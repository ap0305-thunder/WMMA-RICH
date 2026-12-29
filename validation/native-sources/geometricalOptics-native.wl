(* ::Package::"Tags"-><|"PrefixPlus" -> <|Enabled -> False|>, "UppercasePatternBlank" -> <|Enabled -> False|>, "UnexpectedLetterlikeCharacter" -> <|Enabled -> False|>, "SuspiciousBox" -> <|Enabled -> False|>, "UppercasePattern" -> <|Enabled -> False|>, "NoVariables" -> <|"Module" -> <|Enabled -> False|>|>|>:: *)

(* ::Text:: *)
(*This package/notebook does calculations of geometrical optics for a RICH detector, based on own code.*)


(* ::Input::Initialization:: *)
versionTAG="v_06-04-2026";


(* ::Input::Initialization:: *)
(*$NewSymbol=Function[{name,context},If[name==="s",Print["Symbol 's' created in context: ",context,"\n",Stack[_]]]]*)
(**)
(*$NewSymbol=.
$NewSymbol=If[#2=="Global`",Print[" Context: ",#2," new symbol: ",#1]]&;*)
(**)


(* ::Title::Initialization::Closed:: *)
(*---... SETUP*)


(* ::Subtitle::Closed:: *)
(*PREAMBLE*)


(* ::Code::Initialization:: *)
(*\!\( *)
(*TagBox[*)
(*DynamicBox[ToBoxes[FunctionRepository`$c4853f2eca17489d802ba4123575dc13`menu$$, StandardForm],*)
(*ImageSizeCache->{60.958740234375, {7.13232421875, 12.59326171875}}],*)
(*EventHandlerTag[{"MouseEntered" :> (FunctionRepository`$c4853f2eca17489d802ba4123575dc13`menu$$ = FunctionRepository`$c4853f2eca17489d802ba4123575dc13`updateMenu$$[]), Method -> "Preemptive", PassEventsDown -> Automatic, PassEventsUp -> True}]]\)*)
(*\!\(\**)
(*TagBox[GridBox[{*)
(*{*)
(*ButtonBox["\<\"Save a versioned copy\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`saveVersionedCopy[myNotebookInit`versionTAG, NotebookDirectory[]],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Save a txt copy\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>With[{$CellContext`out = myNotebookInit`saveNotebookTextCopy[]}, If[StringQ[$CellContext`out], Print["Saved: ", $CellContext`out]]],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"List init code (prints)\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>Map[Print, myNotebookInit`listInitializationCells[]],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Highlight init cells\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`selectInitializationCells[],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Mark ALL Input cells as initialization\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`markInputCellsAsInitialization[True],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Clear initialization on Input cells\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`markInputCellsAsInitialization[False],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Delete all empty cells\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`deleteAllEmptyCellsInNotebook,*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Export all Output cells to PNG (notebook dir)\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`saveAsPngAllOutputCells[],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Export all Output cells to PDF (notebook dir)\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`saveAsPdfAllOutputCells[],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Show diagnostics\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`showDiagnostics[],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Show error message cells\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>Print[Cells[CellStyle -> {"MSG", "Message"}]],*)
(*Evaluator->Automatic,*)
(*Method->"Preemptive"]}*)
(*},*)
(*DefaultBaseStyle->"Column",*)
(*GridBoxAlignment->{"Columns" -> {{Left}}},*)
(*GridBoxItemSize->{"Columns" -> {{Automatic}}, "Rows" -> {{Automatic}}}],*)
(*"Column"]\)*)


(* ::Subtitle::Closed:: *)
(*COMMON NOTEBOOK SETUP*)


(* ::Subsubtitle::Closed:: *)
(*SCOPE*)


(* ::Input::Initialization:: *)
(*\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550 External Load Tracker\[LongDash]full fixed version \:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550*)
(*\[HorizontalLine]\[HorizontalLine] State \[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]*)
$LoadLog={};
$Tracking=False;
(*\[HorizontalLine]\[HorizontalLine] System-path filter \[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]*)
$SystemPathPatterns={___~~("Wolfram"|"Mathematica"|"SystemFiles"|"Paclets"|"AddOns"|"Applications")~~___,___~~"RichNotebookInit"~~___,___~~".wl",___~~"init.m"};

isSystemPath[sys_String]:=AnyTrue[$SystemPathPatterns,StringMatchQ[sys,#]&];

(*\[HorizontalLine]\[HorizontalLine] Logger (silently drops system paths) \[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]*)
logLoad[type_String,target_String]/;!isSystemPath[target]:=AppendTo[$LoadLog,<|"Type"->type,"Target"->target, "caller nb"->myNotebookInit`nbFileName  ,"Time"->DateString[],"AbsTime"->AbsoluteTime[]|>];

logLoad[_,_]:=Null;

(*\[HorizontalLine]\[HorizontalLine] Hook Get ($Tracking guard prevents infinite recursion) \[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]*)
Unprotect[Get];
Get[file_String,opts___]/;!$Tracking:=Block[{$Tracking=True},logLoad["Get",file];
Get[file,opts]];
Protect[Get];
(*\[HorizontalLine]\[HorizontalLine] Hook Needs \[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]*)
Unprotect[Needs];
Needs[ctx_String,opts___]/;!$Tracking:=Block[{$Tracking=True},logLoad["Needs",ctx];
Needs[ctx,opts]];
Protect[Needs];

(*\[HorizontalLine]\[HorizontalLine] Save log to disk \[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]*)
SaveLoadLog[path_String:"load_log.wdx"]:=(Export[path,$LoadLog];
Print["Log saved to: ",path]);

(*\[HorizontalLine]\[HorizontalLine] Reload log from disk \[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]*)
LoadSavedLog[path_String:"load_log.wdx"]:=($LoadLog=Import[path];
Print["Loaded ",Length[$LoadLog]," entries from: ",path]);

(*\[HorizontalLine]\[HorizontalLine] Summary report \[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]*)
SummarizeLoads[]:=Module[{ds,byType,rows},If[$LoadLog==={},Print["No loads recorded."];Return[]];
ds=Dataset[$LoadLog];
Print["\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501"];
Print["  External Load Summary"];
Print["\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501"];
Print["  Total calls : ",Length[$LoadLog]];
(*Use Counts directly on raw list\[LongDash]no Dataset keys issues*)byType=Counts[$LoadLog[[All,"Type"]]];
Print["  By type:"];
KeyValueMap[Print["    ",#1," \[Rule] ",#2," call(s)"]&,byType];
(*Tally {target,type} pairs directly\[LongDash]no association key unpacking*)rows=ReverseSortBy[Tally[{#["Target"],#["Type"]}&/@$LoadLog],Last];
Print["\n  Calls per target (sorted by frequency):"];
Scan[Print["    ",#[[1,1]],"  [",#[[1,2]],"]  \[Times]",#[[2]]]&,rows];
Print["\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501\:2501"];
ds   (*Dataset renders nicely in the notebook output*)
]

(*\[HorizontalLine]\[HorizontalLine] Reset \[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]\[HorizontalLine]*)
ClearLoadLog[]:=($LoadLog={};Print["Log cleared."]);
(*\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550\:2550*)
Print["Load Tracker ready.  Functions: SummarizeLoads[], ","SaveLoadLog[], LoadSavedLog[], ClearLoadLog[]"];


(* ::Input::Initialization:: *)
ClearLoadLog[]
(* $LoadLog *)(* Dataset[$LoadLog]*)


(* ::Input::Initialization:: *)
SummarizeLoads[]


(* ::Subsubtitle::Closed:: *)
(*INIT*)


(* ::Input::Initialization:: *)
(*TO FIX*)
(*SetDirectory[NotebookDirectory[]];Needs["packageLoadDebugger`"];installPackageLoadDebugger[];clearPackageLoadLog[]*)


(* ::Input::Initialization:: *)
(*TO FIX*)
(*Needs["myNotebookInit`"];*)(*check with loadMyFile: with package can use Needs instead; with notebook need to Get*)
(*Needs["base`"];*)(*check with loadMyFile: with package can use Needs instead; with notebook need to Get*)
(*Needs["statDataAnal`"];*)(*check with loadMyFile: with package can use Needs instead; with notebook need to Get*)
(**)


(* ::Input::Initialization:: *)
(*Off[Unset::norep];*)(*for superClearSet complaints...*)


(* ::Input::Initialization::Closed:: *)
(* ::Section::Initialization::*)
(*Notebook bootstrap (WL 14.3)*)
Module[{dir,pkg},
dir=Quiet@NotebookDirectory[];
If[!StringQ[dir],dir=$HomeDirectory];(*unsaved notebook fallback*)
pkg=FileNameJoin[{dir,"myNotebookInit.wl"}];
If[!FileExistsQ[pkg],MessageDialog["Missing myNotebookInit.wl at:\n"<>pkg];Return[$Failed];];
Get[pkg];
Print@Column[{
Button["Save a versioned copy",myNotebookInit`saveVersionedCopy[myNotebookInit`versionTAG,$dirSave],Method->"Queued"],Button["Save a txt copy",With[{out=myNotebookInit`saveNotebookTextCopy[]},If[StringQ[out],Print["Saved: ",out]]],Method->"Queued"],Button["List init code (prints)",Print/@myNotebookInit`listInitializationCells[],Method->"Queued"],Button["Highlight init cells",myNotebookInit`selectInitializationCells[],Method->"Queued"],Button["Mark ALL Input cells as initialization",myNotebookInit`markInputCellsAsInitialization[True],Method->"Queued"],Button["Clear initialization on Input cells",myNotebookInit`markInputCellsAsInitialization[False],Method->"Queued"],Button["Delete all empty cells",myNotebookInit`deleteAllEmptyCellsInNotebook,Method->"Queued"],Button["Export all Output cells to PNG (notebook dir)",myNotebookInit`saveAsPngAllOutputCells[],Method->"Queued"],Button["Export all Output cells to PDF (notebook dir)",myNotebookInit`saveAsPdfAllOutputCells[],Method->"Queued"],Button["Show diagnostics",myNotebookInit`showDiagnostics[],Method->"Queued"],
Button["Show error message cells",Print[Cells[CellStyle->{"MSG","Message"}]],Method->"Preemptive"]
}]
];

(*Apply default options+optional stylesheet+optional session init*)
myNotebookInit`applyNotebookDefaults[];
myNotebookInit`loadSessionInit[];
myNotebookInit`manageMyStyleNotebook[];
myNotebookInit`applyStyleSheetIfPresent["myStyle.nb"];
(*For string patterns,Information gives a clickable list of matching symbols:*)
Information["myNotebookInit`*","Usage"]


(* ::Print::Closed:: *)
(*SequenceForm["OK -- myStyle.nb already in StyleSheets: ", "C:\\Users\\Ale\\AppData\\Roaming\\Wolfram\\SystemFiles\\FrontEnd\\StyleSheets\\myStyle.nb"]*)


(* ::Print:: *)
(*\!\( *)
(*TagBox[GridBox[{*)
(*{*)
(*ButtonBox["\<\"Save a versioned copy\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`saveVersionedCopy[myNotebookInit`versionTAG, $CellContext`$dirSave],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Save a txt copy\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>With[{$CellContext`out = myNotebookInit`saveNotebookTextCopy[]}, If[StringQ[$CellContext`out], Print["Saved: ", $CellContext`out]]],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"List init code (prints)\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>Map[Print, myNotebookInit`listInitializationCells[]],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Highlight init cells\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`selectInitializationCells[],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Mark ALL Input cells as initialization\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`markInputCellsAsInitialization[True],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Clear initialization on Input cells\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`markInputCellsAsInitialization[False],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Delete all empty cells\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`deleteAllEmptyCellsInNotebook,*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Export all Output cells to PNG (notebook dir)\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`saveAsPngAllOutputCells[],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Export all Output cells to PDF (notebook dir)\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`saveAsPdfAllOutputCells[],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Show diagnostics\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`showDiagnostics[],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Show error message cells\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>Print[Cells[CellStyle -> {"MSG", "Message"}]],*)
(*Evaluator->Automatic,*)
(*Method->"Preemptive"]}*)
(*},*)
(*DefaultBaseStyle->"Column",*)
(*GridBoxAlignment->{"Columns" -> {{Left}}},*)
(*GridBoxItemSize->{"Columns" -> {{Automatic}}, "Rows" -> {{Automatic}}}],*)
(*"Column"]\)*)


(* ::Print:: *)
(*"------------------------------------------------------"*)


(* ::Print:: *)
(*"   (none)"*)


(* ::Print:: *)
(*"\nLoaded lowercase packages NOT on $ContextPath:"*)


(* ::Print:: *)
(*"   myNotebookInit`Private`"*)


(* ::Print:: *)
(*"\nRecently created lowercase contexts:"*)


(* ::Print:: *)
(*"   myNotebookInit`"*)


(* ::Print:: *)
(*"\nYour loaded packages (lowercase only):"*)


(* ::Print:: *)
(*"   System`"*)


(* ::Print:: *)
(*"   myNotebookInit`"*)


(* ::Print:: *)
(*"\n$ContextPath    :"*)


(* ::Print:: *)
(*SequenceForm["$Context        : ", "myNotebookInit`"]*)


(* ::Print:: *)
(*"---------------- Context Diagnostics ----------------"*)


(* ::Print:: *)
(*\!\( *)
(*TagBox[*)
(*TagBox[GridBox[{*)
(*{"\<\"applySettings\"\>"},*)
(*{"\<\"availableSettings\"\>"},*)
(*{"\<\"bannerLine\"\>"},*)
(*{"\<\"bigBanner\"\>"},*)
(*{"\<\"cellsByStyle\"\>"},*)
(*{"\<\"cellStylesEditorPalette\"\>"},*)
(*{"\<\"cellStylesScannerPalette\"\>"},*)
(*{"\<\"checkNewCreatedSymbols\"\>"},*)
(*{"\<\"checkProtection\"\>"},*)
(*{"\<\"deleteAllEmptyCellsInNotebook\"\>"},*)
(*{"\<\"ensureNotebookSaved\"\>"},*)
(*{"\<\"exportGraphicsToPDF\"\>"},*)
(*{"\<\"initialContexts\"\>"},*)
(*{"\<\"killStop\"\>"},*)
(*{"\<\"listInitializationCells\"\>"},*)
(*{"\<\"loadMyFile\"\>"},*)
(*{"\<\"manageMyStyleNotebook\"\>"},*)
(*{"\<\"markInputCellsAsInitialization\"\>"},*)
(*{"\<\"midBanner\"\>"},*)
(*{"\<\"miniBanner\"\>"},*)
(*{"\<\"nb\"\>"},*)
(*{"\<\"nbFileBaseName\"\>"},*)
(*{"\<\"nbFileDirectory\"\>"},*)
(*{"\<\"nbFileName\"\>"},*)
(*{"\<\"notebookPathInfo\"\>"},*)
(*{"\<\"prettyPrintedCellStyleNumber\"\>"},*)
(*{"\<\"printA\"\>"},*)
(*{"\<\"printD\"\>"},*)
(*{"\<\"removeSettings\"\>"},*)
(*{"\<\"safeNotebookBaseName\"\>"},*)
(*{"\<\"safeNotebookDirectory\"\>"},*)
(*{"\<\"safeNotebookFileName\"\>"},*)
(*{"\<\"saveAsPdfAllOutputCells\"\>"},*)
(*{"\<\"saveAsPngAllOutputCells\"\>"},*)
(*{"\<\"saveNotebookTextCopy\"\>"},*)
(*{"\<\"saveVersionedCopy\"\>"},*)
(*{"\<\"selectInitializationCells\"\>"},*)
(*{"\<\"setProtection\"\>"},*)
(*{"\<\"showContextInfo\"\>"},*)
(*{"\<\"showDiagnostics\"\>"},*)
(*{"\<\"showIt\"\>"},*)
(*{"\<\"smallBanner\"\>"},*)
(*{"\<\"superClearSet\"\>"},*)
(*{"\<\"timeBanner\"\>"},*)
(*{"\<\"timeStamp\"\>"},*)
(*{"\<\"versionTAG\"\>"},*)
(*{"\<\"$myNotebookInitLoaded\"\>"}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.5599999999999999]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.4]}, Offset[0.2]}}],*)
(*Column],*)
(*Function[BoxForm`e$, TableForm[BoxForm`e$]]]\)*)


(* ::Print:: *)
(*"---------------- NEWLY DEFINED SYMBOLS ----------------"*)


(* ::Print:: *)
(*"============================================================"*)


(* ::Print:: *)
(*SequenceForm[" Context: ", "myNotebookInit`Private`"]*)


(* ::Print:: *)
(*SequenceForm[" Kernel: ", "14.3.0 for Microsoft Windows (64-bit) (July 8, 2025)"]*)


(* ::Print:: *)
(*SequenceForm[" myNotebookInit  loaded  |  Version: ", "v.18-03-2026"]*)


(* ::Print:: *)
(*"============================================================"*)


(* ::Print:: *)
(*"*==================================================================================================*"*)


(* ::Print:: *)
(*"***----------------------------------- myNotebookInit ---------------------------------------------***"*)


(* ::Print:: *)
(*"*||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||*"*)


(* ::Print:: *)
(*"*==================================================================================================*"*)


(* ::Print:: *)
(*SequenceForm[" Context: ", "Global`", " new symbol: ", "out"]*)


(* ::Print:: *)
(*SequenceForm[" Context: ", "Global`", " new symbol: ", "$dirSave"]*)


(* ::Print:: *)
(*SequenceForm[" Context: ", "Global`", " new symbol: ", "pkg"]*)


(* ::Print:: *)
(*SequenceForm[" Context: ", "Global`", " new symbol: ", "dir"]*)


(* ::Print:: *)
(*SequenceForm["OK -- myStyle.nb already in StyleSheets: ", "C:\\Users\\Ale\\AppData\\Roaming\\Wolfram\\SystemFiles\\FrontEnd\\StyleSheets\\myStyle.nb"]*)


(* ::Print:: *)
(*\!\( *)
(*TagBox[GridBox[{*)
(*{*)
(*ButtonBox["\<\"Save a versioned copy\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`saveVersionedCopy[myNotebookInit`versionTAG, $CellContext`$dirSave],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Save a txt copy\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>With[{$CellContext`out = myNotebookInit`saveNotebookTextCopy[]}, If[StringQ[$CellContext`out], Print["Saved: ", $CellContext`out]]],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"List init code (prints)\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>Map[Print, myNotebookInit`listInitializationCells[]],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Highlight init cells\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`selectInitializationCells[],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Mark ALL Input cells as initialization\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`markInputCellsAsInitialization[True],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Clear initialization on Input cells\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`markInputCellsAsInitialization[False],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Delete all empty cells\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`deleteAllEmptyCellsInNotebook,*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Export all Output cells to PNG (notebook dir)\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`saveAsPngAllOutputCells[],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Export all Output cells to PDF (notebook dir)\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`saveAsPdfAllOutputCells[],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Show diagnostics\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`showDiagnostics[],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Show error message cells\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>Print[Cells[CellStyle -> {"MSG", "Message"}]],*)
(*Evaluator->Automatic,*)
(*Method->"Preemptive"]}*)
(*},*)
(*DefaultBaseStyle->"Column",*)
(*GridBoxAlignment->{"Columns" -> {{Left}}},*)
(*GridBoxItemSize->{"Columns" -> {{Automatic}}, "Rows" -> {{Automatic}}}],*)
(*"Column"]\)*)


(* ::Print:: *)
(*"------------------------------------------------------"*)


(* ::Print:: *)
(*"   (none)"*)


(* ::Print:: *)
(*"\nLoaded lowercase packages NOT on $ContextPath:"*)


(* ::Print:: *)
(*"   myNotebookInit`Private`"*)


(* ::Print:: *)
(*"\nRecently created lowercase contexts:"*)


(* ::Print:: *)
(*"   myNotebookInit`"*)


(* ::Print:: *)
(*"\nYour loaded packages (lowercase only):"*)


(* ::Print:: *)
(*"   System`"*)


(* ::Print:: *)
(*"   myNotebookInit`"*)


(* ::Print:: *)
(*"\n$ContextPath    :"*)


(* ::Print:: *)
(*SequenceForm["$Context        : ", "myNotebookInit`"]*)


(* ::Print:: *)
(*"---------------- Context Diagnostics ----------------"*)


(* ::Print:: *)
(*\!\( *)
(*TagBox[*)
(*TagBox[GridBox[{*)
(*{"\<\"applySettings\"\>"},*)
(*{"\<\"availableSettings\"\>"},*)
(*{"\<\"bannerLine\"\>"},*)
(*{"\<\"bigBanner\"\>"},*)
(*{"\<\"cellsByStyle\"\>"},*)
(*{"\<\"cellStylesEditorPalette\"\>"},*)
(*{"\<\"cellStylesScannerPalette\"\>"},*)
(*{"\<\"checkNewCreatedSymbols\"\>"},*)
(*{"\<\"checkProtection\"\>"},*)
(*{"\<\"deleteAllEmptyCellsInNotebook\"\>"},*)
(*{"\<\"ensureNotebookSaved\"\>"},*)
(*{"\<\"exportGraphicsToPDF\"\>"},*)
(*{"\<\"initialContexts\"\>"},*)
(*{"\<\"killStop\"\>"},*)
(*{"\<\"listInitializationCells\"\>"},*)
(*{"\<\"loadMyFile\"\>"},*)
(*{"\<\"manageMyStyleNotebook\"\>"},*)
(*{"\<\"markInputCellsAsInitialization\"\>"},*)
(*{"\<\"midBanner\"\>"},*)
(*{"\<\"miniBanner\"\>"},*)
(*{"\<\"nb\"\>"},*)
(*{"\<\"nbFileBaseName\"\>"},*)
(*{"\<\"nbFileDirectory\"\>"},*)
(*{"\<\"nbFileName\"\>"},*)
(*{"\<\"notebookPathInfo\"\>"},*)
(*{"\<\"prettyPrintedCellStyleNumber\"\>"},*)
(*{"\<\"printA\"\>"},*)
(*{"\<\"printD\"\>"},*)
(*{"\<\"removeSettings\"\>"},*)
(*{"\<\"safeNotebookBaseName\"\>"},*)
(*{"\<\"safeNotebookDirectory\"\>"},*)
(*{"\<\"safeNotebookFileName\"\>"},*)
(*{"\<\"saveAsPdfAllOutputCells\"\>"},*)
(*{"\<\"saveAsPngAllOutputCells\"\>"},*)
(*{"\<\"saveNotebookTextCopy\"\>"},*)
(*{"\<\"saveVersionedCopy\"\>"},*)
(*{"\<\"selectInitializationCells\"\>"},*)
(*{"\<\"setProtection\"\>"},*)
(*{"\<\"showContextInfo\"\>"},*)
(*{"\<\"showDiagnostics\"\>"},*)
(*{"\<\"showIt\"\>"},*)
(*{"\<\"smallBanner\"\>"},*)
(*{"\<\"superClearSet\"\>"},*)
(*{"\<\"timeBanner\"\>"},*)
(*{"\<\"timeStamp\"\>"},*)
(*{"\<\"versionTAG\"\>"},*)
(*{"\<\"$myNotebookInitLoaded\"\>"}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.5599999999999999]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.4]}, Offset[0.2]}}],*)
(*Column],*)
(*Function[BoxForm`e$, TableForm[BoxForm`e$]]]\)*)


(* ::Print:: *)
(*"---------------- NEWLY DEFINED SYMBOLS ----------------"*)


(* ::Print:: *)
(*"============================================================"*)


(* ::Print:: *)
(*SequenceForm[" Context: ", "myNotebookInit`Private`"]*)


(* ::Print:: *)
(*SequenceForm[" Kernel: ", "14.3.0 for Microsoft Windows (64-bit) (July 8, 2025)"]*)


(* ::Print:: *)
(*SequenceForm[" myNotebookInit  loaded  |  Version: ", "v.18-03-2026"]*)


(* ::Print:: *)
(*"============================================================"*)


(* ::Print:: *)
(*"*==================================================================================================*"*)


(* ::Print:: *)
(*"***----------------------------------- myNotebookInit ---------------------------------------------***"*)


(* ::Print:: *)
(*"*||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||*"*)


(* ::Print:: *)
(*"*==================================================================================================*"*)


(* ::Print:: *)
(*SequenceForm[" Context: ", "Global`", " new symbol: ", "out"]*)


(* ::Print:: *)
(*SequenceForm[" Context: ", "Global`", " new symbol: ", "$dirSave"]*)


(* ::Print:: *)
(*SequenceForm[" Context: ", "Global`", " new symbol: ", "pkg"]*)


(* ::Print:: *)
(*SequenceForm[" Context: ", "Global`", " new symbol: ", "dir"]*)


(* ::Print:: *)
(*SequenceForm["OK -- myStyle.nb already in StyleSheets: ", "C:\\Users\\Ale\\AppData\\Roaming\\Wolfram\\SystemFiles\\FrontEnd\\StyleSheets\\myStyle.nb"]*)


(* ::Print:: *)
(*\!\( *)
(*TagBox[GridBox[{*)
(*{*)
(*ButtonBox["\<\"Save a versioned copy\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`saveVersionedCopy[myNotebookInit`versionTAG, $CellContext`$dirSave],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Save a txt copy\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>With[{$CellContext`out = myNotebookInit`saveNotebookTextCopy[]}, If[StringQ[$CellContext`out], Print["Saved: ", $CellContext`out]]],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"List init code (prints)\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>Map[Print, myNotebookInit`listInitializationCells[]],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Highlight init cells\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`selectInitializationCells[],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Mark ALL Input cells as initialization\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`markInputCellsAsInitialization[True],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Clear initialization on Input cells\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`markInputCellsAsInitialization[False],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Delete all empty cells\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`deleteAllEmptyCellsInNotebook,*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Export all Output cells to PNG (notebook dir)\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`saveAsPngAllOutputCells[],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Export all Output cells to PDF (notebook dir)\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`saveAsPdfAllOutputCells[],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Show diagnostics\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>myNotebookInit`showDiagnostics[],*)
(*Evaluator->Automatic,*)
(*Method->"Queued"]},*)
(*{*)
(*ButtonBox["\<\"Show error message cells\"\>",*)
(*Appearance->Automatic,*)
(*ButtonFunction:>Print[Cells[CellStyle -> {"MSG", "Message"}]],*)
(*Evaluator->Automatic,*)
(*Method->"Preemptive"]}*)
(*},*)
(*DefaultBaseStyle->"Column",*)
(*GridBoxAlignment->{"Columns" -> {{Left}}},*)
(*GridBoxItemSize->{"Columns" -> {{Automatic}}, "Rows" -> {{Automatic}}}],*)
(*"Column"]\)*)


(* ::Print:: *)
(*"------------------------------------------------------"*)


(* ::Print:: *)
(*"   (none)"*)


(* ::Print:: *)
(*"\nLoaded lowercase packages NOT on $ContextPath:"*)


(* ::Print:: *)
(*"   myNotebookInit`Private`"*)


(* ::Print:: *)
(*"\nRecently created lowercase contexts:"*)


(* ::Print:: *)
(*"   myNotebookInit`"*)


(* ::Print:: *)
(*"\nYour loaded packages (lowercase only):"*)


(* ::Print:: *)
(*"   System`"*)


(* ::Print:: *)
(*"   myNotebookInit`"*)


(* ::Print:: *)
(*"\n$ContextPath    :"*)


(* ::Print:: *)
(*SequenceForm["$Context        : ", "myNotebookInit`"]*)


(* ::Print:: *)
(*"---------------- Context Diagnostics ----------------"*)


(* ::Print:: *)
(*\!\( *)
(*TagBox[*)
(*TagBox[GridBox[{*)
(*{"\<\"applySettings\"\>"},*)
(*{"\<\"availableSettings\"\>"},*)
(*{"\<\"bannerLine\"\>"},*)
(*{"\<\"bigBanner\"\>"},*)
(*{"\<\"cellsByStyle\"\>"},*)
(*{"\<\"cellStylesEditorPalette\"\>"},*)
(*{"\<\"cellStylesScannerPalette\"\>"},*)
(*{"\<\"checkNewCreatedSymbols\"\>"},*)
(*{"\<\"checkProtection\"\>"},*)
(*{"\<\"deleteAllEmptyCellsInNotebook\"\>"},*)
(*{"\<\"ensureNotebookSaved\"\>"},*)
(*{"\<\"exportGraphicsToPDF\"\>"},*)
(*{"\<\"initialContexts\"\>"},*)
(*{"\<\"killStop\"\>"},*)
(*{"\<\"listInitializationCells\"\>"},*)
(*{"\<\"loadMyFile\"\>"},*)
(*{"\<\"manageMyStyleNotebook\"\>"},*)
(*{"\<\"markInputCellsAsInitialization\"\>"},*)
(*{"\<\"midBanner\"\>"},*)
(*{"\<\"miniBanner\"\>"},*)
(*{"\<\"nb\"\>"},*)
(*{"\<\"nbFileBaseName\"\>"},*)
(*{"\<\"nbFileDirectory\"\>"},*)
(*{"\<\"nbFileName\"\>"},*)
(*{"\<\"notebookPathInfo\"\>"},*)
(*{"\<\"prettyPrintedCellStyleNumber\"\>"},*)
(*{"\<\"printA\"\>"},*)
(*{"\<\"printD\"\>"},*)
(*{"\<\"removeSettings\"\>"},*)
(*{"\<\"safeNotebookBaseName\"\>"},*)
(*{"\<\"safeNotebookDirectory\"\>"},*)
(*{"\<\"safeNotebookFileName\"\>"},*)
(*{"\<\"saveAsPdfAllOutputCells\"\>"},*)
(*{"\<\"saveAsPngAllOutputCells\"\>"},*)
(*{"\<\"saveNotebookTextCopy\"\>"},*)
(*{"\<\"saveVersionedCopy\"\>"},*)
(*{"\<\"selectInitializationCells\"\>"},*)
(*{"\<\"setProtection\"\>"},*)
(*{"\<\"showContextInfo\"\>"},*)
(*{"\<\"showDiagnostics\"\>"},*)
(*{"\<\"showIt\"\>"},*)
(*{"\<\"smallBanner\"\>"},*)
(*{"\<\"superClearSet\"\>"},*)
(*{"\<\"timeBanner\"\>"},*)
(*{"\<\"timeStamp\"\>"},*)
(*{"\<\"versionTAG\"\>"},*)
(*{"\<\"$myNotebookInitLoaded\"\>"}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.5599999999999999]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.4]}, Offset[0.2]}}],*)
(*Column],*)
(*Function[BoxForm`e$, TableForm[BoxForm`e$]]]\)*)


(* ::Print:: *)
(*"---------------- NEWLY DEFINED SYMBOLS ----------------"*)


(* ::Print:: *)
(*"============================================================"*)


(* ::Print:: *)
(*SequenceForm[" Context: ", "myNotebookInit`Private`"]*)


(* ::Print:: *)
(*SequenceForm[" Kernel: ", "14.3.0 for Microsoft Windows (64-bit) (July 8, 2025)"]*)


(* ::Print:: *)
(*SequenceForm[" myNotebookInit  loaded  |  Version: ", "v.18-03-2026"]*)


(* ::Print:: *)
(*"============================================================"*)


(* ::Print:: *)
(*"*==================================================================================================*"*)


(* ::Print:: *)
(*"***----------------------------------- myNotebookInit ---------------------------------------------***"*)


(* ::Print:: *)
(*"*||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||*"*)


(* ::Print:: *)
(*"*==================================================================================================*"*)


(* ::Print:: *)
(*SequenceForm[" Context: ", "Global`", " new symbol: ", "out"]*)


(* ::Print:: *)
(*SequenceForm[" Context: ", "Global`", " new symbol: ", "$dirSave"]*)


(* ::Print:: *)
(*SequenceForm[" Context: ", "Global`", " new symbol: ", "pkg"]*)


(* ::Print:: *)
(*SequenceForm[" Context: ", "Global`", " new symbol: ", "dir"]*)


(* ::Print:: *)
(*"---------------- NEWLY DEFINED SYMBOLS ---------------f-"*)


(* ::Input::Initialization:: *)
myNotebookInit`loadMyFile["myDockedCells.wl"]


(* ::Input::Initialization:: *)
checkProtection[{$dirBackup,$dirSWRoot,$dirSW,$dirSave,$dirOut}];
setProtection[{$dirBackup,$dirSWRoot,$dirSW,$dirSave,$dirOut},False]
ClearAll[$dirBackup,$dirSWRoot,$dirSW,$dirOut]
$dirBackup="C:\\Users\\Ale\\My Drive\\Mathematica";
$dirSWRoot="D:\\Users\\Ale\\Mathematica";
$dirSW="";
$dirSave=NotebookDirectory[]<>"\\___save";
$dirOut="C:\\TEMP\\";
setProtection[{$dirBackup,$dirSWRoot,$dirSW,$dirSave,$dirOut},True];


(* ::Input::Initialization:: *)
Print@navHistory;


(* ::Input::Initialization:: *)
$trackedContext=$Context;
$trackedPath=$ContextPath;
$Post=Function[expr,
If[$Context=!=$trackedContext,
Print["Changed Context to: ",$Context];
$trackedContext=$Context
];
If[$ContextPath=!=$trackedPath,
Print["Changed ContextPath to: ",$ContextPath];
$trackedPath=$ContextPath];
expr];


(* ::Subsubtitle::Initialization::Closed:: *)
(*BASE OPTIONS*)


(* ::Input::Initialization:: *)
(*Once[*)myNotebookInit`loadMyFile["cellStyleDataRules.m"](*,"Notebook"]*)


(* ::Input::Initialization:: *)
nb[]:=EvaluationNotebook[];
nbFileName:=NotebookFileName[EvaluationNotebook[]];
nbFileDirectory:=NotebookDirectory[EvaluationNotebook[]];
nbFileBaseName:=FileBaseName[EvaluationNotebook[]FileName];
printD[nb[]];
printD[nbFileName];
printD[nbFileDirectory];
printD[nbFileBaseName ];


(* ::Input::Initialization:: *)
$HistoryLength=100;
applySettings["finalNotebook"]:=applySettings[{"visual","window","title","privateNotebookOptions","showCellLabelOff","autoGeneratedPackageNone","autoMultiplicationSymbol","initializationCellHandling","outputSizeLimit","dynamicUpdatingNotebook"}];
SetOptions[EvaluationNotebook[],StyleDefinitions->FileNameJoin[{NotebookDirectory[],"myStyle.nb"}]];


(* ::Input::Initialization:: *)
(*FrontEndExecute[FrontEndToken[nb,"SelectAll"]]*)
(*FrontEndTokenExecute["SelectionCloseAllGroups"]*)
(*FrontEndTokenExecute["SelectionOpenAllGroups"]*)


(* ::Subsubtitle::Initialization::Closed:: *)
(*DETECT AND LOG SOME PROPERTIES OF THIS NOTEBOOK*)


(* ::Input::Initialization:: *)
(*NotebookTools`StylesheetsDump`stylesInAllStylesheets[EvaluationNotebook[]]//Short//Sort*)
(* StyleManager`OpenStyleManager : This does nothing other than trigger the auto-loading of certain symbols.*)
(*StyleManager`OpenStyleManager*)
(*StyleManager`OpenStyleManager[] : open palette*)
(**)
(* to autoload symbols // needed // https://mathematica.stackexchange.com/questions/156437/how-to-list-all-styles-for-current-notebook *)
(*Print@EvaluationNotebook[]//NotebookTools`StylesheetsDump`styleMenuStyles//Map[First];*)
(*thisNbCellsStyles=EvaluationNotebook[]//NotebookTools`StylesheetsDump`styleMenuStyles//Map[First];*)
(*TableForm[Transpose@{thisNbCellsStyles,numberOfCellsPerStyle=Length[Cells[CellStyle->#]]&/@thisNbCellsStyles},TableAlignments->Right]*)
(*Print@Total@numberOfCellsPerStyle;*)
(*printD@Length@Cells[];*)


(* ::Input::Initialization:: *)
(*SetOptions[nb,DockedCells->{Cell[BoxData[ToBoxes[ResourceFunction["NotebookOutlineMenu"][nb]]]]}]*)


(* ::Input::Initialization:: *)
(* output/print cells *)
If[Length@Cells[CellStyle->"Output"]>0,Echo@Cells[CellStyle->"Output"];Print[      "Length@Cells[CellStyle->Output]  ",       Length@Cells[CellStyle->"Output"]      ]];
If[Length@Cells[CellStyle->"Print"]>0,Echo@Cells[CellStyle->"Print"];Print[     "Length@Cells[CellStyle->Print]  ",Length@Cells[CellStyle->"Print"]    ]];
(**)


(* ::Input::Initialization:: *)
(* Cells type inventory for this notebook *)
prettyPrintedCellStyleNumber;
(**)


(* ::Subsubtitle::Closed:: *)
(*END*)


(* ::Input::Initialization:: *)
Print["*==================================================================================================*"];
Print["*||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||*"];
Print["***--- geometricalOptics ---***"];
Print["*VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV*"];
Print["*==================================================================================================*"];


(* ::Subtitle::Initialization::Closed:: *)
(*THIS NOTEBOOK INITIALIZATION*)


(* ::Subsubtitle::Initialization::Closed:: *)
(*INIT*)


(* ::Input::Initialization:: *)
Print[" ************************************************************************************************* "];
Print[" Start running  ",theTimeStamp=timeStamp];
Print[" t0=AbsoluteTime[]   ",t0=AbsoluteTime[]];
Print[" ************************************************************************************************* "];
thisTimeStamp:=theTimeStamp<>"--"<>ToString[Round[1000000*(1000000+(AbsoluteTime[]-t0))]]


(* ::Subsubtitle::Initialization:: *)
(*notes to remember*)


(* ::Subsubtitle::Initialization::Closed:: *)
(*MY LIBRARIES*)


(* ::Input::Initialization:: *)
$Context 
$ContextPath 
checkNewCreatedSymbols[]


(* ::Input::Initialization:: *)
(**************************************************************************************************)
(* my personal stuff *)
(**************************************************************************************************)



(* ::Input::Initialization:: *)
(**************************************************************************************************)
(* rich *)
(**************************************************************************************************)
checkNewCreatedSymbols[]
(*Once[*)
myNotebookInit`loadMyFile["RICH.m"]
(*,"KernelSession"];*)
checkNewCreatedSymbols[]


(* ::Subsubtitle::Initialization::Closed:: *)
(*stuff specific to this notebook*)


(* ::Section::Initialization::Closed:: *)
(*functions*)


(* ::Input:: *)
(*ClearAll[clearAllProtected];*)
(*clearAllProtected[x_]:=Module[{},*)
(*Unprotect[x];*)
(*ClearAll[x];*)
(*Return[]*)
(*];*)
(*SetAttributes[clearAllProtected,HoldAll];*)
(*SetAttributes[clearAllProtected,Listable];*)


(* ::Input:: *)
(*(*fff[x_]:=Sort[DeleteDuplicates[*)
(*Select[*)
(*First[StringSplit[#,"$"]]&/@x*)
(*,*)
(*StringTake[#,1]&/@x=="a"*)
(*]*)
(*]];(*TO DO BETTER WITH TEMPORARY ATTRIBUTE*)*)
(*tentativeListOfOpticsVariables=fff/@tentativeListOfOpticsVariables*)
(*TableForm[Transpose@{tentativeListOfOpticsVariables,ToExpression[tentativeListOfOpticsVariables]}(*,TableAlignments->Center*)]*)
(**)
(*fff["acrossPriMir$"]*)*)


(* ::Section::Initialization::Closed:: *)
(*options*)


(* ::Input::Initialization:: *)
SetOptions[{LogPlot,Plot,Graphics,ListPlot,Histogram},Ticks->{Automatic,Automatic}];
SetOptions[{LogPlot,Plot,Graphics,ListPlot,Histogram},AxesOrigin->{0,0}];
SetOptions[{LogPlot,Plot,(*Graphics,*)ListPlot,Histogram},Frame->True];
SetOptions[{Graphics},AspectRatio->Automatic];
SetOptions[TableForm,TableAlignments->Center](*works?????*);


(* ::Subsubtitle::Initialization::Closed:: *)
(*loading other packages*)


(* ::Section::Initialization::Closed:: *)
(*authorTools*)


(* ::Input::Initialization:: *)
(*<<AuthorTools`OpenAuthorTool[]*)


(* ::Subtitle::Initialization::Closed:: *)
(*END ALL SETUP*)


(* ::Subsubtitle::Initialization::Closed:: *)
(*END*)


(* ::Input::Initialization:: *)
(**)
(*NotebookDelete[Cells[nb,CellStyle\[Rule]{"Output"}]];*)
(*NotebookDelete[Cells[nb,GeneratedCell\[Rule]True]];*)
(*FrontEndExecute[FrontEndToken["DeleteGeneratedCells"]]*)
(**)
bigBanner[" FINISHING INITIALIZATION "]
(**)
(*FrontEndExecute[FrontEndToken[nb,"SelectAll"]];*)
(*FrontEndTokenExecute["SelectionCloseAllGroups"];*)
(*FrontEndTokenExecute["SelectionOpenAllGroups"]*)
(**)


(* ::Input::Initialization:: *)
Cells[CellStyle->{"MSG","Message"}]
(*Cells[CellStyle\[Rule]{"Print","Output"}]*)


(* ::Input::Initialization:: *)
$Context
$ContextPath


(* ::Input::Initialization:: *)
(*bigBanner[" killStop "];killStop*)


(* ::Title::Initialization:: *)
(*---... geometricalOptics*)


(* ::Subtitle::Initialization:: *)
(*>>> INIT PACKAGE*)


(* ::Input::Initialization:: *)
BeginPackage["geometricalOptics`",{"rich`","base`","statDataAnal`"}]
(**)
Print[" loading geometricalOptics "]



(* ::Subsubtitle::Initialization::Closed:: *)
(*GENERAL DEFINITIONS FOR THIS NOTEBOOK*)


(* ::Section::Initialization::Closed:: *)
(*definitions*)


(* ::Input::Initialization:: *)
(* Temporary assumptions for the init part vector analysis *)
(* 2026-12-26: the assumptions found here are put back at the end of the package. Before, the temporary ones stayed after the load *)
geometricalOptics`Private`assumptionsBefore=$Assumptions;
$Assumptions={(a|b|c|\[Alpha]|\[Alpha]1|\[Alpha]2|\[Nu]|p0|x0|xp|rc|p1|p2|n|u|n0)\[Element]Vectors[3,Reals],(k|t|t1|t2)\[Element]Reals};


(* ::Section::Initialization::Closed:: *)
(*formulas*)


(* ::Input::Initialization:: *)
TensorExpand[(b\[Cross]c) . a,Assumptions->a\[Element]Vectors[3,Reals]]
(a\[Cross]b) . c//TensorExpand
a\[Cross](b\[Cross]c)//TensorExpand
(a\[Cross]b)\[Cross]c==-c\[Cross](a\[Cross]b)==-a(b . c)+b(a . c)//TensorExpand
a\[Cross](b\[Cross](c\[Cross]d))==b(a . (c\[Cross]d))-(a . b)c\[Cross]d//TensorExpand
ap=b\[Cross]c/a . b\[Cross]c;bp=c\[Cross]a/a . b\[Cross]c;cp=a\[Cross]b/a . b\[Cross]c;
Outer[Dot,{a,b,c},{ap,bp,cp}]//TensorExpand
TensorExpand[(p1\[Cross]p2) . (p1\[Cross]p2)]
assumptions=Element[#,Vectors[2,Reals]]&/@{a,b};
Reduce@TensorReduce[(a+b) . (a+b)==(a-b) . (a-b),Assumptions->assumptions]
ClearAll[pV1,pV2,pV3,qV1,m]
pV1/:pV1 . pV1:=m^2;
pV2/:pV1 . pV2:=0;
TensorExpand[2(pV1 . qV1)(pV3 . pV2)+(pV1 . pV2)^2+3(pV1 . pV1)^2,Assumptions->(pV1|pV2|pV3|qV1)\[Element]Vectors[d]]
TensorExpand[Dot[a,k(b)],Assumptions->k\[Element]Reals]
TensorExpand[Dot[a,(y . u)b],Assumptions->k\[Element]Reals]
TensorExpand[Dot[a,perpComp[a,n]]]/.n->UnitVector[3,2]


(* ::Input::Initialization:: *)
(**************************************************************************************************)
(**)
(**************************************************************************************************)
ClearAll[normalVector,fn];
fn[x_,y_,z_]:=(10r^2-r*x^2-5y^2-4z^2)
(* 2026-12-24: corrected. The surface is fn[x,y,z]==0: its normal is the gradient of fn, divided by its length. Before, func, that has
   three variables, was called with two, and the result contained derivatives that were not calculated *)
normalVector[fn_,x1_,y1_,z1_]:=Module[{nv,func,x,y,z},
func[x_,y_,z_]=fn[x,y,z];
nv={D[func[x,y,z],x],D[func[x,y,z],y],D[func[x,y,z],z]}/.{x->x1,y->y1,z->z1};
nv=nv/Sqrt[nv . nv];
Return[Assuming[r>0,Simplify@nv]]
]
normalVector[fn,110,0,6]/.r->10//FullSimplify//N


(* ::Input::Initialization:: *)
(**************************************************************************************************)
(**)
(**************************************************************************************************)
Clear[module];
module[x_]:=Sqrt[Dot[x,x]];
(**)
Clear[paraComp];
paraComp[\[Alpha]_,\[Nu]_]:=Module[{result,assumptions},
assumptions=(\[Alpha]|\[Nu])\[Element]Vectors[3,Reals];
If[assumptions!=True,Return["ERROR"]];
result=Simplify[TensorReduce[\[Nu] (\[Alpha] . \[Nu])/(\[Nu] . \[Nu])],assumptions];
Return[result]
];
(**)
Clear[perpComp];
perpComp[\[Alpha]_,\[Nu]_]:=Module[{result,assumptions},
assumptions=(\[Alpha]|\[Nu])\[Element]Vectors[3,Reals];
If[assumptions!=True,Return["ERROR"]];
result=Simplify[TensorReduce[(\[Nu]\[Cross](\[Alpha]\[Cross]\[Nu]))/(\[Nu] . \[Nu])],assumptions];
Return[result]
];
(**)
(* 2026-12-29: reflect[\[Alpha],\[Nu]] moved to base.wl, where it is one function with the reflect of optics.wl; as before, \[Nu] must be a unit vector *)
(**)
Clear[refract];
refract[\[Alpha]_,\[Nu]_,k_]:=Module[{\[Alpha]1,sinT},
(* k:= n2/n1 *)
(*sinT=Sqrt@Dot[perpComp[\[Alpha],\[Nu]],perpComp[\[Alpha],\[Nu]]];*)
sinT=module[perpComp[\[Alpha],\[Nu]]];
(*Print[sinT];*)
\[Alpha]1=(perpComp[\[Alpha],\[Nu]]/k)+\[Nu]*Sqrt[1-(sinT/k)^2]*Dot[\[Alpha],\[Nu]]/Abs[Dot[\[Alpha],\[Nu]]];
Return[\[Alpha]1]
];
refract[\[Alpha],+\[Nu],k]-refract[\[Alpha],-\[Nu],k]//TensorExpand
(**)


(* ::Input::Initialization:: *)
(**)
(* 2026-12-29: t is local. It was the public t: with a value for t in the kernel nothing was expanded, and a t in expr was expanded and set to 1 *)
taylorSeries[expr_,vars_,start_,order_Integer]:=Module[{t},Normal[Series[expr/. Thread[vars->t*(vars-start)+start],{t,0,order}]]/. t->1]
(**)
Normal[Series[f[(x-x0) t+x0,(y-y0) t+y0],{t,0,2}]]/. t->1
(**)
ser=Series[f[x,y],{x,x0,2},{y,y0,2}];
Normal[ser]/.Derivative[m__][f][args__]/;Plus[m]>2:>0
(**)
multiTaylor[f_,{vars_?VectorQ,pt_?VectorQ,n_Integer?NonNegative}]:=Sum[Nest[(vars-pt) . #&,(D[f,{vars,var}]/. Thread[vars->pt]),var]/var!,{var,0,n},Method->"Procedural"]
multiTaylor[f[x,y],{{x,y},{0,0},2}]
f[0,0]+y*Derivative[0,1][f][0,0]+x*Derivative[1,0][f][0,0]+(y*(y*Derivative[0,2][f][0,0]+x*Derivative[1,1][f][0,0])+x*(y*Derivative[1,1][f][0,0]+x*Derivative[2,0][f][0,0]))/2


(* ::Input::Initialization:: *)
(**************************************************************************************************)
(**)
(**************************************************************************************************)
cosAngleLineLine[u_,\[Nu]_]:=
FullSimplify[Cos[VectorAngle[u,\[Nu]]],(u|\[Nu])\[Element]Vectors[3,Reals]&&$Assumptions];
cosAngleLinePlane[u_,\[Nu]_]:=
FullSimplify[Dot[u,perpComp[u,\[Nu]]]/(Norm[u]*Norm[perpComp[u,\[Nu]]]),(u|\[Nu])\[Element]Vectors[3,Reals]&&$Assumptions];
cosAnglePlanePlane[\[Nu]a1_,\[Nu]a2_,\[Nu]b1_,\[Nu]b2_]:=
FullSimplify[Dot[\[Nu]a1\[Cross]\[Nu]a2,\[Nu]b1\[Cross]\[Nu]b2]/(Norm[\[Nu]a1\[Cross]\[Nu]a2]*Norm[\[Nu]b1\[Cross]\[Nu]b2]),(\[Nu]a1|\[Nu]a2|\[Nu]b1|\[Nu]b2)\[Element]Vectors[3,Reals]&&$Assumptions];


(* ::Input::Initialization:: *)
TensorExpand[Dot[perpComp[u,n],perpComp[u,n]],Assumptions->(u|n)\[Element]Vectors[d]]
TensorExpand[Dot[paraComp[u,n],paraComp[u,n]],Assumptions->(u|n)\[Element]Vectors[d]]
TensorReduce[Dot[paraComp[u,n],perpComp[u,n]],Assumptions->(u|n)\[Element]Vectors[d]]
TensorReduce[u-paraComp[u,n]-perpComp[u,n],Assumptions->(u|n)\[Element]Vectors[d]]


(* ::Input::Initialization:: *)
(* Beware: geodetic circles!!! *)
(* Spherical trigonometry // 3 common-origin unit vectors in space <==> angle between vectors is NOT the same as angle between planes containing vectors *)
(* Plane trigonometry// 3 common-origin unit vectors in plane <==> angle between vectors is ALL the story *)
rule={a . b->Cos[\[Gamma]],b . c->Cos[\[Alpha]],a . c->Cos[\[Beta]],a . a->1,b . b->1,c . c->1};
eq=FullSimplify[Cos[A]-TensorExpand[(a\[Cross]b) . (a\[Cross]c) /(Sqrt[(a\[Cross]b) . (a\[Cross]b)]Sqrt[(a\[Cross]c) . (a\[Cross]c)])]//.rule,Assumptions->{Sin[\[Beta]]>=0, Sin[\[Gamma]]>=0}]
Solve[eq==0,Cos[\[Alpha]]]//Expand


(* ::Input::Initialization:: *)
solSecDeg[a_,b_,c_]:=Module[{s, sol,sol1,sol2},
sol=Solve[a s^2+b s + c == 0,s,Reals];
Simplify[sol,Assumptions->{(a|b|c)\[Element]Reals,a!=0}];
sol1=s/.sol[[1]];
sol2=s/.sol[[2]];
Return[Normal[{sol1,sol2}]]
];
solSecDeg[a,b,c]


(* ::Input::Initialization:: *)
grids[min_,max_,step_:1]:=Table[If[EvenQ[i],{i,Red},{i,Blue}],{i,Ceiling[min],Floor[max],step}];
Graphics[{Circle[{0,0},30]},Frame->True,GridLines->grids]


(* ::Input::Initialization:: *)
(* 2026-12-29: swap[v], for one pair, moved to base.wl, where it is one function with the swap for a list of pairs *)


(* ::Input::Initialization:: *)
1/2 (-(-2 rc . u+2 u . p0)+Sqrt[(-2 rc . u+2 u . p0)^2- 4 (p0 . p0-2 rc . p0+rc . rc-r^2)])//FullSimplify
Dot[u,rc-p0]+Sqrt[  (rc . u-u . p0)^2     -(rc-p0)^2   +r^2  ]
-p0 . p0+2 rc . p0-rc . rc+(rc . u-u . p0)^2//TensorExpand//FullSimplify
solSecDeg[1,(-2 rc . u+2 u . p0),p0 . p0-2 rc . p0+rc . rc]


(* ::Input::Initialization:: *)
TensorReduce[cosAngleLinePlane[u,n],Assumptions->(u|n)\[Element]Vectors[d,Reals]]


(* ::Input::Initialization:: *)
EulerMatrix[{\[Alpha],\[Beta],\[Gamma]}]/.{Cos[x_]:>Subscript[c, x],Sin[x_]:>Subscript[s, x]}//MatrixForm
(* the 3D rotation matrix formed by rotating by \[Alpha] around the initial z axis, then by \[Beta] around the initial y axis, and then by \[Gamma] around the initial x axis *)
RollPitchYawMatrix[{\[Alpha],\[Beta],\[Gamma]}]/.{Cos[x_]:>Subscript[c, x],Sin[x_]:>Subscript[s, x]}//MatrixForm 
tra=TranslationTransform[{x0,y0,z0}]
rot=RotationTransform[\[Theta], {{1,1, 1},{1,-2,1}}]


(* ::Input::Initialization:: *)
(* Rodrigues // unused so far *)
rotMat=TransformationMatrix[rot][[1;;3,1;;3]]
MatrixForm[rotMat]
Tr[rotMat]//FullSimplify
ArcCos[(Tr[rotMat]-1)/2]


(* ::Input::Initialization::"Tags"-><|"NoVariables" -> <|"Module" -> <||>|>|>:: *)
(*(*Block[{sol,x,x0,u,t,n,n0},*)
x[t_]:=x0+t*u;
sol=Solve[TensorExpand[Dot[n,(x[t]-n0)]]==0,{t},Reals];
thePoint:=TensorExpand[x[t]/.sol[[1]]];
theTime:=t/.sol[[1]];
Print[" { theTime , thePoint } = {",theTime,",{",thePoint,"}}"]
Clear[sol];
(*];*)
intersectLineToPlane[n_,n0_,x0_,u_]:=Module[{},Return[{(n.n0-n.x0)/n.u,x0+(u n.n0)/n.u-(u n.x0)/n.u}]];
intersectLineToPlane[n,n0,x0,u]
*)
(*Block[{sol,x,start,velo,t,norm,pnt0},*)
Clear[x,pnt0,norm,velo,start,intersectLineToPlane];
$Assumptions={(start|velo|norm|pnt0)\[Element]Vectors[3,Reals],(k|t|t1|t2)\[Element]Reals};
x[w_]:=start+w*velo;
sol=Solve[TensorExpand[Dot[norm,(x[w]-pnt0)]]==0,w,Reals];
thePoint:=TensorExpand[x[w]/.sol[[1]]];
theTime:=w/.sol[[1]];
Print[" { theTime , thePoint } = {",theTime,",{",thePoint,"}}"];
(*intersectLineToPlane[norm_,pnt0_,start_,velo_]:=Module[{},Return[{(norm.pnt0-norm.start)/norm.velo,start+(velo norm.pnt0)/norm.velo-(velo norm.start)/norm.velo}]];*)
intersectLineToPlane[norm_,pnt0_,start_,velo_]:={(norm . pnt0-norm . start)/norm . velo,start+(velo norm . pnt0)/norm . velo-(velo norm . start)/norm . velo}
(*];*)
intersectLineToPlane[norm,pnt0,start,velo]


(* ::Input::Initialization:: *)
blob[x_]:=Rationalize@Chop@FullSimplify[x,$Assumptions];


(* ::Input::Initialization:: *)
(* always check signs during use... *)
calcVectImpaPar[pole_,strt_,dir_]:=Cross[(strt-pole),dir]/Norm[dir];(* like angular momentum *)
(* calcVectImpaPar[{0,0,0},{1,0,0},{0,1,0}] = {0,0,1} *)
(* 2026-12-24: divided by Norm[dir] and no longer by Norm[dir]^2: calcVectImpaPar is already divided by Norm[dir] once.
   Before, it was right only for a direction of length 1 (half the value for a length of 2), and distancePointToLine below too *)
calcPeriCentPnt[pole_,strt_,dir_]:=Cross[dir,calcVectImpaPar[pole,strt,dir]]/Norm[dir]; (* To the axis/track from the point pole; regardless particle verse *)
(* Simplify[ calcPeriCentPnt[{0,0,0},{1,0,0},Normalize[{0,k,0}]] ,Assumptions->k>0] *)


(* ::Input::Initialization:: *)
distancePointToLine[xp_,x0_,n_]:=Norm[calcPeriCentPnt[xp,x0,n]]


(* ::Input::Initialization:: *)
(* 2026-12-24: where a photon hits a plane, after one reflection on a spherical mirror: the vector formula of
   geometricalOptics.nb, section "elab results", written as a function (step 2 of docs/archive/GEOMETRICAL_OPTICS_REVIEW.md).
   The origin of the coordinates is the centre of curvature of the mirror.
     strt     {x,y,z} of a point of the photon path before the mirror, for example the emission point
     dir      direction of the photon, of any length
     rMirr    radius of curvature of the mirror
     norm     normal to the plane, of any length
     hPlane   the plane is norm . {x,y,z} == hPlane; if pnt is a point of the plane: hPlane = norm . pnt
   It returns {x,y,z} of the hit. Example, the screen at z=f of the notebook: hitAfterMirror[strt,dir,r,{0,0,1},f]
   How the formula is found (u: unit direction; |strt|<rMirr, the photon starts inside the sphere):
     halfChord: half of the chord that the photon line cuts in the sphere; the mirror point is
                strt+(halfChord-strt . u)*u, and there the scalar product of the mirror point and u is halfChord;
     reflected direction: u-2*halfChord*(mirror point)/rMirr^2; its scalar product with norm is -sss/rMirr^2;
     the hit is the point of the reflected line that is on the plane.
   zzz and sss are ZZZ and SSS of the notebook.
   It uses no angles, so it works also for a photon parallel to the z axis. The formula result of the notebook needs the
   angles theta and phi of the photon, and toChrRule, which calculates them, gives 1/0 there.
   Not checked here: if the mirror and the screen are large enough to be hit; if the plane is before or behind the
   mirror point. If the reflected photon is parallel to the plane, sss is 0 and there is no hit (1/0). *)
Clear[hitAfterMirror];
hitAfterMirror[strt_,dir_,rMirr_,norm_,hPlane_]:=Module[{u,halfChord,zzz,sss},
u=dir/Sqrt[dir . dir];
halfChord=Sqrt[rMirr^2-strt . strt+(strt . u)^2];
zzz=rMirr^2-2*strt . strt+2*(strt . u)*(strt . u-halfChord);
sss=2*halfChord*(norm . strt)+zzz*(norm . u);
Return[((2*hPlane*halfChord-rMirr^2*(norm . u))*strt+(rMirr^2*(norm . strt)+hPlane*zzz)*u)/sss]
];

(* 2026-12-24: the paraxial matrix (docs/optics/optics.pdf, section 5) as formulas, for the same optics as hitAfterMirror: one reflection on
   a spherical mirror, then a flat screen. They are the first and second derivatives of hitAfterMirror around a central ray.
   Same arguments: strt and dir are now the start and the direction of the central ray. Use numbers, not symbols.
   The central ray:
     ci, si   cosine and sine of the angle of incidence
     ll, dd   path from the start to the mirror, and from the mirror to the screen
   Two directions perpendicular to the ray: 1 in the plane of incidence, on the side of the normal of the mirror (towards the
   centre of curvature); 2 across it. frameIn, frameOut: these two directions before and after the mirror.
   For a small sideways displacement x and a small change of direction a (tangents), both along frameIn:
     position at the screen  = A . x + B . a      (in the plane perpendicular to the central ray, along frameOut)
     direction at the screen = C . x + D . a
   A, B, C, D are diagonal, with the powers p: 2/(rMirr*ci) for 1 and 2*ci/rMirr for 2:
     A = 1-dd*p,  B = ll+dd-ll*dd*p,  C = -p,  D = 1-ll*p
   Second order: the position on the screen gets also x . dA . a + a . dB . a/2 (the hit is on the real, tilted screen, seen along
   the central ray); so, around a photon with the direction a, A becomes A + dA . a and B becomes B + dB . a.
     dA[[k,j,l]]: second derivative of the position k by the displacement j and the direction l;
     dB[[k,j,l]]: second derivative of the position k by the directions j and l.
   They have the factor si, and a part from the tilt of the screen; tilt: tangents of the tilt in the two directions.
   The names and the signs are those of paraxialMatrix and paraxialSecondOrder (paraxialMatrixOptics.wl), so the result can be
   given to paraxialFocus and paraxialErrorMrad; the frames are different: there direction 1 is in the plane x-y of Optica.
   Not included: the second order displacement x displacement. Flat mirror and quartz window: see mirrorImage and
   matrixAfterMirrorWindow below. *)
Clear[matrixAfterMirror];
matrixAfterMirror[strt_,dir_,rMirr_,norm_,hPlane_]:=Module[{u,halfChord,ci,si,ll,dd,mirr,refl,perp,e1,e2,f1,p,aa,bb,cc,dg,kk,tt,dA,dB},
(* the central ray, as in hitAfterMirror *)
u=dir/Sqrt[dir . dir];
halfChord=Sqrt[rMirr^2-strt . strt+(strt . u)^2];
ll=halfChord-strt . u;
mirr=strt+ll*u;
refl=u-2*halfChord*mirr/rMirr^2;
dd=(hPlane-norm . mirr)/(norm . refl);
perp=Cross[mirr,u];
ci=halfChord/rMirr;
si=Sqrt[perp . perp]/rMirr;
(* the two directions; at normal incidence there is no plane of incidence: any two directions are good *)
If[si<10^-9,perp=Cross[u,If[Abs[u[[1]]]<0.9,{1,0,0},{0,1,0}]]];
e2=perp/Sqrt[perp . perp];
e1=Cross[e2,u];
f1=e1-2*(mirr . e1)*mirr/rMirr^2;
(* first order: the two elements of the diagonal of A, B, C, D *)
p={2/(rMirr*ci),2*ci/rMirr};
aa=1-dd*p;
bb=ll+dd-ll*dd*p;
cc=-p;
dg=1-ll*p;
(* second order, screen perpendicular to the central ray *)
kk=2*si/rMirr^2;
dA=ConstantArray[0,{2,2,2}];
dB=ConstantArray[0,{2,2,2}];
dA[[1,1,1]]=kk*(ll*dd+(ll-dd)*rMirr*ci)/ci^3;
dA[[1,2,2]]=kk*(ll*dd*(1+2*ci^2)-(ll+dd)*rMirr*ci)/ci;
dA[[2,1,2]]=-kk*(ll*dd-(ll-dd)*rMirr*ci)/ci;
dA[[2,2,1]]=-kk*(ll*dd-(ll+dd)*rMirr*ci)/ci;
dB[[1,1,1]]=kk*ll*(ll*dd+(ll-2*dd)*rMirr*ci)/ci^3;
dB[[1,2,2]]=kk*ll*(ll*dd*(1+2*ci^2)-(ll+2*dd)*rMirr*ci)/ci;
dB[[2,1,2]]=dB[[2,2,1]]=kk*ll^2*(rMirr*ci-dd)/ci;
(* tilted screen: the ray stops tt . position before (or after), so its position changes by -(tt . position)*direction *)
tt={norm . f1,norm . e2}/(norm . refl);
Do[
If[k==l,dA[[k,j,l]]=dA[[k,j,l]]-tt[[j]]*aa[[j]]*dg[[k]];dB[[k,j,l]]=dB[[k,j,l]]-tt[[j]]*bb[[j]]*dg[[k]]];
If[k==j,dA[[k,j,l]]=dA[[k,j,l]]-cc[[k]]*tt[[l]]*bb[[l]];dB[[k,j,l]]=dB[[k,j,l]]-dg[[k]]*tt[[l]]*bb[[l]]],
{k,2},{j,2},{l,2}];
Return[<|"A"->DiagonalMatrix[aa],"B"->DiagonalMatrix[bb],"C"->DiagonalMatrix[cc],"D"->DiagonalMatrix[dg],"dA"->dA,"dB"->dB,
"incidence"->ArcCos[ci],"pathToMirror"->ll,"pathToScreen"->dd,"tilt"->tt,"mirror"->mirr,"hit"->mirr+dd*refl,
"dirIn"->u,"direction"->refl,"normal"->norm/Sqrt[norm . norm]*Sign[norm . refl],"frameIn"->{e1,e2},"frameOut"->{f1,e2}|>]
];

(* 2026-12-24: the flat mirror. The mirror image of a point in the plane through cenFlat with the normal normFlat.
   With one flat mirror after the spherical one, the hit on the real screen is found with the image of the screen (the virtual screen),
   as if the flat mirror were not there; the image of that hit is the real one. For a direction or a normal: cenFlat={0,0,0}. *)
Clear[mirrorImage];
mirrorImage[pnt_,cenFlat_,normFlat_]:=pnt-2*(normFlat . (pnt-cenFlat))/(normFlat . normFlat)*normFlat;


(* 2026-12-24: the quartz window: a flat plate in front of the screen, with the gas on both sides. In the functions below
     plate     {normal to the window, thickness (mm), index of the window divided by the index of the gas}
   With a flat mirror: the normal of the image of the window, as for the screen.
   The photon leaves the window parallel to itself. windowShift: its shift, along the window, for the direction dir. It does not
   depend on the position of the window. (With cosW=dir . normal: inside the window the photon goes sideways by thick*tang/Sqrt[n^2-1+cosW^2],
   without the window by thick*tang/cosW; tang: the part of dir along the window.) *)
Clear[windowShift];
windowShift[dir_,plate_]:=Module[{u,normWin,thick,nRel,cosW,tang},
u=dir/Sqrt[dir . dir];
{normWin,thick,nRel}=plate;
normWin=normWin/Sqrt[normWin . normWin];
cosW=u . normWin;
If[cosW<0,normWin=-normWin;cosW=-cosW];
tang=u-cosW*normWin;
Return[thick*(1/Sqrt[nRel^2-1+cosW^2]-1/cosW)*tang]
];


(* 2026-12-24: hitAfterMirror with the window: exact. plate=None: no window *)
Clear[hitAfterMirrorWindow];
hitAfterMirrorWindow[strt_,dir_,rMirr_,norm_,hPlane_,plate_]:=Module[{hit,u,halfChord,mirr,refl,shift},
hit=hitAfterMirror[strt,dir,rMirr,norm,hPlane];
If[plate===None,Return[hit]];
(* the direction of the reflected photon, as in hitAfterMirror *)
u=dir/Sqrt[dir . dir];
halfChord=Sqrt[rMirr^2-strt . strt+(strt . u)^2];
mirr=strt+(halfChord-strt . u)*u;
refl=u-2*halfChord*mirr/rMirr^2;
shift=windowShift[refl,plate];
(* back on the screen along the photon, if the window is not parallel to the screen *)
Return[hit+shift-(norm . shift)/(norm . refl)*refl]
];


(* 2026-12-24: matrixAfterMirror with the window, first order. The window adds ww . (direction at the screen) to the position: A becomes
   A + ww . C, B becomes B + ww . D; C and D do not change. ww is minus a length: for a photon perpendicular to the window, thick*(1/nRel-1),
   that is, the foci move farther by thick*(1-1/nRel).
   The second order (dA, dB) with the window is not calculated: they are taken out of the result, if there is a window. *)
Clear[matrixAfterMirrorWindow];
matrixAfterMirrorWindow[strt_,dir_,rMirr_,norm_,hPlane_,plate_]:=Module[{mat,refl,normWin,thick,nRel,cosW,tt,shiftFac,shiftFacDer,ww,shift},
mat=matrixAfterMirror[strt,dir,rMirr,norm,hPlane];
If[plate===None,Return[mat]];
refl=mat["direction"];
{normWin,thick,nRel}=plate;
normWin=normWin/Sqrt[normWin . normWin];
cosW=refl . normWin;
If[cosW<0,normWin=-normWin;cosW=-cosW];
tt=mat["frameOut"] . normWin;
(* the shift is shiftFac*(refl-cosW*normWin); shiftFacDer: derivative of shiftFac by cosW *)
shiftFac=thick*(1/Sqrt[nRel^2-1+cosW^2]-1/cosW);
shiftFacDer=thick*(1/cosW^2-cosW/(nRel^2-1+cosW^2)^(3/2));
shift=windowShift[refl,plate];
(* the last term: the path of the central ray changes, if the window is not parallel to the screen *)
ww=shiftFac*IdentityMatrix[2]-(shiftFac+cosW*shiftFacDer)*Outer[Times,tt,tt]-(norm . shift)/(norm . refl)*IdentityMatrix[2];
mat["A"]=mat["A"]+ww . mat["C"];
mat["B"]=mat["B"]+ww . mat["D"];
mat["hit"]=mat["hit"]+shift-(norm . shift)/(norm . refl)*refl;
Return[KeyDrop[mat,{"dA","dB"}]]
];

(* 2026-12-24: the emission-point error on thetaC (mrad) of one track, by exact tracing with hitAfterMirror.
     strt      the middle of the emission points of the track; the origin is the centre of curvature of the mirror
     trkDir    direction of the track, of any length
     chrAngle  Cherenkov angle (rad)
     emisLen   length of the track with emission (mm), uniform, half before and half after strt
     rMirr, norm, hPlane   the mirror and the screen, as in hitAfterMirror
     plate     the quartz window, as in windowShift; it can be left out: no window. The reconstruction knows the window
   As in calcFocusingError: the photon is emitted at any point of the track, but reconstructed as if from the middle point. For each
   azimuth of the photon around the track: the hit of the photon from its real emission point; then the direction that gives the same
   hit from the middle point; its angle with the track minus chrAngle is the error. RMS over the emission points, then mean over
   the azimuths.
   The direction is found in 3 steps, starting from the true one: the distance from the wanted hit, divided by the matrix B, is the
   correction to the direction.
   The RMS over the emission points: 3 points of Gauss (exact if the error is a polynomial up to the 2nd order in the position). *)
Clear[emissionPointError];
emissionPointError[strt_,trkDir_,chrAngle_,emisLen_,rMirr_,norm_,hPlane_,plate_:None]:=Module[
{u,mat,invB,frIn,frOut,hit0,position,emisPnt,emisWgt,nAzim=24,dirTrue,dirRec,wanted,errs,allErrs},
u=trkDir/Sqrt[trkDir . trkDir];
mat=matrixAfterMirrorWindow[strt,u,rMirr,norm,hPlane,plate];
invB=Inverse[mat["B"]];
frIn=mat["frameIn"];
frOut=mat["frameOut"];
hit0=mat["hit"];
(* position on the screen of the photon from the point pnt, with the direction dirXY (tangents along frIn) from the track *)
position[pnt_,dirXY_]:=frOut . (hitAfterMirrorWindow[pnt,u+dirXY . frIn,rMirr,norm,hPlane,plate]-hit0);
emisPnt=emisLen/2*{-Sqrt[0.6],0.,Sqrt[0.6]};
emisWgt={5.,8.,5.}/18;
allErrs=Table[
dirTrue=Tan[chrAngle]*{Cos[azim],Sin[azim]};
errs=Table[
wanted=position[strt+emis*u,dirTrue];
dirRec=dirTrue;
Do[dirRec=dirRec+invB . (wanted-position[strt,dirRec]),{3}];
ArcTan[Sqrt[dirRec . dirRec]]-chrAngle,
{emis,emisPnt}];
Sqrt[emisWgt . errs^2],
{azim,N[2*Pi*Range[0,nAzim-1]/nAzim]}];
Return[1000*Mean[allErrs]]
];


(* 2026-12-24: the flat screen that is best for many tracks together (docs/optics/optics.pdf, section 5.6):
   the smallest quadratic mean of the emissionPointError of the tracks, all with the same weight. The mirror is fixed.
     tracks    list of {strt,trkDir}, as in emissionPointError
     chrAngle, emisLen, rMirr   as above
     norm      normal to the present screen
     pntCen    centre of the present screen
     axis      the screen turns around this axis, that passes through its centre; None: no tilt, the screen only moves
     plate     the quartz window in front of the present screen, as in windowShift; it can be left out: no window. It moves and turns with
               the screen
   The screen moves along its present normal norm. With norm towards the mirror, a negative move is away from the mirror.
   It returns the move (mm), the tilt (rad, positive as in RotationMatrix[tilt,axis]), the errors of the tracks and their quadratic
   mean (mrad), now and with the best screen, and the best screen: its normal and hPlane, to be used in hitAfterMirror.
   A few seconds for 5 tracks. Not checked here: the size of the mirror and of the screen; the light can reach the tilted screen
   at a large angle. *)
Clear[bestScreen];
bestScreen[tracks_,chrAngle_,emisLen_,rMirr_,norm_,pntCen_,axis_,plate_:None]:=Module[
{unitNorm,turned,screen,errors,quadMean,toMinimize,mv,tl,sol,mvBest,tlBest,errNow,errBest},
unitNorm=N[norm/Sqrt[norm . norm]];
(* the screen moved by m and turned by t: {normal, hPlane, window} *)
turned[vec_,t_]:=If[axis===None,vec,RotationMatrix[t,axis] . vec];
screen[m_,t_]:=Module[{n=turned[unitNorm,t]},
{n,n . (pntCen+m*unitNorm),If[plate===None,None,{turned[plate[[1]],t],plate[[2]],plate[[3]]}]}];
errors[m_,t_]:=Module[{scr=screen[m,t]},Map[emissionPointError[#[[1]],#[[2]],chrAngle,emisLen,rMirr,scr[[1]],scr[[2]],scr[[3]]]&,N[tracks]]];
quadMean[list_]:=Sqrt[Mean[list^2]];
(* ?NumericQ: FindMinimum must give only numbers to the tracing *)
toMinimize[m_?NumericQ,t_?NumericQ]:=quadMean[errors[m,t]];
(* two starting values for each variable: a search without derivatives *)
sol=If[axis===None,
FindMinimum[toMinimize[mv,0.],{mv,0.,-20.},AccuracyGoal->4,PrecisionGoal->4],
FindMinimum[toMinimize[mv,tl],{mv,0.,-20.},{tl,0.,0.05},AccuracyGoal->4,PrecisionGoal->4]];
mvBest=mv/.sol[[2]];
tlBest=If[axis===None,0.,tl/.sol[[2]]];
errNow=errors[0.,0.];
errBest=errors[mvBest,tlBest];
Return[<|"move"->mvBest,"tilt"->tlBest,"errorsNow"->errNow,"errorsBest"->errBest,"meanNow"->quadMean[errNow],"meanBest"->quadMean[errBest],
"norm"->screen[mvBest,tlBest][[1]],"hPlane"->screen[mvBest,tlBest][[2]]|>]
];


(* 2026-12-26: the geometry of a RICH, read from the reference runs of optics.nb (owner's request): the table "Geometry" of the files
   tests/reference/optics/LHCb-<rich>_<optics>_Ale.wxf (the same numbers are in the --run-summary.txt files, to be read by eye).
     rich      "RICH1" or "RICH2"
     optics    "LHCb22Upg1", "LHCb35Upg2FTDR" or "LHCb35Upg2Split"
     side      only for the split optics, that have two spherical mirrors, flat mirrors and screens: "L" or "H"
   It returns, in the frame used by the functions above (origin in the centre of curvature of the spherical mirror, turned so that the
   focal plane is z=hPlane; x is across the plane of the two mirrors, y in this plane):
     "rMirr"          radius of curvature of the spherical mirror (mm)
     "hPlane"         focal plane: the image of the screen in the flat mirror, z=hPlane (mm)
     "screenCentre"   centre of the screen on it, {x,y,hPlane}
     "trkStart"       interaction point, where the tracks start
     "turn"           the rotation from the LHCb axes {x,y,z}, y in the plane of the two mirrors: vertical in RICH1, horizontal in RICH2
     "zEntrance"      z of the entrance of the track in the gas: zFrstEmission of optics.nb (LHCb frame, from the interaction point)
   The test environment does not have the folder tests: there the files are read from the project folder next to it.
   A geometry is read once and kept: run SETUP again after a change of the files. *)
geometricalOptics`Private`runsFolder=FileNameJoin[{StringReplace[ParentDirectory[DirectoryName[$InputFileName]],"-test-environment"~~EndOfString->""],"tests","reference","optics"}];
Clear[geometryFromRun];
geometryFromRun[rich_,optics_]:=geometryFromRun[rich,optics,""];
geometryFromRun[rich_,optics_,side_]:=Module[{runFile,runGeo,val,ry,mirrCen,flatCen,flatNorm,imageCen,imageNorm,turn},
runFile=FileNameJoin[{geometricalOptics`Private`runsFolder,"LHCb-"<>rich<>"_"<>optics<>"_Ale.wxf"}];
If[!FileExistsQ[runFile],Print[" ERROR in geometryFromRun: there is no file ",runFile];Return[$Failed]];
runGeo=Import[runFile]["Geometry"];
(* the value of a variable of optics.nb; the split optics have two of each, with L or H at the end of the name *)
val[name_]:=runGeo[name<>side];
If[!NumericQ[val["radiusPriMir"]],Print[" ERROR in geometryFromRun: ",optics,": the side must be \"L\" or \"H\" for the split optics, nothing for the others"];Return[$Failed]];
(* the files have {z,y} of the points and the angle of the normals from the z axis *)
ry[zy_]:={0.,zy[[2]],zy[[1]]};
mirrCen=ry[val["centerPriMir"]];
flatCen=ry[{val["zSecMir"],val["xSecMir"]}];
flatNorm=ry[{Cos[val["tiltSecMir"]],Sin[val["tiltSecMir"]]}];
(* the image of the screen in the flat mirror: its centre from the centre of curvature, and its normal, pointing away from there *)
imageCen=mirrorImage[ry[{val["zScreen"],val["xScreen"]}],flatCen,flatNorm]-mirrCen;
imageNorm=mirrorImage[ry[{Cos[val["tiltScreen"]],Sin[val["tiltScreen"]]}],{0,0,0},flatNorm];
If[imageNorm . imageCen<0,imageNorm=-imageNorm];
turn={{1.,0.,0.},{0.,imageNorm[[3]],-imageNorm[[2]]},{0.,imageNorm[[2]],imageNorm[[3]]}};
Return[geometryFromRun[rich,optics,side]=<|"rMirr"->N[val["radiusPriMir"]],"hPlane"->imageNorm . imageCen,"screenCentre"->turn . imageCen,
"trkStart"->turn . (-mirrCen),"turn"->turn,"zEntrance"->N[runGeo["zFrstEmission"]]|>]
];


(* 2026-12-26: a track in the gas, in the frame of geometryFromRun: the common part of the functions below. track, geometry: as in hitsExactParaxialGeometricalOptics.
   It returns {entrance of the track in the gas, its direction, length of its path from there to the spherical mirror} *)
Clear[trackInGas];
trackInGas[track_,geometry_]:=Module[{geo,vert,horiz,trkDir,entrance},
geo=geometryFromRun@@geometry;
{vert,horiz}=track;
trkDir={Cos[vert]*Sin[horiz],Sin[vert],Cos[vert]*Cos[horiz]};
If[geometry[[1]]=="RICH2",trkDir=trkDir[[{2,1,3}]]];
entrance=geo["trkStart"]+geo["zEntrance"]/trkDir[[3]]*geo["turn"] . trkDir;
trkDir=geo["turn"] . trkDir;
Return[{entrance,trkDir,-entrance . trkDir+Sqrt[(entrance . trkDir)^2-entrance . entrance+geo["rMirr"]^2]}]
];


(* 2026-12-26: one Cherenkov photon in a RICH: where it arrives on the focal plane, exact and with the paraxial matrix (owner's request).
   ALL THE ANGLES ARE IN rad, NOT IN mrad: 50 mrad is written 0.050. The lengths are in mm.
     thetaCher         Cherenkov angle (rad)
     phiCher           azimuth of the photon around the track (rad): eta of toChrRule, 0 on the side of the z axis of the frame below
     fracOfTrackPath   emission point, as in optics.nb: 0 where the track enters the gas, 1 on the spherical mirror. Split optics: on the mirror
                       of the side chosen (optics.nb: on the mirror L or H where the track arrives, that can be the other one)
     track             {vertical, horizontal} angle of the track (rad), from the interaction point; it can be left out: {0.124,0}
     geometry          {rich, optics} or, for the split optics, {rich, optics, side}: see geometryFromRun. It can be left out: RICH1 2022
   It returns the arrival points "exact" and "paraxial", {x,y} in mm on the focal plane, and the paraxial matrices
   (A and D have no unit, B is in mm/rad, C in rad/mm):
     "A", "B", "C", "D"   around the track: the same for all the photons emitted there, whatever thetaCher and phiCher. "paraxial" uses these
     "Aphoton", "Bphoton", "Cphoton", "Dphoton"   around the photon: they change with thetaCher and phiCher. They are for small changes of
                          the photon itself, for example another emission point or a small error of its direction
   Frame: see geometryFromRun, that gives also the centre of the screen. In RICH1 x is horizontal; in RICH2 x is vertical, and there phiCher
   turns in the opposite sense. No quartz window: in the 2022 optics it moves the photons by up to 0.3 mm in RICH1 and 0.6 mm in RICH2. For
   the optics without window the exact point is that of Optica (tests/GeometricalOpticsTests.wlt).
   Not checked: if the photon is inside the edges of the mirrors and of the screen, and, for the split optics, if it goes to the mirror L or H.
   exact: hitAfterMirror. paraxial, first order: the central ray is the track, from the emission point, so the photon has no sideways
   displacement (A is not needed) and its position is B . ang, with ang the tangents of its angles with the track.
   Along the track A and C do not change; B and D do. The two directions of the matrices: see matrixAfterMirror; direction 1 is in the plane
   of incidence of the ray in the centre, so it is not the same for the track and for the photon.
   Examples, a ring in RICH1 2022 and one in RICH2, split optics:
     Table[hitsExactParaxialGeometricalOptics[0.05,phi,0.5]["exact"],{phi,0.,2*Pi,Pi/36}]
     Table[hitsExactParaxialGeometricalOptics[0.03,phi,0.5,{0.,0.06},{"RICH2","LHCb35Upg2Split","H"}]["exact"],{phi,0.,2*Pi,Pi/36}] *)
(* 2026-12-27: renamed (owner's request), was hitExactParaxial. With the real optics, in optics.nb: hitsExactParaxialFromOPTICA *)
Clear[hitsExactParaxialGeometricalOptics];
hitsExactParaxialGeometricalOptics[thetaCher_,phiCher_,fracOfTrackPath_,track_:{0.124,0.},geometry_:{"RICH1","LHCb22Upg1"}]:=Module[
{geo,rMirr,hPlane,norm={0,0,1},trkDir,entrance,pathLen,emisPnt,eX,eY,phoDir,exact,mat,ang,pos,paraxial,matPho},
geo=geometryFromRun@@geometry;
If[geo===$Failed,Return[$Failed]];
rMirr=geo["rMirr"];
hPlane=geo["hPlane"];
(* the track: the entrance in the gas, its direction, the path from there to the mirror; the emission point *)
{entrance,trkDir,pathLen}=trackInGas[track,geometry];
emisPnt=entrance+fracOfTrackPath*pathLen*trkDir;
(* the direction of the photon around the track; for a track along the z axis any two directions are good *)
eX=Cross[{0,0,1},trkDir];
eX=If[Norm[eX]<10^-9,{1,0,0},Normalize[eX]];
eY=Cross[trkDir,eX];
phoDir=Cos[thetaCher]*trkDir+Sin[thetaCher]*(Cos[phiCher]*eY+Sin[phiCher]*eX);
(* exact *)
exact=hitAfterMirror[emisPnt,phoDir,rMirr,norm,hPlane];
(* paraxial: the position is perpendicular to the central ray; then along this ray to the focal plane *)
mat=matrixAfterMirror[emisPnt,trkDir,rMirr,norm,hPlane];
ang=mat["frameIn"] . phoDir/(trkDir . phoDir);
pos=(mat["B"] . ang) . mat["frameOut"];
paraxial=mat["hit"]+pos-(norm . pos)/(norm . mat["direction"])*mat["direction"];
(* the matrices with the photon as central ray *)
matPho=matrixAfterMirror[emisPnt,phoDir,rMirr,norm,hPlane];
Return[<|"exact"->Take[exact,2],"paraxial"->Take[paraxial,2],"A"->mat["A"],"B"->mat["B"],"C"->mat["C"],"D"->mat["D"],
"Aphoton"->matPho["A"],"Bphoton"->matPho["B"],"Cphoton"->matPho["C"],"Dphoton"->matPho["D"]|>]
];


(* 2026-12-26: how the matrices around the track change with the track and with the emission point, and a parameterization of them (owner's request).
   ALL THE ANGLES ARE IN rad, NOT IN mrad. The lengths are in mm. fracOfTrackPath, track, geometry: as in hitsExactParaxialGeometricalOptics.
   All the elements of A, B, C, D come from three quantities of the track, whatever the optics (see matrixAfterMirror):
     cosIncidence   cosine of the angle of incidence of the track on the spherical mirror
     pathGas        path of the track from its entrance in the gas to the mirror
     pathScreen     path of the reflected track from the mirror to the focal plane
   With the powers p = 2/(rMirr*cosIncidence) for the direction 1 (plane of incidence) and p = 2*cosIncidence/rMirr for the direction 2, and with
   the path from the emission point to the mirror ll = (1-fracOfTrackPath)*pathGas:
     A = 1-pathScreen*p,  B = pathScreen+ll*A,  C = -p,  D = 1-ll*p
   So the emission point does not change A and C, and it changes B and D linearly: this is exact, there is nothing to fit.
   The track changes only the three quantities, that are smooth: for each of them a polynomial in the two angles of the track is enough.

   trackMatrices[fracOfTrackPath,track,geometry]: the matrices of one track, as in hitsExactParaxialGeometricalOptics, and the three quantities
   matrixSequence[fracs,tracks,geometry]: the same for a sequence, a list of associations with the names
     "frac", "vert", "horiz", "A1", "A2", "B1", "B2", "C1", "C2", "D1", "D2", "cosIncidence", "pathGas", "pathScreen"
     (A1 is A[[1,1]], A2 is A[[2,2]]; the other elements are 0). fracs: one number or a list; tracks: one track {vertical,horizontal} or a list
   matrixParameterization[tracks,geometry,order]: fits the three quantities on these tracks with polynomials up to this order. It returns the
     three functions of the angles, f[vertical,horizontal], and the largest error of A, B, C, D on the tracks of the fit. tracks: a grid that covers
     the angles of interest, with at least order+2 different values of each angle. order: 2 if it is left out
   matrixFromFit[par,fracOfTrackPath,track]: the same result as trackMatrices, from the parameterization par
   Not included, as in hitsExactParaxialGeometricalOptics: the quartz window, and if the track meets the mirror and, for the split optics, which one.
   The direction 1 is in the plane of the track and of the centre of curvature of the mirror, so it is not the same for all the tracks.
   Examples, RICH1 2022, tracks up to 250 mrad vertical and 300 mrad horizontal:
     tracks=Tuples[{Subdivide[0.,0.25,9],Subdivide[0.,0.30,9]}];
     seq=matrixSequence[{0.,0.5,1.},tracks,{"RICH1","LHCb22Upg1"}];  MinMax[Map[#["B1"]&,seq]]
     par=matrixParameterization[tracks,{"RICH1","LHCb22Upg1"},2];  par["pathScreen"][vert,horiz]
     matrixFromFit[par,0.5,{0.124,0.1}] *)
Clear[trackMatrices];
trackMatrices[fracOfTrackPath_,track_:{0.124,0.},geometry_:{"RICH1","LHCb22Upg1"}]:=Module[{geo,entrance,trkDir,pathLen,mat},
geo=geometryFromRun@@geometry;
If[geo===$Failed,Return[$Failed]];
{entrance,trkDir,pathLen}=trackInGas[track,geometry];
mat=matrixAfterMirror[entrance+fracOfTrackPath*pathLen*trkDir,trkDir,geo["rMirr"],{0,0,1},geo["hPlane"]];
Return[<|"A"->mat["A"],"B"->mat["B"],"C"->mat["C"],"D"->mat["D"],"cosIncidence"->Cos[mat["incidence"]],"pathGas"->pathLen,
"pathScreen"->mat["pathToScreen"]|>]
];
Clear[matrixSequence];
matrixSequence[fracs_,tracks_,geometry_:{"RICH1","LHCb22Upg1"}]:=Module[{oneRow},
If[(geometryFromRun@@geometry)===$Failed,Return[$Failed]];
oneRow[frac_,track_]:=Module[{mat=trackMatrices[frac,track,geometry]},
<|"frac"->frac,"vert"->track[[1]],"horiz"->track[[2]],"A1"->mat["A"][[1,1]],"A2"->mat["A"][[2,2]],"B1"->mat["B"][[1,1]],"B2"->mat["B"][[2,2]],
"C1"->mat["C"][[1,1]],"C2"->mat["C"][[2,2]],"D1"->mat["D"][[1,1]],"D2"->mat["D"][[2,2]],
"cosIncidence"->mat["cosIncidence"],"pathGas"->mat["pathGas"],"pathScreen"->mat["pathScreen"]|>];
(* Flatten and Partition: one number or one track are good too, not only lists of them *)
Return[Flatten[Table[oneRow[frac,track],{track,Partition[Flatten[{tracks}],2]},{frac,Flatten[{fracs}]}]]]
];
(* the matrices from the three quantities: the formulas written above *)
Clear[matrixFromPaths];
matrixFromPaths[cosInc_,pathGas_,pathScreen_,fracOfTrackPath_,rMirr_]:=Module[{pow,toMirr},
pow={2/(rMirr*cosInc),2*cosInc/rMirr};
toMirr=(1-fracOfTrackPath)*pathGas;
Return[<|"A"->DiagonalMatrix[1-pathScreen*pow],"B"->DiagonalMatrix[pathScreen+toMirr*(1-pathScreen*pow)],"C"->DiagonalMatrix[-pow],
"D"->DiagonalMatrix[1-toMirr*pow],"cosIncidence"->cosInc,"pathGas"->pathGas,"pathScreen"->pathScreen|>]
];
Clear[matrixParameterization];
matrixParameterization[tracks_,geometry_:{"RICH1","LHCb22Upg1"},order_:2]:=Module[{geo,across,powers,exact,fitOne,par,diff},
geo=geometryFromRun@@geometry;
If[geo===$Failed,Return[$Failed]];
(* across: which angle is across the plane where the mirrors are tilted, 2 (horizontal) in RICH1, 1 (vertical) in RICH2. The optics are
   symmetric for this angle, so only its even powers are used, and the fit is good also for the opposite sign *)
across=If[geometry[[1]]=="RICH2",1,2];
powers=Select[Tuples[Range[0,order],2],Total[#]<=order&&EvenQ[#[[across]]]&];
exact=Map[trackMatrices[0.,#,geometry]&,tracks];
(* least squares; the result is written as a function of #1 (vertical angle) and #2 (horizontal angle) *)
fitOne[name_]:=Module[{ver,hor,poly},
poly=Fit[MapThread[Append[#1,#2[name]]&,{tracks,exact}],Map[ver^#[[1]]*hor^#[[2]]&,powers],{ver,hor}];
Function[Evaluate[poly/.{ver->#1,hor->#2}]]];
par=<|"geometry"->geometry,"rMirr"->geo["rMirr"],"order"->order,"vertRange"->MinMax[tracks[[All,1]]],"horizRange"->MinMax[tracks[[All,2]]],
"cosIncidence"->fitOne["cosIncidence"],"pathGas"->fitOne["pathGas"],"pathScreen"->fitOne["pathScreen"]|>;
(* the largest errors: B and D are linear in the emission point, so they are at the entrance or at the mirror *)
diff[name_]:=Max[Table[Abs[matrixFromFit[par,frac,track][name]-trackMatrices[frac,track,geometry][name]],{track,tracks},{frac,{0.,1.}}]];
par["largestErrors"]=<|"A"->diff["A"],"B"->diff["B"],"C"->diff["C"],"D"->diff["D"]|>;
Return[par]
];
Clear[matrixFromFit];
matrixFromFit::range="The track `1` is outside the angles of the fit, vertical `2` and horizontal `3`: the result is an extrapolation.";
matrixFromFit[par_,fracOfTrackPath_,track_]:=Module[{inside},
(* the sign of the angle across the plane of the mirrors does not matter: see matrixParameterization *)
inside[ang_,range_,even_]:=IntervalMemberQ[If[even,Interval[{-Max[Abs[range]],Max[Abs[range]]}],Interval[range]],ang];
If[!(inside[track[[1]],par["vertRange"],par["geometry"][[1]]=="RICH2"]&&inside[track[[2]],par["horizRange"],par["geometry"][[1]]!="RICH2"]),
Message[matrixFromFit::range,track,par["vertRange"],par["horizRange"]]];
Return[matrixFromPaths[par["cosIncidence"]@@track,par["pathGas"]@@track,par["pathScreen"]@@track,fracOfTrackPath,par["rMirr"]]]
];


(* ::Text::Initialization:: *)
(*Move[PRI-MIR-NOW,{{zSpheMirrVar,2104.5326523},{xSpheMirrVar,317.91087325}},{tiltSpheMirrVar,170.3}];Move[SEC-MIR-NOW,{{zPlanMirrVar,1211.2746805},{xPlanMirrVar,764.94493772}},{tiltPlanMirrVar,14.699805192}];Move[QUA-WIN-NOW,{{zScreenVar,1534.841748},{xScreenVar,1238.4773647}},{tiltScreenVar,57.800001097}];Move[THE-PDA-NOW,{{zScreenVar,1641.417},{xScreenVar,1407.716}},{tiltScreenVar,57.800001097}];*)
(**LEGENDA=========================================================================================================transverseCoordinate==perpendicular to beam-line,towards the PD-PLANE,that is:y,for vertical RICH*)
(*x,for horizontal RICH*)
(*thirdDim==perpendicular to beam-line and perpendicular to transverseCoordinate,that is:x,for vertical RICH*)
(*y,for horizontal RICH*)
(*SPHERICAL MIRROR=============================================================================================================Spherical mirror ROC:3650*)
(*P1***{z} Spherical mirror min:+2035.48290-----{transverseCoordinate} Spherical mirror min:+0.00000*)
(*{z} Spherical mirror Vrtx:+2104.53265-----{transverseCoordinate} Spherical mirror Vrtx:+317.91087*)
(*P2***{z} Spherical mirror max:+2145.00100-----{transverseCoordinate} Spherical mirror max:+640.70725*)
(*Tilt Spherical mirror (with respect to the beam-line:=:negative z-axis) DEGREES:+9.70000 RADIANS:+0.16930*)
(*Tilt Spherical mirror (LHCb convention) DEGREES:+14.80844 RADIANS:+0.25846*)
(*COC Spherical mirror {z,transverseCoordinate}:{-1493.28501,+932.89711}*)
(*Vrtx Spherical mirror {z,transverseCoordinate}:{+2104.53265,+317.91087}*)
(*Center of the Sagitta Spherical mirror {z,transverseCoordinate}:{+2090.24195,+320.35363}*)
(*Spherical mirror width:+650.00000------ Spherical mirror ThirdDim:+1500.00000*)
(*PLANE MIRROR=============================================================================================================Plane mirror ROC:0.*)
(*P4***{z} Plane mirror min:+1099.24200-----{transverseCoordinate} Plane mirror min:+1191.99403*)
(*{z} Plane mirror center:+1211.27468-----{transverseCoordinate} Plane mirror center:+764.94494*)
(*P3***{z} Plane mirror max:+1323.30736-----{transverseCoordinate} Plane mirror max:+337.89584*)
(*thetaMinPlanMirr (imposed):0.25 thetaMinPlanMirr (calculated) DEGREES:14.323944878 RADIANS:0.25*)
(*Tilt Plane mirror (with respect to the beam-line:=:positive z-axis) DEGREES:+14.69981 RADIANS:+0.25656*)
(*Plane mirror width:+883.00000-----Plane mirror ThirdDim:+1489.00000*)
(*CHToIPToCcAngle+0.55840---betaVrtx+0.38911*)
(*PD-PLANE=============================================================================================================P8***{z} PD-PLANE center:+1641.41700-----{transverseCoordinate} PD-PLANE center:+1407.71600*)
(*Tilt PD-PLANE (with respect to the beam-line:=:negative z-axis) DEGREES:+57.80000 RADIANS:+1.00880*)
(*PD-PLANE width:+621.50000-----PD-PLANE ThirdDim:+1230.40000*)
(*RICH=1*)
(**==================================================================================================**)
(**)


(* ::Input::Initialization::"Tags"-><|"UnexpectedLetterlikeCharacter" -> <|Enabled -> False|>, "PrefixPlus" -> <||>|>:: *)
(**************************************************************************************************)
(* LHCb RICH1-2022 optics data *)
(**************************************************************************************************)
(**************************************************************************************************)
(* 2026-12-26: only data for reference: no function of the package uses them. Lengths in mm, {z, transverse} in the LHCb frame.
   tiltPlanMirr: tilt of the plane mirror; zPlanMirr, xPlanMirr: its centre; centerSpheMirr: centre of curvature of the spherical mirror.
   2026-12-29: tiltScreen and tiltScreenDegree deleted (owner's request): nothing used them, and in a kernel shared with optics.nb they
   hid its variables of the same names. The tilt of this screen (57.8 degrees) is in optics-def-LHCb22Upg1-rich1.wl *)
tiltPlanMirr=14.699805192 Degree;
zPlanMirr=+1211.27468;
xPlanMirr=+764.94494;
(* 2026-12-24: the next line was centerSpheMirr={zPlanMirr,xPlanMirr}={...}: it replaced the centre of the plane mirror, set just above,
   with the centre of curvature of the spherical mirror *)
centerSpheMirr={\!\(\*
TagBox[
InterpretationBox[
StyleBox["\<\"-1493.28501\"\>",
ShowStringCharacters->False],
-1493.2850098353492`,
AutoDelete->True],
NumberForm[#, {12, 5}, NumberSigns -> {"-", "+"}]& ]\),\!\(\*
TagBox[
InterpretationBox[
StyleBox["\<\"+932.89711\"\>",
ShowStringCharacters->False],
932.8971086610493,
AutoDelete->True],
NumberForm[#, {12, 5}, NumberSigns -> {"-", "+"}]& ]\)};
center=Flatten@{centerSpheMirr,0};
(**)


(* ::Input::Initialization:: *)
(* !@#$% HERE big problems with def/redef variables sca/vec .... u, v, w....*)
(*
plt=Show[Graphics3D[Line[{{0,3,0},{1,1,0}}]]];
rt=ReflectionTransform[{1,0,0}];
rt[{x,y,z}];
rtPlt=MapAt[GeometricTransformation[#,rt]&,plt,{1}];
Show[plt,rtPlt,AspectRatio->Automatic,Axes\[Rule]True];
rt=ReflectionTransform[{u,v,w}]//Simplify[#,{Element[{u,v,w},Reals],u^2+v^2+w^2\[Equal]1}]&;
plt=Show[Graphics3D[Line[{{0,0,0},{0,1000,0}}]]];
rt=ReflectionTransform[{Cos[tiltPlanMirr],Sin[tiltPlanMirr],0},{zPlanMirr,xPlanMirr,0}];
rt[{x,y,z}];
rtPlt=MapAt[GeometricTransformation[#,rt]&,plt,{1}];
Show[Graphics3D[Point[{zPlanMirr,xPlanMirr,0}]],plt,rtPlt,AspectRatio->Automatic,Axes\[Rule]True]
*)


(* ::Input::Initialization:: *)
theRotation[angle_,axis_?VectorQ,vector_?VectorQ]:=Module[{result,unitVector},
unitVector=Normalize[axis];
result=vector+Sin[angle]Cross[unitVector,vector]+(1-Cos[angle])Cross[unitVector,Cross[unitVector,vector]];
Return[result]
];
Series[theRotation[#,{0,0,1},{vx,vy,vz}],{a,0,1}]&


(* ::Input::Initialization:: *)
First@{b*{Cos[\[Beta]],Sin[\[Beta]]}+t*{Sin[\[Beta]],-Cos[\[Beta]]}}/.\[Beta]->(\[Pi]/2+\[Alpha])
Coefficient[%,t,1]
Coefficient[%%,t,0]


(* ::Input::Initialization:: *)
dirTheRay:={0,+Sin[\[Alpha]],+Cos[\[Alpha]]};
rot=RotationTransform[\[Theta],{-1,0,0}]
dirTheRay
rot[dirTheRay]
Simplify@rot[dirTheRay]/.\[Theta]->-\[Alpha]


(* ::Section::Initialization::Closed:: *)
(*Change of coordinate systems formulas*)


(* ::Input::Initialization:: *)
toHA[\[CapitalTheta]_,\[CapitalPhi]_]:=Module[{hei,azi},
(* 2026-12-25: from -pi/2 to pi/2. Before, 0<=hei was assumed: for phi<0 (track below the horizontal plane) the height was 0 *)
hei=ArcSin[Sin[Rationalize[\[CapitalTheta]]]Sin[Rationalize[\[CapitalPhi]]]];
hei=Assuming[ -\[Pi]/2<= hei<=\[Pi]/2  ,Simplify[hei]];
(* two quadrants: ArcCos is not ok!!! *)
(*
azi=ArcCos[Cos[Rationalize[\[CapitalTheta]]]/Sqrt[1-(Sin[hei])^2]];
azi=Assuming[ -\[Pi]/2<= azi<=+\[Pi]/2  ,Simplify[azi]];
*)
azi=ArcSin[Sin[Rationalize[\[CapitalTheta]]]Cos[Rationalize[\[CapitalPhi]]]/Sqrt[1-(Sin[hei])^2]];
azi=Assuming[ -\[Pi]/2<= azi<=+\[Pi]/2  ,Simplify[azi]];
Return[N@{hei,azi}]
];
toTP[\[ScriptCapitalH]_,\[ScriptCapitalA]_]:=Module[{the,phi},
(* just one quadrant, no problem *)
the=ArcCos[Cos[Rationalize[\[ScriptCapitalH]]]Cos[Rationalize[\[ScriptCapitalA]]]];
the=Assuming[ 0<= the<=\[Pi]/2  ,Simplify[the]];
(* two quadrants: ArcSin is not ok!!! *)
(*
phi=ArcSin[Sin[Rationalize[\[ScriptCapitalH]]]/Sqrt[1-(Cos[the])^2]];
phi=Assuming[ 0<= phi<=\[Pi]  ,Simplify[phi]];
*)
(* 2026-12-25: ArcTan[x,y], from -pi to pi. Before, phi was the ArcCos of x/Sqrt[x^2+y^2], that is never negative: for a height<0
   the sign of phi was lost. For a height>=0 nothing changes. For the=0 phi is not defined *)
phi=ArcTan[Cos[Rationalize[\[ScriptCapitalH]]]Sin[Rationalize[\[ScriptCapitalA]]],Sin[Rationalize[\[ScriptCapitalH]]]];
phi=Assuming[ -\[Pi]<= phi<=\[Pi]  ,Simplify[phi]];
Return[N@{the,phi}]
];
checkUnityTP[\[CapitalTheta]_,\[CapitalPhi]_]:=Module[{res,dg=5},
Print[">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>."];
res=toTP[toHA[\[CapitalTheta],\[CapitalPhi]][[1]],toHA[\[CapitalTheta],\[CapitalPhi]][[2]]];
If[
(* 2026-12-24: equal within 10^-dg. Before, N[res,dg]==N[...,dg], that does not round machine numbers to dg digits: it printed
   NOT OK for differences of 10^-15 *)
Max[Abs[res-N[{\[CapitalTheta],\[CapitalPhi]}]]]<10^-dg
,
Print["OK"]
,
Print["NOT...................OK"];
Print[" input  ",N[{\[CapitalTheta],\[CapitalPhi]},dg]];
Print[" output ",N[res,dg]];
Print[" delta  ",res-N[{\[CapitalTheta],\[CapitalPhi]},dg]];
]
]
checkUnityAA[\[ScriptCapitalH]_,\[ScriptCapitalA]_]:=Module[{res,dg=5},
Print[">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>."];
res=toHA[toTP[\[ScriptCapitalH],\[ScriptCapitalA]][[1]],toTP[\[ScriptCapitalH],\[ScriptCapitalA]][[2]]];
If[
(* 2026-12-24: equal within 10^-dg, as in checkUnityTP *)
Max[Abs[res-N[{\[ScriptCapitalH],\[ScriptCapitalA]}]]]<10^-dg
,
Print["OK"]
,
Print["NOT...................OK"];
Print[" input  ",N[{\[ScriptCapitalH],\[ScriptCapitalA]},dg]];
Print[" output ",N[res,dg]];
Print[" delta  ",res-N[{\[ScriptCapitalH],\[ScriptCapitalA]},dg]];
]
]
(* 2026-12-26: at every load these two checks were run 28 times, some with random angles, and printed OK. They are now only in
   tests/GeometricalOpticsTests.wlt (test angle-checks, 201 pairs of angles). Here, to try one: checkUnityTP[Pi/180,Pi/8] *)


(* ::Subsubtitle::Initialization::Closed:: *)
(*GENERAL OPTIONS FOR THIS NOTEBOOK*)


(* ::Section::Initialization:: *)
(*MISCELLANEA OPTIONS*)


(* ::Subtitle::Initialization::Closed:: *)
(*<<< END PACKAGE*)


(* ::Input::Initialization:: *)
(**)
(* 2026-12-26: the variables of the examples above are cleared, and the assumptions of before the load are put back *)
Clear[ap,bp,cp,assumptions,ser,rule,eq,tra,rot,rotMat,x,sol,thePoint,theTime,dirTheRay];
$Assumptions=geometricalOptics`Private`assumptionsBefore;
(**)
Begin["`Private`"] (* Begin Private Context *) 
versionTAG="v.16-01-2025"
End[] (* End Private Context *)
$Context
$ContextPath


(* ::Input::Initialization:: *)
(**)
(*NotebookDelete[Cells[nb,CellStyle\[Rule]{"Output"}]];*)
(**)
NotebookDelete[Cells[nb,GeneratedCell->True]];
(**)
(*FrontEndExecute[FrontEndToken["DeleteGeneratedCells"]]*)
(**)
FrontEndExecute[FrontEndToken[nb,"SelectAll"]];
FrontEndTokenExecute["SelectionCloseAllGroups"];
(*FrontEndTokenExecute["SelectionOpenAllGroups"]*)
(**)


(* ::Input::Initialization:: *)
EndPackage[] 


(* ::Title::Closed:: *)
(*THIS NOTEBOOK*)


(* ::Subtitle::Closed:: *)
(*General Photon using rotations to reduce to standard meridional Photon*)


(* ::Subsubtitle::Closed:: *)
(*Prequel with formula for meridional rays*)


(* ::Input:: *)
(*bigBanner["this section was commented... why?"]*)


(* ::Input::RGBColor[1, 0, 1]:: *)
(*Clear[r, f];(*the parameters*)*)
(*Clear[b, h, \[Iota], \[Alpha]];(*the variables*)*)
(*(**)*)
(*(*==================================================================*)*)
(*(*CAREFUL with sign of b!!! Let it like this,so b is not positive....*)*)
(*(*independent variables \[Alpha] and h*)*)
(*b = h*Cos[\[Alpha]];*)
(*\[Iota] = ArcSin[b/r];*)
(*printD[1 b];*)
(*printD[1 \[Iota]];*)
(*(*independent variables \[Alpha] and b*)*)
(*miniBanner[" careful with b as independent variable: it does not keep the sign of y/h !!! "];*)
(*(*due to \[Alpha], h and b always have the same sign which is BAD!!!*)*)
(*(**)
(*h=b/Cos[\[Alpha]];*)
(*\[Iota]=ArcSin[b/r];*)
(*printD[1 h];*)
(*printD[1 \[Iota]];*)
(**)*)
(*(*independent variables h and \[Iota]*)*)
(*(**)
(*\[Alpha]=ArcCos[b/h];*)
(*b=r Sin[\[Iota]];*)
(*printD[1 b];*)
(*printD[1 \[Alpha]];*)
(**)*)
(*(*==================================================================*)*)
(*(**)*)
(*(*Add minus sign by hand to account for standard SdC*)*)
(*(*intersect at z=f*)*)
(*Clear[meridRaySol];*)
(*(*meridRaySol[\[Alpha]_,h_,f_]=-(h/(Cos[2\[Iota]]-2*h*Sin[\[Alpha]]Cos[\[Iota]]/r)-f*Tan[\[Alpha]+2*\[Iota]])//TrigExpand//FullSimplify*)*)
(*meridRaySol[\[Alpha]_, h_, f_] = (h r)/(2 h Cos[\[Iota]] Sin[\[Alpha]] - r Cos[2 \[Iota]]) + f Tan[\[Alpha] + 2 \[Iota]] // TrigExpand // FullSimplify*)
(*Variables[%]*)
(*rewrite[%%]*)
(*Plot3D[meridRaySol[\[Alpha], h, r/2] //. r -> 3650 /. f -> r/2, {\[Alpha], 28 Degree, 42 Degree}, {h, -1700, -1000}]*)
(*Clear@b*)
(*meridRaySol[\[Alpha], b/Cos[\[Alpha]], r/2] // FullSimplify*)
(*D[%, b] //. r -> 3650 /. f -> r/2 /. \[Alpha] -> 28 Degree /. b -> -900 // N*)
(*Print["ord = 2"];*)
(*ord = 2;*)
(*Clear[meridRaySol1];*)
(*meridRaySol1[\[Alpha]_, h_, f_] = meridRaySol[\[Alpha], h + h0, r/2]*)
(*meridRaySol1[\[Alpha], 0, f]*)
(*Series[meridRaySol1[\[Alpha], h, r/2], {h, 0, ord}] // FullSimplify // Normal*)
(*Print["ord = 1"];*)
(*ord = 1;*)
(*theSeries = Expand@Normal[Series[meridRaySol[\[Alpha], h, r/2], {\[Alpha], 0, ord}, {h, 0, ord}]];*)
(*(*printD@theSeries;*)*)
(*Print[Select[Expand@theSeries, Total[Exponent[#, {\[Alpha], h}]] <= ord &]];*)
(*Print["ord = 5"];*)
(*ord = 5;*)
(*theSeries = Expand@Normal[Series[meridRaySol[\[Alpha], h, r/2], {\[Alpha], 0, ord}, {h, 0, ord}]];*)
(*(*printD@theSeries;*)*)
(*Print[Select[Expand@theSeries, Total[Exponent[#, {\[Alpha], h}]] <= ord &]];*)
(*paraxialRay = Normal[taylor[meridRaySol[\[Alpha], h, r/2], {\[Alpha], h}, 1]]*)
(*(**)*)
(*Print["ord = 3"];*)
(*ord = 3;*)
(*valToOrder = Normal[taylor[meridRaySol[\[Alpha], h, r/2], {\[Alpha], h}, ord]]*)
(*absAberr = valToOrder - paraxialRay // FullSimplify*)
(*relAberr = (absAberr/valToOrder) // FullSimplify;*)
(*MonomialList[valToOrder, {h, \[Alpha]}]*)
(*derivAbsAberr = D[absAberr, h]*)
(*(**)*)
(*Print["ord = 7"];*)
(*ord = 7;*)
(*valToOrder = Normal[taylor[meridRaySol[\[Alpha], h, r/2], {\[Alpha], h}, ord]]*)
(*absAberr = valToOrder - paraxialRay // FullSimplify*)
(*relAberr = (absAberr/valToOrder) // FullSimplify;*)
(*MonomialList[valToOrder, {h, \[Alpha]}]*)
(*derivAbsAberr = D[absAberr, h]*)
(*dat = {r -> 3650, radLength -> 1000, h -> -1700, \[Alpha] -> 42 Degree};*)
(*D[absAberr, h] // FullSimplify*)
(*defocus = Abs[derivAbsAberr*(radLength*Tan[0.05])/Cos[\[Alpha]] /. dat]*)
(*absAberr /. r -> 3650 /. h -> -1700 /. \[Alpha] -> 45 Degree // N*)
(*absAberr /. r -> 3650 /. h -> -1750 /. \[Alpha] -> 45 Degree // N*)
(*g[\[Alpha]_] = meridRaySol[\[Alpha], (radLength*Tan[0.05])/Cos[\[Alpha]], r/2] /. r -> 3650 /. radLength -> 1000*)
(*Plot[g[\[Alpha]], {\[Alpha], 0, 45 Degree}]*)
(*g[0.5050]*)
(*g[0.5051]*)
(*Clear[x, y]*)
(*zBCO = BCOPnt[[3]];*)
(*yBCO = BCOPnt[[2]];*)
(*pnt[\[Xi]_, t_] = {z[\[Xi]_, t_], y[\[Xi]_, t_]} = {zBCO, yBCO} + t*{Cos[\[Xi]], Sin[\[Xi]]}*)
(*sol = NSolve[pnt[thetaTrkMin, t][[1]] == 0, t];*)
(*hMax = pnt[thetaTrkMin, t][[2]] /. sol*)
(*sol = NSolve[pnt[thetaTrkMax, t][[1]] == 0, t];*)
(*hMin = pnt[thetaTrkMax, t][[2]] /. sol*)
(*sol = NSolve[pnt[w, t][[1]] == 0, t];*)
(*hRes[w_] = First[pnt[w, t][[2]] /. sol];*)
(*hRes[\[Alpha]]*)
(*Plot[hRes[\[Alpha]\[Alpha]], {\[Alpha]\[Alpha], thetaTrkMin, thetaTrkMax}]*)
(*Plot[hRes[\[Alpha]\[Alpha]], {\[Alpha]\[Alpha], 0, 1.5}]*)
(*bRes[\[Alpha]\[Alpha]_] = Abs[hRes[\[Alpha]\[Alpha]]*Cos[\[Alpha]\[Alpha]]];*)
(*bRes[\[Alpha]\[Alpha]]*)
(*Plot[bRes[\[Alpha]\[Alpha]], {\[Alpha]\[Alpha], thetaTrkMin, thetaTrkMax}]*)
(*Plot[bRes[\[Alpha]\[Alpha]], {\[Alpha]\[Alpha], 0, 1.5}]*)
(*Plot[meridRaySol[\[Alpha], hRes[\[Alpha]], r/2] /. r -> 3650, {\[Alpha], thetaTrkMin, thetaTrkMax}]*)
(*Plot[meridRaySol[\[Alpha], hRes[\[Alpha]], r/2] /. r -> 3650, {\[Alpha], 0, 1.5}]*)
(*(* values that make sense!!!! *)*)
(*meridRaySol[\[Alpha], h, r/2] /. r -> 3650 /. \[Alpha] -> -45 Degree /. h -> 2000 // N*)
(*meridRaySol[\[Alpha], h, r/2] /. r -> 3650 /. \[Alpha] -> -45 Degree /. h -> 2050 // N*)
(*meridRaySol[\[Alpha], h, r/2] /. r -> 3650 /. \[Alpha] -> 45 Degree /. h -> -2000 // N*)
(*meridRaySol[\[Alpha], h, r/2] /. r -> 3650 /. \[Alpha] -> 45 Degree /. h -> -2050 // N*)


(* ::Text:: *)
(*Focusing error improves for low theta? *)
(*Momentum resolution improves? for low momentum?*)
(*ArcCos[(\[Sqrt](-h^2+r^2+h^2 Sin[\[Alpha]]^2))/r] == gamma // angolo di incidenza!!!*)
(*!@#$%CHECK:*)
(*If r^2-2\[DoubleStruckP]\[DoubleStruckB]^2<0 the reflected ray continues in the positive z direction, so no intersection coming back....*)


(* ::Subsubtitle::Closed:: *)
(*PRELIMINARY*)


(* ::Text:: *)
(*(**************************************************************************************************)*)
(*(* PCP:= Peri-Center Point *)*)
(*(* VIP:= Vector Impact Parameter *)*)
(*(**************************************************************************************************)*)


(* ::Input::"Tags"-><|"SuspiciousBox" -> <|Enabled -> False|>|>:: *)
(**)
(*(**)*)
(*Clear[\[Alpha],\[Beta],b,h,t,s,f,r,\[Theta],\[Phi],\[CapitalTheta],\[CapitalPhi],\[Gamma],\[Eta],\[Iota],*)
(*pntPCPPho0X,pntPCPPho0Y,pntPCPPho0Z,*)
(*pntPCPTrk0X,pntPCPTrk0Y,pntPCPTrk0Z,*)
(*pq0x,pq0y,pq0z,tq0x,tq0y,tq0z,\[DoubleStruckP]\[DoubleStruckB],\[DoubleStruckT]\[DoubleStruckB],p0,t0,*)
(*xc,yc,zc];*)
(*(**)*)
(*(* Reset assumptions and rewrite assumptions for RICH *)*)
(*printD@$Assumptions;*)
(*$Assumptions={*)
(*(*Element[(a|a0|p0|u),Vectors[3,\[DoubleStruckCapitalR]]],*)*)
(*Element[(\[Alpha]|\[Beta]|b|h|t|s|f|r|\[Theta]|\[Phi]|\[CapitalTheta]|\[CapitalPhi]|\[Gamma]|\[Eta]|\[Iota]|*)
(*(*pntPCPPho0X|pntPCPPho0Y|pntPCPPho0Z|pntPCPTrk0X|pntPCPTrk0Y|pntPCPTrk0Z|*)*)
(*pq0x|pq0y|pq0z|tq0x|tq0y|tq0z|\[DoubleStruckP]\[DoubleStruckB]|\[DoubleStruckT]\[DoubleStruckB]|xc|yc|zc),Reals],*)
(*0<\[Theta]<+\[Pi]/2,0<=\[Phi]<+2\[Pi],(* absolute generic spherical angle variables; w.r.t. the chosen SdC *)*)
(*-\[Pi]/2<\[Alpha]<+\[Pi]/2,(* altitude w.r.t. horizontal; w.r.t. the chosen SdC *)*)
(*0< \[CapitalTheta]<+\[Pi]/2,0<=\[CapitalPhi]<+2\[Pi], (* track angle; w.r.t. the beamline *)*)
(*0<=\[Gamma]<1 (* it is a Cherenkov angle *),0<=\[Eta]<+2\[Pi], (* cherenkov photons angle; w.r.t. the track *)*)
(*-r<pq0x<+r,-r<pq0y<+r,-r<pq0z<+r,*)
(*\[DoubleStruckP]\[DoubleStruckB]>0,\[DoubleStruckP]\[DoubleStruckB]<r,*)
(*\[DoubleStruckT]\[DoubleStruckB]>0,\[DoubleStruckT]\[DoubleStruckB]<r,*)
(*0<=\[Iota]<1/2,*)
(*r>0,*)
(*f>0,*)
(*a\[Rho]>0,az>0,*)
(*d>=0*)
(*};*)
(*printD@$Assumptions;*)
(*(* protect from using stupid one-letter variables *)*)
(*Protect[t,s,w];*)


(* ::Input:: *)
(**)


(* ::Input:: *)
(*(* general rules *)*)
(*ruleTrig={Cos[x_]^2+Sin[x_]^2->1,Cos[x_]^2->1-Sin[x]^2};*)
(*ruleASqBSq={Sqrt[(a_+b_)(a_-b_)]->Sqrt[a^2-b^2] };*)
(*(* problem rules *)*)
(*ruleParaxFocus:={f->r/2};*)
(*toChrRule:={\[Theta]->dirTheChrInSphericalCoord[[2]],\[Phi]->dirTheChrInSphericalCoord[[3]]}/.ruleTrig//FullSimplify;*)


(* ::Input:: *)
(*(* general geometry *)*)
(*(* But center of mirror is not rotated in the next!!! !@#$%CHECK *)*)
(*(* !@#$% Rotation around origin or center of mirror??? se ruoto solo TRK and not center of mirror e xc=0 is not relevant?! *)*)
(*(* !@#$% con un solo mirror posso  (*xc=0;yc=0;zc=0;*); se voglio confrontare mirros diversi.... forse no? *)*)
(*(*xc=0 only should be ok*)*)
(* (*xc=0;yc=0;zc=0;*)*)
(*(**)*)
(*xc=0;yc=0;zc=0;*)
(*a\[Rho]=1;(*az=1;*)*)
(*Protect[xc,yc,zc,a\[Rho],az];*)
(*bigBanner[" ===>>> xc=0; yc=0; zc=0; \n ===>>> a\[Rho]=1; a\[Rho]=1; az=1;   "];*)
(*(**)*)


(* ::Subsubtitle::Closed:: *)
(*GENERIC RECTILINEAR EMITTING PARTICLE TRACK*)


(* ::Input:: *)
(**)


(* ::Input:: *)
(*(**************************************************************************************************)*)
(*(* GENERIC RECTILINEAR PARTICLE TRACK *)*)
(*(*dirTheTrk:={Sin[\[CapitalTheta]]Cos[\[CapitalPhi]],Sin[\[CapitalTheta]]Sin[\[CapitalPhi]],Cos[\[CapitalTheta]]}; GENERIC TRACK: absolute angles*)*)
(*(**************************************************************************************************)*)
(*(**)*)
(*(**************************************************************************************************)*)
(*(* !@#$% SHOULD ADD PHOTON/PARTICLE VELOCITY!!! BUT NOT NECESSARY FOR PURE GEOMETRY *)*)
(*(**************************************************************************************************)*)
(*(**)*)
(*tq0:={tq0x,tq0y,tq0z}; (* generic starting point on the particle trajectory, at time=0 *)(* possibly: /.tq0->BCOPnt*)*)
(*(**)*)
(*pntPCPTrk0={0,0,0};(* initialize as it is a vector *)*)
(*pntPCPTrk0X:=pntPCPTrk0[[1]];*)
(*pntPCPTrk0Y:=pntPCPTrk0[[2]];*)
(*pntPCPTrk0Z:=pntPCPTrk0[[3]];*)
(*(**)*)
(*dirTheTrk:={Sin[\[CapitalTheta]]Cos[\[CapitalPhi]],Sin[\[CapitalTheta]]Sin[\[CapitalPhi]],Cos[\[CapitalTheta]]};*)
(*Print[" ============== Norm[dirTheTrk] = \n ",Assuming[$Assumptions,Simplify@Norm[dirTheTrk]]];*)
(*(* original SdC trk *)*)
(*theTrkRaw[timeTrk_]:=blob[First@{tq0+timeTrk*dirTheTrk}]//.ruleTrig;*)
(*Print[" ============== theTrkRaw[timeTrk] = \n ",TableForm@theTrkRaw[timeTrk]];*)
(*(**)*)
(*vecVIPTrk0=Expand@blob[calcVectImpaPar[{xc,yc,zc},tq0,dirTheTrk]];(* w.r.t. {xc,yc,zc}, not origin!!! *)*)
(*bigBanner[" Vector Impact Parameter (angular momentum w.r.t. {xc,yc,zc}) \n vecVIPTrk0 = \n ",TableForm@vecVIPTrk0];*)
(*pntPCPTrk0=Expand@blob[calcPeriCentPnt[{xc,yc,zc},tq0,dirTheTrk]];(* w.r.t. {xc,yc,zc}, not origin!!! *)*)
(*bigBanner[" Point of Closest Passage (position of perihelium w.r.t. {xc,yc,zc}) \n pntPCPTrk0 = \n ",TableForm@pntPCPTrk0];*)
(*(**)*)
(*(* re-parametrize to use the minimum distance point *)*)
(*(*theTrk0[timeTrk_]=Expand@blob[First@{({xc,yc,zc}+pntPCPTrk0+timeTrk*dirTheTrk)}]//.ruleTrig;*)*)
(*theTrk0[timeTrk_]:=blob[First@{({xc,yc,zc}+pntPCPTrk0+timeTrk*dirTheTrk)}]//.ruleTrig;*)
(*Print[" ============== theTrk0[timeTrk] = \n ",TableForm@theTrk0[timeTrk]];*)
(*(**)*)
(*(* check theTrkRaw and theTrk0 are the same line *)*)
(*Print[" ============== (theTrk0[timeTrk]-theTrkRaw[timeTrk]) // dirTheTrk: ==0 ? ",blob[Cross[theTrk0[timeTrk]-theTrkRaw[timeTrk],dirTheTrk]]//.ruleTrig];*)
(*Print[" ============== distance[theTrk0[timeTrk],theTrkRaw[timeTrk]]==0 ? ",blob[distancePointToLine[theTrk0[0],theTrkRaw[0],dirTheTrk]]];*)
(*(* The track // time=0 at BCO - leave possiblity for track to start at time>0 *)*)
(*partVel=0.9999999`;*)
(*partVel=1`;*)
(*tqx[timeTrk_]:=(tq0x+timeTrk*Hold[partVel]*dirTheTrk[[1]])*)
(*tqy[timeTrk_]:=(tq0y+timeTrk*Hold[partVel]*dirTheTrk[[2]])*)
(*tqz[timeTrk_]:=(tq0z+timeTrk*Hold[partVel]*dirTheTrk[[3]])*)
(*(**)*)
(*tq[timeTrk_]:={tqx[timeTrk],tqy[timeTrk],tqz[timeTrk]}*)
(*printD[tq[timeTrk]];*)
(*(**)*)


(* ::Input:: *)
(*(**************************************************************************************************)*)
(*(* RULES - GENERIC TRACK *)*)
(*(**************************************************************************************************)*)
(*ruleTrk={*)
(*-theTrkB2->-\[DoubleStruckT]\[DoubleStruckB]^2,*)
(*+theTrkB2->+\[DoubleStruckT]\[DoubleStruckB]^2,+(((tq0x-xc)Cos[\[CapitalTheta]]+(-tq0z+zc)Cos[\[CapitalPhi]]Sin[\[CapitalTheta]])^2+Sin[\[CapitalTheta]]^2 ((tq0y-yc)Cos[\[CapitalPhi]]+(-tq0x+xc)Sin[\[CapitalPhi]])^2+((tq0y-yc)Cos[\[CapitalTheta]]+(-tq0z+zc)Sin[\[CapitalTheta]]Sin[\[CapitalPhi]])^2)->+\[DoubleStruckT]\[DoubleStruckB]^2,*)
(*-(((tq0x-xc)Cos[\[CapitalTheta]]+(-tq0z+zc)Cos[\[CapitalPhi]]Sin[\[CapitalTheta]])^2+Sin[\[CapitalTheta]]^2 ((tq0y-yc)Cos[\[CapitalPhi]]+(-tq0x+xc)Sin[\[CapitalPhi]])^2+((tq0y-yc)Cos[\[CapitalTheta]]+(-tq0z+zc)Sin[\[CapitalTheta]]Sin[\[CapitalPhi]])^2)->-\[DoubleStruckT]\[DoubleStruckB]^2,*)
(*((-tq0y+yc) Cos[\[CapitalPhi]]+(tq0x-xc) Sin[\[CapitalPhi]])^2+((-tq0z+zc) Sin[\[CapitalTheta]]+Cos[\[CapitalTheta]] ((tq0x-xc) Cos[\[CapitalPhi]]+(tq0y-yc) Sin[\[CapitalPhi]]))^2->\[DoubleStruckT]\[DoubleStruckB]^2*)
(*};*)
(*(**)*)
(*ruleVecVIPTrk={vecVIPTrk0[[1]]->wVecVIPTrkX,vecVIPTrk0[[2]]->wVecVIPTrkY,vecVIPTrk0[[3]]->wVecVIPTrkZ};*)
(*rulePntPCPTrk={pntPCPTrk0[[1]]->wPntPCPTrkX,pntPCPTrk0[[2]]->wPntPCPTrkY,pntPCPTrk0[[3]]->wPntPCPTrkZ};*)
(*(**)*)
(*miniBanner["vecVIPTrk0"]*)
(*vecVIPTrk0//.ruleVecVIPTrk//TableForm*)
(*(*vecVIPTrk0//.rulePntPCPTrk//TableForm*)*)
(*(**)*)
(*miniBanner["pntPCPTrk0"]*)
(*(*pntPCPTrk0//.ruleVecVIPTrk//TableForm*)*)
(*pntPCPTrk0//.rulePntPCPTrk//TableForm*)
(*(**)*)
(*theTrkB2a=Dot[vecVIPTrk0,vecVIPTrk0]//blob;*)
(*theTrkB2b=Dot[pntPCPTrk0,pntPCPTrk0]//blob;*)
(*Print[" ==============  theTrkB2a-theTrkB2b = ",(theTrkB2a-theTrkB2b)//blob];*)
(*theTrkB2:=Dot[pntPCPTrk0,pntPCPTrk0]//blob;*)
(*theTrkB2XY=(tq0x)^2+(tq0y)^2;*)
(*Print[" ==============  theTrkB2 = \n ",theTrkB2];*)
(*(*blob[vecVIPTrk0/Sqrt[theTrkB2]//.ruleTrk]*)*)
(**)


(* ::Subsubtitle::Closed:: *)
(*GENERIC PHOTON*)


(* ::Input::"Tags"-><|"PrefixPlus" -> <|Enabled -> False|>, "UppercasePatternBlank" -> <|Enabled -> False|>, "UnexpectedLetterlikeCharacter" -> <|Enabled -> False|>, "SuspiciousBox" -> <||>|>:: *)
(*(**************************************************************************************************)*)
(*(* GENERIC PHOTON *)*)
(*(*dirThePho={Sin[\[Theta]]Cos[\[Phi]],Sin[\[Theta]]Sin[\[Phi]],Cos[\[Theta]]}; GENERIC PHOTON: absolute angles*)*)
(*(**************************************************************************************************)*)
(*pq0:={pq0x,pq0y,pq0z};(* generic starting point on the photon trajectory, at time=0 *)*)
(*(**)*)
(*pntPCPPho0={0,0,0};(* initialize as it is a vector *)*)
(*pntPCPPho0X:=pntPCPPho0[[1]];*)
(*pntPCPPho0Y:=pntPCPPho0[[2]];*)
(*pntPCPPho0Z:=pntPCPPho0[[3]];*)
(*(**)*)
(*dirThePho={Sin[\[Theta]]Cos[\[Phi]],Sin[\[Theta]]Sin[\[Phi]],Cos[\[Theta]]};*)
(*Print[" ============== Norm[dirThePho] = \n ",Assuming[$Assumptions,Simplify@Norm[dirThePho]]];*)
(*(* original SdC Pho *)*)
(*thePhoRaw[timePho_]:=blob[First@{pq0+timePho*dirThePho}]//.ruleTrig;*)
(*Print[" ============== thePhoRaw[timePho] = \n ",TableForm@thePhoRaw[timePho]];*)
(*(**)*)
(*vecVIPPho0=Expand@blob[calcVectImpaPar[{xc,yc,zc},pq0,dirThePho]];(* w.r.t. {xc,yc,zc}, not origin!!! *)*)
(*pntPCPPho0=Expand@blob[calcPeriCentPnt[{xc,yc,zc},pq0,dirThePho]];(* w.r.t. {xc,yc,zc}, not origin!!! *)*)
(*Print[" ============== vecVIPPho0 = \n ",TableForm@vecVIPPho0];*)
(*Print[" ============== pntPCPPho0 = \n ",TableForm@pntPCPPho0];*)
(*(**)*)
(*(* re-parametrize to use the minimum distance point *)*)
(*(*thePho0[timePho_]=Expand@blob[First@{({xc,yc,zc}+pntPCPPho0+timePho*dirThePho)}]//.ruleTrig;*)*)
(*thePho0[timePho_]:=blob[First@{({xc,yc,zc}+Hold@pntPCPPho0+timePho*dirThePho)}]//.ruleTrig;*)
(*(*thePho0[timePho_]:=blob[First@{({xc,yc,zc}+pntPCPPho0+timePho*{dirThePhoX,dirThePhoY,dirThePhoZ})}]//.ruleTrig;*)*)
(*Print[" ============== thePho0[timePho] = \n ",TableForm@thePho0[timePho]];*)
(*(**)*)
(*(* check thePhoRaw and thePho0 are the same line *)*)
(*Print[" ============== (thePho0[timePho]-thePhoRaw[timePho]) // dirTheTrk: ==0 ?",blob[Cross[thePho0[timePho]-thePhoRaw[timePho],dirThePho]]//.ruleTrig];*)
(*Print[" ============== distance[thePho0[timePho],thePhoRaw[timePho]]==0 ? ",blob[distancePointToLine[thePho0[0],thePhoRaw[0],dirThePho]]];*)
(*(**)*)


(* ::Input:: *)
(*(**************************************************************************************************)*)
(*(* RULES - GENERIC PHOTON *)*)
(*(**************************************************************************************************)*)
(*rulePho={*)
(*-thePhoB2->-\[DoubleStruckP]\[DoubleStruckB]^2,*)
(*+thePhoB2->+\[DoubleStruckP]\[DoubleStruckB]^2,+(((pq0x-xc)Cos[\[Theta]]+(-pq0z+zc)Cos[\[Phi]]Sin[\[Theta]])^2+Sin[\[Theta]]^2 ((pq0y-yc)Cos[\[Phi]]+(-pq0x+xc)Sin[\[Phi]])^2+((pq0y-yc)Cos[\[Theta]]+(-pq0z+zc)Sin[\[Theta]]Sin[\[Phi]])^2)->+\[DoubleStruckP]\[DoubleStruckB]^2,*)
(*-(((pq0x-xc)Cos[\[Theta]]+(-pq0z+zc)Cos[\[Phi]]Sin[\[Theta]])^2+Sin[\[Theta]]^2 ((pq0y-yc)Cos[\[Phi]]+(-pq0x+xc)Sin[\[Phi]])^2+((pq0y-yc)Cos[\[Theta]]+(-pq0z+zc)Sin[\[Theta]]Sin[\[Phi]])^2)->-\[DoubleStruckP]\[DoubleStruckB]^2,*)
(*((-pq0y+yc)Cos[\[Phi]]+(pq0x-xc)Sin[\[Phi]])^2+((-pq0z+zc)Sin[\[Theta]]+Cos[\[Theta]]((pq0x-xc)Cos[\[Phi]]+(pq0y-yc)Sin[\[Phi]]))^2->\[DoubleStruckP]\[DoubleStruckB]^2,*)
(*((pq0y-yc) Cos[\[Phi]]+(-pq0x+xc) Sin[\[Phi]])^2+((-pq0z+zc) Sin[\[Theta]]+Cos[\[Theta]] ((pq0x-xc) Cos[\[Phi]]+(pq0y-yc) Sin[\[Phi]]))^2->\[DoubleStruckP]\[DoubleStruckB]^2,*)
(*(pq0y Cos[\[Phi]]-pq0x Sin[\[Phi]])^2+(pq0z Sin[\[Theta]]-Cos[\[Theta]] (pq0x Cos[\[Phi]]+pq0y Sin[\[Phi]]))^2->\[DoubleStruckP]\[DoubleStruckB]^2*)
(*};*)
(*rulePhoB2={*)
(*-(pq0x Cos[\[Theta]]-pq0z Cos[\[Phi]] Sin[\[Theta]])^2-(pq0y Cos[\[Phi]] Sin[\[Theta]]-pq0x Sin[\[Theta]] Sin[\[Phi]])^2-(pq0y Cos[\[Theta]]-pq0z Sin[\[Theta]] Sin[\[Phi]])^2->-\[DoubleStruckP]\[DoubleStruckB]^2,*)
(*(pq0x Cos[\[Theta]]-pq0z Cos[\[Phi]] Sin[\[Theta]])^2+(pq0y Cos[\[Phi]] Sin[\[Theta]]-pq0x Sin[\[Theta]] Sin[\[Phi]])^2+(pq0y Cos[\[Theta]]-pq0z Sin[\[Theta]] Sin[\[Phi]])^2->\[DoubleStruckP]\[DoubleStruckB]^2,*)
(*(pq0x Cos[\[Theta]]-pq0z Cos[\[Phi]] Sin[\[Theta]])^2+Sin[\[Theta]]^2 (pq0y Cos[\[Phi]]-pq0x Sin[\[Phi]])^2+(pq0y Cos[\[Theta]]-pq0z Sin[\[Theta]] Sin[\[Phi]])^2->\[DoubleStruckP]\[DoubleStruckB]^2,-(pq0x Cos[\[Theta]]-pq0z Cos[\[Phi]] Sin[\[Theta]])^2-Sin[\[Theta]]^2 (pq0y Cos[\[Phi]]-pq0x Sin[\[Phi]])^2-(pq0y Cos[\[Theta]]-pq0z Sin[\[Theta]] Sin[\[Phi]])^2->-\[DoubleStruckP]\[DoubleStruckB]^2,*)
(*(-pq0y Cos[\[Phi]]+pq0x Sin[\[Phi]])^2+(-pq0z Sin[\[Theta]]+Cos[\[Theta]] (pq0x Cos[\[Phi]]+pq0y Sin[\[Phi]]))^2->\[DoubleStruckP]\[DoubleStruckB]^2,*)
(*(pq0y Cos[\[Phi]]-pq0x Sin[\[Phi]])^2+(-pq0z Sin[\[Theta]]+Cos[\[Theta]] (pq0x Cos[\[Phi]]+pq0y Sin[\[Phi]]))^2->\[DoubleStruckP]\[DoubleStruckB]^2,*)
(*(pq0y Cos[\[Phi]]-pq0x Sin[\[Phi]])^2+(pq0z Sin[\[Theta]]-Cos[\[Theta]] (pq0x Cos[\[Phi]]+pq0y Sin[\[Phi]]))^2->\[DoubleStruckP]\[DoubleStruckB]^2,*)
(*pq0y^2 Cos[\[Phi]]^2+pq0x^2 Cos[\[Theta]]^2 Cos[\[Phi]]^2-2 pq0x pq0z Cos[\[Theta]] Cos[\[Phi]] Sin[\[Theta]]+pq0z^2 Sin[\[Theta]]^2-2 pq0x pq0y Cos[\[Phi]] Sin[\[Theta]]^2 Sin[\[Phi]]-pq0y pq0z Sin[2 \[Theta]] Sin[\[Phi]]+pq0x^2 Sin[\[Phi]]^2+pq0y^2 Cos[\[Theta]]^2 Sin[\[Phi]]^2->\[DoubleStruckP]\[DoubleStruckB]^2,*)
(*(pq0y^2+pq0x^2 Cos[\[Theta]]^2) Cos[\[Phi]]^2+pq0z^2 Sin[\[Theta]]^2-2 pq0y pq0z Cos[\[Theta]] Sin[\[Theta]] Sin[\[Phi]]+(pq0x^2+pq0y^2 Cos[\[Theta]]^2) Sin[\[Phi]]^2-2 pq0x Cos[\[Phi]] Sin[\[Theta]] (pq0z Cos[\[Theta]]+pq0y Sin[\[Theta]] Sin[\[Phi]])->\[DoubleStruckP]\[DoubleStruckB]^2*)
(*};*)
(*(**)*)
(*ruleVecVIPPho={vecVIPPho0[[1]]->wVecVIPPhoX,vecVIPPho0[[2]]->wVecVIPPhoY,vecVIPPho0[[3]]->wVecVIPPhoZ};*)
(*rulePntPCPPho={pntPCPPho0[[1]]->wPntPCPPhoX,pntPCPPho0[[2]]->wPntPCPPhoY,pntPCPPho0[[3]]->wPntPCPPhoZ};*)
(*(**)*)


(* ::Input:: *)
(*(**************************************************************************************************)*)
(*(* vecVIPPho0 and pntPCPPho0 *)*)
(*(**************************************************************************************************)*)
(*miniBanner["vecVIPPho0"]*)
(*vecVIPPho0//.ruleVecVIPPho//TableForm*)
(*(**)*)
(*miniBanner["pntPCPPho0"]*)
(*pntPCPPho0//.rulePntPCPPho//TableForm*)
(*(**)*)
(*thePhoB2a:=Dot[vecVIPPho0,vecVIPPho0]//blob;*)
(*thePhoB2b:=Dot[pntPCPPho0,pntPCPPho0]//blob;*)
(*Print[" ==============  thePhoB2a-thePhoB2b = ",(thePhoB2a-thePhoB2b)//blob];*)
(*thePhoB2:=Dot[pntPCPPho0,pntPCPPho0]//blob;*)
(*thePhoB2XY=(pq0x)^2+(pq0y)^2;*)
(*Print[" ==============  thePhoB2 = \n ",blob@Expand@thePhoB2];*)
(*blob[vecVIPPho0/Sqrt[thePhoB2]//.rulePho]*)
(*(**)*)
(*sol=First@Solve[Part[{pq0x,pq0y,pq0z}+t*dirThePho,3]==0,t]//Normal*)
(*thePQ0x=({pq0x,pq0y,pq0z}+t*dirThePho/.sol[[1]])[[1]]*)
(*thePQ0y=({pq0x,pq0y,pq0z}+t*dirThePho/.sol[[1]])[[2]]*)
(*Eliminate[{0==Hold@thePQ0x-(pq0x-pq0z Cos[\[Phi]] Tan[\[Theta]]),0==Hold@thePQ0y-(pq0y-pq0z Sin[\[Phi]] Tan[\[Theta]])},pq0z]*)
(*(**)*)
(*ruleExpandPntPCPPho=Thread[{wPntPCPPhoX,wPntPCPPhoY,wPntPCPPhoZ}->pntPCPPho0];*)
(*TableForm@%*)
(*ruleExpandVecVIPPho=Thread[{wVecVIPPhoX,wVecVIPPhoY,wVecVIPPhoZ}->vecVIPPho0];*)
(*TableForm@%*)
(*rulePhiPntPQ0PhoXY={pq0x->Cos[\[Chi]]*Sqrt[pq0x^2+pq0y^2],pq0y->Sin[\[Chi]]*Sqrt[pq0x^2+pq0y^2]};*)
(*rulePhiPntPCPPhoXY={wPntPCPPhoX->Cos[\[Omega]]Sqrt[wPntPCPPhoX^2+wPntPCPPhoY^2],wPntPCPPhoY->Sin[\[Omega]]Sqrt[wPntPCPPhoX^2+wPntPCPPhoY^2]};*)
(*(**)*)
(*pq0x Cos[\[Phi]]+pq0y Sin[\[Phi]]/.rulePhiPntPQ0PhoXY//TrigReduce*)
(*wPntPCPPhoX Cos[\[Phi]]+wPntPCPPhoY Sin[\[Phi]]/.rulePhiPntPCPPhoXY//TrigReduce*)
(*Print[" ==============  thePhoB2 = \n ",thePhoB2/.rulePhiPntPQ0PhoXY//TrigReduce//blob];*)
(*Clear[g,theImpParModule];*)
(*theImpParModule=thePhoB2/.rulePhiPntPQ0PhoXY//TrigReduce//blob*)
(*g[\[Rho]_,\[Zeta]_,\[Theta]_,\[Phi]_,\[Chi]_]=FullSimplify[theImpParModule/.(pq0x^2+pq0y^2)->\[Rho]^2/.pq0z->\[Zeta],\[Rho]>0&&\[Chi]>0]*)
(*bigBanner[" Easy to find a raw upper limit, given pq0!!! "]*)
(*g[\[Rho],\[Zeta],\[Theta],\[Phi],\[Chi]]*)
(*bigBanner["g[\[Rho],\[Zeta],\[Theta],\[Phi],\[Chi]]<1/4 (4 \!\(\*SuperscriptBox[\(\[Zeta]\), \(2\)]\)+6 \!\(\*SuperscriptBox[\(\[Rho]\), \(2\)]\)+4 \[Rho] \[Zeta] )"];*)
(*theImpParModule=thePhoB2//Expand*)
(*Simplify[theImpParModule]*)
(*Coefficient[theImpParModule,{pq0x^2,pq0y^2,pq0z^2, pq0x*pq0y,pq0y*pq0z,pq0z*pq0x}]//TableForm*)
(*Coefficient[theImpParModule,{pq0x^2,pq0y^2,pq0z^2, pq0x*pq0y,pq0y*pq0z,pq0z*pq0x}]//FullSimplify//TableForm*)


(* ::Subsubtitle::Closed:: *)
(*TRACK EMITTING CHERENKOV PHOTONS*)


(* ::Input:: *)
(*(**************************************************************************************************)*)
(*(* CHERENKOV PHOTON *)*)
(*(*\[Gamma],\[Eta] photon angle with respect to the track // RELATIVE ANGLES*)*)
(*(**************************************************************************************************)*)
(*eZ=UnitVector[3,3];*)
(*urkX:=Cross[eZ,dirTheTrk]/Sin[\[CapitalTheta]]//.ruleTrig//blob;*)
(*urkY:=Cross[dirTheTrk,urkX]//.ruleTrig//blob;*)
(*dirTheChr:=Cos[\[Gamma]]*dirTheTrk+Sin[\[Gamma]]*(urkY*Cos[\[Eta]]+urkX*Sin[\[Eta]])//blob;*)
(*(**)*)
(*Print[" ===================== cross-check must be 1                 ",Dot[urkX,urkX]//.ruleTrig//blob];*)
(*Print[" ===================== cross-check must be 1                 ",Dot[urkY,urkY]//.ruleTrig//blob];*)
(*Print[" ================= urkX                                       ",urkX];*)
(*Print[" ================= urkY                                       ",urkY];*)
(*Print[" ===================== cross-check must be 1                 ",Dot[dirTheChr,dirTheChr]//.ruleTrig//Simplify];*)
(*Print[" ===================== cross-check must be ?{0,0,0}?         ",(dirTheTrk-Cross[urkX,urkY])//.ruleTrig//blob];*)
(*Print[" ============ dirThePho (generic photon with {\[Theta],\[Phi]}            ",dirThePho];*)
(*Print[" ============ dirTheTrk (the Trk)                             ",dirTheTrk];*)
(*Print[" ============ dirTheChr (the Chr Pho)                         ",TableForm[Expand@dirTheChr]];*)
(*Print[" ========== dirTheChrInnerAzimuth (\[CapitalTheta]-\[Gamma]) ?                      ",dirTheChrInnerAzimuth=dirTheChr/.\[Eta]->0//Simplify];*)
(*Print[" ========== dirTheChrOuterAzimuth (\[CapitalTheta]+\[Gamma]) ?                     ",dirTheChrOuterAzimuth=dirTheChr/.\[Eta]->\[Pi]//Simplify];*)
(*Print[" ========== cross-check must be zero                     ",Dot[dirTheTrk,Cross[dirTheChrInnerAzimuth,dirTheChrOuterAzimuth]]//blob];*)
(*Print[" ========== cross-check must be zero                     ",Dot[eZ,Cross[dirTheChrInnerAzimuth,dirTheChrOuterAzimuth]]//blob];*)
(*Print[" ==== dirTheChrInSphericalCoord           ",TableForm[dirTheChrInSphericalCoord=blob[ToSphericalCoordinates[dirTheChr]//.ruleTrig]]];*)
(*Print[" ========== vecVIPPho0 projected along z                     ",Dot[vecVIPPho0,{0,0,1}]//Factor];*)
(*Print[" ========== pntPCPPho0 projected along z                     ",Dot[pntPCPPho0,{0,0,1}]//Factor];*)
(*DeleteDuplicates@Cases[dirTheChr,s_Symbol,Infinity]*)
(*DeleteDuplicates@Cases[dirTheChr,s_Symbol/;Context[s]==="Global`",Infinity]*)
(*DeleteDuplicates@Cases[dirTheChr,s_Symbol/;!NumericQ[s]&&Context[s]==="Global`",Infinity]*)


(* ::Input:: *)
(*dirTheChr//FullSimplify//TableForm*)
(*dirTheChrFunc[\[Gamma]_,\[Eta]_,\[CapitalTheta]_,\[CapitalPhi]_]=dirTheChr*)
(*Series[dirTheChrFunc[\[Gamma],\[Eta],\[CapitalTheta],\[CapitalPhi]],{\[Gamma],\[Gamma]0,1},{\[Eta],\[Eta]0,1}]//FullSimplify//Normal*)


(* ::Input:: *)
(*(**************************************************************************************************)*)
(*(* THE CHERENKOV PHOTON TRAJECTORY *)*)
(*(**************************************************************************************************)*)
(*(*Clear[partVel,timeTrk,t,timeChr,\[Tau],rChrStart,tq,theChr00,theChr0];*)*)
(*emissionTimesList=Table[k,{k,1000,2000,1000/2}]*)
(*(**)*)
(*rChrStart:=tq[\[Tau]];*)
(*printD[rChrStart];*)
(*(**)*)
(*(* emitted at timeChr=\[Tau] *)*)
(*(*theChr00[timeChr_,\[Tau]_:timeChr]:=UnitStep[timeChr-\[Tau]]*thePhoRaw[timeChr-\[Tau]]/.pq0x->tqx[\[Tau]]/.pq0y->tqy[\[Tau]]/.pq0z->tqz[\[Tau]]/.toChrRule/.ruleTrig//Simplify;*)*)
(*theChr00[timeChr_,\[Tau]_:0]:=Piecewise[{{thePhoRaw[timeChr-\[Tau]]/.pq0x->tqx[\[Tau]]/.pq0y->tqy[\[Tau]]/.pq0z->tqz[\[Tau]]/.toChrRule/.ruleTrig//Simplify,timeChr>=\[Tau]}},Indeterminate]*)
(*Print["   theChr00[timeChr,\[Tau]]         ",TableForm@theChr00[timeChr,\[Tau]]];*)
(*(* emitted at \[Tau]=0 *)*)
(*theChr0[timeChr_]:=theChr00[timeChr,0](*/.tq0x->BCOPnt[[1]]/.tq0y->BCOPnt[[2]]/.tq0z->BCOPnt[[3]](*=BCOPnt*)*);*)
(*Print["   theChr0[timeChr]         ",TableForm@theChr0[timeChr]];*)


(* ::Input:: *)
(*expr=theChr0[timeChr];*)
(*vec=First@First@First@expr;*)
(*xComp=vec[[1]]*)
(*yComp=vec[[2]]*)
(*zComp=vec[[3]]*)


(* ::Input:: *)
(*yComp/xComp/.tq0y->0/.tq0x->0//FullSimplify*)


(* ::Input:: *)
(*Sqrt[Cos[\[Eta]]^2 Cos[\[CapitalTheta]]^2 Sin[\[Gamma]]^2+Sin[\[Gamma]]^2 Sin[\[Eta]]^2-2 Cos[\[Gamma]] Cos[\[Eta]] Cos[\[CapitalTheta]] Sin[\[Gamma]] Sin[\[CapitalTheta]]+Cos[\[Gamma]]^2 Sin[\[CapitalTheta]]^2]*)


(* ::Input:: *)
(*(*Reduce[{xxx-xComp==0,yyy-yComp==0},\[Eta]]*)*)


(* ::Input:: *)
(*zzz=Cos[\[Eta]]^2 Cos[\[CapitalTheta]]^2 Sin[\[Gamma]]^2+Sin[\[Gamma]]^2 Sin[\[Eta]]^2-2 Cos[\[Gamma]] Cos[\[Eta]] Cos[\[CapitalTheta]] Sin[\[Gamma]] Sin[\[CapitalTheta]]+Cos[\[Gamma]]^2 Sin[\[CapitalTheta]]^2//FullSimplify*)


(* ::Subsubtitle::Closed:: *)
(*ROTATIONS AND INVERSE-ROTATION*)


(* ::Input:: *)
(*(**************************************************************************************************)*)
(*(* ROTATION: align vecVIP to x; align pntPCP to y; align dir to z; the matrix can be built from <e_i|e_j> *)*)
(*(**************************************************************************************************)*)


(* ::Input:: *)
(*(**************************************************************************************************)*)
(*(* ROTATIONS *)*)
(*(**************************************************************************************************)*)
(*(* Careful with the order, to make sure rotation axis and center of rotation is correct ... *)*)
(*centerOfRot={0,0,0};*)
(*n0=dirThePho;*)


(* ::Input:: *)
(*(**************************************************************************************************)*)
(*(* ROTATION #1 around z: rotate dir *)*)
(*(**************************************************************************************************)*)
(*(* Careful with the order, to make sure rotation axis and center of rotation is correct ... *)*)
(*rot1=RotationTransform[\[Pi]/2-\[Phi],{0,0,1},centerOfRot]*)
(*n1=Simplify@rot1[n0]*)
(*Print[" n1 = ",n1];*)
(*(**)*)
(*pntPCPPho1=Assuming[$Assumptions,Simplify@rot1[pntPCPPho0]];*)
(*Print[" pntPCPPho1 = ",pntPCPPho1];*)


(* ::Input:: *)
(*(**************************************************************************************************)*)
(*(* ROTATION #2 around x: rotate dir *)*)
(*(**************************************************************************************************)*)
(*(* Careful with the order, to make sure rotation axis and center of rotation is correct ... *)*)
(*rot2=RotationTransform[+\[Theta],{1,0,0},centerOfRot]*)
(*n2=Simplify@rot2[n1]*)
(*Print[" n2 = ",n2];*)
(*(*standardize=rot2.rot1*)*)
(*(**)*)
(*(*n2=Assuming[$Assumptions,Simplify@standardize[dirThePho]];*)*)
(*pntPCPPho2=Assuming[$Assumptions,Simplify@rot2[pntPCPPho1]];*)
(*Print[" pntPCPPho2 = ",pntPCPPho2];*)


(* ::Input:: *)
(**)


(* ::Input:: *)
(*(**************************************************************************************************)*)
(*(* ROTATION #3 around x: rotate wPntPCPPho *)*)
(*(**************************************************************************************************)*)
(*(* Careful with the order, to make sure rotation axis and center of rotation is correct ... *)*)
(*rot3=RotationTransform[\[Pi]/2-ArcTan[wPntPCPPhoX,wPntPCPPhoY],{0,0,1},centerOfRot]//.rulePho/.ruleTrig//Simplify;*)
(*Print["  ====== rot3 \n ",Column[TransformationMatrix[rot3],Center]];*)
(*(* same as above *)*)
(*rot3=RotationTransform[\[Pi]/2-ArcTan[pntPCPPho2[[1]],pntPCPPho2[[2]]],{0,0,1},centerOfRot]//.rulePho/.ruleTrig//Simplify;*)
(*Print["  ====== rot3 \n ",Column[TransformationMatrix[rot3],Center]];*)
(*(**)*)
(*n3=Simplify@rot3[n2]; *)
(*Print[" n3 = ",n3];*)
(*(*Print["  ====== rot3 \n ",Column[TransformationMatrix[rot3],Center]];*)*)
(*(**)*)
(*pntPCPPho3=Assuming[$Assumptions,blob[rot3[pntPCPPho2]]//.rulePho//FullSimplify];*)
(*Print[" pntPCPPho3 = ",pntPCPPho3];*)


(* ::Input:: *)
(**)


(* ::Input:: *)
(*(**************************************************************************************************)*)
(*(* CHECK ROTATIONS *)*)
(*(* check all rotations, especially w.r.t center of rotation *)*)
(*(**************************************************************************************************)*)
(*(**)*)
(*(* 0,1,2,3 := after 0,1,2,3 rotations *)*)
(*(**************************************************************************************************)*)
(*(* !@#$% SHOULD ADD PHOTON/PARTICLE VELOCITY!!! BUT NOT NECESSARY FOR PURE GEOMETRY *)*)
(*(**************************************************************************************************)*)
(*(**)*)
(*calcPhoB2=pntPCPPho3[[2]]^2;*)
(*Print[" calcPhoB2 = ",calcPhoB2];*)
(*(* original *)*)
(*pho0[t_]=pntPCPPho0+t*n0;*)
(*(* fully rotated *)*)
(*pho3[t_]=pntPCPPho3+t*n3;*)
(*(**)*)
(*pho0[0]//TableForm*)
(*pho0[1]//TableForm*)
(*pho3[0]*)
(*pho3[1]*)
(*(**)*)
(*thePho3[t_]=FullSimplify[First@{pntPCPPho3+t*n3}//.rulePho];*)
(*Print[" ============== thePho3[t] = \n ",thePho3[t]];*)


(* ::Input:: *)
(**)


(* ::Input:: *)
(*(**************************************************************************************************)*)
(*(* Full rotation matrix *)*)
(*(**************************************************************************************************)*)
(*rot1;*)
(*invRot1=InverseFunction[rot1]/.ruleTrig//FullSimplify*)
(*rot2;*)
(*invRot2=InverseFunction[rot2]/.ruleTrig//FullSimplify*)
(*rot3;*)
(*invRot3=InverseFunction[rot3]/.ruleTrig//FullSimplify*)


(* ::Input:: *)
(*(**************************************************************************************************)*)
(*(* Full inversion matrix *)*)
(*(**************************************************************************************************)*)
(*(*Inactivate[{wPntPCPPho,wPntPCPPhoY,wPntPCPPhoZ,wVecVIPPhoX,wVecVIPPhoY,wVecVIPPhoZ}];*)*)
(*invRot=invRot1 . invRot2 . invRot3//.ruleTrig//.rulePhoB2(*//.ruleVecVIPPho//.rulePntPCPPho*)//FullSimplify;*)
(*Print[" invRot BARE = \n",invRot];*)
(*Print[" invRot BARE /.pq0z->0 = \n",invRot/.pq0z->0];*)
(*(**)*)
(*invRotClean=TransformationFunction[{*)
(*{wVecVIPPhoX/\[DoubleStruckP]\[DoubleStruckB],wPntPCPPhoX/\[DoubleStruckP]\[DoubleStruckB],(\[DoubleStruckP]\[DoubleStruckB] Cos[\[Phi]] Sin[\[Theta]])/\[DoubleStruckP]\[DoubleStruckB],0},*)
(*{wVecVIPPhoY/\[DoubleStruckP]\[DoubleStruckB],wPntPCPPhoY/\[DoubleStruckP]\[DoubleStruckB],(\[DoubleStruckP]\[DoubleStruckB] Sin[\[Theta]] Sin[\[Phi]])/\[DoubleStruckP]\[DoubleStruckB],0},*)
(*{wVecVIPPhoZ/\[DoubleStruckP]\[DoubleStruckB],wPntPCPPhoZ/\[DoubleStruckP]\[DoubleStruckB],(\[DoubleStruckP]\[DoubleStruckB] Cos[\[Theta]])/\[DoubleStruckP]\[DoubleStruckB],0},*)
(*{0,0,0,1}*)
(*}];*)
(*(**)*)
(*MatrixForm[invRotClean];*)
(*bigBanner[" The obvious direction cosines matrix!!! It aligns dirThePho, VecVIP, PntPCP with axes!!! "];*)
(*bigBanner[" BELOW: new unit vectors in the current basis are the columns!!! "];*)
(*Print[" invRotClean CLEAN = ",invRotClean];*)
(*(**)*)
(*(*The next ok but long calculation.... check from time to time*)*)
(*(*Print[" ============== check =0?\n ",(TransformationMatrix@invRotClean-TransformationMatrix@invRot)//.rulePntPCPPho//.ruleVecVIPPho//FullSimplify];*)*)
(*printD[wPntPCPPhoX/.ruleExpandPntPCPPho];*)
(*printD[wPntPCPPhoY/.ruleExpandPntPCPPho];*)
(*printD[wPntPCPPhoZ/.ruleExpandPntPCPPho];*)
(*printD[wVecVIPPhoX/.ruleExpandVecVIPPho];*)
(*printD[wVecVIPPhoY/.ruleExpandVecVIPPho];*)
(*printD[wVecVIPPhoZ/.ruleExpandVecVIPPho];*)
(*(*Clear[wPntPCPPhoX,wPntPCPPhoY,wPntPCPPhoZ];*)
(*Clear[wVecVIPPhoX,wVecVIPPhoY,wVecVIPPhoZ];*)*)


(* ::Input:: *)
(*(**************************************************************************************************)*)
(*(* checks *)*)
(*(**************************************************************************************************)*)
(*blob[Dot[pntPCPPho0,pntPCPPho0]-Dot[vecVIPPho0,vecVIPPho0]]*)
(*Expand[pntPCPPho0]//.ruleVecVIPPho//.rulePntPCPPho*)
(*Expand[pntPCPPho1]//.ruleVecVIPPho//.rulePntPCPPho*)
(*Expand[pntPCPPho2]//.ruleVecVIPPho//.rulePntPCPPho*)
(*Expand[pntPCPPho3]//.ruleVecVIPPho//.rulePntPCPPho*)
(*Expand[vecVIPPho0]//.ruleVecVIPPho//.rulePntPCPPho*)
(*(* checking rotational invariance *)*)
(*Dot[pntPCPPho0,pntPCPPho0]-Dot[vecVIPPho0,vecVIPPho0]//FullSimplify*)
(*Dot[pntPCPPho0,pntPCPPho0]-Dot[pntPCPPho1,pntPCPPho1]//FullSimplify*)
(*Dot[pntPCPPho0,pntPCPPho0]-Dot[pntPCPPho2,pntPCPPho2]//FullSimplify*)
(*Dot[pntPCPPho0,pntPCPPho0]-Dot[pntPCPPho3,pntPCPPho3]//.\[DoubleStruckP]\[DoubleStruckB]^2->thePhoB2//FullSimplify*)
(*blob[*)
(*Dot[calcPeriCentPnt[{xc,yc,zc},pq0,dirThePho],calcPeriCentPnt[{xc,yc,zc},pq0,dirThePho]]-*)
(*Dot[pntPCPPho3,pntPCPPho3]//.\[DoubleStruckP]\[DoubleStruckB]^2-> thePhoB2*)
(*]*)


(* ::Input:: *)
(*(**************************************************************************************************)*)
(*(* Raw solve !@#$% TO BE CHECKED  *)*)
(*(**************************************************************************************************)*)
(*sol10=Solve[(thePho0[timePho][[1]]-xc)^2/a\[Rho]^2+(thePho0[timePho][[2]]-yc)^2/a\[Rho]^2+(thePho0[timePho][[3]]-zc)^2/az^2==r^2,{timePho},Reals];*)
(*(* this result is linked to Sqrt[r^2-\[DoubleStruckP]\[DoubleStruckB]^2] whch can be used to remove conditionals *)*)
(*blob@Last[sol10]/.rulePhoB2*)
(*Print[" # of sol10 = ",Length@sol10];*)
(*t10=Simplify[timePho/.blob[Last@sol10//.rulePho]];*)
(*(* this result is linked to Sqrt[r^2-\[DoubleStruckP]\[DoubleStruckB]^2] whch can be used to remove conditionals *)*)
(*Collect[t10^2//TrigExpand//.rulePho//.rulePhoB2//FullSimplify,pq0]/.pq0z->\[Zeta]*)
(*(* check geometrically ONLY SPHERICAL SURFACE *)*)
(*(*r^2-thePhoB2-t10^2//FullSimplify;Print[t10==Sqrt[r^2-\[DoubleStruckP]\[DoubleStruckB]^2]];*)*)
(*printD[t10]*)
(*(**)*)
(*(* below long calculations *)*)
(*(**)*)
(*(**)
(*pntOnMir0=thePho0[timePho10]//.rulePhoB2;*)
(*Print[" \n pntOnMir0 = ",pntOnMir0,"                          only depends on \[DoubleStruckP]\[DoubleStruckB] !!! "];*)
(*(**)*)
(*dirNormal0=blob[Normalize[{xc,yc,zc}-pntOnMir0]];*)
(*Print[" \n dirNormal0 = ",dirNormal0,"                         only depends on \[DoubleStruckP]\[DoubleStruckB] !!! "];*)
(*(**)*)
(*dirReflectedPho0=blob[reflect[n0,dirNormal0]];*)
(*Print[" \n dirReflectedPho0 = ",dirReflectedPho0,"                          only depends on \[DoubleStruckP]\[DoubleStruckB] !!! "];*)
(*(**)*)
(*angleWithNormal=ArcCos[Dot[n0,dirNormal0]];*)
(*Print[" \n angleWithNormal = ",angleWithNormal,"                          only depends on \[DoubleStruckP]\[DoubleStruckB] !!! "];*)
(*(**)*)
(*Last[blob[intersectLineToPlane[{0,0,1},{0,0,f},pntOnMir0,dirReflectedPho0]]];*)
(*(**)*)
(**)*)


(* ::Input:: *)
(*(**************************************************************************************************)*)
(*(* Transformed solve *)*)
(*(**************************************************************************************************)*)
(*sol13=NSolve[(thePho3[timePho][[1]]-xc)^2/a\[Rho]^2+(thePho3[timePho][[2]]-yc)^2/a\[Rho]^2+(thePho3[timePho][[3]]-zc)^2/az^2==r^2/.rulePho,{timePho},Reals];*)
(*blob@Last@sol13*)
(*Print[" # of sol13 = ",Length@sol13];*)
(*t13=Simplify[timePho/.blob@Last@sol13//.rulePho];*)
(*(**)*)
(*pntOnMir3=thePho3[t13]//.rulePhoB2;*)
(*Print[" \n pntOnMir3 = ",pntOnMir3,"                          only depends on \[DoubleStruckP]\[DoubleStruckB] !!! "];*)
(*(**)*)
(*dirNormal3=blob[Normalize[{xc,yc,zc}-pntOnMir3]];*)
(*Print[" \n dirNormal3 = ",dirNormal3,"                         only depends on \[DoubleStruckP]\[DoubleStruckB] !!! "];*)
(*(**)*)
(*dirReflectedPho3=blob[reflect[n3,dirNormal3]];*)
(*Print[" \n dirReflectedPho3 = ",dirReflectedPho3,"                          only depends on \[DoubleStruckP]\[DoubleStruckB] !!! "];*)
(*(**)*)
(*angleWithNormal=ArcCos[Dot[n3,dirNormal3]];*)
(*Print[" \n angleWithNormal = ",angleWithNormal,"                          only depends on \[DoubleStruckP]\[DoubleStruckB] !!! "];*)


(* ::Input:: *)
(*(**************************************************************************************************)*)
(*(* Solve back in the orginal SdC *)*)
(*(**************************************************************************************************)*)
(*(**)*)
(*invRot=invRotClean;*)
(*(**)*)
(*theInvRotPntOnMir3=invRot[pntOnMir3]//.rulePhoB2//.ruleVecVIPPho//.rulePntPCPPho;*)
(*Print[" \n           starting point for the reflected photon \n theInvRotPntOnMir3 = \n ",TableForm@theInvRotPntOnMir3];*)
(*(**)*)
(*theInvRotDirReflectedPho3=invRot[dirReflectedPho3]//.rulePho;*)
(*Print[" \n           direction for the reflected photon \n theInvRotDirReflectedPho3 = \n ",TableForm@theInvRotDirReflectedPho3]*)
(*(**)*)


(* ::Input::"Tags"-><|"UnexpectedLetterlikeCharacter" -> <||>|>:: *)
(*(**************************************************************************************************)*)
(*(* Temporary check *)*)
(*(* VERYYYYY LONG execution time, commented *)*)
(*(**************************************************************************************************)*)
(*(* Should move to use Hold[] instead of repeted Clear *)*)
(*(**)*)
(*(**)
(*(t13^2/.\[DoubleStruckP]\[DoubleStruckB]^2->thePhoB2)-(t10^2)//FullSimplify;*)
(*(**)*)
(*Print["{wPntPCPPhoX,wPntPCPPhoY,wPntPCPPhoZ} =     ",Column[{wPntPCPPhoX,wPntPCPPhoY,wPntPCPPhoZ}/.ruleExpandPntPCPPho,Center]];*)
(*Print["{wVecVIPPhoX,wVecVIPPhoY,wVecVIPPhoZ} =     ",Column[{wVecVIPPhoX,wVecVIPPhoY,wVecVIPPhoZ}/.ruleExpandVecVIPPho,Center]];*)
(*(**)*)
(*Print[" ? r^2 =? ( !@#$% FALSE: to correct for {xc,yc,zc}!={0,0,0}) ",*)
(*blob[(Dot[pntOnMir3,pntOnMir3])]];*)
(*Print[" ? r^2 =? ( !@#$% FALSE: to correct for {xc,yc,zc}!={0,0,0}) ",blob[(Dot[theInvRotPntOnMir3,theInvRotPntOnMir3])]/.ruleASqBSq/.ruleExpandPntPCPPho//.\[DoubleStruckP]\[DoubleStruckB]^2->thePhoB2//FullSimplify];*)
(*Print[" ? 0 = ? ( !@#$% FALSE: to correct for {xc,yc,zc}!={0,0,0}) ",blob[(Dot[theInvRotPntOnMir3,theInvRotPntOnMir3]-r^2)]/.ruleASqBSq/.ruleExpandPntPCPPho//.\[DoubleStruckP]\[DoubleStruckB]^2->thePhoB2//FullSimplify];*)
(**)*)
(*(**)*)


(* ::Subsubtitle::Closed:: *)
(*RESULT*)


(* ::Input:: *)
(*(**************************************************************************************************)*)
(*(* RESULTS *)*)
(*(* GENERIC COORDINATES HERE!!!!@#$% CHECK *)*)
(*(**************************************************************************************************)*)
(*(**)*)
(*Unprotect[az];*)
(*az=1;*)
(*Protect[az];*)
(*Unprotect[result];*)
(*result=Last[blob[intersectLineToPlane[{0,0,1},{0,0,f},theInvRotPntOnMir3,theInvRotDirReflectedPho3]]]/.ruleASqBSq;*)
(*Protect[result];*)
(*Print@First@blob[intersectLineToPlane[{0,-Sin[\[Xi]], Cos[\[Xi]]},{0,0,f},theInvRotPntOnMir3,theInvRotDirReflectedPho3]];*)
(*Print@Column[Last@blob[intersectLineToPlane[{0,-Sin[\[Xi]], Cos[\[Xi]]},{0,0,f},theInvRotPntOnMir3,theInvRotDirReflectedPho3]],Center];*)
(**)
(*(**)*)
(*(* NB: \[DoubleStruckP]\[DoubleStruckB] is a function of {wPntPCPPhoX,wPntPCPPhoY,wPntPCPPhoZ,\[Theta],\[Phi]} *)*)
(*(* dependence is only from \[DoubleStruckP]\[DoubleStruckB]^2, not \[DoubleStruckP]\[DoubleStruckB] !!! NOOOO: \[DoubleStruckP]\[DoubleStruckB] is inside {wPntPCPPhoX,wPntPCPPhoY,wPntPCPPhoZ} *)*)
(*(**)*)
(*(* different emission points cambiano non solo pbpb ma anche i suoi coseni direttori *)*)
(*(**)*)
(*(* get rid of wPntPCPPhoZ *)*)
(*(* !@#$% CONSTRAINT?????? CAN IT BE USE TO GET RID OF ONE VARIABLE??? *)*)
(*(* IF DOING WITH pq THE DOT PRODUCT IS IDENTICALLY ZERO *)*)
(*Print["\n \!\(\*SuperscriptBox[\(theWPntPCPPhoZ\), \(2\)]\) = INVARIANT UNDER ROTATIONS AROUND Z AND NO SQUARE ROOT !!! "];*)
(*Print["\n \!\(\*SuperscriptBox[\(theWPntPCPPhoZ\), \(2\)]\) = \n ",blob@((theWPntPCPPhoZ)^2)];*)
(*Print["\n theWPntPCPPhoZ = \n ",Simplify@theWPntPCPPhoZ];*)
(*Print["\n theWPntPCPPhoZ = \n ",Simplify[TrigReduce[theWPntPCPPhoZ/.rulePhiPntPCPPhoXY]]];*)
(*(**)*)
(*resultSpherical\[DoubleStruckP]\[DoubleStruckB]=result/.wPntPCPPhoZ->theWPntPCPPhoZ/.wPntPCPPhoX->\[DoubleStruckP]\[DoubleStruckB]*Cos[\[Alpha]x]/.wPntPCPPhoY->\[DoubleStruckP]\[DoubleStruckB]*Cos[\[Alpha]y]//Simplify;*)
(*(**)*)
(*Print[" \n result ============================= \n ",Column[result,Center]];*)
(*Print[" \n result ============================= \n ",Column[Collect[result,{wPntPCPPhoX,wPntPCPPhoY}],Center]];*)
(*Print[" \n resultSpherical\[DoubleStruckP]\[DoubleStruckB] ================== \n ",TableForm@niceSymbolsOrder[resultSpherical\[DoubleStruckP]\[DoubleStruckB],{\[DoubleStruckP]\[DoubleStruckB],r,\[Phi],\[Theta],Cos[\[Phi]]}]];*)
(*Print[" \n resultSpherical\[DoubleStruckP]\[DoubleStruckB] ================== \n ",Column[Collect[resultSpherical\[DoubleStruckP]\[DoubleStruckB],{Cos[\[Alpha]x],Cos[\[Alpha]y],Cos[\[Alpha]z]}],Center]];*)
(*(**)*)
(*bigBanner["Ri-allinea traccia a basso angolo .... check rotation "]*)
(*rot4=RotationTransform[+\[Epsilon],{-1,0,0},centerOfRot]*)
(*TableForm@Assuming[$Assumptions,Simplify@rot4[result]];*)
(*(**)*)
(*ruleIncidenceAngle={\[Sqrt](r^2-\[DoubleStruckP]\[DoubleStruckB]^2)->r Cos[\[Iota]],(r^2-2 \[DoubleStruckP]\[DoubleStruckB]^2)->r^2 Cos[2 \[Iota]],\[DoubleStruckP]\[DoubleStruckB]^2->r^2 Sin[\[Iota]]^2};*)
(*Print[" \n result ============================= \n ",TableForm[ReleaseHold@result /.ruleIncidenceAngle//Simplify]];*)
(*bigBanner["   IS THE GEOMETRY OF MULTIPLE ROTATIONS OK WHEN NOT A SPHERE???? DIREI DI NO, ==>> az=1  BEH NON SO COSA SIA r .....   "]*)


(* ::Input:: *)
(*result /.wPntPCPPhoZ->   -((wPntPCPPhoX Cos[\[Phi]]+wPntPCPPhoY Sin[\[Phi]]) Tan[\[Theta]])  //Simplify//TableForm*)
(*result /.wPntPCPPhoZ->  -\[Sqrt](wPntPCPPhoX^2+wPntPCPPhoY^2) Cos[\[Phi]-\[Omega]] Tan[\[Theta]] //Simplify//TableForm*)


(* ::Input:: *)
(*result /.ruleIncidenceAngle/.wPntPCPPhoZ->   -((wPntPCPPhoX Cos[\[Phi]]+wPntPCPPhoY Sin[\[Phi]]) Tan[\[Theta]])  //Simplify//TableForm*)
(*result /.ruleIncidenceAngle/.wPntPCPPhoZ->  -\[Sqrt](wPntPCPPhoX^2+wPntPCPPhoY^2) Cos[\[Phi]-\[Omega]] Tan[\[Theta]] //Simplify//TableForm*)


(* ::Input:: *)
(*(* check rotational invariance around z and simplify/optimize expression *)*)
(*rulePntPCPPhoZToSphericalFull={*)
(*wPntPCPPhoZ->theWPntPCPPhoZ,*)
(*wPntPCPPhoX->\[DoubleStruckP]\[DoubleStruckB]*Sin[\[Alpha]\[Theta]]*Cos[\[Alpha]\[Phi]],*)
(*wPntPCPPhoY->\[DoubleStruckP]\[DoubleStruckB]*Sin[\[Alpha]\[Theta]]*Sin[\[Alpha]\[Phi]]*)
(*};*)
(*rulePntPCPPhoZToSphericalXY={*)
(*wPntPCPPhoX->\[DoubleStruckP]\[DoubleStruckB]*Sin[\[Alpha]\[Theta]]*Cos[\[Alpha]\[Phi]],*)
(*wPntPCPPhoY->\[DoubleStruckP]\[DoubleStruckB]*Sin[\[Alpha]\[Theta]]*Sin[\[Alpha]\[Phi]]*)
(*};*)
(*ruleOptimizeResult={*)
(*\[DoubleStruckCapitalA]->(2 f \[DoubleStruckP]\[DoubleStruckB] \[Sqrt](r^2-\[DoubleStruckP]\[DoubleStruckB]^2) Sin[\[Alpha]\[Theta]]-r^2 \[DoubleStruckP]\[DoubleStruckB] Cos[\[Theta]] Sin[\[Alpha]\[Theta]]),*)
(*\[DoubleStruckCapitalB]->(r^2 (f+wPntPCPPhoZ)-2 f \[DoubleStruckP]\[DoubleStruckB]^2) Sin[\[Theta]],*)
(*\[DoubleStruckCapitalC]->2 wPntPCPPhoZ \[Sqrt](r^2-\[DoubleStruckP]\[DoubleStruckB]^2)+(r^2-2 \[DoubleStruckP]\[DoubleStruckB]^2) Cos[\[Theta]]*)
(*};*)
(*www={(\[DoubleStruckCapitalA] Cos[\[Alpha]\[Phi]]+\[DoubleStruckCapitalB] Cos[\[Phi]])/\[DoubleStruckCapitalC],(\[DoubleStruckCapitalA] Sin[\[Alpha]\[Phi]]+\[DoubleStruckCapitalB] Sin[\[Phi]])/\[DoubleStruckCapitalC],f}*)
(*(www/.ruleOptimizeResult)-(result/.rulePntPCPPhoZToSphericalXY)//Simplify*)
(*(rot1/.\[Phi]->-\[CapitalPsi]+Pi/2)//MatrixForm*)
(*(rot1/.\[Phi]->-\[CapitalPsi]+Pi/2)[www]//FullSimplify//MatrixForm*)
(*(* interpretation in 2D *)*)
(*Simplify[www[[1]]^2+www[[2]]^2]*)


(* ::Input:: *)
(*(* USE pq *)*)
(*(**)*)
(*pbpb=thePhoB2/.rulePhiPntPQ0PhoXY//TrigReduce//blob;*)
(*pbpb=FullSimplify[pbpb/.ruleExpandPntPCPPho/.rulePhiPntPQ0PhoXY/.(pq0x^2+pq0y^2)->\[Rho]^2/.pq0z->\[Zeta],\[Rho]>0&&\[Chi]>0];*)
(*printD@pbpb;*)
(*printD[pbpb /.\[Zeta]->0];*)
(*(**)*)
(*pqResultTmp=result/.\[DoubleStruckP]\[DoubleStruckB]^2->HoldForm@pbpb/.ruleExpandPntPCPPho/.rulePhiPntPQ0PhoXY/.(pq0x^2+pq0y^2)->\[Rho]^2/.pq0z->\[Zeta];*)
(*Print[" pqResultTmp = ",Simplify[pqResultTmp,\[Rho]>0&&\[Chi]>0]//TableForm];*)
(*pqResultTmpNum=FullSimplify[Collect[blob[Numerator[pqResultTmp]],{\[Sqrt](r^2-\!\(\**)
(*TagBox["pbpb",*)
(*HoldForm]\))}],\[Rho]>0];*)
(*pqResultTmpDen=FullSimplify[blob[Denominator[pqResultTmp]],\[Rho]>0];*)
(*Print[" pqResultTmpNum = \n ",pqResultTmpNum//TableForm];*)
(*Print[" pqResultTmpDen = \n ",pqResultTmpDen//TableForm];*)
(*pqResult=pqResultTmpNum/pqResultTmpDen;*)
(*bigBanner[" RESULTS in terms of pq: variables: \[Rho]=\[Rho], pq0z=\[Xi], \[Theta], \[Phi], \[Chi] === // r, f parameters // COC = origin "]*)
(*niceSymbolsOrder[pbpb,{Cos[\[Phi]],Sin[\[Phi]],Cos[\[Chi]],Sin[\[Chi]],\[Rho],Tan[\[Theta]]}]*)
(*niceSymbolsOrder[ReleaseHold@pbpb,{Cos[\[Phi]],Sin[\[Phi]],Cos[\[Chi]],Sin[\[Chi]],\[Rho],Tan[\[Theta]]}]*)
(*niceSymbolsOrder[pqResult,{Tan[\[Theta]],Cos[\[Phi]],Sin[\[Phi]],Cos[\[Chi]],Sin[\[Chi]],\[Rho]}]//TableForm*)
(*niceSymbolsOrder[ReleaseHold@pqResult,{\[Rho],Tan[\[Theta]],Cos[\[Phi]],Sin[\[Phi]],Cos[\[Chi]],Sin[\[Chi]]}]//TableForm*)
(*(**)*)


(* ::Input:: *)
(**)
(*TensorExpand[(p0\[Cross]u) . (p0\[Cross]u)]*)
(*theImpactParamSquared=Dot[pq0,pq0]-(dirThePho . pq0)^2*)
(*thePhoB2-theImpactParamSquared//FullSimplify*)


(* ::Input:: *)
(*Collect[pqResult,{\[Rho] ,Sqrt[r^2-\!\(\**)
(*TagBox["pbpb",*)
(*HoldForm]\)],Tan[\[Theta]],Cos[\[Phi]],Sin[\[Phi]],Cos[\[Chi]],Sin[\[Chi]]}]//TableForm*)
(*niceSymbolsOrder[%,{r^2,Cos[\[Theta]],\[Sqrt](r^2-\!\(\**)
(*TagBox["pbpb",*)
(*HoldForm]\)),\[Rho],Tan[\[Theta]],Cos[\[Phi]],Sin[\[Phi]],Cos[\[Chi]],Sin[\[Chi]]}]//TableForm*)


(* ::Input:: *)
(*Clear[pqResultX,pqResultY];*)
(*pqResultX[\[Rho]_,\[Chi]_,\[Zeta]_,\[Theta]_,\[Phi]_,r_,f_:(r/2)]=Chop@ReleaseHold@pqResult[[1]]*)
(*pqResultY[\[Rho]_,\[Chi]_,\[Zeta]_,\[Theta]_,\[Phi]_,r_,f_:(r/2)]=Chop@ReleaseHold@pqResult[[2]]*)


(* ::Subsubtitle::Closed:: *)
(*elab results*)


(* ::Input:: *)
(*((2\[ScriptCapitalH]\[DoubleStruckCapitalD]-r^2 \!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\))\!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\)+(r^2 \!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\)+\[ScriptCapitalH](r^2-2\!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\)+2\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\)(-\[DoubleStruckCapitalD]+\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\))))\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\))/(2\[DoubleStruckCapitalD] \!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\)+\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\)(r^2-2\!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\)+2\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\)(-\[DoubleStruckCapitalD]+\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\))))/.r^2-2\!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\)+2\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\)(-\[DoubleStruckCapitalD]+\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\))->ZZZ/.(2\[DoubleStruckCapitalD] \!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\)+ZZZ \!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\))->SSS/.ZZZ->(SSS-2\[DoubleStruckCapitalD] \!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\))/\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\);*)
(*%//Expand(*//Together*)/.r^2 \!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\)\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\)->r^2*Cross[\!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\),Cross[\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\),\!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\)]]+r^2 \!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\)\!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\)*)


(* ::Input:: *)
(*uuu=(2\[ScriptCapitalH]\[DoubleStruckCapitalD] \!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\))/SSS-(r^2 \!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\)\!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\))/SSS+(r^2*Cross[\!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\),Cross[\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\),\!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\)]]+r^2 \!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\)\!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\))/SSS+(\[ScriptCapitalH] \!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\))/\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\)-(2\[ScriptCapitalH]\[DoubleStruckCapitalD] \!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\)\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\))/(SSS \!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\))//Simplify//Together*)
(**)


(* ::Input:: *)
(*vvv=(r^2 \!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\)\[Cross](\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\)\[Cross]\!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\))\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\)+SSS\[ScriptCapitalH] \!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\)+2\[ScriptCapitalH]\[DoubleStruckCapitalD]Cross[\!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\),Cross[\!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\),\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\)]])/(SSS \!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\))*)


(* ::Input:: *)
(*www=(\!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\)\[Cross](\!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\)\[Cross]\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\))(2\[ScriptCapitalH]\[DoubleStruckCapitalD]-r^2 \!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\))+SSS\[ScriptCapitalH] \!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\))/(SSS \!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\))*)


(* ::Input:: *)
(*Solve[(2\[DoubleStruckCapitalD] \!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\)+ZZZ \!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\))==SSS,ZZZ]*)


(* ::Input:: *)
(*(*ZZZ-->>r^2-2rOverscript[\[Alpha], \[RightVector]].Overscript[p, \[RightVector]]*)*)
(*(*SSS-->>2rOverscript[n, \[RightVector]].Overscript[p, \[RightVector]]+Overscript[\[Alpha], \[RightVector]].Overscript[n, \[RightVector]](r^2-2rOverscript[\[Alpha], \[RightVector]].Overscript[p, \[RightVector]])*)*)


(* ::Input:: *)
(*blob[-r^2\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\)\!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\)+r^2 \!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\)\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\)-r^2*blob[Cross[\!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\),Cross[\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\),\!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\)]]]]*)


(* ::Input:: *)
(*2\[ScriptCapitalH]\[DoubleStruckCapitalD](\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\)\!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\)-\!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\)\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\));*)
(*2\[ScriptCapitalH]\[DoubleStruckCapitalD]Cross[\!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\),Cross[\!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\),\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\)]]-2\[ScriptCapitalH]\[DoubleStruckCapitalD](\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\)\!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\)-\!\(\*OverscriptBox[\(n\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\)\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\))//blob*)


(* ::Input:: *)
(*\!\(\*OverscriptBox[\(b\), \(\[RightVector]\)]\)=Cross[\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\),Cross[\!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\),\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\)]]*)
(*Cross[\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\),Cross[\!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\),\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\)]]//blob*)
(*\!\(\*OverscriptBox[\(b\), \(\[RightVector]\)]\) . \!\(\*OverscriptBox[\(b\), \(\[RightVector]\)]\)//blob*)


(* ::Input:: *)
(*\!\(\*OverscriptBox[\(b\), \(\[RightVector]\)]\)=Cross[\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\),Cross[\!\(\*OverscriptBox[\(p\), \(\[RightVector]\)]\),\!\(\*OverscriptBox[\(\[Alpha]\), \(\[RightVector]\)]\)]]//TensorExpand*)


(* ::Input:: *)
(*Dot[\!\(\*OverscriptBox[\(b\), \(\[RightVector]\)]\),\!\(\*OverscriptBox[\(b\), \(\[RightVector]\)]\)]//TensorExpand*)
(**)


(* ::Subsubtitle::Closed:: *)
(*END INIT RUN - run initialization cells up to here*)


(* ::Input::Initialization:: *)
Cells[CellStyle->{"MSG","Message"}]
(*Cells[CellStyle\[Rule]{"Print","Output"}]*)


(* ::Input::Initialization:: *)
(**************************************************************************************************)
bigBanner[" killStop "];
killStop;
(**************************************************************************************************)


(* ::Subtitle::Closed:: *)
(*START prove*)


(* ::Input:: *)
(*aaa=(Cos[\[Phi]] Sin[\[Theta]] (f (\[DoubleStruckP]\[DoubleStruckB]^2+az^2 (\[DoubleStruckP]\[DoubleStruckB]^2-r^2))+Cos[\[Alpha]y] \[DoubleStruckP]\[DoubleStruckB] (\[DoubleStruckP]\[DoubleStruckB]^2+az^2 (-\[DoubleStruckP]\[DoubleStruckB]^2+r^2)) Sin[\[Phi]] Tan[\[Theta]])+Cos[\[Alpha]x] \[DoubleStruckP]\[DoubleStruckB] (-2 az f \[Sqrt](-\[DoubleStruckP]\[DoubleStruckB]^2+r^2)+Cos[\[Theta]] (\[DoubleStruckP]\[DoubleStruckB]^2+az^2 (-\[DoubleStruckP]\[DoubleStruckB]^2+r^2))+(\[DoubleStruckP]\[DoubleStruckB]^2+az^2 (-\[DoubleStruckP]\[DoubleStruckB]^2+r^2)) Cos[\[Phi]]^2 Sin[\[Theta]] Tan[\[Theta]]))/(Cos[\[Theta]] (\[DoubleStruckP]\[DoubleStruckB]^2+az^2 (\[DoubleStruckP]\[DoubleStruckB]^2-r^2))+2 az \[DoubleStruckP]\[DoubleStruckB] \[Sqrt](-\[DoubleStruckP]\[DoubleStruckB]^2+r^2) (Cos[\[Alpha]x] Cos[\[Phi]]+Cos[\[Alpha]y] Sin[\[Phi]]) Tan[\[Theta]])*)
(*Numerator[aaa]/.\[Sqrt](r^2-\[DoubleStruckP]\[DoubleStruckB]^2) ->r(1-\[DoubleStruckP]\[DoubleStruckB]^2/2/r^2)//FullSimplify*)
(*%/.az->1//FullSimplify*)
(*Denominator[aaa]/.\[Sqrt](r^2-\[DoubleStruckP]\[DoubleStruckB]^2) ->r(1-\[DoubleStruckP]\[DoubleStruckB]^2/2/r^2)//FullSimplify*)
(*%/.az->1//FullSimplify*)
(**)


(* ::Input:: *)
(*max=(2/3.6)^2;*)
(*(*max=(1/3.6)^2;*)*)
(*f[x_]:=Sqrt[1+x];*)
(*s[x_,n_]:=Normal@Series[Sqrt[1+x],{x,0,n}]*)
(*Plot[Sqrt[1+x]-(1+x/2(*-x^2/8*)),{x,0,1}]*)
(*Sqrt[1+x]-(1+x/2(*-x^2/8*))/.x->max*)
(*(*Plot[Sqrt[1+x]-(1+x/2-x^2/8),{x,0,1}]*)*)


(* ::Input:: *)
(*thisBCO={0.0,-110.4,+1757.3}; *)
(*theFocal:=theRadius/2;*)
(*theRadius=3650.;*)
(*(*the\[Rho]=Sqrt[(thisBCO[[1]])^2+(thisBCO[[2]])^2];*)*)
(*the\[Rho]=\[Rho];*)
(*the\[Chi]=-Pi/2;*)
(*Clear[the\[Chi]];*)
(*(*the\[Zeta]=thisBCO[[3]];*)*)
(*Clear[the\[Zeta]];*)
(*Clear[the\[Theta]];*)
(*Clear[the\[Phi]];*)
(*pqResultX[\[Rho],\[Chi],the\[Zeta],the\[Theta],the\[Phi],r,f]*)
(*pqResultY[\[Rho],\[Chi],the\[Zeta],the\[Theta],the\[Phi],r,f]*)


(* ::Input:: *)
(*Series[pqResultX[\[Rho],\[Chi],the\[Zeta],the\[Theta],the\[Phi],r,f],{\[Rho],\[Rho]0,0},{\[Chi],-Pi/2,0}]//Simplify//Normal*)


(* ::Input:: *)
(*(* rationalize denominator *)*)
(*pqResult[[1;;2]];*)
(*{num,den}={Numerator[%],Denominator[%]}*)
(*printD@den*)
(*uuu=(r^2 Cos[\[Theta]]-2 Cos[\[Theta]] \!\(\**)
(*TagBox["pbpb",*)
(*HoldForm]\))-\[Sqrt](r^2-\!\(\**)
(*TagBox["pbpb",*)
(*HoldForm]\)) (2 \[Zeta] Sin[\[Theta]]^2-\[Rho] Cos[\[Phi]-\[Chi]] Sin[2 \[Theta]])*)
(*num*uuu//Expand//Variables*)
(*num*uuu//Expand*)
(*num*uuu//FullSimplify//TableForm*)
(*den*uuu//FullSimplify//TableForm*)


(* ::Input:: *)
(*ruleFactorTwo={f_[2*x_ - 2*y_]->f[2(x-y)]};*)
(*ReleaseHold@pqResult/.ruleFactorTwo*)
(*pqResult/.ruleFactorTwo*)


(* ::Input:: *)
(*rrule={Cos[\[Phi]]->dirX/Sin[\[Theta]],Sin[\[Phi]]->dirY/Sin[\[Theta]],Sin[\[Theta]]->dirPerp,Cos[\[Theta]]->dirZeta,Csc[\[Theta]]->1/dirPerp};*)
(*dirTheChr//TableForm*)
(*dirThePho//TableForm*)
(*www=pqResult//.rrule;*)
(*num=Numerator@www//TrigExpand;*)
(*den=Denominator@www//TrigExpand;*)
(*niceSymbolsOrder[num//.rrule//Simplify,{r,f,dirZeta,\[Rho],f}]//TableForm*)


(* ::Input:: *)
(*ruleApproxPbpb=\[Sqrt](r^2-\!\(\**)
(*TagBox["x_",*)
(*HoldForm]\))->Normal@Series[\[Sqrt](r^2-x),{x,0,1}]*)
(*num=Collect[num,\[Sqrt](r^2-\!\(\**)
(*TagBox["pbpb",*)
(*HoldForm]\))]//TableForm*)
(*den=Collect[den,\[Sqrt](r^2-\!\(\**)
(*TagBox["pbpb",*)
(*HoldForm]\))]//TableForm*)
(*num//.rrule/.ruleApproxPbpb//Simplify//TableForm*)
(*den//.rrule/.ruleApproxPbpb//Simplify//TableForm*)


(* ::Input:: *)
(*Factor@Dot[{\[Rho] Cos[\[Chi]],\[Rho] Sin[\[Chi]]},dirThePho[[1;;2]]]*)


(* ::Input:: *)
(*Plot[(1/\[Sqrt](1^2-\[DoubleStruckP]\[DoubleStruckB]^2)-(1+\[DoubleStruckP]\[DoubleStruckB]^2/2(*+(3\[DoubleStruckP]\[DoubleStruckB]^4)/8*)))/(1/\[Sqrt](1^2-\[DoubleStruckP]\[DoubleStruckB]^2)),{\[DoubleStruckP]\[DoubleStruckB],0,.5}]*)


(* ::Input:: *)
(*TableForm[thePho0[time](*/.pq0z->0*)//FullSimplify];*)
(*Solve[thePho0[time][[3]]==0,time];*)
(*t0Z0=time/.blob@%[[1]];*)
(*printD@t0Z0*)
(*thePho0[t0Z0](*/.pq0z->0*)//FullSimplify*)
(*thePho0[time+t0Z0](*/.pq0z->0*)//FullSimplify*)
(*printD@t0Z0*)
(*printD[thePho0[t0Z0]/.pq0z->0//FullSimplify//TableForm];*)
(*printD[thePho0[time+t0Z0]/.pq0z->0//FullSimplify//TableForm];*)


(* ::Input:: *)
(*(**)*)
(*(*pq0x,pq0y,\[Theta] are TOTALLY INDEPENDENT: what if I add \[Phi]? independent also: just construct it!!! *)*)
(*(**)*)
(*(* 2D angle on the xy plane *)*)
(*ang1=Simplify[VectorAngle[{pq0x,pq0y},dirThePho[[1;;2]]]/.rulePhiPntPQ0PhoXY//blob,\[Chi]>0]*)
(*(* 3D angle *)*)
(*ang2=Simplify[VectorAngle[{pq0x,pq0y,0},dirThePho]/.rulePhiPntPQ0PhoXY//blob,\[Chi]>0]*)
(*(* any use? *)*)
(*TrigExpand@Cos[ang1+ang2]*)


(* ::Input:: *)
(*(* invariance under rotation around z *)*)
(*rot=RotationTransform[\[Alpha],{0,0,1}];*)
(*scapro=Dot[rot[{pq0x,pq0y,0}],rot[dirThePho]]/.rulePhiPntPQ0PhoXY//FullSimplify*)
(*TrigExpand[scapro]//Factor*)
(*FullSimplify[scapro]*)


(* ::Input:: *)
(*aaa=ReleaseHold@Sqrt[r^2-y]  ;*)
(*bbb=ReleaseHold@(r^2-2 \!\(\**)
(*TagBox["y",*)
(*HoldForm]\));*)
(*y->r^2-r^2 Cos[\[Iota]]^2;*)
(*Simplify[blob[aaa/.y->r^2-r^2 Cos[\[Iota]]^2],y>0&&r>0&&0<\[Iota]<\[Pi]/2]*)
(*blob[bbb/.y->r^2-r^2 Cos[\[Iota]]^2/.Cos[x_]^2->1-Sin[x]^2]*)


(* ::Input:: *)
(**)
(*pntPCPPho0*)
(*vecVIPPho0*)
(*zero=pq0/.pq0z->0*)
(*zero={pq0x,pq0y,0}*)
(*FullSimplify@Expand[vecVIPPho0 . vecVIPPho0]/.pq0z->0*)
(*Collect[%,(pq0x^2+pq0y^2)]*)
(*FullSimplify@Expand[pntPCPPho0 . pntPCPPho0]/.pq0z->0*)
(*Collect[%,(pq0x^2+pq0y^2)]*)
(*Simplify[zero . zero]*)
(*Simplify[vecVIPPho0 . pntPCPPho0]/.pq0z->0*)
(*Simplify[zero . pntPCPPho0]/.pq0z->0*)
(*Simplify[vecVIPPho0 . zero]/.pq0z->0*)
(**)
(*qf1=FullSimplify@Expand[vecVIPPho0 . vecVIPPho0]*)
(*mat=Last@CoefficientArrays[qf1,pq0,"Symmetric"->True];*)
(*mat//FullSimplify//MatrixForm*)
(*pq0 . mat . pq0==qf1//Simplify*)
(*Eigensystem@mat//FullSimplify*)
(*qf2=FullSimplify@Expand[pntPCPPho0 . pntPCPPho0]*)
(*mat=Last@CoefficientArrays[qf2,pq0,"Symmetric"->True];*)
(*mat//FullSimplify//MatrixForm*)
(*pq0 . mat . pq0==qf2//Simplify*)
(*Eigensystem@mat//FullSimplify*)
(**)


(* ::Input:: *)
(*(* which time the pho passes at PCP? by definition it is at pq0={pq0x,pq0y,pq0z} at t=0 *)*)
(*thePhoRaw[0]*)
(*sol=Normal@Solve[thePhoRaw[t]==pntPCPPho0,t];*)
(*sol=blob@sol;*)
(*timePCPPhoRaw=t/.sol[[1]];*)
(*printD@timePCPPhoRaw;*)
(*FullSimplify[thePhoRaw[timePCPPhoRaw]-pntPCPPho0]*)
(*(* distance PCP-PQ0 *)*)
(*distancePCPPQ0=blob@Norm[pntPCPPho0-pq0];*)
(*printD@distancePCPPQ0;*)
(*(* split trajectory first/after pq0/PCP *)*)
(*afterStartPhoRaw[time_]=(thePhoRaw[time]-pq0)*)
(*Simplify[afterStartPhoRaw[timePCPPhoRaw]+pq0-pntPCPPho0]*)
(*(* split trajectory first/after pq0/PCP *)*)
(*afterStartPhoRaw[time_]=(thePhoRaw[time]-pq0)*)
(*Simplify[afterStartPhoRaw[timePCPPhoRaw]+pq0-pntPCPPho0]//TableForm*)
(*anotherPntPCPPho=Simplify[afterStartPhoRaw[timePCPPhoRaw]+pq0]//Expand*)
(*rulePntPCPPho*)
(* Map[Reverse,rulePntPCPPho]*)
(*anotherPntPCPPho-{wPntPCPPhoX,wPntPCPPhoY,wPntPCPPhoZ}/. Map[Reverse,rulePntPCPPho]//Simplify*)
(*rrr=result/. Map[Reverse,rulePntPCPPho]//FullSimplify*)
(*LeafCount[rrr/.pq0x->0]*)
(*LeafCount[rrr/.pq0y->0]*)
(*LeafCount[rrr/.pq0z->0]*)


(* ::Subsubtitle::Closed:: *)
(*ELABORATE*)


(* ::Text:: *)
(*ruleGold=x_ Cos[\[Phi]_]+y_ Sin[\[Phi]_]->Sqrt[x^2+y^2]*Cos[Hold[ArcTan[x,y]]-\[Phi]];*)
(*a Cos[\[Phi]]+b Sin[\[Phi]]/.ruleGold*)
(*TrigReduce[\[Rho] Cos[\[Alpha]] Cos[\[Phi]]+\[Rho] Sin[\[Alpha]] Sin[\[Phi]]]->\[Rho] Cos[\[Alpha]-\[Phi]]*)
(*Clear[\[Alpha]]*)
(*plap[\[Phi]_,X_, Y_]:=Module[{\[Rho],\[Alpha]},*)
(*\[Rho]=Sqrt[X^2+ Y^2];*)
(*(*Cos[\[Alpha]]=X/\[Rho];*)
(*Sin[\[Alpha]]=Y/\[Rho];*)*)
(*Return[Sqrt[X^2+ Y^2]*Cos[\[Alpha]-\[Phi]]]*)
(*];*)
(*SetAttributes[plap,HoldAll]*)
(*plap[a,c,b]/.b->1*)
(**)


(* ::Input:: *)
(*(* random numerical tests: it is WRONG because not all parameters are independent *)*)
(*Table[ReleaseHold@pqResult/.ruleParaxFocus/.r->3650/.\[Theta]->35 Degree/.\[Phi]->0/.\[Chi]->2,{\[Rho],900,1100,100}]*)
(**)
(*Clear@\[Chi]*)
(*(Cos[\[Chi]] MMM+Cos[\[Phi]] NNN+Sin[\[Phi]] PPP)^2+(Sin[\[Chi]] MMM+Sin[\[Phi]] NNN+Cos[\[Phi]] PPP)^2//Expand//FullSimplify*)
(*(Cos[\[Chi]] MMM+Cos[\[Phi]+\[Eta]]LLL)^2+(Sin[\[Chi]] MMM+Sin[\[Phi]+\[Eta]]LLL)^2//Expand//FullSimplify*)
(**)
(*aaa=(rot1/.\[Phi]->-\[CapitalPsi]+Pi/2)[{Cos[\[Chi]] MMM+Cos[\[Phi]] NNN+Sin[\[Phi]] PPP,Sin[\[Chi]] MMM+Sin[\[Phi]] NNN+Cos[\[Phi]] PPP,f}]//FullSimplify*)
(**)
(*rulePhiPntPQ0PhoXY*)
(*thisBCO={0.0,-110.4,+1757.3};*)
(*pntPCPPho0;*)
(*thisTestPho[t_]=thisBCO+t*dirThePho *)
(*sol=NSolve[thisTestPho[t][[3]]==0,t]//Normal;*)
(*crossXY=thisBCO+t*dirThePho        /.sol[[1]]//FullSimplify;*)
(*theCrossXY=Sqrt[crossXY[[1]]^2+crossXY[[2]]^2]//FullSimplify*)
(*uuu=ReleaseHold@pqResult/.ruleParaxFocus/.r->3650/.\[Rho]->theCrossXY*)
(*Plot[uuu/.\[Theta]->35Degree,{\[Phi],0,2Pi}]*)
(**)


(* ::Input:: *)
(*(**)*)
(*(* only useful for paraxial optics if \[DoubleStruckP]\[DoubleStruckB]=0 ... *)*)
(*(**)*)
(*series0=(Series[resultSpherical\[DoubleStruckP]\[DoubleStruckB],{\[DoubleStruckP]\[DoubleStruckB],pb0,0}])//Normal//Simplify;*)
(*series1=(Series[resultSpherical\[DoubleStruckP]\[DoubleStruckB],{\[DoubleStruckP]\[DoubleStruckB],pb0,1}])//Normal//Simplify;*)
(*series2=(Series[resultSpherical\[DoubleStruckP]\[DoubleStruckB],{\[DoubleStruckP]\[DoubleStruckB],pb0,2}])//Normal//Simplify;*)
(*(**)*)
(*seriesOrder0=series0//blob;*)
(*seriesOrder1=series1-series0//blob;*)
(*seriesOrder2=series2-series1//blob;*)
(*(**)*)
(*Print[" \n seriesOrder0 ================== \n ",Column[seriesOrder0,Left]];*)
(*Print[" \n seriesOrder1 ================== \n ",Column[seriesOrder1,Left]];*)
(*Print[" \n seriesOrder2 ================== \n ",Column[seriesOrder2,Left]];*)
(*(**)*)


(* ::Input:: *)
(*thePhoB2//FullSimplify*)
(*thePhoB2//Expand/.pq0x->0/.pq0y->0/.pq0z->\[ScriptCapitalD]//FullSimplify*)


(* ::Input:: *)
(*(wPntPCPPhoZ-theWPntPCPPhoZ)/.ruleExpandPntPCPPho*)
(*Coefficient[%,pq0]//TableForm*)
(*(* No dependence on pq0z.... *)*)
(*Last@Coefficient[%%,pq0]//Simplify*)


(* ::Input:: *)
(*(* \[DoubleStruckP]\[DoubleStruckB]2 RELOADED !!! *)*)
(*(* !@#$% STILL TO ADD CIRCULAR SYMMETRY!!!!!!!!!!!!!!!!!!!!!!! *)*)
(*(*Clear[wPntPCPPhoX,wPntPCPPhoY,wPntPCPPhoZ];*)
(*Clear[wVecVIPPhoX,wVecVIPPhoY,wVecVIPPhoZ];*)*)
(*the\[DoubleStruckP]\[DoubleStruckB]2=wPntPCPPhoX^2+wPntPCPPhoY^2+((1/2) Sec[\[Theta]] (-wPntPCPPhoY Cos[\[Theta]-\[Phi]]+wPntPCPPhoY Cos[\[Theta]+\[Phi]]-wPntPCPPhoX Sin[\[Theta]-\[Phi]]-wPntPCPPhoX Sin[\[Theta]+\[Phi]]))^2//blob*)


(* ::Input:: *)
(*rresult=result/.\[DoubleStruckP]\[DoubleStruckB]^2->the\[DoubleStruckP]\[DoubleStruckB]2/.wPntPCPPhoZ->theWPntPCPPhoZ;*)
(*TableForm@rresult*)


(* ::Input:: *)
(*tmp=rresult[[1]]^2 +rresult[[2]]^2//Simplify;*)
(*Numerator[tmp]*)
(*rewrite[%]*)
(*Denominator[tmp]*)
(*(*Collect[%,{wPntPCPPhoX,wPntPCPPhoY}]*)*)


(* ::Input:: *)
(*(*{wPntPCPPhoX,wPntPCPPhoY,wPntPCPPhoZ}=pntPCPPho0;*)*)
(*resResult=result;*)
(*Print[" \n \[DoubleStruckP]\[DoubleStruckB] depends on pq0; \n result = \n ",resResult//TableForm];*)
(*printD[Collect[Numerator@resResult[[1]]/.ruleASqBSq,{pq0x,pq0y,pq0z,r}]]*)
(*printD[Collect[Numerator@resResult[[2]]/.ruleASqBSq,{pq0x,pq0y,pq0z,r}]]*)
(*(*Clear[wPntPCPPhoX,wPntPCPPhoY,wPntPCPPhoZ];*)*)


(* ::Input:: *)
(*(* LONG CALC *)*)
(*(**)
(*{wPntPCPPhoX,wPntPCPPhoY,wPntPCPPhoZ}=pntPCPPho0;*)
(*rulepq0Zperp={pq0x->pq0Zperp Cos[\[Alpha]],pq0y->pq0Zperp Sin[\[Alpha]]};*)
(*result/.ruleASqBSq/.\[DoubleStruckP]\[DoubleStruckB]->Sqrt@thePhoB2/.rulepq0Zperp//Simplify;*)
(*Variables[%];*)
(*Clear[wPntPCPPhoX,wPntPCPPhoY,wPntPCPPhoZ];*)
(**)*)


(* ::Input:: *)
(*(**************************************************************************************************)*)
(*(* reference center for TAYLOR series: BCO *)*)
(*(**************************************************************************************************)*)
(*scale=1;*)
(*scale=3650;*)
(*Clear[resResResult,resResResultR];*)
(*(* Exact result for pq0x=pq0y=0, pq0z=(r/2) *)*)
(*resResResultR[pq0x_,pq0y_,pq0z_:(r/2)]=resResult/.ruleExpandPntPCPPho/.ruleParaxFocus/.\[DoubleStruckP]\[DoubleStruckB]->Sqrt@thePhoB2;*)
(*resResResultR[0,0,r/2]//.ruleTrig//Simplify//TableForm*)
(*resResResult[pq0x_,pq0y_,pq0z_:(scale/2)]=resResult/.ruleExpandPntPCPPho/.ruleParaxFocus/.\[DoubleStruckP]\[DoubleStruckB]->Sqrt@thePhoB2/.r->scale;*)
(*resResResult[0,0]//.ruleTrig//Simplify//TableForm*)


(* ::Input:: *)
(*Series[resResResultR[0,0,r/2]//.ruleTrig//Simplify,{\[Theta],0,3}]//TableForm*)


(* ::Input:: *)
(*Series[resResResultR[pq0x,pq0y]//.ruleTrig//Simplify,{pq0x,0,1},{pq0y,0,1}]//Normal//blob//TableForm*)


(* ::Input:: *)
(*(**)*)
(*Plot[Evaluate[Table[{resResResult[0,0][[1]],resResResult[0,0][[2]],resResResult[0,0][[1]]/\[Theta],resResResult[0,0][[2]]/\[Theta]},{\[Phi],0,2Pi-epsilonQuantum,Pi/4}]],{\[Theta],0Degree,85Degree},PlotRange->All,GridLines->Automatic,ImageSize->Large]*)
(*(**)*)
(*Table[Plot[{resResResult[0,0][[1]],resResResult[0,0][[2]],resResResult[0,0][[1]]/\[Theta],resResResult[0,0][[2]]/\[Theta]},{\[Theta],0Degree,85Degree},PlotRange->{All,{-3000,+3000}},GridLines->Automatic,ImageSize->300],{\[Phi],0,2Pi-epsilonQuantum,Pi/2}]*)
(*(**)*)


(* ::Input:: *)
(*(**)*)
(*Plot[Evaluate[Table[Abs[resResResult[0,0][[1]]-resResResult[100(scale/3650),0][[1]]],{\[Phi],0,2Pi,Pi/4}]],{\[Theta],0Degree,45Degree},PlotRange->All]*)
(*Plot[Evaluate[Table[Abs[resResResult[0,100(scale/3650)][[1]]-resResResult[0,0][[1]]],{\[Phi],0,2Pi,Pi/4}]],{\[Theta],0Degree,45Degree},PlotRange->All]*)
(*Plot[Evaluate[Table[Abs[resResResult[0,100(scale/3650)][[1]]-resResResult[100(scale/3650),0][[1]]],{\[Phi],0,2Pi,Pi/4}]],{\[Theta],0Degree,45Degree},PlotRange->All]*)
(*(**)*)


(* ::Input:: *)
(*(**)*)
(*Plot[Evaluate[Table[Abs[resResResult[0,0][[2]]-resResResult[100(scale/3650),0][[2]]],{\[Phi],0,2Pi,Pi/4}]],{\[Theta],0Degree,45Degree},PlotRange->All]*)
(*Plot[Evaluate[Table[Abs[resResResult[0,100(scale/3650)][[2]]-resResResult[0,0][[2]]],{\[Phi],0,2Pi,Pi/4}]],{\[Theta],0Degree,45Degree},PlotRange->All]*)
(*Plot[Evaluate[Table[Abs[resResResult[0,100(scale/3650)][[2]]-resResResult[100(scale/3650),0][[2]]],{\[Phi],0,2Pi,Pi/4}]],{\[Theta],0Degree,45Degree},PlotRange->All]*)
(*(**)*)


(* ::Input:: *)
(*s00=Series[resResResultR[pq0x,pq0y],{pq0x,0,0},{pq0y,0,0}]//Normal//FullSimplify*)
(*s10=Series[resResResultR[pq0x,pq0y],{pq0x,0,1},{pq0y,0,0}]//Normal//Simplify*)
(*s01=Series[resResResultR[pq0x,pq0y],{pq0x,0,0},{pq0y,0,1}]//Normal//Simplify*)
(*s11=Series[resResResultR[pq0x,pq0y],{pq0x,0,1},{pq0y,0,1}]//Normal//Simplify*)


(* ::Input:: *)
(**)
(*resResResultR[pq0x,pq0y]/.r->scale/.pq0x->0/.pq0y->0/.\[Theta]->28Degree/.\[Phi]->0//N*)
(**)


(* ::Input:: *)
(*Plot[Evaluate[Table[(resResResultR[pq0x,pq0y]-s11)/.r->scale/.pq0x->100/.pq0y->300,{\[Phi],0,2Pi,Pi/8}]],{\[Theta],0Degree,45Degree},PlotRange->All]*)


(* ::Input:: *)
(*cff10=(s10-s00)//Simplify*)
(*cff01=(s01-s00)//Simplify*)
(*Variables[cff10]*)
(*Variables[cff01]*)


(* ::Input:: *)
(*Plot[{s00,cff10,cff01}/.pq0x->100/.pq0y->100/.\[Theta]->40Degree,{\[Phi],0,2Pi}]*)


(* ::Input:: *)
(*resResResult00=resResult/.\[DoubleStruckP]\[DoubleStruckB]->Sqrt@thePhoB2/.pq0x->\[Delta]/.pq0y->h/.pq0z->r/2/.ruleParaxFocus//Simplify;*)
(*TableForm@resResResult00*)
(**)


(* ::Input:: *)
(*Series[resResResult00,{\[Delta],0,1},{h,h0,1}]//Normal//Simplify*)
(**)


(* ::Input:: *)
(*resResResult10=*)
(*(Normal@Series[resResult/.ruleASqBSq/.\[DoubleStruckP]\[DoubleStruckB]->Sqrt@thePhoB2/.pq0y->0/.pq0z->r/2/.ruleParaxFocus,{pq0x,0,1}]-resResResult00)//Simplify*)
(*resResResult01=(Normal@Series[resResult/.ruleASqBSq/.\[DoubleStruckP]\[DoubleStruckB]->Sqrt@thePhoB2/.pq0x->0/.pq0z->r/2/.ruleParaxFocus,{pq0y,0,1}]-resResResult00)//Simplify*)


(* ::Input:: *)
(*rrr101=resResResult10[[1]]//FullSimplify*)
(*d101=Denominator[%]*)
(*n101=Numerator[%%]*)
(*rrr102=resResResult10[[2]]//FullSimplify*)
(*d102=Denominator[%]*)
(*n102=Numerator[%%]*)
(*rrr011=resResResult01[[1]]//FullSimplify*)
(*d011=Denominator[%]*)
(*n011=Numerator[%%]*)
(*rrr012=resResResult01[[2]]//FullSimplify*)
(*d012=Denominator[%]*)
(*n012=Numerator[%%]*)


(* ::Input:: *)
(*d101*)
(*d102*)
(*d011*)
(*d012*)


(* ::Input:: *)
(*Plot[   Evaluate[Table[     rrr101/pq0x,{\[Theta],0,Pi/4,Pi/10}]],{\[Phi],0,2Pi}]*)
(*Plot[   Evaluate[Table[     rrr102/pq0x,{\[Theta],0,Pi/4,Pi/10}]],{\[Phi],0,2Pi}]*)
(*Plot[   Evaluate[Table[     rrr011/pq0y,{\[Theta],0,Pi/4,Pi/10}]],{\[Phi],0,2Pi}]*)
(*Plot[   Evaluate[Table[     rrr012/pq0y,{\[Theta],0,Pi/4,Pi/10}]],{\[Phi],0,2Pi}]*)


(* ::Input:: *)
(*resResResult11=%*)
(*resResResult00=resResResult11/.pq0x->0/.pq0y->0*)
(*(resResResult11-resResResult00)/.pq0x->\[Alpha]x*r/.pq0y->\[Alpha]y*r//FullSimplify*)
(*deltaResResResult11=%*)
(*Plot[Evaluate[Table[deltaResResResult11,{\[Theta],0,Pi/4,Pi/10}]],{\[Phi],0,2Pi}]*)


(* ::Text:: *)
(*NB: \[DoubleStruckP]\[DoubleStruckB], for Chr from a fixed track and fixed {\[Theta],\[Phi]}, depends on emission point, but only its module does!!!*)
(*NB: {wPntPCPPhoX,wPntPCPPhoY,wPntPCPPhoZ} does not change by rotation around the {xc,yc,zc}==pole.*)
(*???, for the base point fixed (for instance the BCO)!!!*)
(*Noooooooooooo, se cambio centro cambia, e` par. imp.!!!!*)
(*O si se scelgo punto base qualunque?????*)


(* ::Subsubtitle::Closed:: *)
(*USE RESULTS - PROVE*)


(* ::Input:: *)
(*(**************************************************************************************************)*)
(*(* CYLINDRICAL SYMMETRY AROUND Z *)*)
(*(* ONLY THREE DEGREES OF FREEDOM: DISTANCE FROM Z OF pq0={pq0x,pq0y,pq0z}, \[Theta], \[Phi] *)*)
(*(**************************************************************************************************)*)


(* ::Input:: *)
(*(*Clear[wPntPCPPhoX,wPntPCPPhoY,wPntPCPPhoZ];*)
(*Clear[wVecVIPPhoX,wVecVIPPhoY,wVecVIPPhoZ];*)*)
(*{theX,theY}={result[[1]],result[[2]]};*)
(*{theX,theY}//Column*)
(*\[Rho]2=theX^2+theY^2//.ruleASqBSq(* should only depend on (pq0x^2+pq0y^2) to within \[Phi] !!! *)*)


(* ::Input:: *)
(*Numerator[\[Rho]2]//FullSimplify*)
(*Collect[Numerator[\[Rho]2]/.ruleASqBSq,{wPntPCPPhoX,wPntPCPPhoY}]*)


(* ::Input:: *)
(*Denominator[\[Rho]2]*)


(* ::Input:: *)
(*{theX,theY}={resResult[[1]],resResult[[2]]}/.\[DoubleStruckP]\[DoubleStruckB]->Sqrt[thePhoB2]*)
(*Variables[%]*)


(* ::Input:: *)
(*{theX,theY}={resResult[[1]],resResult[[2]]}/.\[DoubleStruckP]\[DoubleStruckB]->Sqrt[thePhoB2];*)
(*theResult[f_,pq0x_,pq0y_,pq0z_,r_,\[Theta]_,\[Phi]_]={theX,theY};*)
(*\[Rho]2=theX^2+theY^2(*//FullSimplify*)(* should only depend on (pq0x^2+pq0y^2) to within \[Phi] !!!  *)*)
(*(*blob[\[Rho]2/.pq0x->Cos[\[Alpha]]/.pq0y->Sin[\[Alpha]]]*)(*thanks to rotational invariance set pq0x->0 to within \[Phi] !!! *)*)


(* ::Input:: *)
(*{wPntPCPPhoX,wPntPCPPhoY,wPntPCPPhoZ}=pntPCPPho0;*)
(*(*blob[\[Rho]2/.pq0x->0/.pq0y->\[DoubleStruckP]\[DoubleStruckB]/.pq0z->zE](*thanks to rotational invariance set pq0x->0 to within \[Phi] !!!*)*)*)
(*\[Rho]2/.\[DoubleStruckP]\[DoubleStruckB]->Sqrt[thePhoB2]/.pq0x->0/.pq0y->hE/.pq0z->zE;*)
(*res=%*)


(* ::Input:: *)
(*wPntPCPPhoX^2+wPntPCPPhoY^2+wPntPCPPhoZ^2/.pq0x ->0/.pq0y->h/.pq0z->d //Simplify*)
(*%-(h^2+d^2)(Sin[\[Theta]])^2//FullSimplify*)


(* ::Input:: *)
(*res/.\[Theta]->0*)


(* ::Input:: *)
(*Sqrt[res]/.r->1000/. hE->1/.f->3650/.\[Theta]->0.05/.zE->0*)


(* ::Input:: *)
(*Plot[ Evaluate[Table[Sqrt[res]/.ruleParaxFocus/.r->3650/.hE->60/.\[Theta]->0.05  ,{zE,0,100,17}  ]  ]   ,{\[Phi],0,2Pi}]*)


(* ::Input:: *)
(*Plot[Evaluate[Table[theResult[3650/2,0,500,zE,3650,0.05,\[Phi]],{zE,0,1000,200}]],{\[Phi],0,2Pi}]*)


(* ::Input:: *)
(*ParametricPlot[Evaluate[Table[{theResult[3650/2,0,2000,zE,3650,0.05,\[Phi]][[1]],theResult[3650/2,0,500,zE,3650,0.05,\[Phi]][[2]]},{zE,0,1000,200}]],{\[Phi],0,2Pi},GridLines->Automatic,AspectRatio->Automatic]*)


(* ::Input:: *)
(*Collect[\[Rho]2,{wPntPCPPhoX,wPntPCPPhoY,wPntPCPPhoZ}]*)
(*Collect[Numerator[\[Rho]2],{wPntPCPPhoX,wPntPCPPhoY,wPntPCPPhoZ},FullSimplify]*)


(* ::Input:: *)
(*Clear[x,y,z];*)
(*Series[theResult[k*r/2,x,y,z,r,\[Theta],\[Phi]],{\[Theta],0,2},{x,0,2},{y,0,2}]//Normal//FullSimplify//TableForm*)


(* ::Input:: *)
(*(* Development at {x->0,y->0,\[Theta]->0} at first order gives zero/infinte gradient so derivative are not calculated at point *)*)
(*startDevelop={x->0,y->0,\[Theta]->0};*)
(*(**)
(*D[theResult[k*r/2,x,y,z,r,\[Theta],\[Phi]],\[Theta]]/.startDevelop;*)
(*D[theResult[k*r/2,x,y,z,r,\[Theta],\[Phi]],x]/.startDevelop;*)
(*D[theResult[k*r/2,x,y,z,r,\[Theta],\[Phi]],y]/.startDevelop;*)
(**)*)
(*(**)*)
(*series1=taylorSeries[theResult[k*r/2,x,y,z,r,\[Theta],\[Phi]],{\[Theta],x,y},{0,0,0},1]//FullSimplify;*)
(*series1//TableForm*)
(*(**)*)
(*series2=taylorSeries[theResult[k*r/2,x,y,z,r,\[Theta],\[Phi]],{\[Theta],x,y},{0,0,0},2]//FullSimplify;*)
(*series2//TableForm*)
(*(**)*)
(*series3=taylorSeries[theResult[k*r/2,x,y,z,r,\[Theta],\[Phi]],{\[Theta],x,y},{0,0,0},3]//FullSimplify;*)
(*series3//TableForm*)
(*series3[[1]]*)
(*MonomialList[series3[[1]],{\[Theta],x,y}]//TableForm*)
(*SymmetricReduction[series3[[1]],{x,y}]//TableForm*)
(*series3[[2]]*)
(*MonomialList[series3[[2]],{\[Theta],x,y}]//TableForm*)
(*SymmetricReduction[series3[[2]],{x,y}]//TableForm*)


(* ::Input:: *)
(*(*<<Notation`*)*)
(*Symbolize[NotationTemplateTag[Subscript[\[Theta], 0]]]*)
(*Symbolize[NotationTemplateTag[Subscript[y, 0]]]*)
(*Symbolize[NotationTemplateTag[Subscript[x, 0]]]*)
(*Symbolize[NotationTemplateTag[Subscript[z, 0]]]*)


(* ::Input:: *)
(*series2=taylorSeries[theResult[k*r/2,0,y,z,r,\[Theta],\[Phi]],{\[Theta],y},{Subscript[\[Theta], 0],Subscript[y, 0]},0](*//FullSimplify*);*)
(*series2//TableForm*)


(* ::Input:: *)
(*D[series3,k]/.k->1//FullSimplify//TableForm*)


(* ::Input:: *)
(*Clear[t,x,y,z];*)
(*g[t_]=theResult[k*r/2,x*t,y*t,z,r,\[Theta]*t,\[Phi]];*)
(*k=1;*)
(*Print["\n\n\n ====================================== ord=0 \n      "];*)
(*Normal[Series[g[t],{t,0,0}]]/.t->1//FullSimplify//TableForm*)
(*Normal[Series[g[t],{t,0,0}]]/.t->1/.x->0//FullSimplify//TableForm*)
(*Normal[Series[g[t],{t,0,0}]]/.t->1/.y->0//FullSimplify//TableForm*)
(*Print["\n\n\n ====================================== ord=1 \n      "];*)
(*Normal[Series[g[t],{t,0,1}]]/.t->1//FullSimplify//TableForm*)
(*Normal[Series[g[t],{t,0,1}]]/.t->1/.x->0//FullSimplify//TableForm*)
(*Normal[Series[g[t],{t,0,1}]]/.t->1/.y->0//FullSimplify//TableForm*)
(*Print["\n\n\n ====================================== ord=2 \n      "];*)
(*Normal[Series[g[t],{t,0,2}]]/.t->1//FullSimplify//TableForm*)
(*Normal[Series[g[t],{t,0,2}]]/.t->1/.x->0//FullSimplify//TableForm*)
(*Normal[Series[g[t],{t,0,2}]]/.t->1/.y->0//FullSimplify//TableForm*)
(*Print["\n\n\n ====================================== ord=3 \n      "];*)
(*rreess=Normal[Series[g[t],{t,0,3}]]/.t->1//FullSimplify//TableForm*)
(*Normal[Series[g[t],{t,0,3}]]/.t->1/.x->0//FullSimplify//TableForm*)
(*Normal[Series[g[t],{t,0,3}]]/.t->1/.y->0//FullSimplify//TableForm*)
(*Clear[k];*)
(*MonomialList[rreess,{x,y,\[Theta]}]//TableForm*)
(*CoefficientRules[rreess,{x,y,\[Theta]}]//TableForm*)


(* ::Input:: *)
(*{wPntPCPPhoX,wPntPCPPhoY,wPntPCPPhoZ}=pntPCPPho0;*)
(*{wVecVIPPhoX,wVecVIPPhoY,wVecVIPPhoZ}=vecVIPPho0;*)
(*printD[pntPCPPho0//TableForm]*)
(*printD[vecVIPPho0//TableForm]*)
(*(* rewrite: yes wPntPCPPho is the perp component of pq0 to dirThePho *)*)
(*(pq0x-Cos[\[Phi]] Sin[\[Theta]]*Dot[pq0,dirThePho])-wPntPCPPhoX//Simplify*)
(*(pq0y-Sin[\[Phi]] Sin[\[Theta]]*Dot[pq0,dirThePho])-wPntPCPPhoY//Simplify*)
(*(pq0z-Cos[\[Theta]]*Dot[pq0,dirThePho])-wPntPCPPhoZ//Simplify*)


(* ::Input:: *)
(*(*check: for \[Theta]->0 should be phi independent*)*)
(*\[Rho]2/.\[Theta]->0//FullSimplify*)


(* ::Input:: *)
(*res=Assuming[r^2>\[DoubleStruckP]\[DoubleStruckB]^2,FullSimplify[result/.pq0x->0]];*)
(*Column[res,Center]*)


(* ::Input:: *)
(*(*rrr[wPntPCPPhoX_,wPntPCPPhoY_,wPntPCPPhoZ_,\[Theta]_,\[Phi]_]=Collect[result,{wPntPCPPhoX,wPntPCPPhoY}]/.(r-\[DoubleStruckP]\[DoubleStruckB])(r+\[DoubleStruckP]\[DoubleStruckB])->r^2-\[DoubleStruckP]\[DoubleStruckB]^2/.\[DoubleStruckP]\[DoubleStruckB]^2->wPntPCPPhoX^2+wPntPCPPhoY^2+wPntPCPPhoZ^2*)*)
(*(*Series[rrr[wPntPCPPhoX,wPntPCPPhoY,wPntPCPPhoZ,\[Theta],\[Phi]],{wPntPCPPhoX,0,2},{wPntPCPPhoY,H,2},{wPntPCPPhoZ,D,2}]*)*)
(*rBCO={0,hBCO,dBCO}*)
(*periCentPnt=blob@calcPeriCentPnt[{0,0,0},rBCO,dirThePho]*)
(*(**)
(*TensorExpand[Dot[calcVectImpaPar[pole,strt,dir],calcVectImpaPar[pole,strt,dir]]]//FullSimplify;*)
(*TensorExpand[Dot[calcPeriCentPnt[pole,strt,dir],calcPeriCentPnt[pole,strt,dir]]]//FullSimplify;*)
(*TensorExpand[Dot[calcPeriCentPnt[pole,strt,dir],calcVectImpaPar[pole,strt,dir]]]//FullSimplify;*)
(**)*)


(* ::Input:: *)
(*ToSphericalCoordinates[periCentPnt]//FullSimplify*)


(* ::Input:: *)
(*Clear[f,fx,fy]*)
(*fx[\[Theta]_,\[Phi]_,y_,f_]=res[[1]]/.\[DoubleStruckP]\[DoubleStruckB]->y/. pq0y->y//FullSimplify*)
(*fy[\[Theta]_,\[Phi]_,y_,f_]=res[[2]]/.\[DoubleStruckP]\[DoubleStruckB]->y/. pq0y->y//FullSimplify*)


(* ::Input:: *)
(*(* Fix \[Theta],\[Phi],f and change y, as for cherenkov in the x=0 plane *)*)
(*FullSimplify[D[fx[\[Theta],\[Phi],y,f],y]]*)
(*FullSimplify[D[fy[\[Theta],\[Phi],y,f],y]]*)


(* ::Input:: *)
(**)
(*res=Assuming[r^2>\[DoubleStruckP]\[DoubleStruckB]^2,FullSimplify[result/.pq0x->0]];*)
(*Column[res,Center]*)


(* ::Input:: *)
(*Clear[g,gx,gy]*)
(*gx[\[Theta]_,\[Phi]_,x_,y_,f_]=res[[1]]/.pq0x->x/. pq0y->y//FullSimplify*)
(*gy[\[Theta]_,\[Phi]_,x_,y_,f_]=res[[2]]/.pq0x->x/. pq0y->y//FullSimplify*)


(* ::Input:: *)
(*\[DoubleStruckP]\[DoubleStruckB]^2->thePhoB2/.pq0z->\[Zeta]//FullSimplify*)


(* ::Input:: *)
(*(**************************************************************************************************)*)
(*bigBanner[" killStop "];*)
(*killStop;*)
(*(**************************************************************************************************)*)


(* ::Subtitle::Closed:: *)
(*RICH - Chr Pho emitted by track*)


(* ::Subsubtitle::Closed:: *)
(*Analyze  RICH init*)


(* ::Input:: *)
(**)
(*(*type="rich1-2022";*)*)
(*type="rich1-upg2";*)
(*Print[" run for system type : ",type];*)


(* ::Input:: *)
(*(*SetOptions[$FrontEndSession,"DynamicUpdating"->False]*)*)
(*SetOptions[Graphics,AspectRatio->Automatic];*)
(*SetOptions[Graphics,Axes->True];*)
(*SetOptions[Graphics,ImageSize->Large];*)
(*SetOptions[Plot,ImageSize->Full];*)
(*SetOptions[Graphics,Ticks->Automatic];*)
(*SetOptions[Plot,Ticks->Automatic];*)


(* ::Input:: *)
(*If[type=="rich1-2022",*)
(*bigBanner[" {x,y,z}-> permutation w.r.t. LHCb-optics "];*)
(*Clear[focalLength];*)
(*radius2022=3650.00000`;*)
(*theRICH1:={*)
(*r->radius2022,tq0x->kx*r,tq0y->ky*r,tq0z->kz*r,focalLength->kf*r,kx->kx0,ky->ky0,kz->kz0,kf->kf0*)
(*};*)
(*BCOInLHCbFrame={0,0,0};*)
(*newOriginInLHCbFrame={0,932.89711`,-1493.28501`};*)
(*zScreenBot2=373.19031;yScreenBot2=840.43239;*)
(*zScreenCen2=520.99240;yScreenCen2=1113.78218;*)
(*zScreenTop2=668.79448;yScreenTop2=1387.13197;*)
(*thetaZeroOffsetDegree=-28.400390713;*)
(*radLength=1000;*)
(*];*)


(* ::Text:: *)
(* dirTheScreenPara degrees w.r.t. z-axis = {+0.47563,+0.87965} angle with horizontal +61.59961*)
(* dirTheScreenPerp degrees w.r.t. z-axis = {+0.87965,-0.47563} angle with horizontal -28.40039*)
(* z (virtual screen) = +373.19031 --- y (virtual screen) = +840.43239*)
(* z (virtual screen) = +520.99240 --- y (virtual screen) = +1113.78218*)
(* z (virtual screen) = +668.79448 --- y (virtual screen) = +1387.13197*)


(* ::Text:: *)
(*TrkStartPnt = {0., -110.36714716, 1757.2752285}*)
(*theRICH1 = {r -> 3650, pq0x -> kx r, pq0y -> ky r, pq0z -> kz r, focalLength -> kf r, kx -> 0., ky -> -0.030237574563, kz -> 0.48144526809, kf -> 0.46186721251}*)


(* ::Input:: *)
(*If[type=="rich1-upg2",*)
(*bigBanner[" {x,y,z}-> permutation w.r.t. LHCb-optics "];*)
(*Clear[focalLength];*)
(*radiusLUpg2=5161.87950`;*)
(*radiusHUpg2=3646.35000`;*)
(*theRICH1:={*)
(*r->radiusLUpg2,tq0x->kx*r,tq0y->ky*r,tq0z->kz*r,focalLength->kf*r,kx->kx0,ky->ky0,kz->kz0,kf->kf0*)
(*};*)
(*     BCOInLHCbFrame={0,0,0};*)
(*newOriginInLHCbFrame={0,0,-3061.87950`};*)
(*zScreenBot2=-477.26609;yScreenBot2=-134.54014;*)
(*zScreenCen2=-477.26609;yScreenCen2=140.45986;*)
(*zScreenTop2=-477.26609;yScreenTop2=415.45986;*)
(*thetaZeroOffsetDegree=0;*)
(*radLength=1000;*)
(*];*)


(* ::Input:: *)
(*sysRICHData:={*)
(*r/.theRICH1,*)
(*(**)
(*pq0x:=kx r,*)
(*pq0y:=ky r,*)
(*pq0z:=kz r,*)
(*focalLength:=kf r,*)
(*kx=0.05`,*)
(*ky=-0.1`,*)
(*kz=0.4`,*)
(*kf=0.45`,*)
(**)*)
(*pntBCO1,*)
(*pntIni1,*)
(*pntEnd1,*)
(*pntBCO3,*)
(*pntIni3,*)
(*pntEnd3,*)
(*thetaZeroOffsetDegree,*)
(*BCOInLHCbFrame,*)
(*newOriginInLHCbFrame,*)
(*thetaZeroOffset ,*)
(*thetaTrkMin,*)
(*thetaTrkMax,*)
(*thetaTrkMinDegree,*)
(*thetaTrkMaxDegree,*)
(*zBoxMin=0985,*)
(*zBoxMax=2245,BCOPnt,*)
(*rScreenBot2,*)
(*rScreenCen2,*)
(*rScreenTop2,*)
(*rScreenBot3,*)
(*rScreenCen3,*)
(*rScreenTop3,*)
(*zFocalPlane*)
(*}*)
(*Print[sysRICHData//TableForm]*)


(* ::Input:: *)
(*thetaZeroOffset := thetaZeroOffsetDegree Degree;*)
(*thetaTrkMin:=0.00-thetaZeroOffsetDegree Degree;*)
(*thetaTrkMax:=0.25-thetaZeroOffsetDegree Degree;*)
(*thetaTrkMinDegree:=thetaTrkMin/Degree;*)
(*thetaTrkMaxDegree:=thetaTrkMax/Degree;*)


(* ::Input:: *)
(*(*****************************************************************)*)
(*(* Parametrization default values *)*)
(*(*****************************************************************)*)
(*Clear[kx,ky,kz,kf];*)
(*kx0=+0.05;(* default init. *)*)
(*ky0=-0.10;(* default init. *)*)
(*kz0=+0.40;(* default init. *)*)
(*kf0=+0.45;(* default init. *)*)
(*(**)*)


(* ::Input:: *)
(*(**)*)
(*zBoxMin=0985;(* !@#$% Cherenkov emission range to be refined *)*)
(*zBoxMax=2245;(* !@#$% Cherenkov emission range to be refined *)*)
(*(**)*)
(*xBox=1500;*)
(*yBox=1500;*)
(*zBoxMin=0;*)
(*zBoxMax=6000;*)
(*(*\[Tau]Min=1000;*)*)
(*(*\[Tau]Max=2200;*)*)


(* ::Input:: *)
(*(*****************************************************************)*)
(*(* Move from LHCb to the optical system SdC*)
(*TRANSLATION to the COC followed by a ROTATION to elevate *)*)
(*(*****************************************************************)*)
(*(*{depth-entering,vertical-ordinate,horizontal-abscissa}*)*)
(*(* MMA functions are active transformations: I am using passive, so put a minus sign *)*)
(*(*****************************************************************)*)
(*(**)*)
(*tra=N@TranslationTransform[-newOriginInLHCbFrame];*)
(*rot=N@RotationTransform[-thetaZeroOffset, {-1,0, 0}];*)
(*BCOPnt=rot[tra[BCOInLHCbFrame]];*)
(*printD[BCOPnt];*)


(* ::Input:: *)
(*rScreenBot2:={0,yScreenBot2,zScreenBot2};*)
(*rScreenCen2:={0,yScreenCen2,zScreenCen2};*)
(*rScreenTop2:={0,yScreenTop2,zScreenTop2};*)
(*rScreenBot3=rot[tra[rScreenBot2]]*)
(*rScreenCen3=rot[tra[rScreenCen2]]*)
(*rScreenTop3=rot[tra[rScreenTop2]]*)
(*zFocalPlane:=focalLength/.focalLength->Last@rot[tra[rScreenCen2]]*)
(*pntBCO1={0,822.52998337,263.99022006};*)
(*pntIni1={0,1291.0257378,1130.4408696};*)
(*pntEnd1={0,1890.3197994,2238.7939847};*)
(*pntBCO3=rot[tra[pntBCO1]]*)
(*pntIni3=rot[tra[pntIni1]]*)
(*pntEnd3=rot[tra[pntEnd1]]*)


(* ::Input:: *)
(*(* \[CapitalTheta]->0 Degree is broken *)*)
(*testChr[w_]=ReleaseHold@theChr0[w]/.\[Gamma]->0.00/.\[CapitalPhi]->\[Pi]/2/.\[CapitalTheta]->0.1Degree/.\[Tau]->1000//FullSimplify*)
(*testChr[-10]*)
(*testChr[999]*)


(* ::Input:: *)
(*Simplify[ReleaseHold@theChr00[0],\[Tau]>0]*)
(*Simplify[ReleaseHold@theChr00[\[Tau]-7],\[Tau]>0](* ok *)*)
(*Simplify[ReleaseHold@theChr00[\[Tau]],\[Tau]>0]==rChrStart*)
(*Simplify[ReleaseHold@theChr00[\[Tau]+7],\[Tau]>0]*)


(* ::Input:: *)
(**)
(*pwe=ReleaseHold@PiecewiseExpand[theChr00[w,\[Tau]]]*)
(*pew1=Apply[List,pwe];*)
(*funcX=Flatten[pew1][[1]];*)
(*funcY=Flatten[pew1][[2]];*)
(*funcZ=Flatten[pew1][[3]];*)
(*func=funcZ*)
(*(**)
(*Simplify[Reduce[func==\[Xi],w],Cos[\[CapitalTheta]]!=0&&partVel>0]*)
(*Solve[%,w]*)
(**)*)
(*wSolZ\[Xi] =(-tq0z Sec[\[CapitalTheta]]+\[Xi] Sec[\[CapitalTheta]])/partVel*)
(*{funcX,funcY,funcZ}/.w->wSolZ\[Xi]//Simplify*)
(*(**)
(*Reduce[func==\[Xi],w]*)
(*Simplify[Reduce[func==\[Xi],w],partVel\[NotEqual]0 &&Cos[\[CapitalTheta]]\[NotEqual]0]*)
(*Solve[%,w]*)
(*Solve[partVel w+tq0z Sec[\[CapitalTheta]]\[Equal]\[Xi] Sec[\[CapitalTheta]],{w},\[DoubleStruckCapitalR]]*)
(**)*)


(* ::Input:: *)
(*(**)*)
(*TrkStartPnt=BCOPnt;*)
(*printD[TrkStartPnt];*)
(*(* Update to REAL values *)*)
(*kf0=zFocalPlane/r//.theRICH1;*)
(*kz0=TrkStartPnt[[3]]/r//.theRICH1;*)
(*ky0=TrkStartPnt[[2]]/r//.theRICH1;*)
(*kx0=TrkStartPnt[[1]]/r//.theRICH1;*)
(*(**)*)
(*(* testing purposes *)*)
(*If[type=="rich1-upg2",*)
(*kf0=0.50;*)
(*];*)
(*printD[theRICH1];*)


(* ::Input::Bold:: *)
(*\[Eta]Plot=0;*)
(*{wPntPCPPhoX,wPntPCPPhoY,wPntPCPPhoZ}=pntPCPPho0;*)
(*{wVecVIPPhoX,wVecVIPPhoY,wVecVIPPhoZ}=vecVIPPho0;*)


(* ::Subsubtitle::Closed:: *)
(*EXEC calcFocusingError*)


(* ::Input::Bold:: *)
(*eps=epsilonQuantum;*)
(*SetOptions[Plot,Filling->Axis];*)
(*(* !@#$% approximate geometrical transformation..... to do better..... *)*)
(*(**)*)
(*(* Be careful to avoid \[CapitalTheta]=0!!! *)*)
(*(* Set the appropriate limitss in \[CapitalTheta] *)*)
(*(* \[ScriptCapitalA] != 0 must be corrected!!! *)*)
(*Print[" run for system type : ",type];*)
(*printD@thetaZeroOffset;*)
(*(**)*)
(*minAcc=0.050;*)
(*(**)*)
(*\[ScriptCapitalH]Min=minAcc;(* actually, should be on the angle w.r.t. the beam *)*)
(*\[ScriptCapitalH]Max=0.100;*)
(*(**)*)
(*(* Rotate AASdC to let the PDA vertical *)*)
(*\[ScriptCapitalH]List:=\[ScriptCapitalH]List0-thetaZeroOffset*)
(*\[ScriptCapitalA]List:=\[ScriptCapitalA]List0*)
(*(**)*)
(*(* Single track *)*)
(*\[ScriptCapitalH]List0=N@{\[ScriptCapitalH]Max};*)
(*\[ScriptCapitalA]List0=N@{0};*)
(*(* AA in LHCb real SdC *)*)
(*\[ScriptCapitalH]List0=N[Table[k,{k,\[ScriptCapitalH]Min,\[ScriptCapitalH]Max,2*(\[ScriptCapitalH]Max-\[ScriptCapitalH]Min)/2}]];*)
(*\[ScriptCapitalA]List0=N[Table[k,{k,0,+3/10,3/10}]];*)
(*(* AA in LHCb real SdC *)*)
(*\[ScriptCapitalH]List0=N[Table[k,{k,\[ScriptCapitalH]Min,\[ScriptCapitalH]Max,(\[ScriptCapitalH]Max-\[ScriptCapitalH]Min)/2}]];*)
(*\[ScriptCapitalA]List0=N[Table[k,{k,-3/10,+3/10,3/10}]];*)
(*(**)*)
(*(* a few probe tracks *)*)
(*\[ScriptCapitalH]List0=N@{0.050,0.150(*,0.250*)};*)
(*\[ScriptCapitalA]List0=N@{(*-0.250,*)0.000,+0.150(*,+0.300*)};*)
(*(*type="rich1-upg2";*)*)
(*(*type="rich1-2022";*)*)
(*(*PlotRange->{-1,+2},*)*)
(*(*PlotRange->{-3,+6},*)*)
(*,*)
(*If[type=="rich1-2022",*)
(*\[ScriptCapitalH]List0=N@{0.050,0.150,0.250};*)
(*\[ScriptCapitalA]List0=N@{0.000,+0.150,+0.300};*)
(*theDeltaPlotRange={-3,+6};*)
(*listToProcess={{1}, {3},{ 7},{ 9}};*)
(*];*)
(*If[type=="rich1-upg2",*)
(*\[ScriptCapitalH]List0=N@{0.050};*)
(*\[ScriptCapitalA]List0=N@{0.000,+0.300};*)
(*theDeltaPlotRange={-1,+2};*)
(*listToProcess={{1}, {2}};*)
(*];*)
(*];*)
(*printD@theDeltaPlotRange;*)
(*(**)*)
(*allAnglePairsOriginal=Flatten[Outer[{#1,#2}&,\[ScriptCapitalH]List0,\[ScriptCapitalA]List0],1];*)
(*Print["allAnglePairsOriginal = {\[ScriptCapitalH]List0,\[ScriptCapitalA]List0} = ",NumberForm[Column[allAnglePairsOriginal],{15,3}]];*)
(*allAnglePairsOriginal=Extract[Flatten[Outer[{#1,#2}&,\[ScriptCapitalH]List0,\[ScriptCapitalA]List0],1],listToProcess];*)
(*Print["allAnglePairsOriginal = {\[ScriptCapitalH]List0,\[ScriptCapitalA]List0} = ",NumberForm[Column[allAnglePairsOriginal],{15,3}]];*)
(*(* Only use a subset - do by hand // must rewrite all of them *)*)
(*allAnglePairsHA=Extract[Flatten[Outer[{#1,#2}&,\[ScriptCapitalH]List,\[ScriptCapitalA]List],1],listToProcess];*)
(*allAnglePairsTP=Map[toTP[#[[1]],#[[2]]]&,allAnglePairsHA];*)
(*(**)*)
(*Print["*==================================================================================================*"];*)
(*(* !@#$% CHECK CHECK *)*)
(*Print["allAnglePairsHA =        {\[ScriptCapitalH]List,\[ScriptCapitalA]List} = ",NumberForm[Column[allAnglePairsHA],{15,3},NumberSigns->{"-","+"}]];*)
(*Print["allAnglePairsTP =        {\[CapitalTheta]List,\[CapitalPhi]List} = ",NumberForm[Column[allAnglePairsTP],{15,3},NumberSigns->{"-","+"}]];*)
(*Print["*==================================================================================================*"];*)
(*Print[Graphics[{PointSize[0.03],Point[Map[swap[#]&,allAnglePairsTP]]},*)
(*Frame->True,*)
(*GridLines->{Table[k*\[Pi],{k,1/2-3*1/12,1/2+3*1/12,1/12}],{0.1,0.2,0.3,0.4,0.5,0.6,0.7,0.8,0.9}},*)
(*PlotRange->{{\[Pi]/2-3*0.6,\[Pi]/2+3*0.6},{0.001,1}}*)
(*(*Ticks->{Table[k*\[Pi],{k,1/2-3*1/12,1/2+3*1/12,1/12}],Automatic},*)*)
(*(*Ticks->{\[Pi]/4,\[Pi]/3,(5\[Pi])/12,\[Pi]/2,(7\[Pi])/12,(2\[Pi])/3,(3\[Pi])/4},*)]*)
(*];*)
(*(**)*)
(*Print[" theChr0[time] --->>> ",ReleaseHold@TableForm[theChr0[time]]];*)
(*(* rough calculations *)*)
(*(**)*)
(*(* mm <--> mrad // for \[Delta]\[Gamma]=1mrad *)*)
(*Print[" approx oneMmToMrads-->> ",*)
(*oneMmToMRadsApprox=1000/(focalLength)/.focalLength->(r/2)/.theRICH1,*)
(*" (mm/mrad) <<-- range here"];*)
(*(*chrAng={0.052,0.053};*)(* list length=1 bugged, to check *)*)
(*(*chrAng={0.05088};*)(* list length=1 bugged, to check *)*)
(*bigBanner[" chrAng ust be smaller than minAcc "];*)
(*(**)*)
(*chrAng={0.050,0.051};*)
(*chrAng={0.049,0.0499999};*)
(*chrAng={0.0499999999`};*)
(*(**)*)
(*fileNameTag:=( *)
(*"-"<>type<>"---"<>ToString[Round[1000*chrAng[[loopChrAngCnt]]]]<>*)
(*"-"<>ToString[Round[1000*allAnglePairsOriginal[[idxTestTrack]][[1]]]]<>*)
(*"-"<>ToString[If[allAnglePairsOriginal[[idxTestTrack]][[2]]==0,"Z00",If[allAnglePairsOriginal[[idxTestTrack]][[2]]>0,"P","N"]]]<>*)
(*ToString[Abs[Round[1000*allAnglePairsOriginal[[idxTestTrack]][[2]]]]]*)
(*);*)
(*(**)*)
(*Off[NIntegrate::slwcon]*)
(*Off[NIntegrate::eincr]*)
(*(**)*)


(* ::Input::Bold:: *)
(*Clear[calcFocusingError];*)
(*calcFocusingError[chrAng_,numTimSteps_:3,\[Tau]Min_:1100,\[Tau]Max_:2100]:=Module[{(*\[CapitalTheta],\[CapitalPhi],\[ScriptCapitalH],\[ScriptCapitalA], se li metto locali sembra che non !@#$% funzioni...... *)*)
(*plotPhoPaths,plotPoints,ave,max,min,*)
(*\[Delta]\[Theta]HlfAve,\[Delta]\[Theta]HlfMax,\[Delta]\[Theta]HlfAve1,\[Delta]\[Theta]HlfMax1,*)
(*\[Tau]Med,distanceBetweenRings,aveX,aveY,*)
(*xyDistTwoChrSampledAngAll,numSamplesInEta,etaSample,numTestTrack,xyDistTwoChrSampledAng,*)
(*(*medDist,*)pl1,pl2,pl3,pl4,*)
(*ringImageDistanceLstFrs,*)
(*theChrPho,theChrPhoEmsFrs,theChrPhoEmsMid,theChrPhoEmsLst,emsPnt,ringImage,ringImageFrs,ringImageMid,ringImageLst,theChrPhoEmsTimSeq,*)
(*wMin,wMax,w},*)
(*allTheRingImages={};allTheImgMid={};referenceResults={};*)
(*(*===============================================================================================*)*)
(*(* Loop on different Chr angles <loopChrAngCnt> *)*)
(*(* !@#$% beware: chromatic error must be included *)*)
(*(*===============================================================================================*)*)
(*Do[*)
(*Clear[\[Gamma]];(*Clear[\[CapitalTheta],\[CapitalPhi],\[ScriptCapitalH],\[ScriptCapitalA]];*)*)
(*chrDat={\[Gamma]->chrAng[[loopChrAngCnt]]};*)
(*bigBanner[" start track at given Chr angle "];*)
(*Print[" chrAng = ",chrAng[[loopChrAngCnt]]];*)
(*(*===============================================================================================*)*)
(*(* Loop on different track angles, just a list <idxTestTrack> *)*)
(*(*===============================================================================================*)*)
(*numTestTrack=Length@allAnglePairsTP;*)
(*(*numTestTrack=3;*)*)
(*Do[*)
(*(*Do[*)*)
(*(**)*)
(*(**)
(*printD@i\[CapitalTheta];*)
(*printD@i\[CapitalPhi];*)
(*(* track *)*)
(*(* WRONG \[CapitalTheta]=allAnglePairsTP[[i\[CapitalTheta]]][[1]];\[CapitalPhi]=allAnglePairsTP[[i\[CapitalPhi]]][[2]]; *)*)
(*(*\[ScriptCapitalH]=\[CapitalTheta]+thetaZeroOffset;(* !@#$% not really correct???? CHECK CHECK CHECK *)*)*)
(*(*\[ScriptCapitalA]=\[CapitalPhi];(* !@#$% check!!! *)*)*)
(*\[ScriptCapitalH]=\[ScriptCapitalH]List0[[i\[CapitalTheta]]];*)
(*\[ScriptCapitalA]=\[ScriptCapitalA]List0[[i\[CapitalPhi]]];*)
(**)*)
(*{\[CapitalTheta],\[CapitalPhi]}=allAnglePairsTP[[idxTestTrack]];*)
(*{\[ScriptCapitalH],\[ScriptCapitalA]}=allAnglePairsHA[[idxTestTrack]];*)
(*(*allAnglePairsTP=Map[toTP[#[[1]],#[[2]]]&,allAnglePairsHA*)*)
(*Print[" \[ScriptCapitalH] = ",NumberForm[Chop[\[ScriptCapitalH]],{7,3}]];*)
(*Print[" \[ScriptCapitalA] = ",NumberForm[Chop[\[ScriptCapitalA]],{7,3}]];*)
(*Print[" \[CapitalTheta] = ",NumberForm[Chop[\[CapitalTheta]],{7,3}]];*)
(*Print[" \[CapitalPhi] = ",NumberForm[Chop[\[CapitalPhi]],{7,3}]];*)
(*(**)*)
(*(*===============================================================================================*)*)
(*(* Chr photon emission times *)*)
(*(*===============================================================================================*)*)
(*theChrPhoEmsTimSeq=Table[\[Tau],{\[Tau],\[Tau]Min,\[Tau]Max,(\[Tau]Max-\[Tau]Min)/(numTimSteps-1)}];*)
(*\[Tau]Med=(\[Tau]Max+\[Tau]Min)/2;*)
(*(**)*)
(*(*===============================================================================================*)*)
(*(* Chr trajectories: first, middle, last emission point *)*)
(*(*===============================================================================================*)*)
(*theChrPho=Table[*)
(*ReleaseHold@theChr00[w,\[Tau]]/.tq0x->TrkStartPnt[[1]]/.tq0y->TrkStartPnt[[2]]/.tq0z->TrkStartPnt[[3]]/.chrDat*)
(*,{\[Tau],\[Tau]Min,\[Tau]Max,(\[Tau]Max-\[Tau]Min)/(numTimSteps-1)}];*)
(*wMin=0;wMax=3000;*)
(*plotPhoPaths=ParametricPlot3D[{{theChrPho[[1]]/.\[Eta]->\[Eta]Plot},{theChrPho[[2]]/.\[Eta]->\[Eta]Plot},{theChrPho[[3]]/.\[Eta]->\[Eta]Plot}}*)
(*,{w,wMin,wMax},PlotRange->{{-xBox,+xBox},{-yBox,+yBox},{zBoxMin,zBoxMax}},ViewPoint->{Back,Left},ImageSize->Large];*)
(*emsPnt={*)
(*ReleaseHold@theChr00[\[Tau]Min,\[Tau]Min],ReleaseHold@theChr00[\[Tau]Med,\[Tau]Med],ReleaseHold@theChr00[\[Tau]Max,\[Tau]Max]}*)
(*/.tq0x->TrkStartPnt[[1]]/.tq0y->TrkStartPnt[[2]]/.tq0z->TrkStartPnt[[3]]/.chrDat;*)
(*{theChrPhoEmsFrs,theChrPhoEmsMid,theChrPhoEmsLst}=Chop@emsPnt;*)
(*(**)*)
(*(*===============================================================================================*)*)
(*(* 3D view of the event *)*)
(*(*===============================================================================================*)*)
(*plotPoints=Graphics3D[{*)
(*Style[Point[emsPnt],Green,AbsolutePointSize[10]],*)
(*Style[Point[TrkStartPnt],Red,AbsolutePointSize[15]],*)
(*Style[Point[{0,0,0}],Black,AbsolutePointSize[25]]},*)
(*ImageSize->Large];*)
(*Print[Row[{*)
(*Show[plotPhoPaths,plotPoints,*)
(*Axes->True,PlotRange->{{-xBox,+xBox},{-yBox,+yBox},{zBoxMin,zBoxMax}}(*AxesOrigin->TrkStartPnt,*),AxesOrigin->{0,0,0},*)
(*Boxed->False,ViewPoint->{-10000,5000,-5000},ViewVertical->{0,1,0},ImageSize->Medium,AxesLabel->{"x","y","z"}],*)
(*Show[plotPhoPaths,plotPoints,*)
(*Axes->True,PlotRange->{{-xBox,+xBox},{-yBox,+yBox},{zBoxMin,zBoxMax}}(*AxesOrigin->TrkStartPnt,*),AxesOrigin->{0,0,0},*)
(*Boxed->False,ViewPoint->{0,0,10000},ViewVertical->{0,1,0},ImageSize->Medium,AxesLabel->{"x","y","z"},*)
(*PlotLabel->" LOOKING TO THE BCO "]*)
(*}]];*)
(*(**)*)
(*(*===============================================================================================*)*)
(*(* plot in \[Eta] for every photon *)*)
(*(*===============================================================================================*)*)
(*colors={Blue,Green,Red};*)
(*ringPlot={};*)
(*ringPlotCoordListAtFixedAzimuth={};*)
(*(*===============================================================================================*)*)
(*(* Loop on different emission points  <idxEmsPnt> *)*)
(*(*===============================================================================================*)*)
(*Do[*)
(*(*Swap for graphics *)*)
(*ringImage=result/.\[DoubleStruckP]\[DoubleStruckB]^2->thePhoB2/.toChrRule/.f->focalLength//.theRICH1*)
(*/.pq0x->emsPnt[[idxEmsPnt]][[1]]/.pq0y->emsPnt[[idxEmsPnt]][[2]]/.pq0z->emsPnt[[idxEmsPnt]][[3]]/.chrDat;*)
(*(**)*)
(*AppendTo[ringPlot,ParametricPlot[{ringImage[[1]],ringImage[[2]]},{\[Eta],0,2\[Pi]-eps},PlotStyle->Directive[colors[[idxEmsPnt]],Thick]]];*)
(*AppendTo[ringPlot,{*)
(*Graphics[Style[Point[{ringImage[[1]],ringImage[[2]]}/.\[Eta]->0],AbsolutePointSize[9],Red]],*)
(*Graphics[Style[Point[{ringImage[[1]],ringImage[[2]]}/.\[Eta]->Pi/4],AbsolutePointSize[7],Red]],*)
(*Graphics[Style[Point[{ringImage[[1]],ringImage[[2]]}/.\[Eta]->Pi/2],AbsolutePointSize[5],Red]],Graphics[Style[Point[{ringImage[[1]],ringImage[[2]]}/.\[Eta]->Pi/1],AbsolutePointSize[8],Yellow]]*)
(*}];*)
(*(**)*)
(*AppendTo[ringPlotCoordListAtFixedAzimuth,{ringImage[[1]],ringImage[[2]]}/.\[Eta]->Pi/2];*)
(*(**)*)
(*AppendTo[allTheRingImages,ringPlot];*)
(*(*AppendTo[allTheRingImages,{*)
(*Graphics[Style[Point[{ringImage[[1]],ringImage[[2]]}/.\[Eta]->0],PointSize[2.0],Orange]],*)
(*Graphics[Style[Point[{ringImage[[1]],ringImage[[2]]}/.\[Eta]->Pi/4],PointSize[1.5],Orange]],Graphics[Style[Point[{ringImage[[1]],ringImage[[2]]}/.\[Eta]->Pi/2],PointSize[1.0],Orange]],*)
(*Graphics[Style[Point[{ringImage[[1]],ringImage[[2]]}/.\[Eta]->Pi/1],PointSize[1.0],Yellow]]*)
(*}];*)*)
(*(**)*)
(*,{idxEmsPnt,1,Length[emsPnt]}*)
(*];*)
(*(**)*)
(*(* after the loop, to have the image of all emissin point rings *)*)
(*(* show at the end*)
(*bigBanner["Print@Show[allTheRingImages,PlotRange->All,Frame\[Rule]True,GridLines->Automatic,(*AxesOrigin->{0,0,0},*)ImageSize->Medium]"];*)
(*Print@Show[allTheRingImages,PlotRange->All,Frame\[Rule]True,GridLines->Automatic,(*AxesOrigin->{0,0,0},*)ImageSize->Medium];*)
(**)*)
(*(**)*)
(*ringPlotCoordListAtFixedAzimuth=Transpose@ringPlotCoordListAtFixedAzimuth;*)
(*ExtraMinPlot=-5;*)
(*ExtraMaxPlot=+5;*)
(*pixelGrid=1;*)
(*(**)*)
(*bigBanner["RingsPlot"];*)
(*extraPlotSize=20;*)
(*thisPlotRange=Round[MapAt[#+extraPlotSize&,MapAt[#-extraPlotSize&,PlotRange@Show[ringPlot],{All,1}],{All,2}]];*)
(*Print[pl1=Show[ringPlot,PlotRange->thisPlotRange,GridLines->Automatic,Axes->True,AxesOrigin->Map[Mean[#]&,PlotRange@Show[ringPlot]]]];*)
(*(**)*)
(*bigBanner["RingsPlotZoomed"];*)
(*plRngX=Mean@{Min[ringPlotCoordListAtFixedAzimuth[[1]]],Max[ringPlotCoordListAtFixedAzimuth[[1]]]}+{ExtraMinPlot,ExtraMaxPlot};*)
(*plRngY=Mean@{Min[ringPlotCoordListAtFixedAzimuth[[2]]],Max[ringPlotCoordListAtFixedAzimuth[[2]]]}+{ExtraMinPlot,ExtraMaxPlot};*)
(*Print[pl2=Show[ringPlot,*)
(*Axes->True,AxesOrigin->Round[Mean/@{plRngX,plRngY}],PlotRange->{plRngX,plRngY},*)
(*Ticks->{*)
(*Table[k,{k,Round[plRngX][[1]],Round[plRngX][[2]],pixelGrid}],*)
(*Table[k,{k,Round[plRngY][[1]],Round[plRngY][[2]],pixelGrid}]*)
(*},*)
(*GridLines->{grids[Round[plRngX][[1]],Round[plRngX][[2]],pixelGrid],grids[Round[plRngY][[1]],Round[plRngY][[2]],pixelGrid]}*)
(*]];*)
(*Print["  coordinate of first emitted photon    ",theChrPhoEmsFrs];*)
(*Print["  coordinate of mid   emitted photon    ",theChrPhoEmsMid];*)
(*Print["  coordinate of last  emitted photon    ",theChrPhoEmsLst];*)
(*ringImageFrs=result/.\[DoubleStruckP]\[DoubleStruckB]^2->thePhoB2//.toChrRule/.f->focalLength//.theRICH1/.pq0x->theChrPhoEmsFrs[[1]]/.pq0y->theChrPhoEmsFrs[[2]]/.pq0z->theChrPhoEmsFrs[[3]]/.chrDat;*)
(*ringImageLst=result/.\[DoubleStruckP]\[DoubleStruckB]^2->thePhoB2//.toChrRule/.f->focalLength//.theRICH1/.pq0x->theChrPhoEmsLst[[1]]/.pq0y->theChrPhoEmsLst[[2]]/.pq0z->theChrPhoEmsLst[[3]]/.chrDat;*)
(*ringImageMid=result/.\[DoubleStruckP]\[DoubleStruckB]^2->thePhoB2//.toChrRule/.f->focalLength//.theRICH1/.pq0x->theChrPhoEmsMid[[1]]/.pq0y->theChrPhoEmsMid[[2]]/.pq0z->theChrPhoEmsMid[[3]]/.chrDat;*)
(*(**)*)
(*AppendTo[allTheImgMid,{\[ScriptCapitalH],\[ScriptCapitalA],\[Gamma]/.chrDat,ringImageMid}];*)
(*bigBanner["delta"];*)
(*ringImageDistanceLstFrs[\[Eta]_]:=Sqrt[(ringImageLst[[1]]-ringImageFrs[[1]])^2+(ringImageLst[[2]]-ringImageFrs[[2]])^2];*)
(*(*Print[ringImageDistanceLstFrs[\[Eta]]];*)*)
(*Print[pl3=Plot[{*)
(*Labeled[ringImageLst[[1]]-ringImageFrs[[1]],"\[Delta]x",Above,LabelStyle->Orange],*)
(*Labeled[ringImageLst[[2]]-ringImageFrs[[2]],"\[Delta]y",Above,LabelStyle->Orange],*)
(*Labeled[ringImageDistanceLstFrs[\[Eta]],"\[Delta]=\!\(\*SqrtBox[\(\*SuperscriptBox[\(\[Delta]x\), \(2\)] + \*SuperscriptBox[\(\[Delta]y\), \(2\)]\)]\)",{Right,Top},LabelStyle->Green]}*)
(*,{\[Eta],0,2\[Pi]-eps},*)
(*AxesLabel->{"\[Eta] (rad)","\[Delta] (mm)"},LabelStyle->Directive[Black,Bold,14],*)
(*ImageSize->Large,PlotStyle->{{Orange,Dashed},{Orange,Dashed},{Green,Thickness[0.02]}},*)
(*(*PlotRange->{-1,+2},*)*)
(*(*PlotRange->{-3,+6},*)*)
(*PlotRange->theDeltaPlotRange,*)
(*GridLines->Automatic,*)
(*AspectRatio->1/2,PlotLabel->" Local Coordinate Difference: (Last-First)photon "<>*)
(*"\n \[Alpha]_V = "<>ToString[NumberForm[N[1.0*allAnglePairsOriginal[[idxTestTrack]][[1]]],{7,3}]]<>*)
(*"         \[Alpha]_H = "<>ToString[NumberForm[N[1.0*allAnglePairsOriginal[[idxTestTrack]][[2]]],{7,3},NumberSigns->{"-","+"}]]*)
(*]];*)
(*(*===============================================================================================*)*)
(*bigBanner[" report for this Chr angle and Trk "];*)
(*(*===============================================================================================*)*)
(*Print[" signed \[Delta]x (mm) = ",NumberForm[aveX=Chop@NIntegrate[ringImageLst[[1]]-ringImageFrs[[1]],{\[Eta],0,2\[Pi]},(*Method\[Rule]{"GlobalAdaptive","MaxErrorIncreases"\[Rule]10000,Method\[Rule]"GaussKronrodRule"},*)MaxRecursion->20*)
(*(*,WorkingPrecision->30*)*)
(*]/(2\[Pi]),{7,3}]];*)
(*Print[" signed \[Delta]y (mm) = ",NumberForm[aveY=Chop@NIntegrate[ringImageLst[[2]]-ringImageFrs[[2]],{\[Eta],0,2\[Pi]},(*Method\[Rule]{"GlobalAdaptive","MaxErrorIncreases"\[Rule]10000,Method\[Rule]"GaussKronrodRule"},*)MaxRecursion->20*)
(*(*,WorkingPrecision->30*)*)
(*]/(2\[Pi]),{7,3}]];*)
(*Print[" average \[Delta] (mm) = ",NumberForm[*)
(*ave=Chop@NIntegrate[ringImageDistanceLstFrs[\[Eta]],{\[Eta],0,2\[Pi]}(*,WorkingPrecision->30*)]/(2\[Pi]),{7,3}]];*)
(*Print[" maximum \[Delta] (mm) = ",NumberForm[max=NMaximize[{ringImageDistanceLstFrs[\[Eta]],\[Eta]>=0&&\[Eta]<2\[Pi]},\[Eta],Method->"RandomSearch"],{7,3}]];*)
(*Print[" minimum \[Delta] (mm) = ",NumberForm[min=NMinimize[{ringImageDistanceLstFrs[\[Eta]],\[Eta]>=0&&\[Eta]<2\[Pi]},\[Eta],Method->"RandomSearch"],{7,3}]];*)
(*(* !@#$% CHECK ((+/-)) estimating the \[Delta]\[Theta]HlfAve in mrad with lever arm: (r-f); halfWidth/effectiveFocalLength *)*)
(*Print[" min ",min];*)
(*Print[" max ",max];*)
(*(**)
(*\[Delta]\[Theta]HlfMax=(max[[1]]/2)/(r-focalLength)//.theRICH1;*)
(*\[Delta]\[Theta]HlfAve=(ave/2)/(r-focalLength)//.theRICH1;*)
(**)*)
(*(**)
(*\[Delta]\[Theta]HlfMax1=(max[[1]]/2)/(focalLength)//.theRICH1;*)
(*\[Delta]\[Theta]HlfAve1=(ave/2)/(focalLength)//.theRICH1;*)
(**)*)
(*\[Delta]\[Theta]HlfMax1=0;*)
(*\[Delta]\[Theta]HlfAve1=0;*)
(*\[Delta]\[Theta]HlfMax=(max[[1]]/2)/(r/2)//.theRICH1;*)
(*\[Delta]\[Theta]HlfAve=(ave/2)/(r/2)//.theRICH1;*)
(*Print[" 1/(r-f) ",1/(r-focalLength)//.theRICH1];*)
(*Print[" 1/(f) ",1/(focalLength)//.theRICH1];*)
(*Print[" 1/(r/2) ",1/(r/2)//.theRICH1];*)
(*AppendTo[referenceResults,{*)
(*(*Chop@\[ScriptCapitalH],Chop@\[ScriptCapitalA],*)*)
(*Chop[allAnglePairsOriginal[[idxTestTrack]][[1]]],Chop[allAnglePairsOriginal[[idxTestTrack]][[2]]],*)
(*aveX,aveY,ave,max,min,*)
(*1000*\[Delta]\[Theta]HlfAve,1000*\[Delta]\[Theta]HlfMax,1000*\[Delta]\[Theta]HlfAve1,1000*\[Delta]\[Theta]HlfMax1,*)
(*oneMmToMRadsApprox,theChrPhoEmsTimSeq,\[Gamma]/.chrDat*)
(*}];*)
(*Print["  referenceResults  ",{*)
(*(*Chop@\[ScriptCapitalH],Chop@\[ScriptCapitalA],*)*)
(*Chop[allAnglePairsOriginal[[idxTestTrack]][[1]]],Chop[allAnglePairsOriginal[[idxTestTrack]][[2]]],*)
(*aveX,aveY,ave,max,min,*)
(*1000*\[Delta]\[Theta]HlfAve,1000*\[Delta]\[Theta]HlfMax,1000*\[Delta]\[Theta]HlfAve1,1000*\[Delta]\[Theta]HlfMax1,*)
(*oneMmToMRadsApprox,theChrPhoEmsTimSeq,\[Gamma]/.chrDat*)
(*}];*)
(*Export["C:\\TEMP\\plot-"<>fileNameTag<>"-ringsPlot"<>".pdf",pl1,"PDF"];*)
(*Export["C:\\TEMP\\plot-"<>fileNameTag<>"-ringsPlotZoomed"<>".pdf",pl2,"PDF"];*)
(*Export["C:\\TEMP\\plot-"<>fileNameTag<>"-delta"<>".pdf",pl3,"PDF"];*)
(*If[Length@chrAng==2,Export["C:\\TEMP\\plot-"<>fileNameTag<>"-distanceBetweenTheTwoRingsAtDifferentTheta"<>".pdf",pl4,"PDF"]];*)
(*,{idxTestTrack,1,numTestTrack}*)
(*];*)
(*,{loopChrAngCnt,1,Length@chrAng}*)
(*];*)
(*(*===============================================================================================*)*)
(*(* post main loop *)*)
(*(*===============================================================================================*)*)
(*If[Length@chrAng==2,*)
(*(*===============================================================================================*)*)
(*(* angle to distance conversion for Length@chrAng==2 *)*)
(*(*===============================================================================================*)*)
(*bigBanner["TO CHECK"];*)
(*Do[*)
(*{\[CapitalTheta],\[CapitalPhi]}=allAnglePairsTP[[idxTestTrack]];*)
(*{\[ScriptCapitalH],\[ScriptCapitalA]}=allAnglePairsHA[[idxTestTrack]];*)
(*(*allAnglePairsTP=Map[toTP[#[[1]],#[[2]]]&,allAnglePairsHA*)*)
(*Print[" \[ScriptCapitalH] = ",NumberForm[Chop[\[ScriptCapitalH]],{7,3}]];*)
(*Print[" \[ScriptCapitalA] = ",NumberForm[Chop[\[ScriptCapitalA]],{7,3}]];*)
(*Print[" \[CapitalTheta] = ",NumberForm[Chop[\[CapitalTheta]],{7,3}]];*)
(*Print[" \[CapitalPhi] = ",NumberForm[Chop[\[CapitalPhi]],{7,3}]];*)
(*(**)*)
(*distanceBetweenRings[idxTestTrack_,\[Eta]_]:=Sqrt[*)
(*(allTheImgMid[[idxTestTrack,4]][[1]]-allTheImgMid[[idxTestTrack+numTestTrack,4]][[1]])^2*)
(*+*)
(*(allTheImgMid[[idxTestTrack,4]][[2]]-allTheImgMid[[idxTestTrack+numTestTrack,4]][[2]])^2*)
(*];*)
(*Print[pl4=Plot[distanceBetweenRings[idxTestTrack,\[Eta]],{\[Eta],0,2\[Pi]-eps},PlotRange->All,ImageSize->Medium]];*)
(*etaSample=Table[k,{k,0,2\[Pi]-eps,\[Pi]/6}];*)
(*Print[" mean distance at fixed \[Eta] among the two chr angles (mm) =    ....            "]*)
(*(*,NumberForm[Mean[Map[Evaluate@distanceBetweenRings[idxTestTrack,#]&,etaSample]],{7,3}]*)*)
(*,{idxTestTrack,1,numTestTrack}*)
(*];*)
(*(**)*)
(*xyDistTwoChrSampledAngAll={};*)
(*numSamplesInEta=4*16;*)
(*Do[*)
(*Do[*)
(*xyDistTwoChrSampledAng=distanceBetweenRings[idxTestTrack,\[Eta]];*)
(*AppendTo[xyDistTwoChrSampledAngAll,xyDistTwoChrSampledAng]*)
(*,{idxTestTrack,1,numTestTrack}*)
(*]*)
(*,{\[Eta],0,2\[Pi]-eps,2\[Pi]/numSamplesInEta}*)
(*];*)
(*Print[ListPlot[xyDistTwoChrSampledAngAll,Joined->True,AxesLabel->{"\[Eta]"," distance (mm)"},ImageSize->Medium]];*)
(*Print["====================== median distance (mm) ",nf[medDist=Median[xyDistTwoChrSampledAngAll],5,2]];*)
(*];*)
(*bigBanner["all full rings"];*)
(*Print@Show[allTheRingImages,PlotRange->All,Frame->True,GridLines->Automatic,(*AxesOrigin->{0,0,0},*)ImageSize->Full];*)
(*(*Print@PlotExplorer[Show[allTheRingImages,PlotRange->All]];*)*)
(*(**)*)
(*Print[" theChrPhoEmsTimSeq = ",theChrPhoEmsTimSeq];*)
(*(**)*)
(*(*===============================================================================================*)*)
(*bigBanner["reports"];*)
(*bigBanner[" Chromatic Error Must Be INCLUDED "];*)
(*(*===============================================================================================*)*)
(*(**)*)
(*Print[" ReleaseHold@theChr0[w] ",TableForm@Chop@ReleaseHold@theChr0[w]];*)
(*printD@thetaZeroOffset;*)
(*tableHeader=*)
(*{"\!\(\*SubscriptBox[\(\[Alpha]\), \(H\)]\)","\!\(\*SubscriptBox[\(\[Alpha]\), \(V\)]\)","aveX","aveY","ave","max","\[Eta]Max","min","\[Eta]Min","\[Delta]\[Theta]HlfAve","\[Delta]\[Theta]HlfMax","\[Delta]\[Theta]HlfAve1","\[Delta]\[Theta]HlfMax1","mm ~> mrads","emsDstX","emsDstY","emsDstZ","\!\(\*SubscriptBox[\(\[Theta]\), \(C\)]\)"};*)
(*Print[tableHeader];*)
(*Print[NumberForm[TableForm@N@referenceResults,{10,4}]];*)
(*Panel[*)
(*Style[*)
(*TableForm[nf[N[Flatten/@referenceResults],4,3,4],*)
(*TableSpacing->{1,1},TableHeadings->{None,Style[""<>#,Bold,TextAlignment->Right,10]&/@tableHeader},TableAlignments->{Center,Bottom}]*)
(*,14,FontFamily->"Georgia"]*)
(*]*)
(*Export["C:\\TEMP\\tabl--"<>type<>"-data-export-"<>timeStamp<>".txt",N[Flatten/@referenceResults],"Text"]*)
(*(**)*)
(*(*Clear[\[CapitalTheta],\[CapitalPhi],\[ScriptCapitalH],\[ScriptCapitalA]];*)*)
(*];*)
(*(**)*)
(*(******************************************************************************)*)
(*(******************************************************************************)*)
(*calcFocusingError[chrAng]*)
(*(******************************************************************************)*)
(*(******************************************************************************)*)
(*If[Length@chrAng==2&&(chrAng[[2]]-chrAng[[1]])==0.001,*)
(*bigBanner[" one mrad \!\(\*SubscriptBox[\(\[Theta]\), \(C\)]\) change -->> results "];*)
(*Print[" oneMradToMm=medDist -->> ",oneMradToMm=medDist," (mm/mrad) <<-- range here"];*)
(*Print[" rough cross-check from focalLength approx r/2: must be one mm = (mm) ",nf[1000*(medDist/focalLength),5,5]/.focalLength->(r/2)/.theRICH1," <<-- range here"];*)
(*(**)*)
(*Print[" single-\[Gamma] pixel error for 2 mm pixel size => \[Sigma]/Sqrt[12] (in mrad)  =  ",nf[1000*(2/focalLength)/Sqrt[12],5,5]/.focalLength->(r/2)/.theRICH1," <<-- RMS, not range here"];*)
(*Print[" single-\[Gamma] pixel error for 4 mm pixel size => \[Sigma]/Sqrt[12] (in mrad)  =  ",nf[1000*(4/focalLength)/Sqrt[12],5,5]/.focalLength->(r/2)/.theRICH1," <<-- RMS, not range here"];*)
(*Print[" single-\[Gamma] pixel error for 6 mm pixel size => \[Sigma]/Sqrt[12] (in mrad)  =  ",nf[1000*(6/focalLength)/Sqrt[12],5,5]/.focalLength->(r/2)/.theRICH1," <<-- RMS, not range here"]*)
(*];*)


(* ::Text:: *)
(*SequenceForm["thetaZeroOffset = ", 0]*)


(* ::Text:: *)
(*{"\!\(\*SubscriptBox[\(\[Alpha]\), \(H\)]\)","\!\(\*SubscriptBox[\(\[Alpha]\), \(V\)]\)","aveX","aveY","ave","max","\[Eta]Max","min","\[Eta]Min","\[Delta]\[Theta]HlfAve","\[Delta]\[Theta]HlfMax","\[Delta]\[Theta]HlfAve1","\[Delta]\[Theta]HlfMax1","mm ~> mrads","emsDstX","emsDstY","emsDstZ","\!\(\*SubscriptBox[\(\[Theta]\), \(C\)]\)"}*)


(* ::Text:: *)
(*\!\( *)
(*TagBox[*)
(*InterpretationBox[GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0500\"\>",*)
(*ShowStringCharacters->False],*)
(*0.05,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"-0.2500\"\>",*)
(*ShowStringCharacters->False],*)
(*-0.25,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"-0.3462\"\>",*)
(*ShowStringCharacters->False],*)
(*-0.34622225656918965`,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0700\"\>",*)
(*ShowStringCharacters->False],*)
(*0.07002940958812316,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.7412\"\>",*)
(*ShowStringCharacters->False],*)
(*0.7412083197736038,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1.0225\"\>",*)
(*ShowStringCharacters->False],*)
(*1.02251926595301,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"1.5925\"\>",*)
(*ShowStringCharacters->False],*)
(*1.5925377794731546`,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.2168\"\>",*)
(*ShowStringCharacters->False],*)
(*0.21680380111853706`,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox[*)
(*RowBox[{"\<\"2.0393\"\>", "*", *)
(*SuperscriptBox["10", "\<\"-8\"\>"]}],*)
(*ShowStringCharacters->False],*)
(*2.03932890037554*^-8,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.1436\"\>",*)
(*ShowStringCharacters->False],*)
(*0.143592720398375,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.1981\"\>",*)
(*ShowStringCharacters->False],*)
(*0.19809049512934387`,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.1436\"\>",*)
(*ShowStringCharacters->False],*)
(*0.143592720398375,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.1981\"\>",*)
(*ShowStringCharacters->False],*)
(*0.19809049512934387`,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.3875\"\>",*)
(*ShowStringCharacters->False],*)
(*0.3874557707129738,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1100.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1600.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1600.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"2100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*2100.,*)
(*AutoDelete->True]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0500\"\>",*)
(*ShowStringCharacters->False],*)
(*0.0499999999,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0500\"\>",*)
(*ShowStringCharacters->False],*)
(*0.05,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*0.,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*0.,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0715\"\>",*)
(*ShowStringCharacters->False],*)
(*0.07147147245198443,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0885\"\>",*)
(*ShowStringCharacters->False],*)
(*0.08850458412497578,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.1706\"\>",*)
(*ShowStringCharacters->False],*)
(*0.17059301115234246`,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"3.1416\"\>",*)
(*ShowStringCharacters->False],*)
(*3.1415917725034785`,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0186\"\>",*)
(*ShowStringCharacters->False],*)
(*0.01859721496286854,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"6.2832\"\>",*)
(*ShowStringCharacters->False],*)
(*6.283185150301363,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0171\"\>",*)
(*ShowStringCharacters->False],*)
(*0.01714580592688686,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0330\"\>",*)
(*ShowStringCharacters->False],*)
(*0.0330486233071389,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0171\"\>",*)
(*ShowStringCharacters->False],*)
(*0.01714580592688686,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0330\"\>",*)
(*ShowStringCharacters->False],*)
(*0.0330486233071389,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.3875\"\>",*)
(*ShowStringCharacters->False],*)
(*0.3874557707129738,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1100.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1600.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1600.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"2100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*2100.,*)
(*AutoDelete->True]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0500\"\>",*)
(*ShowStringCharacters->False],*)
(*0.0499999999,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0500\"\>",*)
(*ShowStringCharacters->False],*)
(*0.05,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.2500\"\>",*)
(*ShowStringCharacters->False],*)
(*0.25,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.3462\"\>",*)
(*ShowStringCharacters->False],*)
(*0.34622225656916916`,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0700\"\>",*)
(*ShowStringCharacters->False],*)
(*0.0700294095881103,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.7412\"\>",*)
(*ShowStringCharacters->False],*)
(*0.7412083197735909,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1.0225\"\>",*)
(*ShowStringCharacters->False],*)
(*1.0225192659530287`,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"1.5925\"\>",*)
(*ShowStringCharacters->False],*)
(*1.5925383902041164`,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.2168\"\>",*)
(*ShowStringCharacters->False],*)
(*0.21680380111865186`,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox[*)
(*RowBox[{"\<\"1.1518\"\>", "*", *)
(*SuperscriptBox["10", "\<\"-7\"\>"]}],*)
(*ShowStringCharacters->False],*)
(*1.1518208373186884`*^-7,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.1436\"\>",*)
(*ShowStringCharacters->False],*)
(*0.14359272039837254`,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.1981\"\>",*)
(*ShowStringCharacters->False],*)
(*0.19809049512934748`,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.1436\"\>",*)
(*ShowStringCharacters->False],*)
(*0.14359272039837254`,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.1981\"\>",*)
(*ShowStringCharacters->False],*)
(*0.19809049512934748`,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.3875\"\>",*)
(*ShowStringCharacters->False],*)
(*0.3874557707129738,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1100.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1600.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1600.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"2100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*2100.,*)
(*AutoDelete->True]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0500\"\>",*)
(*ShowStringCharacters->False],*)
(*0.0499999999,*)
(*AutoDelete->True]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[2.0999999999999996`]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.4]}, Offset[0.2]}}],*)
(*TableForm[{{0.05, -0.25, -0.34622225656918965`, 0.07002940958812316, 0.7412083197736038, {1.02251926595301, {$CellContext`\[Eta] -> 1.5925377794731546`}}, {0.21680380111853706`, {$CellContext`\[Eta] -> 2.03932890037554*^-8}}, 0.143592720398375, 0.19809049512934387`, 0.143592720398375, 0.19809049512934387`, 0.3874557707129738, {1100., 1600., 2100.}, 0.0499999999}, {0.05, 0., 0., 0.07147147245198443, 0.08850458412497578, {0.17059301115234246`, {$CellContext`\[Eta] -> 3.1415917725034785`}}, {0.01859721496286854, {$CellContext`\[Eta] -> 6.283185150301363}}, 0.01714580592688686, 0.0330486233071389, 0.01714580592688686, 0.0330486233071389, 0.3874557707129738, {1100., 1600., 2100.}, 0.0499999999}, {0.05, 0.25, 0.34622225656916916`, 0.0700294095881103, 0.7412083197735909, {1.0225192659530287`, {$CellContext`\[Eta] -> 1.5925383902041164`}}, {0.21680380111865186`, {$CellContext`\[Eta] -> 1.1518208373186884`*^-7}}, 0.14359272039837254`, 0.19809049512934748`, 0.14359272039837254`, 0.19809049512934748`, 0.3874557707129738, {1100., 1600., 2100.}, 0.0499999999}}]],*)
(*NumberForm[#, {10, 4}]& ]\)*)


(* ::Text:: *)
(*"C:\\TEMP\\tabl-rich1-upg2-data-export-D220901-T195902.txt" Panel[Style[{{0.05, -0.25, -0.34622225656918965`, 0.07002940958812316, 0.7412083197736038, 1.02251926595301, $CellContext`\[Eta] -> 1.5925377794731546`, 0.21680380111853706`, $CellContext`\[Eta] -> 2.03932890037554*^-8, 0.143592720398375, 0.19809049512934387`, 0.143592720398375, 0.19809049512934387`, 0.3874557707129738, 1100., 1600., 2100., 0.0499999999}, {0.05, 0., 0., 0.07147147245198443, 0.08850458412497578, 0.17059301115234246`, $CellContext`\[Eta] -> 3.1415917725034785`, 0.01859721496286854, $CellContext`\[Eta] -> 6.283185150301363, 0.01714580592688686, 0.0330486233071389, 0.01714580592688686, 0.0330486233071389, 0.3874557707129738, 1100., 1600., 2100., 0.0499999999}, {0.05, 0.25, 0.34622225656916916`, 0.0700294095881103, 0.7412083197735909, 1.0225192659530287`, $CellContext`\[Eta] -> 1.5925383902041164`, 0.21680380111865186`, $CellContext`\[Eta] -> 1.1518208373186884`*^-7, 0.14359272039837254`, 0.19809049512934748`, 0.14359272039837254`, 0.19809049512934748`, 0.3874557707129738, 1100., 1600., 2100., 0.0499999999}}, FontFamily -> "Georgia", FontSize -> 14]]*)


(* ::Text:: *)
(*SequenceForm["thetaZeroOffset = ", -0.49568032679466995`]*)


(* ::Text:: *)
(*{"\!\(\*SubscriptBox[\(\[Alpha]\), \(H\)]\)","\!\(\*SubscriptBox[\(\[Alpha]\), \(V\)]\)","aveX","aveY","ave","max","\[Eta]Max","min","\[Eta]Min","\[Delta]\[Theta]HlfAve","\[Delta]\[Theta]HlfMax","\[Delta]\[Theta]HlfAve1","\[Delta]\[Theta]HlfMax1","mm ~> mrads","emsDstX","emsDstY","emsDstZ","\!\(\*SubscriptBox[\(\[Theta]\), \(C\)]\)"}*)


(* ::Text:: *)
(*\!\( *)
(*TagBox[*)
(*InterpretationBox[GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5457\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5456803267946699,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"-0.2500\"\>",*)
(*ShowStringCharacters->False],*)
(*-0.25,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"-0.1676\"\>",*)
(*ShowStringCharacters->False],*)
(*-0.16764063001568713`,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5250\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5250486119159388,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"2.2848\"\>",*)
(*ShowStringCharacters->False],*)
(*2.28478809058566,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"2.8809\"\>",*)
(*ShowStringCharacters->False],*)
(*2.880870649768081,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"1.9110\"\>",*)
(*ShowStringCharacters->False],*)
(*1.9110065957514129`,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1.3125\"\>",*)
(*ShowStringCharacters->False],*)
(*1.3124702429000215`,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0601\"\>",*)
(*ShowStringCharacters->False],*)
(*0.060058715348108374`,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5816\"\>",*)
(*ShowStringCharacters->False],*)
(*0.581612336450711,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.7334\"\>",*)
(*ShowStringCharacters->False],*)
(*0.7333502465843111,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.6777\"\>",*)
(*ShowStringCharacters->False],*)
(*0.6776507703977733,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.8544\"\>",*)
(*ShowStringCharacters->False],*)
(*0.8544443238634266,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5479\"\>",*)
(*ShowStringCharacters->False],*)
(*0.547945205479452,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1100.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1600.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1600.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"2100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*2100.,*)
(*AutoDelete->True]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0500\"\>",*)
(*ShowStringCharacters->False],*)
(*0.0499999999,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5457\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5456803267946699,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*0.,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*0.,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5525\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5524854041180962,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"2.0484\"\>",*)
(*ShowStringCharacters->False],*)
(*2.0483512241852897`,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"2.9041\"\>",*)
(*ShowStringCharacters->False],*)
(*2.9041436406363097`,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"3.1416\"\>",*)
(*ShowStringCharacters->False],*)
(*3.1415922327803742`,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1.4420\"\>",*)
(*ShowStringCharacters->False],*)
(*1.4419512249538937`,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"1.1159\"\>",*)
(*ShowStringCharacters->False],*)
(*1.1159200779768494`,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5214\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5214253112920868,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.7393\"\>",*)
(*ShowStringCharacters->False],*)
(*0.7392745853231378,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.6075\"\>",*)
(*ShowStringCharacters->False],*)
(*0.607525394076516,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.8613\"\>",*)
(*ShowStringCharacters->False],*)
(*0.8613469159490117,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5479\"\>",*)
(*ShowStringCharacters->False],*)
(*0.547945205479452,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1100.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1600.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1600.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"2100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*2100.,*)
(*AutoDelete->True]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0500\"\>",*)
(*ShowStringCharacters->False],*)
(*0.0499999999,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5457\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5456803267946699,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.2500\"\>",*)
(*ShowStringCharacters->False],*)
(*0.25,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.1676\"\>",*)
(*ShowStringCharacters->False],*)
(*0.16764063001568036`,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5250\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5250486119159602,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"2.2848\"\>",*)
(*ShowStringCharacters->False],*)
(*2.2847880905856286`,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"2.8809\"\>",*)
(*ShowStringCharacters->False],*)
(*2.8808706497681826`,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"4.3722\"\>",*)
(*ShowStringCharacters->False],*)
(*4.372178545389968,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1.3125\"\>",*)
(*ShowStringCharacters->False],*)
(*1.3124702428999084`,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"6.2231\"\>",*)
(*ShowStringCharacters->False],*)
(*6.223126428046717,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5816\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5816123364507029,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.7334\"\>",*)
(*ShowStringCharacters->False],*)
(*0.733350246584337,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.6777\"\>",*)
(*ShowStringCharacters->False],*)
(*0.677650770397764,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.8544\"\>",*)
(*ShowStringCharacters->False],*)
(*0.8544443238634568,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5479\"\>",*)
(*ShowStringCharacters->False],*)
(*0.547945205479452,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1100.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1600.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1600.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"2100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*2100.,*)
(*AutoDelete->True]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0500\"\>",*)
(*ShowStringCharacters->False],*)
(*0.0499999999,*)
(*AutoDelete->True]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[2.0999999999999996`]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.4]}, Offset[0.2]}}],*)
(*TableForm[{{0.5456803267946699, -0.25, -0.16764063001568713`, 0.5250486119159388, 2.28478809058566, {2.880870649768081, {$CellContext`\[Eta] -> 1.9110065957514129`}}, {1.3124702429000215`, {$CellContext`\[Eta] -> 0.060058715348108374`}}, 0.581612336450711, 0.7333502465843111, 0.6776507703977733, 0.8544443238634266, 0.547945205479452, {1100., 1600., 2100.}, 0.0499999999}, {0.5456803267946699, 0., 0., 0.5524854041180962, 2.0483512241852897`, {2.9041436406363097`, {$CellContext`\[Eta] -> 3.1415922327803742`}}, {1.4419512249538937`, {$CellContext`\[Eta] -> 1.1159200779768494`}}, 0.5214253112920868, 0.7392745853231378, 0.607525394076516, 0.8613469159490117, 0.547945205479452, {1100., 1600., 2100.}, 0.0499999999}, {0.5456803267946699, 0.25, 0.16764063001568036`, 0.5250486119159602, 2.2847880905856286`, {2.8808706497681826`, {$CellContext`\[Eta] -> 4.372178545389968}}, {1.3124702428999084`, {$CellContext`\[Eta] -> 6.223126428046717}}, 0.5816123364507029, 0.733350246584337, 0.677650770397764, 0.8544443238634568, 0.547945205479452, {1100., 1600., 2100.}, 0.0499999999}}]],*)
(*NumberForm[#, {10, 4}]& ]\)*)


(* ::Text:: *)
(*"C:\\TEMP\\tabl-rich1-2022-data-export-D220901-T195359.txt" Panel[Style[{{0.5456803267946699, -0.25, -0.16764063001568713`, 0.5250486119159388, 2.28478809058566, 2.880870649768081, $CellContext`\[Eta] -> 1.9110065957514129`, 1.3124702429000215`, $CellContext`\[Eta] -> 0.060058715348108374`, 0.581612336450711, 0.7333502465843111, 0.6776507703977733, 0.8544443238634266, 0.547945205479452, 1100., 1600., 2100., 0.0499999999}, {0.5456803267946699, 0., 0., 0.5524854041180962, 2.0483512241852897`, 2.9041436406363097`, $CellContext`\[Eta] -> 3.1415922327803742`, 1.4419512249538937`, $CellContext`\[Eta] -> 1.1159200779768494`, 0.5214253112920868, 0.7392745853231378, 0.607525394076516, 0.8613469159490117, 0.547945205479452, 1100., 1600., 2100., 0.0499999999}, {0.5456803267946699, 0.25, 0.16764063001568036`, 0.5250486119159602, 2.2847880905856286`, 2.8808706497681826`, $CellContext`\[Eta] -> 4.372178545389968, 1.3124702428999084`, $CellContext`\[Eta] -> 6.223126428046717, 0.5816123364507029, 0.733350246584337, 0.677650770397764, 0.8544443238634568, 0.547945205479452, 1100., 1600., 2100., 0.0499999999}}, FontFamily -> "Georgia", FontSize -> 14]]*)


(* ::Text:: *)
(**)
(*Assume uniform distribution between \[Eta]Min and \[Eta]Max == >> stdErr\[Theta]=(((\[Eta]Max+\[Eta]Min)/2)/Sqrt[12])*mmToMrad*)
(*(\[Eta]Max+\[Eta]Min)/2 <--> \[Eta]Ave*)


(* ::Input:: *)
(*1.023/Sqrt[12]*)
(*rms=0.387*1.023/Sqrt[12]*)
(*0.741/Sqrt[12]/2*)


(* ::Text:: *)
(*upg2*)


(* ::Text:: *)
(*\!\( *)
(*TagBox[*)
(*InterpretationBox[GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5457\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5456803267946699,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"-0.2500\"\>",*)
(*ShowStringCharacters->False],*)
(*-0.25,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"-0.1676\"\>",*)
(*ShowStringCharacters->False],*)
(*-0.16763995990140088`,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5250\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5250465121299781,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"2.2848\"\>",*)
(*ShowStringCharacters->False],*)
(*2.284783401413408,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"2.8809\"\>",*)
(*ShowStringCharacters->False],*)
(*2.880864471298959,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"1.9110\"\>",*)
(*ShowStringCharacters->False],*)
(*1.9110061578524817`,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1.3125\"\>",*)
(*ShowStringCharacters->False],*)
(*1.3124682301370278`,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0601\"\>",*)
(*ShowStringCharacters->False],*)
(*0.06005849959186145,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5816\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5816111427818359,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.7333\"\>",*)
(*ShowStringCharacters->False],*)
(*0.733348673802189,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1100.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1600.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1600.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"2100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*2100.,*)
(*AutoDelete->True]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0500\"\>",*)
(*ShowStringCharacters->False],*)
(*0.0499999,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5457\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5456803267946699,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*0.,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*0.,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5525\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5524831942107029,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"2.0483\"\>",*)
(*ShowStringCharacters->False],*)
(*2.048346946474967,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"2.9041\"\>",*)
(*ShowStringCharacters->False],*)
(*2.9041364919720065`,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"3.1416\"\>",*)
(*ShowStringCharacters->False],*)
(*3.14159301725872,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1.4419\"\>",*)
(*ShowStringCharacters->False],*)
(*1.4419490538161697`,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"1.1159\"\>",*)
(*ShowStringCharacters->False],*)
(*1.1159203245287248`,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5214\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5214242223643626,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.7393\"\>",*)
(*ShowStringCharacters->False],*)
(*0.7392727655695401,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1100.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1600.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1600.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"2100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*2100.,*)
(*AutoDelete->True]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0500\"\>",*)
(*ShowStringCharacters->False],*)
(*0.0499999,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5457\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5456803267946699,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.2500\"\>",*)
(*ShowStringCharacters->False],*)
(*0.25,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.1676\"\>",*)
(*ShowStringCharacters->False],*)
(*0.16763995990140781`,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5250\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5250465121299052,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"2.2848\"\>",*)
(*ShowStringCharacters->False],*)
(*2.2847834014134034`,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"2.8809\"\>",*)
(*ShowStringCharacters->False],*)
(*2.8808644712988243`,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"4.3722\"\>",*)
(*ShowStringCharacters->False],*)
(*4.372178854300362,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1.3125\"\>",*)
(*ShowStringCharacters->False],*)
(*1.3124682301368078`,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"6.2231\"\>",*)
(*ShowStringCharacters->False],*)
(*6.223127008878774,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5816\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5816111427818349,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.7333\"\>",*)
(*ShowStringCharacters->False],*)
(*0.7333486738021547,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1100.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1600.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1600.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"2100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*2100.,*)
(*AutoDelete->True]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0500\"\>",*)
(*ShowStringCharacters->False],*)
(*0.0499999,*)
(*AutoDelete->True]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[2.0999999999999996`]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.4]}, Offset[0.2]}}],*)
(*TableForm[{{0.5456803267946699, -0.25, -0.16763995990140088`, 0.5250465121299781, 2.284783401413408, {2.880864471298959, {$CellContext`\[Eta] -> 1.9110061578524817`}}, {1.3124682301370278`, {$CellContext`\[Eta] -> 0.06005849959186145}}, 0.5816111427818359, 0.733348673802189, {1100., 1600., 2100.}, 0.0499999}, {0.5456803267946699, 0., 0., 0.5524831942107029, 2.048346946474967, {2.9041364919720065`, {$CellContext`\[Eta] -> 3.14159301725872}}, {1.4419490538161697`, {$CellContext`\[Eta] -> 1.1159203245287248`}}, 0.5214242223643626, 0.7392727655695401, {1100., 1600., 2100.}, 0.0499999}, {0.5456803267946699, 0.25, 0.16763995990140781`, 0.5250465121299052, 2.2847834014134034`, {2.8808644712988243`, {$CellContext`\[Eta] -> 4.372178854300362}}, {1.3124682301368078`, {$CellContext`\[Eta] -> 6.223127008878774}}, 0.5816111427818349, 0.7333486738021547, {1100., 1600., 2100.}, 0.0499999}}]],*)
(*NumberForm[#, {10, 4}]& ]\)*)


(* ::Text:: *)
(*upg2*)


(* ::Text:: *)
(*\!\( *)
(*TagBox[*)
(*InterpretationBox[GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0500\"\>",*)
(*ShowStringCharacters->False],*)
(*0.05,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"-0.2500\"\>",*)
(*ShowStringCharacters->False],*)
(*-0.25,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"-0.3462\"\>",*)
(*ShowStringCharacters->False],*)
(*-0.34622087081076414`,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0700\"\>",*)
(*ShowStringCharacters->False],*)
(*0.07002912929461964,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.7412\"\>",*)
(*ShowStringCharacters->False],*)
(*0.7412066290491387,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1.0225\"\>",*)
(*ShowStringCharacters->False],*)
(*1.0225173322944063`,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"4.6906\"\>",*)
(*ShowStringCharacters->False],*)
(*4.6906476437771225`,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.2168\"\>",*)
(*ShowStringCharacters->False],*)
(*0.2168029813214766,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox[*)
(*RowBox[{"\<\"6.4188\"\>", "*", *)
(*SuperscriptBox["10", "\<\"-13\"\>"]}],*)
(*ShowStringCharacters->False],*)
(*6.418834323868731*^-13,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.1436\"\>",*)
(*ShowStringCharacters->False],*)
(*0.14359239285789968`,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.1981\"\>",*)
(*ShowStringCharacters->False],*)
(*0.1980901205257516,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1100.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1600.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1600.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"2100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*2100.,*)
(*AutoDelete->True]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0500\"\>",*)
(*ShowStringCharacters->False],*)
(*0.0499999,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0500\"\>",*)
(*ShowStringCharacters->False],*)
(*0.05,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*0.,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*0.,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0715\"\>",*)
(*ShowStringCharacters->False],*)
(*0.07147118634485879,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0885\"\>",*)
(*ShowStringCharacters->False],*)
(*0.08850406191055639,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.1706\"\>",*)
(*ShowStringCharacters->False],*)
(*0.1705921528129065,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"3.1416\"\>",*)
(*ShowStringCharacters->False],*)
(*3.141591933133165,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0186\"\>",*)
(*ShowStringCharacters->False],*)
(*0.01859696566349575,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox[*)
(*RowBox[{"\<\"2.7375\"\>", "*", *)
(*SuperscriptBox["10", "\<\"-7\"\>"]}],*)
(*ShowStringCharacters->False],*)
(*2.737518564012633*^-7,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0171\"\>",*)
(*ShowStringCharacters->False],*)
(*0.01714570475939169,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0330\"\>",*)
(*ShowStringCharacters->False],*)
(*0.03304845702285505,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1100.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1600.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1600.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"2100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*2100.,*)
(*AutoDelete->True]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0500\"\>",*)
(*ShowStringCharacters->False],*)
(*0.0499999,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0500\"\>",*)
(*ShowStringCharacters->False],*)
(*0.05,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.2500\"\>",*)
(*ShowStringCharacters->False],*)
(*0.25,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.3462\"\>",*)
(*ShowStringCharacters->False],*)
(*0.3462208708107476,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0700\"\>",*)
(*ShowStringCharacters->False],*)
(*0.07002912929462168,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.7412\"\>",*)
(*ShowStringCharacters->False],*)
(*0.7412066290491423,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1.0225\"\>",*)
(*ShowStringCharacters->False],*)
(*1.0225173322943217`,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"4.6906\"\>",*)
(*ShowStringCharacters->False],*)
(*4.6906477896557055`,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.2168\"\>",*)
(*ShowStringCharacters->False],*)
(*0.216802981321355,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox[*)
(*RowBox[{"\<\"1.5837\"\>", "*", *)
(*SuperscriptBox["10", "\<\"-7\"\>"]}],*)
(*ShowStringCharacters->False],*)
(*1.5837218863862444`*^-7,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.1436\"\>",*)
(*ShowStringCharacters->False],*)
(*0.14359239285790035`,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.1981\"\>",*)
(*ShowStringCharacters->False],*)
(*0.19809012052573519`,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1100.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1600.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1600.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"2100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*2100.,*)
(*AutoDelete->True]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0500\"\>",*)
(*ShowStringCharacters->False],*)
(*0.0499999,*)
(*AutoDelete->True]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[2.0999999999999996`]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.4]}, Offset[0.2]}}],*)
(*TableForm[{{0.05, -0.25, -0.34622087081076414`, 0.07002912929461964, 0.7412066290491387, {1.0225173322944063`, {$CellContext`\[Eta] -> 4.6906476437771225`}}, {0.2168029813214766, {$CellContext`\[Eta] -> 6.418834323868731*^-13}}, 0.14359239285789968`, 0.1980901205257516, {1100., 1600., 2100.}, 0.0499999}, {0.05, 0., 0., 0.07147118634485879, 0.08850406191055639, {0.1705921528129065, {$CellContext`\[Eta] -> 3.141591933133165}}, {0.01859696566349575, {$CellContext`\[Eta] -> 2.737518564012633*^-7}}, 0.01714570475939169, 0.03304845702285505, {1100., 1600., 2100.}, 0.0499999}, {0.05, 0.25, 0.3462208708107476, 0.07002912929462168, 0.7412066290491423, {1.0225173322943217`, {$CellContext`\[Eta] -> 4.6906477896557055`}}, {0.216802981321355, {$CellContext`\[Eta] -> 1.5837218863862444`*^-7}}, 0.14359239285790035`, 0.19809012052573519`, {1100., 1600., 2100.}, 0.0499999}}]],*)
(*NumberForm[#, {10, 4}]& ]\)*)


(* ::Text::RGBColor[1, 0, 0]:: *)
(*\!\( *)
(*TagBox[*)
(*InterpretationBox[GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5457\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5456803267946699,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*0.,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*0.,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5525\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5524854044538676,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"2.0484\"\>",*)
(*ShowStringCharacters->False],*)
(*2.0483512243068307`,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"2.9041\"\>",*)
(*ShowStringCharacters->False],*)
(*2.904143650259141,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"3.1416\"\>",*)
(*ShowStringCharacters->False],*)
(*3.1415916910705897`,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1.4420\"\>",*)
(*ShowStringCharacters->False],*)
(*1.4419512142993838`,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"5.1673\"\>",*)
(*ShowStringCharacters->False],*)
(*5.167265271073604,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5214\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5214253111155162,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.7393\"\>",*)
(*ShowStringCharacters->False],*)
(*0.7392745874785052,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1100.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1600.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1600.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"2100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*2100.,*)
(*AutoDelete->True]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0500\"\>",*)
(*ShowStringCharacters->False],*)
(*0.05,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5457\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5456803267946699,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.2500\"\>",*)
(*ShowStringCharacters->False],*)
(*0.25,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.1676\"\>",*)
(*ShowStringCharacters->False],*)
(*0.16764063040785038`,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5250\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5250486122220024,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"2.2848\"\>",*)
(*ShowStringCharacters->False],*)
(*2.2847880888989325`,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"2.8809\"\>",*)
(*ShowStringCharacters->False],*)
(*2.8808706427454496`,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"4.3722\"\>",*)
(*ShowStringCharacters->False],*)
(*4.37217876030351,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1.3125\"\>",*)
(*ShowStringCharacters->False],*)
(*1.3124702527568441`,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"6.2231\"\>",*)
(*ShowStringCharacters->False],*)
(*6.223126697441457,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5816\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5816123357898776,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.7334\"\>",*)
(*ShowStringCharacters->False],*)
(*0.7333502445047914,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1100.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1600.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1600.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"2100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*2100.,*)
(*AutoDelete->True]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0500\"\>",*)
(*ShowStringCharacters->False],*)
(*0.05,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.6957\"\>",*)
(*ShowStringCharacters->False],*)
(*0.69568032679467,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*0.,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*0.,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5443\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5442585851802966,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"3.3439\"\>",*)
(*ShowStringCharacters->False],*)
(*3.3438660379018783`,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"5.1807\"\>",*)
(*ShowStringCharacters->False],*)
(*5.1806768369582885`,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"4.6442\"\>",*)
(*ShowStringCharacters->False],*)
(*4.6442227367696525`,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0186\"\>",*)
(*ShowStringCharacters->False],*)
(*0.01862795827946684,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*0.,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.8512\"\>",*)
(*ShowStringCharacters->False],*)
(*0.8512096794980204,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"1.3188\"\>",*)
(*ShowStringCharacters->False],*)
(*1.318785567359946,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1100.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1600.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1600.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"2100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*2100.,*)
(*AutoDelete->True]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0500\"\>",*)
(*ShowStringCharacters->False],*)
(*0.05,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.6957\"\>",*)
(*ShowStringCharacters->False],*)
(*0.69568032679467,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.2500\"\>",*)
(*ShowStringCharacters->False],*)
(*0.25,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.1240\"\>",*)
(*ShowStringCharacters->False],*)
(*0.12402859911282109`,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5143\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5143189706926543,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"3.9602\"\>",*)
(*ShowStringCharacters->False],*)
(*3.9601714530736016`,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"6.2104\"\>",*)
(*ShowStringCharacters->False],*)
(*6.210427522153847,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"4.6376\"\>",*)
(*ShowStringCharacters->False],*)
(*4.6375587562522895`,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0920\"\>",*)
(*ShowStringCharacters->False],*)
(*0.09196657652743263,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"3.1167\"\>",*)
(*ShowStringCharacters->False],*)
(*3.1166761840753257`,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"1.0081\"\>",*)
(*ShowStringCharacters->False],*)
(*1.0080954904052009`,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"1.5809\"\>",*)
(*ShowStringCharacters->False],*)
(*1.5809174054099424`,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1100.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1600.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1600.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"2100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*2100.,*)
(*AutoDelete->True]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0500\"\>",*)
(*ShowStringCharacters->False],*)
(*0.05,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5457\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5456803267946699,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*0.,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*0.,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5748\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5748287236671672,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"2.0912\"\>",*)
(*ShowStringCharacters->False],*)
(*2.091227954187664,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"2.9760\"\>",*)
(*ShowStringCharacters->False],*)
(*2.976008254308341,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"3.1416\"\>",*)
(*ShowStringCharacters->False],*)
(*3.1415921798450297`,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1.4635\"\>",*)
(*ShowStringCharacters->False],*)
(*1.4635121607188333`,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"1.1110\"\>",*)
(*ShowStringCharacters->False],*)
(*1.1109742664373234`,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5323\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5323399491680284,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.7576\"\>",*)
(*ShowStringCharacters->False],*)
(*0.7575683366558358,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1100.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1600.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1600.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"2100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*2100.,*)
(*AutoDelete->True]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0510\"\>",*)
(*ShowStringCharacters->False],*)
(*0.051,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5457\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5456803267946699,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.2500\"\>",*)
(*ShowStringCharacters->False],*)
(*0.25,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.1744\"\>",*)
(*ShowStringCharacters->False],*)
(*0.17441565690585864`,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5463\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5462783929688207,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"2.3318\"\>",*)
(*ShowStringCharacters->False],*)
(*2.3317647878759336`,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"2.9428\"\>",*)
(*ShowStringCharacters->False],*)
(*2.942834779885226,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"4.3667\"\>",*)
(*ShowStringCharacters->False],*)
(*4.366658567431204,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1.3325\"\>",*)
(*ShowStringCharacters->False],*)
(*1.3325286317184284`,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"6.2226\"\>",*)
(*ShowStringCharacters->False],*)
(*6.222589320638581,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5936\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5935706560176753,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.7491\"\>",*)
(*ShowStringCharacters->False],*)
(*0.7491237452124379,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1100.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1600.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1600.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"2100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*2100.,*)
(*AutoDelete->True]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0510\"\>",*)
(*ShowStringCharacters->False],*)
(*0.051,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.6957\"\>",*)
(*ShowStringCharacters->False],*)
(*0.69568032679467,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*0.,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*0.,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5663\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5662516071639915,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"3.4113\"\>",*)
(*ShowStringCharacters->False],*)
(*3.4112554094956615`,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"5.2839\"\>",*)
(*ShowStringCharacters->False],*)
(*5.283912428993512,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"1.6404\"\>",*)
(*ShowStringCharacters->False],*)
(*1.640384230594216,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0137\"\>",*)
(*ShowStringCharacters->False],*)
(*0.013659899961112387`,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*0.,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.8684\"\>",*)
(*ShowStringCharacters->False],*)
(*0.868364220004646,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"1.3451\"\>",*)
(*ShowStringCharacters->False],*)
(*1.3450650696525164`,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1100.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1600.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1600.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"2100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*2100.,*)
(*AutoDelete->True]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0510\"\>",*)
(*ShowStringCharacters->False],*)
(*0.051,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.6957\"\>",*)
(*ShowStringCharacters->False],*)
(*0.69568032679467,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.2500\"\>",*)
(*ShowStringCharacters->False],*)
(*0.25,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.1290\"\>",*)
(*ShowStringCharacters->False],*)
(*0.12903687585656792`,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.5351\"\>",*)
(*ShowStringCharacters->False],*)
(*0.5350978543793478,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"4.0393\"\>",*)
(*ShowStringCharacters->False],*)
(*4.039337344927305,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"6.3346\"\>",*)
(*ShowStringCharacters->False],*)
(*6.334636221370707,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"4.6366\"\>",*)
(*ShowStringCharacters->False],*)
(*4.636554161405796,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"0.1038\"\>",*)
(*ShowStringCharacters->False],*)
(*0.10380615971027986`,*)
(*AutoDelete->True]},*)
(*{*)
(*RowBox[{"\[Eta]", "->", *)
(*InterpretationBox[*)
(*StyleBox["\<\"3.1167\"\>",*)
(*ShowStringCharacters->False],*)
(*3.1166882186274414`,*)
(*AutoDelete->True]}]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"1.0282\"\>",*)
(*ShowStringCharacters->False],*)
(*1.0282478447962422`,*)
(*AutoDelete->True], *)
(*InterpretationBox[*)
(*StyleBox["\<\"1.6125\"\>",*)
(*ShowStringCharacters->False],*)
(*1.6125357913897793`,*)
(*AutoDelete->True], GridBox[{*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1100.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"1600.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*1600.,*)
(*AutoDelete->True]},*)
(*{*)
(*InterpretationBox[*)
(*StyleBox["\<\"2100.0000\"\>",*)
(*ShowStringCharacters->False],*)
(*2100.,*)
(*AutoDelete->True]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[0.7]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.1]}, Offset[0.2]}}], *)
(*InterpretationBox[*)
(*StyleBox["\<\"0.0510\"\>",*)
(*ShowStringCharacters->False],*)
(*0.051,*)
(*AutoDelete->True]}*)
(*},*)
(*GridBoxAlignment->{"Columns" -> {{Left}}, "Rows" -> {{Baseline}}},*)
(*GridBoxSpacings->{"Columns" -> {Offset[0.27999999999999997`], {Offset[2.0999999999999996`]}, Offset[0.27999999999999997`]}, "Rows" -> {Offset[0.2], {Offset[0.4]}, Offset[0.2]}}],*)
(*TableForm[{{0.5456803267946699, 0., 0., 0.5524854044538676, 2.0483512243068307`, {2.904143650259141, {$CellContext`\[Eta] -> 3.1415916910705897`}}, {1.4419512142993838`, {$CellContext`\[Eta] -> 5.167265271073604}}, 0.5214253111155162, 0.7392745874785052, {1100., 1600., 2100.}, 0.05}, {0.5456803267946699, 0.25, 0.16764063040785038`, 0.5250486122220024, 2.2847880888989325`, {2.8808706427454496`, {$CellContext`\[Eta] -> 4.37217876030351}}, {1.3124702527568441`, {$CellContext`\[Eta] -> 6.223126697441457}}, 0.5816123357898776, 0.7333502445047914, {1100., 1600., 2100.}, 0.05}, {0.69568032679467, 0., 0., 0.5442585851802966, 3.3438660379018783`, {5.1806768369582885`, {$CellContext`\[Eta] -> 4.6442227367696525`}}, {0.01862795827946684, {$CellContext`\[Eta] -> 0.}}, 0.8512096794980204, 1.318785567359946, {1100., 1600., 2100.}, 0.05}, {0.69568032679467, 0.25, 0.12402859911282109`, 0.5143189706926543, 3.9601714530736016`, {6.210427522153847, {$CellContext`\[Eta] -> 4.6375587562522895`}}, {0.09196657652743263, {$CellContext`\[Eta] -> 3.1166761840753257`}}, 1.0080954904052009`, 1.5809174054099424`, {1100., 1600., 2100.}, 0.05}, {0.5456803267946699, 0., 0., 0.5748287236671672, 2.091227954187664, {2.976008254308341, {$CellContext`\[Eta] -> 3.1415921798450297`}}, {1.4635121607188333`, {$CellContext`\[Eta] -> 1.1109742664373234`}}, 0.5323399491680284, 0.7575683366558358, {1100., 1600., 2100.}, 0.051}, {0.5456803267946699, 0.25, 0.17441565690585864`, 0.5462783929688207, 2.3317647878759336`, {2.942834779885226, {$CellContext`\[Eta] -> 4.366658567431204}}, {1.3325286317184284`, {$CellContext`\[Eta] -> 6.222589320638581}}, 0.5935706560176753, 0.7491237452124379, {1100., 1600., 2100.}, 0.051}, {0.69568032679467, 0., 0., 0.5662516071639915, 3.4112554094956615`, {5.283912428993512, {$CellContext`\[Eta] -> 1.640384230594216}}, {0.013659899961112387`, {$CellContext`\[Eta] -> 0.}}, 0.868364220004646, 1.3450650696525164`, {1100., 1600., 2100.}, 0.051}, {0.69568032679467, 0.25, 0.12903687585656792`, 0.5350978543793478, 4.039337344927305, {6.334636221370707, {$CellContext`\[Eta] -> 4.636554161405796}}, {0.10380615971027986`, {$CellContext`\[Eta] -> 3.1166882186274414`}}, 1.0282478447962422`, 1.6125357913897793`, {1100., 1600., 2100.}, 0.051}}]],*)
(*NumberForm[#, {10, 4}]& ]\)*)


(* ::Text:: *)
(*stop necessary calculations*)


(* ::Subsubtitle::Closed:: *)
(*prove 1*)


(* ::Input:: *)
(*(*grids[min_,max_,step_:1]:=Table[If[EvenQ[i],{i,Red},{i,Blue}],{i,Ceiling[min],Floor[max],step}]*)*)
(*Print[Show[allTheRingImages,*)
(*PlotRange->All,*)
(*Frame->True,GridLines->{grids[-150,+150,10],grids[0,400,5]},*)
(*(*AxesOrigin->{0,0,0},*)*)
(*ImageSize->Large]]*)


(* ::Input:: *)
(*allPhotonHits3D1=ReadRays[analyzedSystem,RayEnd,onTheFS][[All,1]];*)
(*allPhotonHits3D2=ReadRays[analyzedSystem,RayEnd,onTheFS][[All,2]];*)
(*allPhotonHits3D3=ReadRays[analyzedSystem,RayEnd,onTheFS][[All,3]];*)
(*virtualFS={};*)
(*Do[*)
(*AppendTo[virtualFS,*)
(*reflectNew[   allPhotonHits3D1[[i]],allPhotonHits3D2[[i]]    ,dirVect[zTheReflPlanMin,xTheReflPlanMin,zTheReflPlanMax,xTheReflPlanMax],zSecMir,xSecMir]]*)
(*,{i,1,Length@allPhotonHits3D1}];*)
(*MinMax[Transpose[virtualFS][[2]]]*)
(*Histogram[Transpose[virtualFS][[1]],100]*)
(*Histogram[Transpose[virtualFS][[2]],100]*)


(* ::Input:: *)
(*ord=1;*)
(*{theX,theY}=Series[{result[[1]],result[[2]]}/.\[DoubleStruckP]\[DoubleStruckB]^2-> thePhoB2,{pq0x,0,ord},{pq0y,0,ord},{\[Theta],0,ord}]//Normal//FullSimplify;*)
(*{theX,theY}//Column*)


(* ::Input:: *)
(*max=1;*)
(*Flatten[Table[{k1,k2,k3},{k1,0,max},{k2,0,max-k1},{k3,0,max-k1-k2}],2]*)


(* ::Input:: *)
(*max=3;*)
(*list=Flatten[Table[{k1,k2,k3},{k1,0,max},{k2,0,max-k1},{k3,0,max-k1-k2}],2];*)
(*list=SortBy[list,Total,NumericalOrder]*)
(*Transpose[{list,Map[SeriesCoefficient[{theX,theY},{pq0x,0,#[[1]]},{pq0y,0,#[[2]]},{\[Theta],0,#[[3]]}]&,list]}]//TableForm*)


(* ::Input:: *)
(*With[{n=1},*)
(*f[pq0x_,pq0y_,\[Theta]_]={result[[1]],result[[2]]}/.\[DoubleStruckP]\[DoubleStruckB]^2-> thePhoB2/.\[Theta]->\[Theta]+\[Theta]0;*)
(*fTaylor[pq0x_,pq0y_,\[Theta]_]=Normal[Series[Apply[f,{pq0x,pq0y,\[Theta]} t],{t,0,n}]]/. t->1//FullSimplify;*)
(*{theX,theY}=fTaylor[pq0x,pq0y,\[Theta]];*)
(*];*)
(*Print[{theX,theY}/.pq0z->\[Zeta]//FullSimplify//TableForm];*)


(* ::Input:: *)
(*Print[{theX,theY}/.ruleParaxFocus//FullSimplify//TableForm];*)
(*Print[{theX,theY}/.pq0z->\[Zeta]//FullSimplify//TableForm];*)
(*Print[{theX,theY}/.ruleParaxFocus/.pq0z->\[Zeta]//FullSimplify//TableForm];*)


(* ::Input:: *)
(*(**)
(*With[{n=3},*)
(*f[pq0x_,pq0y_,\[Theta]_]={result[[1]],result[[2]]}/.\[DoubleStruckP]\[DoubleStruckB]^2-> thePhoB2/.\[Theta]->\[Theta]+\[Theta]0;*)
(*fTaylor[pq0x_,pq0y_,\[Theta]_]=Normal[Series[Apply[f,{pq0x,pq0y,\[Theta]} t],{t,0,n}]]/. t->1//FullSimplify;*)
(*{theX,theY}=fTaylor[pq0x,pq0y,\[Theta]];*)
(*];*)
(*Print[{theX,theY}/.ruleParaxFocus//FullSimplify//TableForm];*)
(*Print[Variables[%]];*)
(*Print[{theX,theY}/.ruleParaxFocus/.pq0z->\[Zeta]//FullSimplify//TableForm];*)
(**)*)


(* ::Input:: *)
(*dirThePho*)
(*unit=Normalize[{dirX,dirY,dirZ}]*)
(*FullSimplify[ToSphericalCoordinates[unit],Assumptions->{dirZ>0,dirX\[Element]Reals,dirY\[Element]Reals}]*)
(*{theta,phi}={%[[2]],%[[3]]}*)
(*FullSimplify[Cos[ArcCot[dirZ/Sqrt[dirX^2+dirY^2]]]-Cos[ArcCos[dirZ/Sqrt[dirZ^2+dirX^2+dirY^2]]],Assumptions->{dirZ>0,dirX\[Element]Reals,dirY\[Element]Reals}]*)


(* ::Input:: *)
(*ParametricPlot[{fTaylor[pq0x,pq0y,\[Theta]][[1]],fTaylor[pq0x,pq0y,\[Theta]][[2]]}/.ruleParaxFocus/.\[Theta]->0Degree/.\[Theta]0->45Degree/.pq0x->0/.pq0z->r/2/.r->3650,{pq0y,00,00+50},{\[Phi],0,2\[Pi]},PlotRange->All]*)


(* ::Input:: *)
(*dirThePho*)
(*TableForm[result//.{dirThePho[[1]]->dirThePhoX,dirThePho[[2]]->dirThePhoY,dirThePho[[3]]->dirThePhoZ}//.ruleTrig]*)


(* ::Input:: *)
(*\[DoubleStruckP]\[DoubleStruckB]2=\[DoubleStruckP]\[DoubleStruckB]^2/.\[DoubleStruckP]\[DoubleStruckB]^2-> thePhoB2//Expand*)
(*FullSimplify[\[DoubleStruckP]\[DoubleStruckB]2]*)


(* ::Input:: *)
(*(* Develop Sqrt@\[DoubleStruckP]\[DoubleStruckB]2 around {0,0,f} *)*)
(*(* But pq0x,pq0y,pq0z are not independent? *)*)
(*Print[" Sqrt@\[DoubleStruckP]\[DoubleStruckB]2 = ",Sqrt@\[DoubleStruckP]\[DoubleStruckB]2];*)


(* ::Input:: *)
(*(**)*)
(*ord=1;*)
(*(**)
(*Series[Sqrt@\[DoubleStruckP]\[DoubleStruckB]2,{pq0x,0,ord},{pq0y,0,ord},{pq0z,f,ord}]//Normal;*)
(*\[DoubleStruckP]\[DoubleStruckB]FirstA=FullSimplify[%,Assumptions->{pq0z>0,f>0}](* order >= 1 ! *)*)
(**)*)
(*taylor[Sqrt@\[DoubleStruckP]\[DoubleStruckB]2/.pq0z->pq0z+f,pq0,ord]//Normal;*)
(*\[DoubleStruckP]\[DoubleStruckB]FirstB=FullSimplify[%,Assumptions->{pq0z>0,f>0}];(* order == 1 ! *)*)
(*FullSimplify[\[DoubleStruckP]\[DoubleStruckB]FirstB,Assumptions->Join[$Assumptions,{pq0z>0,f>0}]]*)


(* ::Input:: *)
(*(**)*)
(*ord=2;*)
(*(**)
(*Series[Sqrt@\[DoubleStruckP]\[DoubleStruckB]2,{pq0x,0,ord},{pq0y,0,ord},{pq0z,f,ord}]//Normal;*)
(*\[DoubleStruckP]\[DoubleStruckB]SecndA=FullSimplify[%,Assumptions->{pq0z>0,f>0}](* order >= 2 ! *)*)
(**)*)
(*taylor[Sqrt@\[DoubleStruckP]\[DoubleStruckB]2/.pq0z->pq0z+f,pq0,ord]//Normal;*)
(*\[DoubleStruckP]\[DoubleStruckB]SecndB=FullSimplify[%,Assumptions->{pq0z>0,f>0}];(* order == 2 ! *)*)
(*FullSimplify[\[DoubleStruckP]\[DoubleStruckB]SecndB,Assumptions->Join[$Assumptions,{pq0z>0,f>0}]]*)


(* ::Input:: *)
(*(**)*)
(*ord=3;*)
(*(**)
(*Series[Sqrt@\[DoubleStruckP]\[DoubleStruckB]2,{pq0x,0,ord},{pq0y,0,ord},{pq0z,f,ord}]//Normal;*)
(*\[DoubleStruckP]\[DoubleStruckB]ThirdA=FullSimplify[%,Assumptions->{pq0z>0,f>0}](* order >= 3 ! *)*)
(**)*)
(*taylor[Sqrt@\[DoubleStruckP]\[DoubleStruckB]2/.pq0z->pq0z+f,pq0,ord]//Normal;*)
(*\[DoubleStruckP]\[DoubleStruckB]ThirdB=FullSimplify[%,Assumptions->{pq0z>0,f>0}];(* order == 3 ! *)*)
(*FullSimplify[\[DoubleStruckP]\[DoubleStruckB]ThirdB,Assumptions->Join[$Assumptions,{pq0z>0,f>0}]]*)


(* ::Input:: *)
(*(* pho parallel to the axis *)*)
(*resultThetaZero=result/.\[DoubleStruckP]\[DoubleStruckB]->Sqrt[calcPhoB2]/.\[Theta]->0//FullSimplify*)
(*result/.\[DoubleStruckP]\[DoubleStruckB]->Sqrt[calcPhoB2]/.pq0x->0/.pq0y->0/.pq0z->\[Zeta]*)
(*ord=1;*)
(*Normal[Series[resultThetaZero,{pq0x,0,ord},{pq0y,0,ord}]]*)
(*ord=2;*)
(*Normal[Series[resultThetaZero,{pq0x,0,ord},{pq0y,0,ord}]]*)
(*ord=3;*)
(*Map[Collect[Normal[Series[resultThetaZero,{pq0x,0,ord},{pq0y,0,ord}]],#,Factor]&,{pq0x,pq0y}]//TableForm*)


(* ::Input:: *)
(*ord=1;*)
(*{theX,theY}=Series[result[[1;;2]]/.\[DoubleStruckP]\[DoubleStruckB]^2->thePhoB2/.pq0z->f/.ruleParaxFocus,{pq0x,0,ord},{pq0y,0,ord},{\[Theta],0.5,ord}]//Normal//FullSimplify;*)


(* ::Input:: *)
(*ord=1;*)
(*{theX,theY}=Series[result[[1;;2]]/.\[Theta]->\[Theta]+\[Theta]0/.\[DoubleStruckP]\[DoubleStruckB]^2->thePhoB2/.pq0z->f/.ruleParaxFocus,{pq0x,0,ord},{pq0y,0,ord},{\[Theta],\[Theta]0,ord}]//Normal//FullSimplify;*)


(* ::Input:: *)
(*taylor[result[[1]]/.\[Theta]->\[Theta]+\[Theta]0/.\[DoubleStruckP]\[DoubleStruckB]^2->thePhoB2/.pq0z->f/.ruleParaxFocus,{pq0x,pq0y,\[Theta]},ord]//Normal//FullSimplify*)


(* ::Input:: *)
(*calcPhoB2*)
(*gradCalcPhoB2=D[calcPhoB2,{pq0}]//.ruleTrig//FullSimplify*)
(*aaa=Dot[gradCalcPhoB2,{dpq0x,dpq0y,dpq0z}]//.ruleTrig//FullSimplify*)
(*Reduce[aaa==0,dpq0z,Reals]*)


(* ::Input:: *)
(*\[DoubleStruckP]\[DoubleStruckB]^2/.\[DoubleStruckP]\[DoubleStruckB]->Sqrt[calcPhoB2]//.toChrRule//FullSimplify*)


(* ::Input:: *)
(*\[DoubleStruckP]\[DoubleStruckB]^2/.\[DoubleStruckP]\[DoubleStruckB]->Sqrt[calcPhoB2]//.toChrRule/.pq0z->\[Zeta]/.\[CapitalTheta]->0//FullSimplify*)


(* ::Input:: *)
(*(* Should develop also \[DoubleStruckP]\[DoubleStruckB] inside result ... *)*)
(*(* LONG *)*)
(*(*\[DoubleStruckP]\[DoubleStruckB]save=\[DoubleStruckP]\[DoubleStruckB]/.\[DoubleStruckP]\[DoubleStruckB]->Sqrt[calcPhoB2]//.toChrRule(*/.pq0z->\[Zeta]*)/.ruleTrig//FullSimplify*)*)


(* ::Input:: *)
(*(* Should develop also \[DoubleStruckP]\[DoubleStruckB] inside result ... *)*)
(*\[DoubleStruckP]\[DoubleStruckB]save=\[DoubleStruckP]\[DoubleStruckB]/.\[DoubleStruckP]\[DoubleStruckB]->Sqrt[calcPhoB2]//.toChrRule/.pq0z->\[Zeta]/.\[CapitalTheta]->0/.ruleTrig//. \[Eta]->\[Alpha]+\[CapitalPhi]//FullSimplify*)


(* ::Input:: *)
(*(* Should develop also \[DoubleStruckP]\[DoubleStruckB] inside result ... *)*)
(*(* develop \[DoubleStruckP]\[DoubleStruckB] to order ord, replace in result and develop result to order less than ord .... *)*)
(*(* Try with both \[CapitalPhi]->0 and \[CapitalPhi]->\[Pi]/2: they should be interchangeable if pq0x \[NotEqual] 0 and pq0y \[NotEqual] 0 *)*)
(*(* pq0z=0 is fundamental to get xy symmetrical solutions !!! *)*)
(*(* How to use pq0z=0 for photons emitted randomly? generate it an then reconstuct the pq0 such that pq0z=0? !!! *)*)
(*theResult=result//.toChrRule//.pq0z->\[Zeta]/.\[CapitalPhi]->0/.ruleTrig//FullSimplify*)
(*TableForm@theResult*)
(*ord=1;*)
(*theResultDev=Normal[blob[Series[theResult,{\[Gamma],0,ord}]]]//FullSimplify;*)
(*theResultDev//TableForm*)
(*Integrate[theResultDev[[1]],{\[Eta],0,2\[Pi]}]/(2\[Pi])//FullSimplify*)
(*Integrate[theResultDev[[2]],{\[Eta],0,2\[Pi]}]/(2\[Pi])//FullSimplify*)


(* ::Input:: *)
(*resultFunc[pq0x_,pq0y_]=result/.toChrRule/.pq0z->\[Zeta]/.ruleTrig//FullSimplify*)


(* ::Input:: *)
(*(resultFunc[pq0y,pq0x][[1]]-resultFunc[pq0x,pq0y][[2]])/.\[Theta]->0//FullSimplify*)


(* ::Input::"Tags"-><|"UnexpectedLetterlikeCharacter" -> <||>|>:: *)
(*Reduce`FreeVariables[result]*)
(*(**)*)
(*result/.ruleParaxFocus/.\[DoubleStruckP]\[DoubleStruckB]^2->thePhoB2/.pq0z->\[Zeta]/.toChrRule;*)
(*DeleteDuplicates@Cases[%,_Symbol,Infinity]*)
(*result[[1]]/.ruleParaxFocus/.\[DoubleStruckP]\[DoubleStruckB]^2->thePhoB2/.pq0z->\[Zeta]/.toChrRule;*)
(*DeleteDuplicates@Cases[%,_Symbol,Infinity]*)
(*result[[1]]/.ruleParaxFocus/.\[DoubleStruckP]\[DoubleStruckB]^2->thePhoB2/.pq0z->\[Zeta]/.toChrRule;*)
(*DeleteDuplicates@Cases[%,_Symbol,Infinity]*)
(*(**)*)
(*ord=0;*)
(*Normal[Series[result[[1]]/.ruleParaxFocus//.\[DoubleStruckP]\[DoubleStruckB]^2->thePhoB2/.pq0z->\[Zeta]/.toChrRule,{\[CapitalTheta],0,ord},{pq0x,0,ord},{pq0y,0,ord}]]//.ruleTrig*)
(*Normal[Series[result[[2]]/.ruleParaxFocus//.\[DoubleStruckP]\[DoubleStruckB]^2->thePhoB2/.pq0z->\[Zeta]/.toChrRule,{\[CapitalTheta],0,ord},{pq0x,0,ord},{pq0y,0,ord}]]//.ruleTrig*)
(*(**)*)


(* ::Input:: *)
(*ord=1;*)
(*Normal[Series[blob[result[[1]]/.ruleParaxFocus//.\[DoubleStruckP]\[DoubleStruckB]^2->thePhoB2/.toChrRule/.pq0z->\[Zeta]/.ruleTrig],{\[CapitalTheta],0,ord},{pq0x,0,ord},{pq0y,0,ord}]]*)


(* ::Input:: *)
(*Normal[Series[result[[2]]/.ruleParaxFocus//.\[DoubleStruckP]\[DoubleStruckB]^2->thePhoB2/.toChrRule/.pq0z->\[Zeta],{\[CapitalTheta],0,ord},{pq0x,0,ord},{pq0y,0,ord}]]//.ruleTrig//Simplify*)
(**)


(* ::Input:: *)
(*results=result/.\[DoubleStruckP]\[DoubleStruckB]->Sqrt[thePhoB2]/.pq0z ->0/.\[Theta]->0.35/.\[Phi]->0//.ruleTrig;*)
(*ParametricPlot[*)
(*Evaluate[Table[{results[[1]],results[[2]]}/.ruleParaxFocus/.r->3650,{pq0x,-2000,+2000,200}]],{pq0y,-2000,+2000}*)
(*,AspectRatio->Automatic]*)


(* ::Input:: *)
(*ord=2;*)
(*resultFunc[pq0x_,pq0y_]=Part[Normal@Series[results,{pq0x ,0,ord},{pq0y ,0,ord}]/.ruleParaxFocus/.r->3650,1;;2]*)
(*pnts=Flatten[Table[ {ipq0x,ipq0y},{ipq0x,-1000,+1000,40},{ipq0y,-1000,+1000,40} ],1];*)
(*pntsList=Transpose[pnts];*)
(*Graphics[Point[Thread[resultFunc[pntsList[[1]],pntsList[[2]]]]]]*)


(* ::Input:: *)
(*resultx=Normal[Series[result[[1]]/.pq0z->\[Zeta]/.ruleParaxFocus,{\[Theta],0,ord}]]//Simplify*)


(* ::Input:: *)
(*resultxTestQ0y=Collect[resultx,\[Sqrt](r^2-\[DoubleStruckP]\[DoubleStruckB]^2)]/.pq0x->0*)
(*resultxTestQ0x=Collect[resultx,\[Sqrt](r^2-\[DoubleStruckP]\[DoubleStruckB]^2)]/.pq0y->0*)


(* ::Input:: *)
(*resulty=Normal[Series[result[[2]]/.pq0z->\[Zeta]/.ruleParaxFocus,{\[Theta],0,ord}]]//Simplify*)


(* ::Input:: *)
(*resultyTestQ0y=Collect[resulty,\[Sqrt](r^2-\[DoubleStruckP]\[DoubleStruckB]^2)]/.pq0x->0*)
(*resultyTestQ0x=Collect[resulty,\[Sqrt](r^2-\[DoubleStruckP]\[DoubleStruckB]^2)]/.pq0y->0*)


(* ::Input:: *)
(*Series[blob[resultxTestQ0y//.\[DoubleStruckP]\[DoubleStruckB]->Abs@pq0y//.\[DoubleStruckP]\[DoubleStruckB]^2->pq0y^2],{pq0y,0,ord}];*)
(*theX=Normal@%*)
(*Series[blob[resultyTestQ0y//.\[DoubleStruckP]\[DoubleStruckB]->Abs@pq0y//.\[DoubleStruckP]\[DoubleStruckB]^2->pq0y^2],{pq0y,0,ord}];*)
(*theY=Normal@%*)
(*ParametricPlot[{theX,theY}/.ruleParaxFocus/.r->3650/.\[Theta]->0.05,{\[Phi],0,2\[Pi]},{pq0y,0,1000},AspectRatio->Automatic]*)


(* ::Input:: *)
(*ParametricPlot[Evaluate[Table[{theX,theY}/.ruleParaxFocus/.r->3650/.\[Theta]->0.05,{pq0y,0,2000,400}]],{\[Phi],0,2\[Pi]},AspectRatio->Automatic]*)


(* ::Input:: *)
(*Series[blob[resultxTestQ0x//.\[DoubleStruckP]\[DoubleStruckB]->Abs@pq0x//.\[DoubleStruckP]\[DoubleStruckB]^2->pq0x^2],{pq0x,0,ord}];*)
(*theX=Normal@%*)
(*Series[blob[resultyTestQ0x//.\[DoubleStruckP]\[DoubleStruckB]->Abs@pq0x//.\[DoubleStruckP]\[DoubleStruckB]^2->pq0x^2],{pq0x,0,ord}];*)
(*theY=Normal@%*)
(*ParametricPlot[{theX,theY}/.ruleParaxFocus/.r->3650/.\[Theta]->0.05,{\[Phi],0,2\[Pi]},{pq0x,0,1000},AspectRatio->Automatic]*)


(* ::Input:: *)
(*ParametricPlot[Evaluate[Table[{theX,theY}/.ruleParaxFocus/.r->3650/.\[Theta]->0.25,{pq0x,0,2000,400}]],{\[Phi],0,2\[Pi]},AspectRatio->Automatic]*)


(* ::Input:: *)
(*resultx/.\[DoubleStruckP]\[DoubleStruckB]->( thePhoB2/.pq0z->\[Zeta])*)


(* ::Input:: *)
(*resultxTest=Collect[resultx,\[Sqrt](r^2-\[DoubleStruckP]\[DoubleStruckB]^2)]/.\[DoubleStruckP]\[DoubleStruckB]->( thePhoB2/.pq0z->\[Zeta])*)
(*resultyTest=Collect[resulty,\[Sqrt](r^2-\[DoubleStruckP]\[DoubleStruckB]^2)]/.\[DoubleStruckP]\[DoubleStruckB]->( thePhoB2/.pq0z->\[Zeta])*)
(*Series[resultxTest,{pq0x,0,ord},{pq0y,0,ord}];*)
(*theX=Normal@%*)
(*Series[resultyTest,{pq0x,0,ord},{pq0y,0,ord}];*)
(*theY=Normal@%*)
(*ParametricPlot[{theX,theY}/.ruleParaxFocus/.r->3650/.\[Theta]->0.05,{\[Phi],0,2\[Pi]},{pq0y,0,1000},AspectRatio->Automatic]*)


(* ::Input:: *)
(*\[DoubleStruckP]\[DoubleStruckB]->( thePhoB2/.pq0z->\[Zeta])*)


(* ::Input:: *)
(**)
(*results=Normal[Series[result/.\[DoubleStruckP]\[DoubleStruckB]->(theB/.pq0z->\[Zeta])/.pq0z->\[Zeta],{\[Theta],0,ord},{pq0x,0,ord},{pq0y,0,ord}]]//Simplify*)
(*results[[1]]//Expand*)
(*results[[2]]//Expand*)
(*results=Normal[Series[result/.\[DoubleStruckP]\[DoubleStruckB]->(theB/.pq0z->\[Zeta])/.pq0z->\[Zeta],{\[Theta],0,ord},{pq0x,0,ord},{pq0y,0,ord}]]/.ruleParaxFocus//Simplify*)


(* ::Input:: *)
(**)
(*results=Normal[Series[result/.\[DoubleStruckP]\[DoubleStruckB]->(theB/.pq0z->\[Zeta])/.pq0z->\[Zeta],{\[Theta],0,ord},{pq0x,0,ord},{pq0y,0,ord}]]//Simplify*)
(*results=Normal[Series[result/.\[DoubleStruckP]\[DoubleStruckB]->(theB/.pq0z->\[Zeta])/.pq0z->\[Zeta],{\[Theta],0,ord},{pq0x,0,ord},{pq0y,0,ord}]]/.ruleParaxFocus//Simplify*)


(* ::Input:: *)
(*rewrite[result]*)


(* ::Input:: *)
(*ppp=blob[result/.pq0x->0/.pq0y->\[DoubleStruckP]\[DoubleStruckB]/.pq0z->\[Zeta]/.ruleParaxFocus/.r->1000/.\[Theta]->.0/.\[Phi]->.1]*)
(*Plot[ppp[[2]],{\[DoubleStruckP]\[DoubleStruckB],0,100},PlotRange->All]*)


(* ::Input:: *)
(*ppp=blob[result/.pq0x->3\[DoubleStruckP]\[DoubleStruckB]/.pq0y->\[DoubleStruckP]\[DoubleStruckB]/.pq0z->\[Zeta]/.ruleParaxFocus/.r->3650/.\[Theta]->0.7];*)
(*ParametricPlot[  Evaluate[  Table[  {ppp[[1]],ppp[[2]]} , {\[DoubleStruckP]\[DoubleStruckB],0,500  ,50}  ]  ] ,  {\[Phi],0,2\[Pi]} ]*)


(* ::Input:: *)
(*(* result does not depend on t... *)*)
(*g=result[[1]]//.\[DoubleStruckP]\[DoubleStruckB]^2->thePhoB2/.pq0x->thePhoRaw[t][[1]]/.pq0y->thePhoRaw[t][[2]]/.pq0z->thePhoRaw[t][[3]];*)
(*Coefficient[g,t]//FullSimplify*)
(*D[g,t]//FullSimplify*)
(*g=result[[2]]//.\[DoubleStruckP]\[DoubleStruckB]^2->thePhoB2/.pq0x->thePhoRaw[t][[1]]/.pq0y->thePhoRaw[t][[2]]/.pq0z->thePhoRaw[t][[3]];*)
(*Coefficient[g,t]//FullSimplify*)
(*D[g,t]//FullSimplify*)


(* ::Input:: *)
(**)
(*(* thePhoB2 does not depend on t... *)*)
(*g=thePhoB2/.pq0x->thePhoRaw[t][[1]]/.pq0y->thePhoRaw[t][[2]]/.pq0z->thePhoRaw[t][[3]]//Expand*)
(*Coefficient[g,t]*)
(*D[g,t]//FullSimplify*)


(* ::Subsubtitle::Closed:: *)
(*prove 2*)


(* ::Input:: *)
(*Column[theChr00[w]/.\[Tau]->1000/.\[Gamma]->0.5/.\[Eta]->0/.\[CapitalPhi]->\[Pi]/6/.\[CapitalTheta]->30Degree/.tq0x->BCOPnt[[1]]/.tq0y->BCOPnt[[2]]/.tq0z->BCOPnt[[3]]]*)


(* ::Input:: *)
(*pl1=ParametricPlot3D[Evaluate[Table[{*)
(*theChr00[w]/.\[Tau]->1/.\[Gamma]->0.05/.\[CapitalPhi]->\[Pi]/6/.\[CapitalTheta]->0Degree/.tq0x->BCOPnt[[1]]/.tq0y->BCOPnt[[2]]/.tq0z->BCOPnt[[3]]*)
(*},{\[Eta],0,2\[Pi],\[Pi]/6}]]*)
(*,{w,0,3000},PlotRange->{{-1000,+1000},{-1000,+1000},{0,5000}},ViewPoint->{Back,Left}*)
(*];*)
(*pl2=ParametricPlot3D[Evaluate[Table[{*)
(*theChr00[w]/.\[Tau]->1/.\[Gamma]->0.05/.\[CapitalPhi]->\[Pi]/6/.\[CapitalTheta]->20Degree/.tq0x->BCOPnt[[1]]/.tq0y->BCOPnt[[2]]/.tq0z->BCOPnt[[3]]*)
(*},{\[Eta],0,2\[Pi],\[Pi]/6}]]*)
(*,{w,0,3000},PlotRange->{{-1000,+1000},{-1000,+1000},{0,5000}},ViewPoint->{Back,Left}*)
(*];*)
(*pl3=ParametricPlot3D[Evaluate[Table[{*)
(*theChr00[w]/.\[Tau]->1/.\[Gamma]->0.5/.\[CapitalPhi]->\[Pi]/6/.\[CapitalTheta]->10Degree/.tq0x->BCOPnt[[1]]/.tq0y->BCOPnt[[2]]/.tq0z->BCOPnt[[3]]*)
(*},{\[Eta],0,2\[Pi],4\[Pi]/6}]]*)
(*,{w,0,3000},PlotRange->{{-1000,+1000},{-1000,+1000},{0,5000}},ViewPoint->{Back,Left}*)
(*];*)
(*pl4=ParametricPlot3D[Evaluate[Table[{*)
(*theChr00[w]/.\[Tau]->1000/.\[Gamma]->0.5/.\[CapitalPhi]->\[Pi]/6/.\[CapitalTheta]->20Degree/.tq0x->BCOPnt[[1]]/.tq0y->BCOPnt[[2]]/.tq0z->BCOPnt[[3]]*)
(*},{\[Eta],0,2\[Pi],4\[Pi]/6}]]*)
(*,{w,0,3300},PlotRange->{{-1000,+1000},{-1000,+1000},{0,5000}},ViewPoint->{Back,Left}*)
(*];*)
(*pl5=ParametricPlot3D[Evaluate[Table[{*)
(*theChr00[w]/.\[Tau]->2000/.\[Gamma]->0.5/.\[CapitalPhi]->\[Pi]/6/.\[CapitalTheta]->30Degree/.tq0x->BCOPnt[[1]]/.tq0y->BCOPnt[[2]]/.tq0z->BCOPnt[[3]]*)
(*},{\[Eta],0,2\[Pi],4\[Pi]/6}]]*)
(*,{w,0,3300},PlotRange->{{-1000,+1000},{-1000,+1000},{0,5000}},ViewPoint->{Back,Left}*)
(*];*)
(*Show[pl3,pl4,pl5,Graphics3D[Point[BCOPnt]],ViewPoint->{Back,Left}]*)


(* ::Input:: *)
(*theResult=result[[1]]//.\[DoubleStruckP]\[DoubleStruckB]->Sqrt[calcPhoB2]//.toChrRule/.pq0x->\[Rho] Cos[\[Tau]]/.pq0y->\[Rho] Sin[\[Tau]]/.\[Eta]->\[CapitalPhi]+\[Delta]/.ruleTrig//FullSimplify*)
(*Variables[%]*)


(* ::Input:: *)
(*Cos[\[CapitalTheta]]^2 Cos[\[Delta]+\[CapitalPhi]]^2 Sin[\[Gamma]]^2-2 Cos[\[Gamma]] Cos[\[CapitalTheta]] Cos[\[Delta]+\[CapitalPhi]] Sin[\[Gamma]] Sin[\[CapitalTheta]]+Cos[\[Gamma]]^2 Sin[\[CapitalTheta]]^2+(Cos[\[Gamma]] Cos[\[CapitalTheta]]+Cos[\[Delta]+\[CapitalPhi]] Sin[\[Gamma]] Sin[\[CapitalTheta]])^2+Sin[\[Gamma]]^2 Sin[\[Delta]+\[CapitalPhi]]^2/.ruleTrig//FullSimplify*)


(* ::Chapter:: *)
(*OTHER SERIOUS STUDIES*)


(* ::Subtitle::Closed:: *)
(*Meridional Ray with arbitrary FS - full analytic solution - OK!!!*)


(* ::Subsubtitle::Closed:: *)
(*INIT*)


(* ::Input:: *)
(*(**************************************************************************************************)*)
(*(* z left-to-right *)*)
(*(* y up *)*)
(*(* x enters *)*)
(*(* Here: 2D with x=0 *)*)
(*(* use: h>=0 always possible; try to patch the result at the end *)*)
(*(* if alpha is general, can refer to the normal to the focal plane; only their difference counts *)*)
(*(* Given any ray: move to the meridional plane of the ray *)*)
(*(* Can generate the Cherenkov ring, but need changing the focal plane *)*)
(*(* While changing the focal plane you need to use local 2d coordinates on the focal plane!!! *)*)
(*(**************************************************************************************************)*)
(*Clear[r,\[Alpha],b,h,j,\[DoubleStruckCapitalH],\[DoubleStruckCapitalJ],\[DoubleStruckCapitalJ]1,\[DoubleStruckCapitalJ]1,\[DoubleStruckCapitalJ]2,\[DoubleStruckCapitalJ]3,H,J,L,s,t];*)
(*xc=0;yc=0;zc=0;*)
(*ax=1;ay=1;az=1;*)
(*(* Reset assumptions and rewrite assumptions for RICH *)*)
(*$Assumptions=True;*)
(*$Assumptions={*)
(*Element[(r|\[Alpha]|b|h|j|\[DoubleStruckCapitalH]|\[DoubleStruckCapitalJ]|\[DoubleStruckCapitalJ]1|\[DoubleStruckCapitalJ]2|\[DoubleStruckCapitalJ]3|H|J|s|t),Reals],*)
(*-\[Pi]/2<\[Alpha]<+\[Pi]/2,(* this means that \[Alpha] and Sin[\[Alpha]] are one-to-one !!! *)*)
(*0<=h<+r,*)
(*h Cos[\[Alpha]]<r, (* scalar impact parameter less than r *)*)
(*\[DoubleStruckCapitalH]>0,\[DoubleStruckCapitalJ]>0,\[DoubleStruckCapitalJ]1>0,\[DoubleStruckCapitalJ]2>0,\[DoubleStruckCapitalJ]3>0,*)
(*\[DoubleStruckCapitalH]<r,\[DoubleStruckCapitalJ]<r,*)
(*HH>0,JJ>0,JJ1>0,JJ2>0,JJ3>0,*)
(*f>0,f<r,*)
(*r>0*)
(*};*)
(*ruleTrig={Cos[x_]^2+Sin[x_]^2->1,(y_)Cos[x_]^2+(y_)Sin[x_]^2->y};*)
(*(**)*)
(*(*\[Alpha]=0;*)*)
(*\[Beta]:=(\[Pi]/2+\[Alpha]);*)
(*\[Gamma]:=+ArcCos@Abs[Dot[dirNormal,dirTheRay]];(* dont use 0,1 for dirNormal dirTheRay *)*)
(*(**)*)


(* ::Input:: *)
(*(* Auxiliary functions *)*)
(*(**************************************************************************************************)*)
(*(* NOTE CAREFULLY: h \[DoubleStruckCapitalH] \[Alpha] are not independent each other!!! However it simplifies formulas!!! Keep in mind, for instance, to Taylorize  *)*)
(*(* I am ignoring algebraic conditions.... to be checked.... *)*)
(*(**************************************************************************************************)*)
(*(**)*)
(*Simplify[-h^2+r^2+h^2 (1-Cos[\[Alpha]]^2)](* J1 squared distance between periaxis and pntOnMir *)*)
(*Clear[theK,H,J,L,HH,JJ,JJ1]*)
(*\[DoubleStruckCapitalH][\[Alpha]_]=-h Sin[\[Alpha]]+\[Sqrt](-h^2+r^2+h^2 Sin[\[Alpha]]^2);*)
(*\[DoubleStruckCapitalJ]1[\[Alpha]_]=\[Sqrt](-h^2+r^2+h^2 Sin[\[Alpha]]^2);*)
(*\[DoubleStruckCapitalJ]2[\[Alpha]_]=\[Sqrt](-h^2+2 r^2-h^2 Cos[2 \[Alpha]])/\[Sqrt]2;*)
(*\[DoubleStruckCapitalJ]3[\[Alpha]_]=\[Sqrt](r^2-h^2 Cos[\[Alpha]]^2);*)
(*(* checks *)*)
(*theH=-h Sin[\[Alpha]]+\[Sqrt](-h^2+r^2+h^2 Sin[\[Alpha]]^2);*)
(*sol=Solve[theK^2 (Cos[\[Alpha]])^2+(h+theK(Sin[\[Alpha]]))^2-r^2==0,theK,Reals];*)
(*theK=theK/.Last@sol;*)
(*theK=FullSimplify[theK//.ruleTrig,r>h];*)
(*theK-theH//FullSimplify*)
(*Clear[theK]*)
(*\[DoubleStruckCapitalJ]1[\[Alpha]]-\[DoubleStruckCapitalJ]2[\[Alpha]]//FullSimplify*)
(*\[DoubleStruckCapitalJ]2[\[Alpha]]-\[DoubleStruckCapitalJ]3[\[Alpha]]//FullSimplify*)
(*\[DoubleStruckCapitalJ]3[\[Alpha]]-\[DoubleStruckCapitalJ]1[\[Alpha]]//FullSimplify*)
(*\[DoubleStruckCapitalJ][\[Alpha]]=\[DoubleStruckCapitalJ]3[\[Alpha]];*)
(*(**)*)
(*(* JJ := |PR| *)*)
(*(* HH := |SR| *)*)
(*ruleCompact={*)
(*-h Sin[\[Alpha]]+\[Sqrt](-h^2+r^2+h^2 Sin[\[Alpha]]^2)->HH,*)
(*\[Sqrt](-h^2+2 r^2-h^2 Cos[2 \[Alpha]])/\[Sqrt]2->JJ,*)
(*\[Sqrt](-h^2+r^2+h^2 Sin[\[Alpha]]^2)->JJ,*)
(*\[Sqrt](r^2-h^2 Cos[\[Alpha]]^2)->JJ,*)
(*JJ-h Sin[\[Alpha]]->HH,*)
(*-h Sin[\[Alpha]]->HH-JJ,*)
(*Cos[\[Alpha]]^2->1-Sin[\[Alpha]]^2*)
(*};*)
(*ruleExpand={*)
(*HH->-h Sin[\[Alpha]]+Sqrt[-h^2+r^2+h^2 Sin[\[Alpha]]^2],*)
(*JJ->Sqrt[-h^2+2 r^2-h^2 Cos[2 \[Alpha]]]/Sqrt[2]*)
(*};*)


(* ::Input:: *)
(*Clear[x,y,z,\[Epsilon]]*)
(*(*shapeEq:=fpx*x+fpy*y+fpz*z-fpp/.\[Epsilon]->0;*)*)
(*shapeEq:=fpx*x+fpy*y+fpz*z-fpp;*)
(*(**)*)
(*fpx=Sin[\[Epsilon]];*)
(*fpy=0;*)
(*fpz=Cos[\[Epsilon]];*)
(*(**)*)
(*fpp=+f Cos[\[Epsilon]];*)
(*(**)*)
(*(*fpVec={fpx,fpy,fpz}*)*)
(*fpVec={fpx*Cos[\[Iota]],Sin[\[Iota]],fpz*Cos[\[Iota]]}*)
(*FullSimplify[Norm[fpVec],(\[Epsilon]|\[Iota])\[Element]Reals]*)
(*(**)*)
(*fpPnt={0,0,f}*)
(*(**)*)
(*shapeEq/.x->0/.y->0/.z->f*)
(*Print[" ============== shapeEq ==>> ",shapeEq];*)


(* ::Subsubtitle::Closed:: *)
(*theRay0 // standard parameterization*)


(* ::Input:: *)
(*p0={0,h,0};*)
(*dirTheRay={0,+Sin[\[Alpha]],+Cos[\[Alpha]]};*)
(*(*p0+t*dirTheRay*)*)
(*(*First@{p0+t*dirTheRay}*)*)
(*theRay0[t_]=blob[First@{p0+t*dirTheRay}](* why First ??? *)*)
(*Print[" ============== theRay0[t] = ",theRay0[t]];*)
(*(**)*)
(*Assuming[$Assumptions,vb=Simplify@distancePointToLine[{xc,yc,zc},{0,h,0},dirTheRay]];*)
(*Print[" ============== vb = ",vb]*)
(*Assuming[$Assumptions,Simplify@Norm[vb]];*)
(*(**)*)
(*Assuming[$Assumptions,theB=Simplify@calcVectImpaPar[{xc,yc,zc},p0,dirTheRay]];*)
(*Assuming[$Assumptions,thePeriAxis=Simplify[calcPeriCentPnt[{xc,yc,zc},{0,h,0},dirTheRay]]];*)
(*Print[" ============== calcVectImpaPar = ",theB];*)
(*Print[" ============== thePeriAxis = ",thePeriAxis];*)
(*Assuming[$Assumptions,Simplify@Norm[theB]];*)
(*Assuming[$Assumptions,Simplify@Norm[thePeriAxis]];*)
(*(**)*)


(* ::Section::Closed:: *)
(*calc1 - analytic ray-tracing to FS*)


(* ::Input:: *)
(*(* Intersect with mirror *)*)
(*Clear[sol1];*)
(*sol1=Solve[(theRay0[t][[1]]-xc)^2/ax^2+(theRay0[t][[2]]-yc)^2/ay^2+(theRay0[t][[3]]-zc)^2/az^2==r^2,{t},Reals];*)
(*Print[" # of sol1 = ",Length@sol1];*)
(*t1=t/.blob[Last@sol1]//.ruleCompact;*)
(*Print[" ============== t1 = ",t1];*)
(*(**)*)
(*pntOnMir0=blob[theRay0[t1]]//.ruleCompact;*)
(*Print[" ============== pntOnMir0 = ",pntOnMir0];*)
(*(**)*)
(*dirNormal=blob[Normalize[{xc,yc,zc}-pntOnMir0]]//.ruleCompact;*)
(*Print[" ============== dirNormal = ",dirNormal];*)
(*(**)*)
(*dirReflectedRay0=blob[reflect[dirTheRay,dirNormal]]//.ruleCompact;*)
(*Print[" ============== dirReflectedRay0 = ",dirReflectedRay0];*)
(*Print[" ============== Normalized dirReflectedRay0 = ",Simplify@Norm@dirReflectedRay0];*)
(*(**)*)
(*theReflectedRay0[t_]=blob[pntOnMir0-(t-t1)*dirReflectedRay0//.ruleCompact];*)
(*Print[" ============== theReflectedRay0[t] = ",theReflectedRay0[t]];*)
(*(**)*)
(*(* Intersect with FS *)*)
(*Clear[sol2];*)
(*sol2=intersectLineToPlane[fpVec,fpPnt,pntOnMir0,dirReflectedRay0];*)
(*Print[" ============== # of sol2 ",Length@Flatten@sol2 ];*)
(*t2=blob[First@sol2//.ruleCompact];*)
(*Print[" ============== t2 ",t2];*)
(*pEnd0=blob[Last@sol2//.ruleCompact];*)
(*Print[" ============== pEnd0 ",pEnd0];*)
(*pEnd0a=pEnd0;*)


(* ::Section::Closed:: *)
(*calc2 - analytic ray-tracing to FS*)


(* ::Input:: *)
(*(* alternative..... beware of conditions    *)*)


(* ::Input:: *)
(*(* Intersect with mirror *)*)
(*Clear[sol1];*)
(*sol1=Solve[(theRay0[t][[1]]-xc)^2/ax^2+(theRay0[t][[2]]-yc)^2/ay^2+(theRay0[t][[3]]-zc)^2/az^2==r^2,{t},Reals];*)
(*Print[" # of sol1 = ",Length@sol1];*)
(*t1=t/.blob[Last@sol1/.ruleCompact]/.ruleCompact;*)
(*Print[" ============== t1 = ",t1];*)
(*(**)*)
(*pntOnMir0=blob[theRay0[t1]/.ruleCompact];*)
(*Print[" ============== pntOnMir0 = ",pntOnMir0];*)
(*(**)*)
(*dirNormal=blob[Normalize[{xc,yc,zc}-pntOnMir0]/.ruleCompact];*)
(*Print[" ============== dirNormal  = ",dirNormal];*)
(*(**)*)
(*dirReflectedRay0=blob@reflect[dirTheRay,dirNormal];*)
(*Print[" ============== dirReflectedRay0  = ",dirReflectedRay0];*)
(*Print[" ============== dirReflectedRay0 norm = ",Simplify@Norm@dirReflectedRay0];*)
(*(**)*)
(*theReflectedRay0[t_]=blob[pntOnMir0-(t-t1)*dirReflectedRay0//.ruleCompact];*)
(*Print[" ============== theReflectedRay0[t] = ",theReflectedRay0[t]]*)
(*(**)*)
(*(* Intersect with FS *)*)
(*Clear[sol2];*)
(*sol2=intersectLineToPlane[fpVec,fpPnt,pntOnMir0,dirReflectedRay0];*)
(*Print[" ============== # of sol2 ",Length@Flatten@sol2 ];*)
(*t2=blob[First@sol2//.ruleCompact];*)
(*Print[" ============== t2 ",t2];*)
(*pEnd0=blob[Last@sol2//.ruleCompact];*)
(*Print[" ============== pEnd0 ",pEnd0];*)
(*pEnd0b=pEnd0;*)


(* ::Subsubtitle::Closed:: *)
(*theRay1 // parameterization from periCenter*)


(* ::Input:: *)
(*(* just another parametrization of the ray, starting from the calcPeriCentPnt *)*)
(*thePeriAxis;*)
(*theRay1[s_]=blob[First@{+thePeriAxis+s*dirTheRay}];*)
(*(**)*)
(*(*rule=Simplify[Dot[theRay0[t]-theRay1[s],dirTheRay]];*)*)
(*theRay1[s]-theRay0[t]/.s->t+h Sin[\[Alpha]]//Simplify;*)
(*(**)*)


(* ::Section::Closed:: *)
(*calc1 - analytic ray-tracing to FS*)


(* ::Input:: *)
(*(* Intersect with mirror *)*)
(*Clear[sol1];*)
(*sol1=Solve[(theRay1[t][[1]]-xc)^2/ax^2+(theRay1[t][[2]]-yc)^2/ay^2+(theRay1[t][[3]]-zc)^2/az^2==r^2,{t},Reals];*)
(*Print[" # of sol1 = ",Length@sol1];*)
(*t1=Assuming[\[Alpha]!=0,blob[t/.Last@sol1]//.ruleCompact];*)
(*Print[" ============== t1 = ",t1];*)
(*(**)*)
(*pntOnMir1=blob[theRay1[t1]//.ruleCompact];*)
(*Print[" ============== pntOnMir = ",pntOnMir1];*)
(*(**)*)
(*dirNormal=blob[Normalize[{xc,yc,zc}-pntOnMir1]//.ruleCompact];*)
(*Print[" ============== dirNormal  = ",dirNormal];*)
(*(**)*)
(*dirReflectedRay1=blob[reflect[dirTheRay,dirNormal]];*)
(*Print[" ============== dirReflectedRay1 = ",dirReflectedRay1];*)
(*Print[" ============== dirReflectedRay1 norm = ",Simplify@Norm@dirReflectedRay1];*)
(*(**)*)
(*theReflectedRay1[t_]=blob[pntOnMir1-(t-t1)*dirReflectedRay1];*)
(*Print[" ============== theReflectedRay1[t] = ",theReflectedRay1[t]];*)
(*(**)*)
(*(* Intersect with FS *)*)
(*Clear[sol2];*)
(*sol2=intersectLineToPlane[fpVec,fpPnt,pntOnMir1,dirReflectedRay1];*)
(*Print[" ============== # of sol2 ",Length@Flatten@sol2 ];*)
(*t2=blob[First@sol2//.ruleCompact];*)
(*Print[" ============== t2 ",t2];*)
(*pEnd1=blob[Last@sol2//.ruleCompact];*)
(*Print[" ============== pEnd1 ",pEnd1];*)
(*pEnd1a=pEnd1;*)


(* ::Section::Closed:: *)
(*calc2 - analytic ray-tracing to FS*)


(* ::Input:: *)
(*(* Intersect with mirror *)*)
(*Clear[sol1];*)
(*sol1=Solve[(theRay1[t][[1]]-xc)^2/ax^2+(theRay1[t][[2]]-yc)^2/ay^2+(theRay1[t][[3]]-zc)^2/az^2==r^2,{t},Reals];*)
(*sol1=FullSimplify[sol1,$Assumptions];*)
(*Print[" # of sol1 = ",Length@sol1];*)
(*(**)*)
(*t1=Normal[t/.Last@sol1,ConditionalExpression];*)
(*pntOnMir1=blob[theRay1[t1]//.ruleCompact];*)
(*Print[" ============== pntOnMir = ",pntOnMir1];*)
(*(**)*)
(*dirNormal=blob[Normalize[{xc,yc,zc}-pntOnMir1]//.ruleCompact];*)
(*Print[" ============== dirNormal  = ",dirNormal];*)
(*(**)*)
(*dirReflectedRay1=blob[reflect[dirTheRay,dirNormal]];*)
(*Print[" ============== dirReflectedRay1  bis  = ",dirReflectedRay1];*)
(*Print[" ============== dirReflectedRay1  bis norm = ",Simplify@Norm@dirReflectedRay1];*)
(*(**)*)
(*theReflectedRay1[t_]=blob[pntOnMir1-(t-t1)*dirReflectedRay1//.ruleCompact];*)
(*Print[" ============== theReflectedRay1[t] = ",theReflectedRay1[t]];*)
(*(**)*)
(*(* Intersect with FS *)*)
(*Clear[sol2];*)
(*sol2=intersectLineToPlane[fpVec,fpPnt,pntOnMir1,dirReflectedRay1];*)
(*Print[" ============== # of sol2 ",Length@Flatten@sol2 ];*)
(*t2=blob[First@sol2//.ruleCompact];*)
(*Print[" ============== t2 ",t2];*)
(*pEnd1=blob[Last@sol2//.ruleCompact];*)
(*Print[" ============== pEnd1 ",pEnd1];*)
(*pEnd1b=pEnd1;*)


(* ::Subsubtitle::Closed:: *)
(*RESULT and compare ray0 and ray1*)


(* ::Input:: *)
(*ppEnd0a=blob[pEnd0a//.ruleCompact];*)
(*TableForm@%*)
(*ppEnd0b=blob[pEnd0b//.ruleCompact];*)
(*TableForm@%*)
(*ppEnd1a=blob[pEnd1a//.ruleCompact];*)
(*TableForm@%*)
(*ppEnd1b=blob[pEnd1b//.ruleCompact];*)
(*TableForm@%*)
(*(**)*)
(*ppEnd0a==ppEnd0b*)
(*ppEnd1a==ppEnd1b*)
(*ppEnd0a==ppEnd1a*)
(*ppEnd0b==ppEnd1b*)


(* ::Input:: *)
(*pppEnd0a=blob[ppEnd0a//.ruleExpand];*)
(*TableForm@%*)
(*pppEnd0b=blob[ppEnd0b//.ruleExpand];*)
(*TableForm@%*)
(*pppEnd1a=blob[ppEnd1a//.ruleExpand];*)
(*TableForm@%*)
(*pppEnd1b=blob[ppEnd1b//.ruleExpand];*)
(*TableForm@%*)
(*(**)*)
(*pppEnd0a==pppEnd0b*)
(*pppEnd1a==pppEnd1b*)
(*pppEnd0a==pppEnd1a*)
(*pppEnd0b==pppEnd1b*)


(* ::Input:: *)
(*Clear@pppEnd*)
(*pppEnd[h_,\[Alpha]_]=pppEnd1b;*)
(*pppEnd[h,\[Alpha]]//.ruleCompact//TableForm*)
(*aaaa=Denominator[pppEnd[h,\[Alpha]]]//FullSimplify*)


(* ::Input:: *)
(*aaaa[[2]]-aaaa[[3]]//FullSimplify*)
(**)


(* ::Input:: *)
(*Series[pppEnd[h,\[Alpha]],{h,0,1},{\[Alpha],0,1}]//FullSimplify//Normal//TableForm*)


(* ::Input:: *)
(*Normal@Series[pppEnd[h,\[Alpha]]/.ruleParaxFocus/. Thread[{h,\[Alpha]}->{0,0}+t {h,\[Alpha]}],{t,0,0}]/. t->1//TableForm*)
(*Normal@Series[pppEnd[h,\[Alpha]]/.ruleParaxFocus/. Thread[{h,\[Alpha]}->{0,0}+t {h,\[Alpha]}],{t,0,1}]/. t->1//TableForm*)
(*Normal@Series[pppEnd[h,\[Alpha]]/.ruleParaxFocus/. Thread[{h,\[Alpha]}->{0,0}+t {h,\[Alpha]}],{t,0,2}]/. t->1//TableForm*)


(* ::Subsubtitle::Closed:: *)
(*OLD --- Generally rotated screen/ray with cylindrical symmetry - needs reviewing*)


(* ::Input:: *)
(*pEnd0=brute[pEnd0]/.HH->\[DoubleStruckCapitalH][\[Alpha]]//FullSimplify*)
(*pntOnMir0=brute[pntOnMir0]/.HH->\[DoubleStruckCapitalH][\[Alpha]]//FullSimplify*)


(* ::Input:: *)
(*rot1=RotationTransform[\[Xi],{0,1,0}]*)
(*rot1PEnd0=rot1[pEnd0]//.ruleCompact//FullSimplify*)
(*rot1PntOnMir0=rot1[pntOnMir0]//.ruleCompact//FullSimplify*)


(* ::Input:: *)
(*ppp[t_]=rot1PntOnMir0+t*(rot1PEnd0-rot1PntOnMir0);*)
(*result=Last[intersectLineToPlane[{0,0,1},{0,0,f},rot1PntOnMir0,Normalize[rot1PEnd0-rot1PntOnMir0]]/.HH->\[DoubleStruckCapitalH][\[Alpha]]/.JJ->\[DoubleStruckCapitalJ][\[Alpha]]]//FullSimplify;*)
(*result=result/.\[Alpha]->-Subscript[\[Alpha], x]/.\[Xi]->Subscript[\[Alpha], y];*)
(*result//TableForm*)


(* ::Input:: *)
(*ord=1;*)
(*Series[result,{Subscript[\[Alpha], x],0,ord},{Subscript[\[Alpha], y],0,ord},{h,0,ord}]/.ruleParaxFocus//Normal//Expand*)


(* ::Input:: *)
(*rot2=RotationTransform[\[Phi]-\[Pi]/2,{0,0,1}]*)
(*rot2PEnd0=rot2[rot1PEnd0]//.ruleCompact//FullSimplify*)
(*rot2PntOnMir0=rot2[rot1PntOnMir0]//.ruleCompact//FullSimplify*)
(*(*/.HH->\[DoubleStruckCapitalH][\[Alpha]]/.JJ->\[DoubleStruckCapitalJ][\[Alpha]];*)*)


(* ::Input:: *)
(*ppp[t_]=rot2PntOnMir0+t*(rot2PEnd0-rot2PntOnMir0);*)
(*result=Last[intersectLineToPlane[{0,0,1},{0,0,f},rot2PntOnMir0,Normalize[rot2PEnd0-rot2PntOnMir0]]];*)
(*blob@result//TableForm*)


(* ::Input:: *)
(*(* degenerate cases... *)*)
(*theRes[\[Rho]_,\[Phi]_,\[Alpha]_,\[Xi]_]=result/.HH->\[DoubleStruckCapitalH][\[Alpha]]/.JJ->\[DoubleStruckCapitalJ][\[Alpha]]/.h->\[Rho];*)
(*Variables[theRes[\[Rho],\[Phi],\[Alpha],\[Xi]]]*)
(*theRes[\[Rho],\[Phi],\[Alpha],\[Xi]]/.\[Rho]->0/.\[Alpha]->0/.\[Phi]->0//FullSimplify//TrigReduce*)
(*theRes[\[Rho],\[Phi],\[Alpha],\[Xi]]/.\[Rho]->0/.\[Alpha]->0/.\[Phi]->\[Pi]/2//FullSimplify//TrigReduce*)
(*theRes[\[Rho],\[Phi],\[Alpha],\[Xi]]/.\[Rho]->0/.\[Xi]->0/.\[Phi]->0//FullSimplify//TrigReduce*)
(*theRes[\[Rho],\[Phi],\[Alpha],\[Xi]]/.\[Rho]->0/.\[Xi]->0/.\[Phi]->\[Pi]/2//FullSimplify//TrigReduce*)


(* ::Input:: *)
(*{theX0,theY0,theZ0}=theRes[\[Rho],\[Phi],\[Alpha],\[Xi]]/.ruleParaxFocus;*)
(*(*theX0^2+theY0^2//FullSimplify*)*)
(*Variables[%]*)


(* ::Input:: *)
(*ord=1;*)
(*{theX,theY,theZ}=Series[theRes[\[Rho],\[Phi],\[Alpha],\[Xi]]/.ruleParaxFocus,{\[Rho],0,ord},{\[Alpha],0,ord},{\[Xi],0,ord}]//Normal//ExpandAll;*)
(*If[ord==1,{theXParA,theYParA,theZParA}={theX,theY,theZ}];*)
(*{theX,theY,theZ}//TableForm*)
(*rhoPrimeSq=theX^2+theY^2//FullSimplify(* rot invariance *)*)
(*Variables[%]*)
(*rhoPrimeSq//.ruleTrig//ExpandAll//FullSimplify*)
(*Variables[%]*)
(*D[rhoPrimeSq,\[Phi]]//FullSimplify*)


(* ::Input:: *)
(*ord=2;*)
(*{theX,theY,theZ}=Series[theRes[\[Rho],\[Phi],\[Alpha],\[Xi]]/.ruleParaxFocus,{\[Rho],0,ord},{\[Alpha],0,ord},{\[Xi],0,ord}]//Normal//ExpandAll;*)
(*If[ord==1,{theXParA,theYParA,theZParA}={theX,theY,theZ}];*)
(*{theX,theY,theZ}//TableForm*)
(*rhoPrimeSq=theX^2+theY^2//FullSimplify(* rot invariance *)*)
(*Variables[%]*)
(*rhoPrimeSq//.ruleTrig//ExpandAll//FullSimplify*)
(*Variables[%]*)
(*D[rhoPrimeSq,\[Phi]]//FullSimplify*)


(* ::Input:: *)
(*{theX-theXParA,theY-theYParA,theZ-theZParA}//Factor*)


(* ::Input:: *)
(*{theX,theY,theZ}/.\[Phi]->0*)
(*{theX,theY,theZ}/.\[Phi]->\[Pi]/2*)
(*{theX,theY,theZ}/.\[Phi]->\[Pi]*)
(*{theX,theY,theZ}/.\[Phi]->3\[Pi]/2*)


(* ::Input:: *)
(*ord=1;*)
(*theXParA=taylor[theRes[\[Rho],\[Phi],\[Alpha],\[Xi]][[1]]/.ruleParaxFocus,{\[Rho],\[Alpha],\[Xi]},ord]//Factor*)
(*theYParA=taylor[theRes[\[Rho],\[Phi],\[Alpha],\[Xi]][[2]]/.ruleParaxFocus,{\[Rho],\[Alpha],\[Xi]},ord]//Factor*)
(*ord=3;*)
(*theX3=taylor[theRes[\[Rho],\[Phi],\[Alpha],\[Xi]][[1]]/.ruleParaxFocus,{\[Rho],\[Alpha],\[Xi]},ord]*)
(*theY3=taylor[theRes[\[Rho],\[Phi],\[Alpha],\[Xi]][[2]]/.ruleParaxFocus,{\[Rho],\[Alpha],\[Xi]},ord]*)


(* ::Input:: *)
(*{theX3-theXParA,theY3-theYParA}/.\[Phi]->0\[Pi]//FullSimplify//TableForm*)
(*{theX3-theXParA,theY3-theYParA}/.\[Phi]->1\[Pi]//FullSimplify//TableForm*)
(*{theX3-theXParA,theY3-theYParA}/.\[Phi]->1\[Pi]/2//FullSimplify//TableForm*)
(*{theX3-theXParA,theY3-theYParA}/.\[Phi]->3\[Pi]/2//FullSimplify//TableForm*)


(* ::Input:: *)
(*ruleToCCart={Cos[\[Phi]]->x/\[Rho] ,Sin[\[Phi]]->y/\[Rho] ,      \[Phi]->ArcCos[x/\[Rho]]           } ;(* check sign, orientation ... all *)*)
(*ord=1;*)
(*result1a=Series[theRes[\[Rho],\[Phi],\[Alpha],\[Xi]],{\[Rho],0,ord},{\[Phi],0,ord},{\[Alpha],0,ord}]//Normal//ExpandAll//TableForm*)
(*result1b=Series[theRes[\[Rho],\[Phi],\[Alpha],\[Xi]],{\[Rho],0,ord},{\[Phi],0,ord},{\[Alpha],0,ord}]/.ruleParaxFocus//Normal//ExpandAll//TableForm*)
(*result1c=Series[theRes[\[Rho],\[Phi],\[Alpha],\[Xi]]/.ruleParaxFocus,{\[Rho],0,ord},{\[Phi],0,ord},{\[Alpha],0,ord}]/.ruleToCCart//Normal//ExpandAll//TableForm*)
(*result1a/.\[Phi]->0*)


(* ::Input:: *)
(*ord=2;*)
(*Series[theRes[\[Rho],\[Phi],\[Alpha],\[Xi]],{\[Rho],0,ord},{\[Phi],0,ord},{\[Alpha],0,ord}]//Normal//ExpandAll//TableForm*)
(*Series[theRes[\[Rho],\[Phi],\[Alpha],\[Xi]]/.ruleParaxFocus,{\[Rho],0,ord},{\[Phi],0,ord},{\[Alpha],0,ord}]//Normal//ExpandAll//TableForm*)


(* ::Input:: *)
(*u=rot2[rot1[dirTheRay]]*)
(*theRes[\[Rho],\[Phi],\[Alpha],\[Xi]]/.\[Alpha]->0/.\[Xi]->0/.\[Phi]->\[Pi]/2/.\[Rho]->r/1000/.ruleParaxFocus//FullSimplify//N*)
(*ParametricPlot[{theRes[\[Rho],\[Phi],\[Alpha],\[Xi]][[1]],theRes[\[Rho],\[Phi],\[Alpha],\[Xi]][[2]]}/.\[Alpha]->0.0/.\[Xi]->0/.\[Rho]->r/10/.ruleParaxFocus/.r->3650,{\[Phi],0,2\[Pi]}]*)
(*u=rot2[rot1[dirTheRay]]*)


(* ::Input:: *)
(*{ux,uy,uz}={Cos[\[Phi]] Sin[\[Alpha]]+Cos[\[Alpha]] Sin[\[Xi]] Sin[\[Phi]],-Cos[\[Alpha]] Cos[\[Phi]] Sin[\[Xi]]+Sin[\[Alpha]] Sin[\[Phi]],Cos[\[Alpha]] Cos[\[Xi]]}*)
(*Cos[\[Phi]] Sin[\[Alpha]]+Cos[\[Alpha]] Sin[\[Xi]] Sin[\[Phi]]//.Sin[\[Alpha]] ->k Sqrt[1-(uz/Cos[\[Xi]])^2]//.Cos[\[Alpha]] ->(uz/Cos[\[Xi]])*)
(*%//.Cos[\[Alpha]] ->uz/Cos[\[Xi]]*)
(*eq=-(uz/Cos[\[Xi]] ) Cos[\[Phi]] (ux-k Sqrt[1-(uz/Cos[\[Xi]])^2] Cos[\[Phi]])/((uz/Cos[\[Xi]]) Sin[\[Phi]])+k Sqrt[1-(uz/Cos[\[Xi]])^2] Sin[\[Phi]]-uy*)
(*Clear[k]*)
(*$Assumptions={*)
(*-\[Pi]/2<\[Xi]<+\[Pi]/2,*)
(*-\[Pi]/2<\[Alpha]<+\[Pi]/2,*)
(*k!=0,*)
(*uz>0*)
(*}*)
(*sol=Solve[eq==0,Sec[\[Xi]]]//FullSimplify*)
(*Sec[\[Xi]]  /.sol*)
(*Cos[\[Alpha]] ->(uz (Sec[\[Xi]]  /.sol)    )*)
(*Sec[\[Xi]]  ->Sec[\[Xi]] /.sol*)
(*Sec[\[Xi]] *)
(**)


(* ::Subtitle::Closed:: *)
(*Example numerics for meridional ray*)


(* ::Input:: *)
(*\[Alpha]=-30Degree;*)
(*r=1000.;*)
(*h=200;*)
(*\[Epsilon]=0*)
(*(**)*)
(*thePoint[\[Delta]_]:=First@{r/2*{Cos[\[Alpha]],Sin[\[Alpha]]}+\[Delta]*{-Sin[\[Alpha]],+Cos[\[Alpha]]}};*)
(*fact=1.3;*)
(*plotTheReflectedRay:=ParametricPlot[theReflectedRay[t][[{3,2}]],{t,t1,t2},PlotStyle->Black];*)
(*mirror=Graphics[Style[Circle[{zc,yc},r,{-1,+1}],Red],PlotRange->{{zc,yc+fact*r},{zc-r/2,yc+fact*r/2}},AspectRatio->Automatic];*)
(*mirrorFocalSurface=Graphics[Circle[{zc,yc},r/2,{-1,+1.5}],PlotRange->{{zc,yc+fact*r},{zc-r/2,yc+fact*r}},AspectRatio->Automatic];*)
(*centerMirror=Graphics[Style[Point[{zc,yc}],Red,PointSize[0.03]]];*)
(*axis=Graphics[Style[Line[{{zc,yc},fact*{zc+r,yc}}],Dashed]];*)
(*inclinedAxis=Graphics[Style[Line[{{zc,yc},{zc,yc}+fact*r*{Cos[\[Alpha]],Sin[\[Alpha]]}}],Dashed]];*)
(*idealFPInclined=Graphics[Style[Line[{{zc,yc}+r/2*{Cos[\[Alpha]],Sin[\[Alpha]]}+300*{Sin[\[Alpha]],-Cos[\[Alpha]]},{zc,yc}+r/2*{Cos[\[Alpha]],Sin[\[Alpha]]}-300*{Sin[\[Alpha]],-Cos[\[Alpha]]}}],Cyan]];*)
(*idealFPAxis=Graphics[Style[Line[{{zc,yc}+{r/2,-300},{zc,yc}+{r/2,+300}}],Green]];*)
(*inclinedRay=Graphics[Line[{{zc,yc}+Norm[vb]*{Cos[\[Beta]],Sin[\[Beta]]}+3000*{Sin[\[Beta]],-Cos[\[Beta]]},{zc,yc}+Norm[vb]*{Cos[\[Beta]],Sin[\[Beta]]}-300*{Sin[\[Beta]],-Cos[\[Beta]]}}]];*)
(*pntOnMirPlot:=ParametricPlot[theRay[t][[1;;2]],{t,0,t1},PlotStyle->Black];*)
(*abe=-4.39219617291198`*)
(*delta=Dot[dirNormal,dirTheRay]+Dot[dirReflectedRay,dirNormal]*)
(*Show[mirror,centerMirror,mirrorFocalSurface,axis,inclinedAxis,idealFPInclined,idealFPAxis,*)
(*inclinedRay,*)
(*Graphics@Point[{r/2*{Cos[\[Beta]],Sin[\[Beta]]}}],*)
(*Graphics@Style[Point@thePoint[abe],Red],*)
(*ParametricPlot[lineByTwoPoints[pntOnMir[[{3,2}]],thePoint[abe]],{t,0,fact*r}],*)
(*ParametricPlot[lineByTwoPoints[{zc,yc},pntOnMir[[{3,2}]]],{t,0,fact*r},PlotStyle->DotDashed],*)
(*ParametricPlot[lineByTwoPoints[{zc,yc},vd[[{3,2}]]],{t,0,fact*r},PlotStyle->DotDashed],*)
(*plotTheReflectedRay,*)
(*pntOnMirPlot,*)
(*GridLines->Automatic,Axes->Automatic]*)


(* ::Subtitle::Closed:: *)
(*General Ray in Cartesian Coordinates - blind calc...*)


(* ::Input:: *)
(*Clear[\[Alpha],r,d,\[Phi],\[Delta]];*)
(*xc=0;yc=0;zc=0;*)
(*ax=1;ay=1;az=1;*)
(*$Assumptions=True;*)
(*$Assumptions={*)
(*Element[\[Alpha]|\[Delta]|d|r,Reals],*)
(*-\[Pi]/2<\[Alpha]<+\[Pi]/2,*)
(*-\[Pi]<\[Phi]<=+\[Pi],*)
(*-\[Pi]/2<\[Delta]<+\[Pi]/2,*)
(*0<r,*)
(*0<d,*)
(*d<r*)
(*}*)
(*\[Beta]:=(\[Pi]/2+\[Alpha]);*)
(*(**)*)
(*(* z left-to-right *)*)
(*(* y up *)*)
(*(* x enters *)*)
(*p0=d*{Sin[\[Phi]],Cos[\[Phi]],0}*)
(*dirTheRay={+Sin[\[Alpha]]Sin[\[Phi]+\[Delta]],+Sin[\[Alpha]]Cos[\[Phi]+\[Delta]],+Cos[\[Alpha]]};*)
(*(**)*)
(*theRay[t_]=blob[First@{p0+t*dirTheRay},$Assumptions];*)
(*theRay[t]*)
(*(**)*)
(*sol1=Solve[(theRay[t][[1]]-xc)^2/ax^2+(theRay[t][[2]]-yc)^2/ay^2+(theRay[t][[3]]-zc)^2/az^2==r^2,{t},Reals];*)
(*Print[" # of sol1 = ",Length@sol1];*)
(*t1=TrigReduce@Simplify[t/.blob@Last@sol1,$Assumptions];*)
(*pntOnMir=theRay[t1];*)
(*pntOnMir//TableForm*)
(*(**)*)
(*dirNormal=blob[Normalize[{xc,yc,zc}-pntOnMir]];*)
(*dirNormal//TableForm*)
(*(**)*)
(*dirReflectedRay=blob[reflect[dirTheRay,dirNormal]];*)
(*dirReflectedRay//TableForm*)
(*(**)*)
(*theReflectedRay[t_]=blob[pntOnMir-(t-t1)*dirReflectedRay];*)
(*theReflectedRay[t]//TableForm*)


(* ::Input:: *)
(*(**)*)
(*Clear[x,y,z]*)
(*fpx=0;fpy=0;fpz=1;fpp=r/2;*)
(*(**)*)
(*shapeEq:=fpx*x+fpy*y+fpz*z-fpp;*)
(*sol2=Solve[{theReflectedRay[t]=={x,y,z},shapeEq==0},{t,x,y,z},Reals];*)
(*Print[" # of sol2 = ",Length@sol2];*)
(*t2=TrigReduce@Simplify[t/.blob@Last@sol2,$Assumptions];*)


(* ::Input:: *)
(*t2*)
(*theReflectedRay[t2]//FullSimplify*)
(**)


(* ::Input:: *)
(*pEnd:={theReflectedRay[t2][[1]],theReflectedRay[t2][[2]],theReflectedRay[t2][[3]]};*)
(*pEnd//TableForm*)


(* ::Input:: *)
(**)
(*Series[pEnd[[2]]/.r->1000,{\[Delta],0,1},{d,0,1},{\[Alpha],0,1},{\[Phi],0,1}]//Simplify*)
(*Normal[%]*)
(**)


(* ::Input:: *)
(*pEnd[[3]]-r/2*)


(* ::Input:: *)
(*Solve[fpx*  theReflectedRay[t][[1]] +fpy* theReflectedRay[t][[2]] +fpz* theReflectedRay[t][[3]]==fpp,{t},Reals];*)
(*Coefficient[%,t,1]*)
(*Coefficient[%%,t,0]*)


(* ::Input:: *)
(*Map[D[theReflectedRay[t][[1]],#]&,{\[Alpha],r,d,\[Phi],\[Delta]}]//TableForm*)


(* ::Input:: *)
(*Reduce[  fpx*  theReflectedRay[t][[1]] +fpy* theReflectedRay[t][[2]] +fpz* theReflectedRay[t][[3]]  ==fpp ,{t}]*)


(* ::Input:: *)
(*blob[pEnd[[1]]/.\[Delta]->0/.\[Phi]->0]*)
(*blob[pEnd[[2]]/.\[Delta]->0/.\[Phi]->0]*)
(*blob[pEnd[[3]]/.\[Delta]->0/.\[Phi]->0]*)
(**)


(* ::Input:: *)
(*theReflectedRay[t]*)


(* ::Input:: *)
(**)
(*Series[pEnd[[2]]/.r->1000,{\[Delta],0,1},{d,0,1},{\[Alpha],0,1},{\[Phi],0,1}]//Simplify*)
(*Normal[%]*)
(**)


(* ::Input:: *)
(*(*theReflectedRay[t_]:=blob[pntOnMir-(t-t1)*{Cos[\[Alpha]+2\[Gamma]],Sin[\[Alpha]+2\[Gamma]],0}];*)*)
(*(**)*)
(*Clear[x,y,z]*)
(*fpx=1;*)
(*fpy=0;*)
(*fpz=0;*)
(*fpp=r/2;*)
(*shapeEq:=fpx*x+fpy*y+fpz*z-fpp;*)
(*(**)*)
(*sol=Solve[{theReflectedRay[t]=={x,y,z},shapeEq==0},{t},Reals];*)
(*Print[" # of sol ",Length@sol ];*)
(**)


(* ::Subtitle::Closed:: *)
(*AEROGEL*)


(* ::Input:: *)
(*Clear[r,\[Theta],\[Phi],\[Alpha],b,h,pntPCPPho0X,pntPCPPho0Y,pntPCPPho0Z,pntPCPPho0,q0,q0x,q0y,q0z];*)
(*$Assumptions=True;*)
(*$Assumptions={*)
(*(*Element[(a|a0|p0|u),Vectors[3,\[DoubleStruckCapitalR]]],*)*)
(*Element[(r|\[Theta]|\[Phi]|pntPCPPho0X|pntPCPPho0Y|pntPCPPho0Z|q0x|q0y|q0z|\[DoubleStruckB]),Reals],*)
(*0<\[Theta]<+\[Pi]/2,*)
(*-r<q0x<+r,-r<q0y<+r,-r<q0z<+r,*)
(*\[DoubleStruckB]>0,\[DoubleStruckB]<r,*)
(*r>0*)
(*};*)
(*ruleTrig={Cos[x_]^2+Sin[x_]^2->1};*)
(*$Assumptions*)
(*refrIndex=1.03;*)
(*ruleDir={\[Theta]->ArcCos[1/refrIndex]};*)
(*q0={q0x,q0y,q0z};(* generic starting point on the line // it is a data *)*)
(*q0x=0;*)
(*q0z=0;*)
(*(**)*)
(*dirThePho={Cos[\[Theta]],Sin[\[Theta]],0};*)
(*Print[" ============== Norm[dirThePho] = \n ",Assuming[$Assumptions,Simplify@Norm[dirThePho]]];*)
(*(* original SdC pho *)*)
(*thePhoRaw[t_]=blob[First@{q0+t*dirThePho}]//.ruleTrig;*)
(*Print[" ============== thePhoRaw[t] = \n ",TableForm@thePhoRaw[t]];*)
(*(**)*)
(*pntPCPPho0=q0;*)
(*thePho0[t_]=blob[First@{pntPCPPho0+t*dirThePho}]//.ruleTrig;*)
(*Print[" ============== thePho0[t] = \n ",TableForm@thePho0[t]];*)
(*(**)*)
(*Print[dirThePho/.ruleDir]*)
(*refract[dirThePho,{1,0,0},refrIndex]/.ruleDir*)


(* ::Subtitle::Closed:: *)
(*PROVE*)


(* ::Input:: *)
(*theVector=Array[v,3];*)
(*theVector+{1,2,3}*)
(**)
(**)
(*Remove["Global`*"];*)
(*(*a=Array[thea,3];*)
(*a0=Array[thea0,3];*)
(*p0=Array[thep0,3];*)
(*u=Array[theu,3];*)
(*(*p=Array[thep,3];*)*)
(*fP=Array[thefP,3];*)
(*fPp=Array[thefPp,3];*)
(*rP=Array[therP,3];*)*)
(*$Assumptions=True;*)
(*$Assumptions=Element[(a|a0|p0|u|p|fP|fPp|rP),Vectors[3,Reals]];*)
(*p[t_]=TensorExpand[p0+t*u]; (* not sure it helps.... to force p[t_} to be a vector.... *)*)
(*(*p[t][[1]]; !@#$% DNW! *)*)
(*(*p[t][[2]]; !@#$% DNW! *)*)
(*(*p[t][[3]]; !@#$% DNW! *)*)
(*sol=Solve[TensorExpand[Dot[a,(p[t]-a0)]]==0,{t},Reals]*)
(*thePoint:=TensorExpand[p[t]/.sol[[1]]];*)
(*Print[" thePoint = ",thePoint];*)
(*(*intersectLineToPlane[a_,a0_,p0_,u_]:=Module[{},Return[TensorExpand[p0+(u a.a0)/a.u-(u a.p0)/a.u]]];*)*)
(*(**)
(*rP={x,y,z};*)
(*fP={fPx,fPy,fPz};*)
(*fPp={0,0,f};*)
(*p0={p0x,p0y,p0z};*)
(*u={ux,uy,uz};*)
(**)*)
(*shapeEq:=Dot[fP,rP]-fPp/.\[Epsilon]->0*)
(**)
(*(**)
(*fPx=0;*)
(*fPy=Sin[\[Epsilon]];*)
(*fPz=Cos[\[Epsilon]];*)
(*fPz=1;*)
(*(**)*)
(*fPp=Cos[\[Epsilon]]*r/2;*)
(*fPp=f;*)
(**)*)
(*Print[" tSol = ",ttt=intersectLineToPlane[fP,fPp,p0,u]];*)
(*Print[" pSol = ",p[ttt]];*)
(*ttt=TensorExpand[intersectLineToPlane[fP,fPp,p0,u]]*)
(*ttt/.u->{0,0,f}*)
(*Head[a]*)
(*Array[a,3]*)
(*Head[%]*)
(*aVec=Array[a,3]*)
(*Head@aVec*)
(*ppp=aVec+{1,2,3}*)
(*Head@%*)


(* ::Input:: *)
(*a=-Cos[\[Alpha]-\[Delta]-\[Phi]]+Cos[\[Alpha]+\[Delta]+\[Phi]]*)


(* ::Input:: *)
(*TrigFactor[a]*)


(* ::Input:: *)
(*c= Cos[2 \[Alpha]-2 \[Delta]-2 \[Phi]]+ Cos[2 \[Alpha]+2 \[Delta]+2 \[Phi]]*)


(* ::Input:: *)
(*TrigReduce[c]*)


(* ::Input:: *)
(*TrigFactor[c]*)


(* ::Input:: *)
(*c1=Cos[2 \[Alpha]]- Cos[2 \[Delta]+2 \[Phi]]*)


(* ::Input:: *)
(*TrigFactor[c1]*)


(* ::Subsubtitle::Closed:: *)
(*General Ray cartesian*)


(* ::Input:: *)
(*Clear[\[Alpha],r,d,\[Phi],\[Delta]];*)
(*xc=0;yc=0;zc=0;*)
(*ax=1;ay=1;az=1;*)
(*$Assumptions=True;*)
(*$Assumptions={*)
(*Element[d0x|d0y|\[Alpha]x|\[Alpha]y|\[Alpha]z,Reals]*)
(*}*)
(*\[Beta]:=(\[Pi]/2+\[Alpha]);*)
(*(**)*)
(*(* z left-to-right *)*)
(*(* y up *)*)
(*(* x enters *)*)
(*p0={d0x,d0y,0}*)
(*dirTheRay={\[Alpha]x,\[Alpha]y,\[Alpha]z};*)
(*(**)*)
(*theRay[t_]=blob[First@{p0+t*dirTheRay}];*)
(*theRay[t]*)
(*(**)*)
(*sol1=Solve[(theRay[t][[1]]-xc)^2/ax^2+(theRay[t][[2]]-yc)^2/ay^2+(theRay[t][[3]]-zc)^2/az^2==r^2,{t},Reals];*)
(*Print[" # of sol1 = ",Length@sol1];*)
(*t1=Simplify[t/.blob@Last@sol1];*)
(*pntOnMir=theRay[t1];*)
(*pntOnMir//TableForm*)
(*(**)*)
(*dirNormal=blob[Normalize[{xc,yc,zc}-pntOnMir]];*)
(*dirNormal//TableForm*)
(*(**)*)
(*dirReflectedRay=blob[reflect[dirTheRay,dirNormal]];*)
(*dirReflectedRay//TableForm*)
(*(**)*)
(*theReflectedRay[t_]=blob[pntOnMir-(t-t1)*dirReflectedRay];*)
(*theReflectedRay[t]//TableForm*)


(* ::Subtitle::Closed:: *)
(*test*)


(* ::Input:: *)
(*Assuming[$Assumptions,Solve[-Sqrt[-b^2+r^2] Cos[\[Alpha]]+b Sin[\[Alpha]]>0]]*)


(* ::Input:: *)
(*(-Sqrt[-b^2+r^2] Cos[\[Alpha]]+b Sin[\[Alpha]])^2//Expand*)


(* ::Input:: *)
(*Assuming[$Assumptions,vb=Simplify@distancePointToLine[{0,0,0},{0,h,0},dirTheRay]];*)
(*Print[" ============== vb = \n ",vb]*)
(*Assuming[$Assumptions,vd=Simplify@periAxis[{0,0,0},{0,h,0},dirTheRay]];*)
(*Print[" ============== vd = \n ",vd]*)
(**)


(* ::Input:: *)
(*r^2-(Norm[thePeriAxis])^2*)


(* ::Input:: *)
(*Simplify[r^2-Abs[h Cos[\[Alpha]]^2]^2-Abs[h Cos[\[Alpha]] Sin[\[Alpha]]]^2]*)


(* ::Input:: *)
(*vecVIPRay*)


(* ::Input:: *)
(*Dot[theRay[t]-theRay1[s],dirTheRay]*)


(* ::Input:: *)
(*Simplify[Sin[\[Alpha]] (h-h Cos[\[Alpha]]^2-s Sin[\[Alpha]]+t Sin[\[Alpha]])+Cos[\[Alpha]] (t Cos[\[Alpha]]-Cos[\[Alpha]] (s-h Sin[\[Alpha]]))]*)


(* ::Input:: *)
(*theRay1[t+h Sin[\[Alpha]]]-theRay[t]//Simplify*)


(* ::Input:: *)
(*(* /.\[CapitalPhi]->\[Pi]/2/.\[Eta]->0; parallel to the x=0 plane; in the x=0 plane ifoif pq0x=0 *)*)
(*theResult=result//.\[DoubleStruckP]\[DoubleStruckB]->Sqrt[calcPhoB2]//.toChrRule/.\[CapitalPhi]->\[Pi]/2/.\[Eta]->0(*ruleFocus/.*)/.ruleTrig//FullSimplify;*)
(*TableForm@theResult*)
(*TableForm@Map[Variables,theResult]*)
(*{theXMu,theYMu,theZMu}=theResult;*)


(* ::Input:: *)
(*(* /.\[CapitalPhi]->\[Pi]/2/.\[Eta]->\[Pi]; parallel to the x=0 plane; in the x=0 plane ifoif pq0x=0 *)*)
(*theResult=result//.\[DoubleStruckP]\[DoubleStruckB]->Sqrt[calcPhoB2]//.toChrRule/.\[CapitalPhi]->\[Pi]/2/.\[Eta]->0(*ruleFocus/.*)/.ruleTrig//FullSimplify;*)
(*TableForm@theResult*)
(*TableForm@Map[Variables,theResult]*)
(*{theXMd,theYMd,theZMd}=theResult;*)


(* ::Input:: *)
(*(* /.\[CapitalPhi]->\[Pi]/2/.\[Eta]->\[Pi]/2 track in the x=0 plane ifoif pq0x=0; photon orthogonal to it *)*)
(*theResult=result//.\[DoubleStruckP]\[DoubleStruckB]->Sqrt[calcPhoB2]//.toChrRule/.\[CapitalPhi]->\[Pi]/2/.\[Eta]->0(*ruleFocus/.*)/.ruleTrig//FullSimplify;*)
(*TableForm@theResult*)
(*TableForm@Map[Variables,theResult]*)
(*{theXS1,theYS1,theZS1}=theResult;*)


(* ::Input:: *)
(*(* /.\[CapitalPhi]->\[Pi]/2/.\[Eta]->3\[Pi]/2 track in the x=0 plane ifoif pq0x=0; photon orthogonal to it *)*)
(*theResult=result//.\[DoubleStruckP]\[DoubleStruckB]->Sqrt[calcPhoB2]//.toChrRule/.\[CapitalPhi]->\[Pi]/2/.\[Eta]->0(*ruleFocus/.*)/.ruleTrig//FullSimplify;*)
(*TableForm@theResult*)
(*TableForm@Map[Variables,theResult]*)
(*{theXS2,theYS2,theZS2}=theResult;*)


(* ::Input:: *)
(*rMu={theXMu,theYMu,theZMu}/.pq0x->0//.\[Gamma]->\[Delta]+\[CapitalTheta]//Simplify*)
(*Variables[%]*)
(*rMd={theXMd,theYMd,theZMd}/.pq0x->0//.\[Gamma]->\[Delta]-\[CapitalTheta]//Simplify*)
(*Variables[%]*)


(* ::Subtitle::Closed:: *)
(*Geometric Transformations*)


(* ::Input:: *)
(*type="rich1-2022"*)
(*If[type=="rich1-2022",*)
(*Clear[focalLength];*)
(*theRICH1:={r->3650,pq0x->kx*r,pq0y->ky*r,pq0z->kz*r,focalLength->kf*r,kx->kx0,ky->ky0,kz->kz0,kf->kf0};*)
(*BCOInLHCbFrame={0,0,0};*)
(*newOriginInLHCbFrame={0,932.8971086610493`,-1493.2850098353492`};*)
(*zScreenBot2=373.19031;yScreenBot2=840.43239;*)
(*zScreenCen2=520.99240;yScreenCen2=1113.78218;*)
(*zScreenTop2=668.79448;yScreenTop2=1387.13197;*)
(*thetaZeroOffsetDegree=-28.4;*)
(*radLength=1000;*)
(*];*)


(* ::Input:: *)
(*assumptionsGeometricTransform={d>=0,v>=0,0<=\[Alpha]<=\[Pi]/2,0<=\[CapitalTheta]<=\[Pi]/2,0<=\[CapitalPhi]<=2\[Pi]};*)
(*$Assumptions*)


(* ::Input:: *)
(*Clear[d,v];*)
(*d=0;*)
(*eX={1,0,0};eY={0,1,0};eZ={0,0,1};*)
(*newOriginInLHCbFrame*)
(*theBCO:={0,0,0};*)
(*vect:={0,0,v};*)
(*COC=newOriginInLHCbFrame;*)
(*{theBCO, vect,COC};*)
(*hRef=newOriginInLHCbFrame[[2]]*)
(*zRef=newOriginInLHCbFrame[[3]]*)
(*alphaZeroOffsetRefDegree=(ArcSin[newOriginInLHCbFrame[[2]]/Norm[newOriginInLHCbFrame]]/Degree)*)
(*alphaZeroOffsetRef=(ArcSin[newOriginInLHCbFrame[[2]]/Norm[newOriginInLHCbFrame]]/Degree)Degree;*)


(* ::Input:: *)
(*matTra=TranslationTransform[theBCO]*)
(*matTra=TranslationTransform[COC]*)
(*theBCOTra=First@matTra[theBCO]/.theH->hRef/.theZ->zRef*)
(*matRot1=RotationTransform[+\[CapitalTheta],{0,1,0},theBCOTra]*)
(*matRot2=RotationTransform[+\[CapitalPhi],{0,0,1},theBCOTra]*)
(*matRot3=RotationTransform[-\[Alpha],{1,0,0},{0,0,0}]*)
(*matRot=TransformationMatrix[matRot3 . matRot2 . matRot1][[1;;3,1;;3]];*)
(*matRotTra=TransformationMatrix[matRot3 . matRot2 . matRot1 . matTra][[1;;3,1;;3]];*)
(*matRot//Expand//Chop//Rationalize//MatrixForm*)
(*matRotTra//Expand//Chop//Rationalize//MatrixForm*)
(*matRotTra-matRot//Simplify//Rationalize//MatrixForm*)


(* ::Input:: *)
(*elevate[\[Alpha]_]=Chop@matRot3;*)
(*theBCOTraElv=elevate[-alphaZeroOffsetRef][theBCOTra]/.data//Chop*)
(*elevate[+alphaZeroOffsetRef][theBCOTraElv]//FullSimplify*)
(*elevate[-alphaZeroOffsetRef][theBCO]//FullSimplify*)
(*dirTheTrkRot=elevate[\[Alpha]][dirTheTrk]//Expand;*)
(*%//TableForm*)
(*dirTheChrRot=elevate[\[Alpha]][dirTheChr]//Expand;*)
(*%//TableForm*)
(*Transpose[{dirThePho,dirTheTrk,dirTheChr}]//Expand//TableForm*)
(*ruleAngles:=Thread[dirThePho->dirTheChrRot];*)


(* ::Input:: *)
(*theBCO*)
(*Simplify@matRotTra . theBCO*)
(*vect*)
(*Simplify@matRotTra . vect*)


(* ::Input:: *)
(*tf={theBCO, vect}/.data*)
(*tf=Simplify@matTra[tf]/.data*)
(*tf=Simplify@matRot1[tf]/.data*)
(*tf=Simplify@matRot2[tf]/.data*)
(*tf=Simplify@matRot3[tf]/.data(*/.\[CapitalTheta]->Pi/4/.\[CapitalPhi]->Pi/2/.\[Alpha]->Pi/2*)//Simplify*)


(* ::Input:: *)
(*x0=First@tf/.\[Alpha]->Pi/4/.data*)
(*dir=(Last@tf-First@tf)/.v->1//Expand*)
(*(*$Assumptions*)*)
(*(*FullSimplify[dir]*)*)
(*(*dir=(Last@tf-First@tf)/.v->1//Simplify*)*)
(*(*FullSimplify[Norm@dir,assumptionsGeometricTransform]*)*)


(* ::Input:: *)
(*(*cosAngleLinePlane[dir,eX]//Simplify*)
(*cosAngleLinePlane[dir,eX]/.\[Alpha]->0//Simplify*)
(*cosAngleLinePlane[dir,eY]//Simplify*)
(*cosAngleLinePlane[dir,eY]/.\[Alpha]->0//Simplify*)
(*cosAngleLinePlane[dir,eZ]//Simplify*)
(*cosAngleLinePlane[dir,eZ]/.\[Alpha]->0//Simplify*)*)


(* ::Input:: *)
(*data={d->Norm[newOriginInLHCbFrame]/1000,\[Alpha]->alphaZeroOffsetRef,\[CapitalTheta]->15Degree,\[CapitalPhi]->0,\[Gamma]->0.05,theH->hRef,theZ->zRef};*)
(*x0/.data*)
(*dirTheTrkRot/.data*)
(*Print@Graphics3D[{FaceForm[LightGray],*)
(*{Opacity[0.1],InfinitePlane[{0,0,0},{eX,eY}]},*)
(*{Opacity[0.1],InfinitePlane[{0,0,0},{eY,eZ}]},*)
(*{Opacity[0.1],InfinitePlane[{0,0,0},{eZ,eX}]},*)
(*{Opacity[0.1],InfinitePlane[{0,0,0},{eX,theBCOTraElv/.data}]},*)
(*{Opacity[0.4],InfinitePlane[{0,0,(focalLength/1000)//.theRICH1//.kf0->1/2},{eX,eY}]},*)
(*{Opacity[0.5],Sphere[{0,0,0},(r/1000)/.theRICH1]},*)
(*Directive[Red,Thick],Arrow[Tube[{{0,0,0},x0/.data}]],*)
(*Directive[Black,Dotted](*,Evaluate[Table[*)
(*{Arrow[{x0/.data,(x0/.data)+(4dirTheTrkRot/.data/.\[CapitalPhi]->j*Degree)}],*)
(*Arrow[{x0/.data,(x0/.data)+(2dirTheChrRot/.data/.\[CapitalPhi]->j*Degree/.\[Eta]->k*Degree)}]}*)
(*,{k,0,360,60},{j,0,180,30}*)
(*]]*)*)
(*},*)
(*PlotRangePadding->1,*)
(*Axes->True,AxesLabel->{x,y,z},*)
(*AspectRatio->1,*)
(*PlotRange->{{-1,+1},{0,4},{0,4}},*)
(*ViewCenter->x0/.data,*)
(*ViewPoint->{-10,1,5},*)
(*ViewVertical->{0,1,0},*)
(*ImageSize->Large*)
(*]*)


(* ::Input:: *)
(*x0//TableForm*)
(*dir//TableForm*)
(*x0+t*dir//TableForm*)
(*tZero=FullSimplify[-x0[[3]]/dir[[3]],0<\[Alpha]<\[Pi]/2]*)


(* ::Input:: *)
(*(*930<\[DoubleStruckP]\[DoubleStruckB]<1280*)*)
(*\[DoubleStruckP]\[DoubleStruckB]Min=930;*)
(*\[DoubleStruckP]\[DoubleStruckB]Max=1280;*)
(*Mean[{\[DoubleStruckP]\[DoubleStruckB]Min,\[DoubleStruckP]\[DoubleStruckB]Max}]*)
(*(\[DoubleStruckP]\[DoubleStruckB]Max-\[DoubleStruckP]\[DoubleStruckB]Min)/2*)
(*dValue=Sqrt[1493^2+933^2]//N*)
(*Sqrt[1493^2+933^2]Sin[58/4Degree+32Degree]//N*)
(*Sqrt[3650.^2-930^2]*)
(*Sqrt[3650.^2-2*930^2]*)
(*Sqrt[3650.^2-1280^2]*)
(*Sqrt[3650.^2-2*1280^2]*)


(* ::Input:: *)
(*(* generic ray *)*)
(*TableForm@dirThePho*)
(*(* track *)*)
(*TableForm@dirTheTrkRot*)
(*(* cherenkov photons from the track *)*)
(*TableForm[dirTheChrRot//Expand]*)


(* ::Input:: *)
(*dirTheTrk==dirTheChr/.\[Gamma]->0*)
(*dirTheTrkRot==dirTheChrRot/.\[Gamma]->0*)


(* ::Input:: *)
(*(* in absolute SdC *)*)
(*{wPntPCPPhoX,wPntPCPPhoY,wPntPCPPhoZ}=pntPCPPho0;*)
(*{wVecVIPPhoX,wVecVIPPhoY,wVecVIPPhoZ}=vecVIPPho0;*)
(*printD[pntPCPPho0//TableForm]*)
(*printD[vecVIPPho0//TableForm]*)
(*(* rewrite: yes wPntPCPPho is the perp component of pq0 to dirThePho *)*)
(*(pq0x-Cos[\[Phi]] Sin[\[Theta]]*Dot[pq0,dirThePho])-wPntPCPPhoX//Simplify*)
(*(pq0y-Sin[\[Phi]] Sin[\[Theta]]*Dot[pq0,dirThePho])-wPntPCPPhoY//Simplify*)
(*(pq0z-Cos[\[Theta]]*Dot[pq0,dirThePho])-wPntPCPPhoZ//Simplify*)


(* ::Input:: *)
(*(* Simplify by geometry *)*)
(*pcp0=blob@calcPeriCentPnt[{0,0,0},x0,dir]/.\[Alpha]->0;*)
(*pcp=blob@calcPeriCentPnt[{0,0,0},x0,dir];*)
(*pcp0//TableForm*)
(*pcp//TableForm*)
(*pcp0[[3]]*)
(*pcp[[3]]*)
(*blob@Norm@calcPeriCentPnt[{0,0,0},x0,dir]/.\[Alpha]->0*)
(*blob@Norm@calcPeriCentPnt[{0,0,0},x0,dir]*)


(* ::Input:: *)
(*ruleAngles//TableForm*)


(* ::Input:: *)
(*(*(* !@#$% SHIFT 90DEGR IN PHI TO FIX *)*)
(*ttest={\[CapitalTheta]->-17Pi/8,\[CapitalPhi]->5.8Pi/2,pq0x->0,pq0y->d Sin[\[Alpha]],pq0z->d Cos[\[Alpha]],\[Alpha]->0,\[Gamma]->0,Sin[x_]^2->1-Cos[x]^2};*)
(*pntPCPPho0//.ruleAngles//.ttest//.ruleAngles//.ttest//Simplify//Chop;*)
(*pcp//.ttest//Simplify*)*)


(* ::Input:: *)
(*FullSimplify@calcPeriCentPnt[{0,0,0},x0,dir]*)


(* ::Input:: *)
(*(*rotMatCentral1=RotationTransform[-\[CapitalTheta],{1,0,0}]*)
(*rotMatCentral2=RotationTransform[+\[CapitalPhi],{0,0,1}]*)
(*rotMatCentral3=RotationTransform[-\[Alpha],{1,0,0}]*)
(*rotMatCentral=TransformationMatrix[rotMatCentral3.rotMatCentral2.rotMatCentral1][[1;;3,1;;3]];*)
(*rotMatCentral//MatrixForm*)
(*rotMat==rotMatCentral*)
(*Det[rotMatCentral]//FullSimplify*)*)


(* ::Input:: *)
(*blob@VectorAngle[theBCOTraElv,dir]*)


(* ::Input::"Tags"-><|"UppercasePattern" -> <||>|>:: *)
(*m[\[CapitalTheta]_,\[CapitalPhi]_,\[Alpha]_]=RollPitchYawMatrix[{+\[CapitalTheta],+\[CapitalPhi],-\[Alpha]},{2,3,1}];*)
(*MatrixForm[m[\[CapitalTheta],\[CapitalPhi],\[Alpha]]]*)
(*m[\[CapitalTheta],0,0] . theBCO*)
(*matRot==m[\[CapitalTheta],\[CapitalPhi],\[Alpha]]*)
(*Clear[m]*)


(* ::Input::"Tags"-><|"UppercasePatternBlank" -> <||>|>:: *)
(*tfBare=Simplify@matRot2[matRot1[{theBCO,vect}]]//Simplify*)
(*dirBare=tfBare[[2]]-tfBare[[1]]/.v->1*)
(*dirBareTest[\[CapitalTheta]_,\[CapitalPhi]_]=tfBare[[2]]-tfBare[[1]]/.v->1*)


(* ::Input::"Tags"-><|"PrefixPlus" -> <||>|>:: *)
(*Print@Map[dirBareTest[\[Pi]/2,#]&,{0,\[Pi]/2,\[Pi],3\[Pi]/2}];*)
(*(*UP,-x,DOWN,+x*)*)
(*Print@Map[dirBareTest[\[Pi]/2,#]&,{-\[Pi]/2,0,+\[Pi]/2}];*)
(*(*{-\[Pi]/2,0,+\[Pi]/2}*)*)
(*(*+x|UP|-x*)*)


(* ::Input:: *)
(*cosAngleLineLine[dirBare,eX]*)
(*cosAngleLineLine[dirBare,eY]*)
(*cosAngleLineLine[dirBare,eZ]*)
(*cosAngleLinePlane[dirBare,eX]*)
(*cosAngleLinePlane[dirBare,eY]*)
(*cosAngleLinePlane[dirBare,eZ]*)
(*cosAnglePlanePlane[dirBare,eZ,eX,eY]*)
(*cosAnglePlanePlane[dirBare,eZ,eY,eZ]*)
(*cosAnglePlanePlane[dirBare,eZ,eZ,eX]*)
(*cosAnglePlanePlane[dirBare,eY,eZ,eY]*)


(* ::Input:: *)
(*Assuming[assumptionsGeometricTransform,cosAngleLineLine[theBCOTraElv,eX]]*)
(*Assuming[assumptionsGeometricTransform,cosAngleLineLine[theBCOTraElv,eY]]*)
(*Assuming[assumptionsGeometricTransform,cosAngleLineLine[theBCOTraElv,eZ]]*)
(*Assuming[assumptionsGeometricTransform,cosAngleLinePlane[theBCOTraElv,eX]]*)
(*Assuming[assumptionsGeometricTransform,cosAngleLinePlane[theBCOTraElv,eY]]*)
(*Assuming[assumptionsGeometricTransform,cosAngleLinePlane[theBCOTraElv,eZ]]*)
(*Assuming[assumptionsGeometricTransform,cosAnglePlanePlane[theBCOTraElv,eZ,eX,eY]]*)
(*Assuming[assumptionsGeometricTransform,cosAnglePlanePlane[theBCOTraElv,eZ,eY,eZ]]*)
(*Assuming[assumptionsGeometricTransform,cosAnglePlanePlane[theBCOTraElv,eZ,eZ,eX]]*)


(* ::Input:: *)
(*Assuming[assumptionsGeometricTransform,cosAngleLineLine[dir,eX]]*)
(*Assuming[assumptionsGeometricTransform,cosAngleLineLine[dir,eY]]*)
(*Assuming[assumptionsGeometricTransform,cosAngleLineLine[dir,eZ]]*)
(*Assuming[assumptionsGeometricTransform,cosAngleLinePlane[dir,eX]]*)
(*Assuming[assumptionsGeometricTransform,cosAngleLinePlane[dir,eY]]*)
(*Assuming[assumptionsGeometricTransform,cosAngleLinePlane[dir,eZ]]*)
(*Assuming[assumptionsGeometricTransform,cosAnglePlanePlane[dir,eZ,eX,eY]]*)
(*Assuming[assumptionsGeometricTransform,cosAnglePlanePlane[dir,eZ,eY,eZ]]*)
(*Assuming[assumptionsGeometricTransform,cosAnglePlanePlane[dir,eZ,eZ,eX]]*)


(* ::Input:: *)
(*FullSimplify[cosAngleLinePlane[dirBare,eX]^2+cosAngleLinePlane[dirBare,eY]^2+cosAngleLinePlane[dirBare,eZ]^2,0<=\[CapitalTheta]<=\[Pi]]*)
(*FullSimplify[cosAngleLineLine[dirBare,eX]^2+cosAngleLineLine[dirBare,eY]^2+cosAngleLineLine[dirBare,eZ]^2,0<=\[CapitalTheta]<=\[Pi]]*)


(* ::Input:: *)
(*FullSimplify[Norm@pntPCPPho0]*)


(* ::Input:: *)
(*cosAngleLineLine[dirTheChrRot,eX]//FullSimplify*)
(*cosAngleLineLine[dirTheChrRot,eY]//FullSimplify*)
(*cosAngleLineLine[dirTheChrRot,eZ]//FullSimplify*)


(* ::Input:: *)
(*(cosAngleLinePlane[dirTheChrRot,eX])^2//Expand//FullSimplify*)
(*(cosAngleLinePlane[dirTheChrRot,eY])^2//Expand//FullSimplify*)
(*(cosAngleLinePlane[dirTheChrRot,eZ])^2//Expand//FullSimplify*)


(* ::Input:: *)
(*(* /.\[CapitalPhi]->\[Pi]/2/.\[Eta]->\[Pi]/2 track in the x=0 plane; photon orthogonal to it *)*)
(*pqx[t_]=(pq0x+t*dirTheChrRot[[1]])//FullSimplify*)
(*pqy[t_]=(pq0y+t*dirTheChrRot[[2]])//FullSimplify*)
(*pqz[t_]=(pq0z+t*dirTheChrRot[[3]])//FullSimplify*)


(* ::Subsubtitle::Closed:: *)
(*prove*)


(* ::Input:: *)
(*theTrkRaw[s]*)
(*theTrk0[s]*)
(*thePhoRaw[t]*)
(*thePho0[t]*)


(* ::Input:: *)
(*elevate[\[Alpha]][theBCO]-theBCOTraElv//FullSimplify*)
(*elevate[\[Alpha]][dirTheChr]-dirTheChrRot//FullSimplify*)


(* ::Input:: *)
(*w0Sq[\[Gamma]_,\[Eta]_,\[CapitalTheta]_,\[CapitalPhi]_,\[Alpha]_]=Simplify[(Norm[calcPeriCentPnt[{0,0,0},theBCO,dirTheChr]])^2,d>0]*)
(*w1Sq[\[Gamma]_,\[Eta]_,\[CapitalTheta]_,\[CapitalPhi]_,\[Alpha]_]=Simplify[(Norm[calcPeriCentPnt[{0,0,0},theBCOTraElv,dirTheChrRot]])^2,d>0]*)


(* ::Input:: *)
(*DeleteDuplicates@Cases[w0Sq[\[Gamma],\[Eta],\[CapitalTheta],\[CapitalPhi],\[Alpha]],_Symbol,\[Infinity]]*)
(*DeleteDuplicates@Cases[w1Sq[\[Gamma],\[Eta],\[CapitalTheta],\[CapitalPhi],\[Alpha]],_Symbol,\[Infinity]]*)


(* ::Input:: *)
(*listVars[expr_]:=Select[DeleteDuplicates@Level[expr,Depth@expr],Head[#]==Symbol&]*)
(*listVars[w0Sq[\[Gamma],\[Eta],\[CapitalTheta],\[CapitalPhi],\[Alpha]]]*)
(*listVars[w1Sq[\[Gamma],\[Eta],\[CapitalTheta],\[CapitalPhi],\[Alpha]]]*)


(* ::Text:: *)
(*d^2 ((Cos[\[Eta]]^2 Cos[\[CapitalTheta]]^2 Sin[\[Gamma]]^2+Sin[\[Gamma]]^2 Sin[\[Eta]]^2-2 Cos[\[Gamma]] Cos[\[Eta]] Cos[\[CapitalTheta]] Sin[\[Gamma]] Sin[\[CapitalTheta]]+Cos[\[Gamma]]^2 Sin[\[CapitalTheta]]^2)^2+(Cos[\[Gamma]] Cos[\[CapitalTheta]]+Cos[\[Eta]] Sin[\[Gamma]] Sin[\[CapitalTheta]])^2 (Cos[\[Eta]] Cos[\[CapitalTheta]] Cos[\[CapitalPhi]] Sin[\[Gamma]]-Cos[\[Gamma]] Cos[\[CapitalPhi]] Sin[\[CapitalTheta]]+Sin[\[Gamma]] Sin[\[Eta]] Sin[\[CapitalPhi]])^2+(Cos[\[Gamma]] Cos[\[CapitalTheta]]+Cos[\[Eta]] Sin[\[Gamma]] Sin[\[CapitalTheta]])^2 (Cos[\[CapitalPhi]] Sin[\[Gamma]] Sin[\[Eta]]+(-Cos[\[Eta]] Cos[\[CapitalTheta]] Sin[\[Gamma]]+Cos[\[Gamma]] Sin[\[CapitalTheta]]) Sin[\[CapitalPhi]])^2)*)


(* ::Text:: *)
(*-(1/32) d^2 (-20+4 Cos[2 \[Gamma]]-2 Cos[2 \[Gamma]-2 \[Eta]]+4 Cos[2 \[Eta]]-2 Cos[2 (\[Gamma]+\[Eta])]+6 Cos[2 \[Gamma]-2 \[CapitalTheta]]+Cos[2 \[Gamma]-2 \[Eta]-2 \[CapitalTheta]]+4 Cos[2 \[Gamma]-\[Eta]-2 \[CapitalTheta]]+4 Cos[2 \[Gamma]+\[Eta]-2 \[CapitalTheta]]-2 Cos[2 \[Eta]-2 \[CapitalTheta]]+Cos[2 (\[Gamma]+\[Eta]-\[CapitalTheta])]+4 Cos[2 \[CapitalTheta]]+6 Cos[2 (\[Gamma]+\[CapitalTheta])]+Cos[2 (\[Gamma]-\[Eta]+\[CapitalTheta])]-2 Cos[2 (\[Eta]+\[CapitalTheta])]+Cos[2 (\[Gamma]+\[Eta]+\[CapitalTheta])]-4 Cos[2 \[Gamma]-\[Eta]+2 \[CapitalTheta]]-4 Cos[2 \[Gamma]+\[Eta]+2 \[CapitalTheta]])*)


(* ::Input:: *)
(*(* Independent from \[Alpha] and \[CapitalPhi] ! *)*)
(*(*Clear[w0Sq];*)
(*w0Sq[\[Gamma]_,\[Eta]_,\[CapitalTheta]_,\[CapitalPhi]_,\[Alpha]_]=d^2 ((Cos[\[Eta]]^2 Cos[\[CapitalTheta]]^2 Sin[\[Gamma]]^2+Sin[\[Gamma]]^2 Sin[\[Eta]]^2-2 Cos[\[Gamma]] Cos[\[Eta]] Cos[\[CapitalTheta]] Sin[\[Gamma]] Sin[\[CapitalTheta]]+Cos[\[Gamma]]^2 Sin[\[CapitalTheta]]^2)^2+(Cos[\[Gamma]] Cos[\[CapitalTheta]]+Cos[\[Eta]] Sin[\[Gamma]] Sin[\[CapitalTheta]])^2 (Cos[\[Eta]] Cos[\[CapitalTheta]] Cos[\[CapitalPhi]] Sin[\[Gamma]]-Cos[\[Gamma]] Cos[\[CapitalPhi]] Sin[\[CapitalTheta]]+Sin[\[Gamma]] Sin[\[Eta]] Sin[\[CapitalPhi]])^2+(Cos[\[Gamma]] Cos[\[CapitalTheta]]+Cos[\[Eta]] Sin[\[Gamma]] Sin[\[CapitalTheta]])^2 (Cos[\[CapitalPhi]] Sin[\[Gamma]] Sin[\[Eta]]+(-Cos[\[Eta]] Cos[\[CapitalTheta]] Sin[\[Gamma]]+Cos[\[Gamma]] Sin[\[CapitalTheta]]) Sin[\[CapitalPhi]])^2)*)
(*Variables[%]*)*)


(* ::Input:: *)
(*(*w0Sq[\[Gamma],\[Eta],\[CapitalTheta],\[CapitalPhi],\[Alpha]]//FullSimplify*)*)


(* ::Input:: *)
(*D[w0Sq[\[Gamma],\[Eta],\[CapitalTheta],\[CapitalPhi],\[Alpha]],\[Gamma]]//FullSimplify*)
(*D[w0Sq[\[Gamma],\[Eta],\[CapitalTheta],\[CapitalPhi],\[Alpha]],\[Eta]]//FullSimplify*)
(*D[w0Sq[\[Gamma],\[Eta],\[CapitalTheta],\[CapitalPhi],\[Alpha]],\[CapitalTheta]]//FullSimplify*)
(*D[w0Sq[\[Gamma],\[Eta],\[CapitalTheta],\[CapitalPhi],\[Alpha]],\[CapitalPhi]]//FullSimplify*)
(*D[w0Sq[\[Gamma],\[Eta],\[CapitalTheta],\[CapitalPhi],\[Alpha]],\[Alpha]]//FullSimplify*)


(* ::Input:: *)
(*(* Independent from \[Alpha] and \[CapitalPhi] ! *)*)
(*(*Clear[w1Sq];*)
(*w1Sq[\[Gamma]_,\[Eta]_,\[CapitalTheta]_,\[CapitalPhi]_,\[Alpha]_]=-(1/32) d^2 (-20+4 Cos[2 \[Gamma]]-2 Cos[2 \[Gamma]-2 \[Eta]]+4 Cos[2 \[Eta]]-2 Cos[2 (\[Gamma]+\[Eta])]+6 Cos[2 \[Gamma]-2 \[CapitalTheta]]+Cos[2 \[Gamma]-2 \[Eta]-2 \[CapitalTheta]]+4 Cos[2 \[Gamma]-\[Eta]-2 \[CapitalTheta]]+4 Cos[2 \[Gamma]+\[Eta]-2 \[CapitalTheta]]-2 Cos[2 \[Eta]-2 \[CapitalTheta]]+Cos[2 (\[Gamma]+\[Eta]-\[CapitalTheta])]+4 Cos[2 \[CapitalTheta]]+6 Cos[2 (\[Gamma]+\[CapitalTheta])]+Cos[2 (\[Gamma]-\[Eta]+\[CapitalTheta])]-2 Cos[2 (\[Eta]+\[CapitalTheta])]+Cos[2 (\[Gamma]+\[Eta]+\[CapitalTheta])]-4 Cos[2 \[Gamma]-\[Eta]+2 \[CapitalTheta]]-4 Cos[2 \[Gamma]+\[Eta]+2 \[CapitalTheta]])*)
(*Variables[%]*)*)


(* ::Input:: *)
(*(*w1Sq[\[Gamma],\[Eta],\[CapitalTheta],\[CapitalPhi],\[Alpha]]//FullSimplify*)*)


(* ::Input:: *)
(*D[w1Sq[\[Gamma],\[Eta],\[CapitalTheta],\[CapitalPhi],\[Alpha]],\[Gamma]]//FullSimplify*)
(*D[w1Sq[\[Gamma],\[Eta],\[CapitalTheta],\[CapitalPhi],\[Alpha]],\[Eta]]//FullSimplify*)
(*D[w1Sq[\[Gamma],\[Eta],\[CapitalTheta],\[CapitalPhi],\[Alpha]],\[CapitalTheta]]//FullSimplify*)
(*D[w1Sq[\[Gamma],\[Eta],\[CapitalTheta],\[CapitalPhi],\[Alpha]],\[CapitalPhi]]//FullSimplify*)
(*D[w1Sq[\[Gamma],\[Eta],\[CapitalTheta],\[CapitalPhi],\[Alpha]],\[Alpha]]//FullSimplify*)


(* ::Input:: *)
(*Simplify[w1Sq[\[Gamma],\[Eta],\[CapitalTheta],\[CapitalPhi],\[Alpha]]-w0Sq[\[Gamma],\[Eta],\[CapitalTheta],\[CapitalPhi],\[Alpha]]]*)


(* ::Input:: *)
(*FullSimplify[cosAngleLineLine[dirTheChrRot,theBCOTraElv],assumptionsGeometricTransform]*)


(* ::Input:: *)
(*cosAngleLineLine[dirThePho,eZ]*)
(*cosAngleLineLine[dirTheChrRot,eZ]*)


(* ::Input:: *)
(*dirThePho//TableForm*)
(*dirTheChrRot//TableForm*)


(* ::Input:: *)
(*cosTheta=dirTheChrRot[[3]]*)
(*sinThetaSq=dirTheChrRot[[1]]^2+dirTheChrRot[[2]]^2//FullSimplify*)
(*sinThetaSq+dirTheChrRot[[3]]^2//Simplify*)


(* ::Input:: *)
(*(* RULES *)*)
(*ruleAngles:=Thread[dirThePho->dirTheChrRot];*)
(*ruleAngles//TableForm*)
(*rulePCP:={wPntPCPPhoX->\[DoubleStruckP]\[DoubleStruckB]*Cos[\[Beta]x],wPntPCPPhoY->\[DoubleStruckP]\[DoubleStruckB]*Cos[\[Beta]y],wPntPCPPhoZ->\[DoubleStruckP]\[DoubleStruckB]*Cos[\[Beta]z]};*)
(*ruleFocus:={f->r/(2*Sec[\[Theta]])};*)
(*ruleFocus//TableForm*)


(* ::Input:: *)
(*Clear[wPntPCPPhoX,wPntPCPPhoY,wPntPCPPhoZ]*)
(*Collect[result//.ruleASqBSq,{wPntPCPPhoX,wPntPCPPhoY}]//TableForm*)


(* ::Input:: *)
(*(* \[DoubleStruckP]\[DoubleStruckB] depends on \[Phi]!!! *)*)
(*result\[DoubleStruckP]\[DoubleStruckB][\[DoubleStruckP]\[DoubleStruckB]_]=FullSimplify[result//.ruleASqBSq//.rulePCP,ExcludedForms->{(a_)^2-(b_)^2}];*)
(*result\[DoubleStruckP]\[DoubleStruckB][\[DoubleStruckP]\[DoubleStruckB]]//TableForm*)
(*result\[DoubleStruckP]\[DoubleStruckB][\[DoubleStruckP]\[DoubleStruckB]0]//TableForm*)


(* ::Input:: *)
(*dResult\[DoubleStruckP]\[DoubleStruckB][\[DoubleStruckP]\[DoubleStruckB]_]=FullSimplify[D[result\[DoubleStruckP]\[DoubleStruckB][\[DoubleStruckP]\[DoubleStruckB]],\[DoubleStruckP]\[DoubleStruckB]]//.ruleASqBSq//.rulePCP//.ruleASqBSq,ExcludedForms->{(a_)^2-(b_)^2}];*)
(*dResult\[DoubleStruckP]\[DoubleStruckB][\[DoubleStruckP]\[DoubleStruckB]]//.ruleFocus//TableForm*)


(* ::Input:: *)
(*\[Delta]=1000*Sin[\[Gamma]]*)
(*ppp=\[Delta]*dResult\[DoubleStruckP]\[DoubleStruckB][\[DoubleStruckP]\[DoubleStruckB]0]//.ruleFocus/.ruleAngles/.\[CapitalTheta]->10 Degree/.\[Gamma]->0.5/.\[CapitalPhi]->2Pi/2/.\[Alpha]->32Degree/.r->3650/.\[DoubleStruckP]\[DoubleStruckB]0->1000/.\[Beta]z->ArcCos[1/3]/.\[Beta]x->ArcCos[1/3]/.\[Beta]y->ArcCos[1/3]//Simplify;*)
(*Plot[{ppp,Norm@ppp},{\[Eta],0,2Pi}]*)


(* ::Input:: *)
(*ruleAngles/.\[CapitalTheta]->10 Degree/.\[Gamma]->0.5/.\[CapitalPhi]->Pi/2/.\[Alpha]->32Degree/.r->3650//TableForm*)


(* ::Input:: *)
(*Sqrt[w1Sq[0.05,-Pi,15 Degree,-Pi/2,32Degree]]/.d->dValue*)


(* ::Input:: *)
(*D[w1Sq[\[Gamma],\[Eta],\[CapitalTheta],\[CapitalPhi],\[Alpha]]^2,\[Eta]]//FullSimplify*)
(*D[w0Sq[\[Gamma],\[Eta],\[CapitalTheta],\[CapitalPhi],\[Alpha]]^2,\[Eta]]//FullSimplify*)


(* ::Input:: *)
(*rule\[DoubleStruckP]\[DoubleStruckB]=\[DoubleStruckP]\[DoubleStruckB]->Sqrt[w1Sq[\[Gamma],\[Eta],\[CapitalTheta],\[CapitalPhi],\[Alpha]]];*)
(*D[First@result\[DoubleStruckP]\[DoubleStruckB][\[DoubleStruckP]\[DoubleStruckB]]/.rule\[DoubleStruckP]\[DoubleStruckB],\[Eta]]//FullSimplify*)
(**)


(* ::Input:: *)
(*(* Generic f *)*)
(*seriesResult\[DoubleStruckP]\[DoubleStruckB]=Series[result\[DoubleStruckP]\[DoubleStruckB][w],{w,0,3}]//.ruleASqBSq//Simplify//TableForm*)
(*(* Around \[DoubleStruckP]\[DoubleStruckB]=0 first and second order terms are zero for r=2*f*Sec[\[Theta]] !!! It is focusing ! *)*)
(*seriesResult\[DoubleStruckP]\[DoubleStruckB]=Series[result\[DoubleStruckP]\[DoubleStruckB][w],{w,0,3}]//.ruleASqBSq//.ruleFocus//Simplify//TableForm*)


(* ::Input:: *)
(*SeriesCoefficient[result\[DoubleStruckP]\[DoubleStruckB][w],{w,\[ScriptW],1}]//Simplify//.ruleASqBSq//.ruleAngles//Simplify//TableForm*)
(*testFunction[\[ScriptW]_,\[Eta]_,f_:(r/2)]=SeriesCoefficient[result\[DoubleStruckP]\[DoubleStruckB][w],{w,\[ScriptW],1}]//.ruleASqBSq//.ruleAngles//Simplify;*)


(* ::Input:: *)
(*(* General *)*)
(*seriesResult\[DoubleStruckP]\[DoubleStruckB]=Series[result\[DoubleStruckP]\[DoubleStruckB][w],{w,\[ScriptW],2}]//.ruleASqBSq//Simplify//TableForm*)


(* ::Input:: *)
(*series0Result\[DoubleStruckP]\[DoubleStruckB]=SeriesCoefficient[result\[DoubleStruckP]\[DoubleStruckB][w]//.ruleFocus,{w,0,0}]//Simplify;*)
(*%//TableForm*)
(*series1Result\[DoubleStruckP]\[DoubleStruckB]=SeriesCoefficient[result\[DoubleStruckP]\[DoubleStruckB][w]//.ruleFocus,{w,0,1}]//Simplify;*)
(*%//TableForm*)
(*series2Result\[DoubleStruckP]\[DoubleStruckB]=SeriesCoefficient[result\[DoubleStruckP]\[DoubleStruckB][w]//.ruleFocus,{w,0,2}]//Simplify;*)
(*%//TableForm*)


(* ::Input:: *)
(*series0Result\[DoubleStruckP]\[DoubleStruckB]=SeriesCoefficient[result\[DoubleStruckP]\[DoubleStruckB][w],{w,\[ScriptW],0}]//Simplify;*)
(*%//TableForm*)
(*series1Result\[DoubleStruckP]\[DoubleStruckB]=SeriesCoefficient[result\[DoubleStruckP]\[DoubleStruckB][w],{w,\[ScriptW],1}]//Simplify;*)
(*%//TableForm*)
(*series2Result\[DoubleStruckP]\[DoubleStruckB]=SeriesCoefficient[result\[DoubleStruckP]\[DoubleStruckB][w],{w,\[ScriptW],2}]//Simplify;*)
(*%//TableForm*)


(* ::Input:: *)
(*series0Result\[DoubleStruckP]\[DoubleStruckB]//.ruleFocus/.\[ScriptW]->0//Simplify*)
(*series1Result\[DoubleStruckP]\[DoubleStruckB]//.ruleFocus/.\[ScriptW]->0//Simplify*)
(*series2Result\[DoubleStruckP]\[DoubleStruckB]//.ruleFocus/.\[ScriptW]->0//Simplify*)


(* ::Input:: *)
(*(*ArcCos[1/2]*)
(*(58/8+32.)Degree*)*)
(*\[Beta]z//.test*)


(* ::Input:: *)
(*test={ruleFocus,r->3650,\[ScriptW]->1105,\[CapitalDelta]\[ScriptW]->175,\[Theta]->.68,\[Beta]z->Sqrt[1-\[Beta]x^2-\[Beta]y^2],\[Beta]x->\[Pi]/6,\[Beta]y->\[Pi]/6,\[Beta]z->Sqrt[1-\[Beta]x^2-\[Beta]y^2]};*)
(*series0Result\[DoubleStruckP]\[DoubleStruckB]/.ruleFocus//.test//.\[Phi]->\[Pi]/2*)
(*series1Result\[DoubleStruckP]\[DoubleStruckB]*\[CapitalDelta]\[ScriptW]/.ruleFocus//.test//.\[Phi]->\[Pi]/2*)
(*series2Result\[DoubleStruckP]\[DoubleStruckB]*\[CapitalDelta]\[ScriptW]^2/.ruleFocus//.test//.\[Phi]->\[Pi]/2*)
(*Plot[{*)
(*series0Result\[DoubleStruckP]\[DoubleStruckB]/.ruleFocus//.test,*)
(*series1Result\[DoubleStruckP]\[DoubleStruckB]*\[CapitalDelta]\[ScriptW]/.ruleFocus//.test,*)
(*series2Result\[DoubleStruckP]\[DoubleStruckB]*\[CapitalDelta]\[ScriptW]^2/.ruleFocus//.test*)
(*},{\[Phi],0,2Pi},PlotRange->All]*)
(**)


(* ::Input:: *)
(*ClearAll[terms]*)
(*SetAttributes[terms,HoldAll]*)
(*terms[Plus[a__]]:={a}*)
(*terms[a_?AtomQ]:={a}*)
(*terms[a_]:=a*)


(* ::Input:: *)
(*Denominator[testFunction[\[ScriptW],\[Eta]]]//TableForm*)


(* ::Input:: *)
(*functNum=Expand[Numerator[testFunction[\[ScriptW],\[Eta]][[1]]]]*)
(*functDen=Expand[Denominator[testFunction[\[ScriptW],\[Eta]][[1]]]]*)


(* ::Input:: *)
(*ruleMajorate=0<\[Beta]x<\[Pi]/2&&0<\[Beta]y<\[Pi]/2&&0<\[Beta]z<\[Pi]/2&&\[ScriptW]>0&&r>0&&\[ScriptW]<r;*)
(*Total[FullSimplify[Abs[terms[Evaluate[functNum]]],ruleMajorate]/.Cos[x_]->1/.Sin[x_]->1]*)
(*FullSimplify[%,\[ScriptW]>0&&r>0&&\[ScriptW]<r]*)


(* ::Input:: *)
(*rulePhiPntPQ0PhoXY*)
(*pbpb/.\[Zeta]->0/.\[Chi]->-Pi/2*)
(*ReleaseHold@pqResult/.\[Zeta]->0/.\[Chi]->-Pi/2//Variables*)
(*TableForm@ReleaseHold@pqResult/.\[Zeta]->0/.\[Chi]->-Pi/2*)
(*g[\[Rho]_,\[Theta]_,\[Phi]_,r_,f_:(r/2)]=ReleaseHold@pqResult/.\[Zeta]->0/.\[Chi]->-Pi/2;*)
(*TableForm@f[\[Rho],\[Theta],\[Phi],r,f]*)
(*g[\[Rho],\[Theta],\[Phi],r,(r/2)]//Simplify;*)
(**)
(*(*\[Rho]0=distBCO*Tan[\[Theta]0]*)*)
(*(*pbpb/\[Rho]0=Cos[\[Theta]0]*)*)
(*g[distBCO*Tan[\[Theta]],\[Theta],\[Phi],r,(r/2)]//FullSimplify//TableForm*)


(* ::Input:: *)
(*$Assumptions={(aa|cc|vv|pp|abc|zz)\[Element]Vectors[3,Reals],(k|t)\[Element]Reals};*)
(*cc={xc,yc,zc}*)
(*vv={vx,vy,vz}*)
(*pp={xp,yp,zp}*)
(*abc={ax,ay,az}*)
(*zz=pp+t*vv-cc;*)
(*TensorExpand[zz . zz]*)
(**)
(*Solve[Expand[(x-xc)^2/ax^2+(y-yc)^2/ay^2+(z-zc)^2/az^2-r^2]==0,t]//FullSimplify*)
(*Solve[Expand[(x[t]-xc)^2/ax^2+(y[t]-yc)^2/ay^2+(z[t]-zc)^2/az^2-r^2]==0,t]//FullSimplify*)
(*x[t_]=xp+t*vx*)
(*y[t_]=yp+t*vy*)
(*z[t_]=zp+t*vz*)
(**)
(*xx[t_]=(xp+t*vx-xc)/ax*)
(*yy[t_]=(yp+t*vy-yc)/ay*)
(*zz[t_]=(zp+t*vz-zc)/az*)
(*aaa=Expand[(x[t]-xc)^2/ax^2+(y[t]-yc)^2/ay^2+(z[t]-zc)^2/az^2-r^2]*)
(**)
(*(xx[t])^2+(yy[t])^2+(zz[t])^2-r^2*)


(* ::Input:: *)
(*aa=result[[1]]*)
(*aaa=aa/.az->1*)


(* ::Input:: *)
(*Cancel[aaa]/.ruleASqBSq/.\[DoubleStruckP]\[DoubleStruckB]^2->wPntPCPPhoX^2+ wPntPCPPhoY^2+ wPntPCPPhoZ^2/.wPntPCPPhoZ->        -((wPntPCPPhoX Cos[\[Phi]]+wPntPCPPhoY Sin[\[Phi]]) Tan[\[Theta]])//FullSimplify;*)
(*aaaa[wPntPCPPhoX_,wPntPCPPhoY_]=%*)


(* ::Input:: *)
(**)
(*aaaa[wX,wY]*)


(* ::Input:: *)
(*taylor[aaaa[wX,wY],{wX,wY},1]//FullSimplify*)
(*taylorSeries[aaaa[wX,wY],{wX,wY},{wX0,wY0},1]//FullSimplify*)


(* ::Input:: *)
(*Series[aaaa[wX,wY],{wX,wY},{wX0,wY0},1]//FullSimplify*)


(* ::Input:: *)
(*aaaa[wX,wY]/.wX Cos[\[Phi]]+wY Sin[\[Phi]]->H/.wX Cos[\[Phi]] Sin[\[Theta]]+wY Sin[\[Theta]] Sin[\[Phi]]->H  Sin[\[Theta]](* H dipende da wX, wY *)*)


(* ::Input:: *)
(*aaaa[wX0,wY0]//FullSimplify*)
(*D[aaaa[wX,wY],wX]//FullSimplify*)
(*D[aaaa[wX,wY],wY]//FullSimplify*)


(* ::Input:: *)
(*D[Log[Numerator[aaaa[wX,wY]]]-Log[Denominator[aaaa[wX,wY]]],wX]*)


(* ::Input:: *)
(*rx=(wPntPCPPhoX (2 az f \[Sqrt](r^2-\[DoubleStruckP]\[DoubleStruckB]^2)+(-\[DoubleStruckP]\[DoubleStruckB]^2-az^2 (r-\[DoubleStruckP]\[DoubleStruckB]) (r+\[DoubleStruckP]\[DoubleStruckB])) Cos[\[Theta]]))/(2 az wPntPCPPhoZ \[Sqrt](r^2-\[DoubleStruckP]\[DoubleStruckB]^2)+(az^2 r^2-(1+az^2) \[DoubleStruckP]\[DoubleStruckB]^2) Cos[\[Theta]])+(((-f+wPntPCPPhoZ) \[DoubleStruckP]\[DoubleStruckB]^2+az^2 (f+wPntPCPPhoZ) (r-\[DoubleStruckP]\[DoubleStruckB]) (r+\[DoubleStruckP]\[DoubleStruckB])) Cos[\[Phi]] Sin[\[Theta]])/(2 az wPntPCPPhoZ \[Sqrt](r^2-\[DoubleStruckP]\[DoubleStruckB]^2)+(az^2 r^2-(1+az^2) \[DoubleStruckP]\[DoubleStruckB]^2) Cos[\[Theta]])*)
(*ry=(wPntPCPPhoY (2 az f \[Sqrt](r^2-\[DoubleStruckP]\[DoubleStruckB]^2)+(-\[DoubleStruckP]\[DoubleStruckB]^2-az^2 (r-\[DoubleStruckP]\[DoubleStruckB]) (r+\[DoubleStruckP]\[DoubleStruckB])) Cos[\[Theta]]))/(2 az wPntPCPPhoZ \[Sqrt](r^2-\[DoubleStruckP]\[DoubleStruckB]^2)+(az^2 r^2-(1+az^2) \[DoubleStruckP]\[DoubleStruckB]^2) Cos[\[Theta]])+(((-f+wPntPCPPhoZ) \[DoubleStruckP]\[DoubleStruckB]^2+az^2 (f+wPntPCPPhoZ) (r-\[DoubleStruckP]\[DoubleStruckB]) (r+\[DoubleStruckP]\[DoubleStruckB])) Sin[\[Theta]] Sin[\[Phi]])/(2 az wPntPCPPhoZ \[Sqrt](r^2-\[DoubleStruckP]\[DoubleStruckB]^2)+(az^2 r^2-(1+az^2) \[DoubleStruckP]\[DoubleStruckB]^2) Cos[\[Theta]])*)
(*rx=rx//FullSimplify*)
(*ry=ry//FullSimplify*)
(*den=Denominator[rx]*)
(**)
(*num=Numerator[rx]*)
(**)
(*num*)
(*den*)
(*fact=(2 az wPntPCPPhoZ \[Sqrt]((r-\[DoubleStruckP]\[DoubleStruckB]) (r+\[DoubleStruckP]\[DoubleStruckB]))-(az^2 r^2-(1+az^2) \[DoubleStruckP]\[DoubleStruckB]^2) Cos[\[Theta]]);*)
(**)
(*rule={wPntPCPPhoX->wX,wPntPCPPhoY->wY,wPntPCPPhoZ->wZ};*)
(**)


(* ::Input:: *)
(*den1=FullSimplify[den*fact]/.ruleASqBSq/.\[DoubleStruckP]\[DoubleStruckB]^2->wPntPCPPhoX^2+ wPntPCPPhoY^2+ wPntPCPPhoZ^2/.rulePntPCPCylCalcZ/.rule*)
(*MonomialList[den1,{wX,wY,wZ}]//TableForm*)


(* ::Input:: *)
(*num1=FullSimplify@Expand[num*fact]//.ruleASqBSq//.\[DoubleStruckP]\[DoubleStruckB]^4->(wPntPCPPhoX^2+ wPntPCPPhoY^2+ wPntPCPPhoZ^2)^2//.ruleASqBSq//.\[DoubleStruckP]\[DoubleStruckB]^2->wPntPCPPhoX^2+ wPntPCPPhoY^2+ wPntPCPPhoZ^2//.rulePntPCPCylCalcZ//.rule*)
(*MonomialList[num1,{wX,wY,wZ}]//TableForm;*)


(* ::Input:: *)
(*%/.wX->0*)
(**)


(* ::Input:: *)
(*TableForm@Sort@Names["rule*"]*)


(* ::Input:: *)
(*rulePntPCPCyl={wX Cos[\[Phi]]+wY Sin[\[Phi]]->H,wX Cos[\[Phi]] Sin[\[Theta]]+wY Sin[\[Theta]] Sin[\[Phi]]->H  Sin[\[Theta]]}(* H dipende da wX, wY *)*)
(*\[DoubleStruckP]\[DoubleStruckB]^2->wPntPCPPhoX^2+ wPntPCPPhoY^2+ wPntPCPPhoZ^2*)
(*rulePntPCPCylCalcZ=wPntPCPPhoZ->        -((wPntPCPPhoX Cos[\[Phi]]+wPntPCPPhoY Sin[\[Phi]]) Tan[\[Theta]])*)


(* ::Subsubtitle::Closed:: *)
(*quadricsRayTrace*)


(* ::Input:: *)
(*func[ax_,ay_,az_,rr_]:=Module[{g,s,conic},*)
(*g[s_]=If[s!=0,Sign[s]/s^2,0];*)
(*conic=g[ax]*x^2+g[ay]*y^2+g[az]*z^2-rr^2;*)
(*Return[conic];*)
(*]*)
(*surf[x_,y_,z_]=func[1,1,61,8]*)
(*cSurf[\[Rho]_,z_]=surf[x,y,z]/.x^2+y^2->\[Rho]*)


(* ::Input:: *)
(*shapeEq=bx*x^2+by*y^2+bz*z^2-1;*)
(*crossing:=Block[{x,y,z,t,p0,p1,tSol1,tSol2,pSol1,pSol2,res},*)
(*(* declaration as vector non needed; actually breaks it .. probabily the equation to solve implies it ... *)*)
(*(*$Assumptions={(p0|p1)\[Element]Vectors[3,Reals],(x|y|z|t)\[Element]Reals};*)*)
(*sol=Solve[{{x,y,z}==t*p1+(1-t) p0,shapeEq==0},{t,x,y,z}];*)
(*res=FullSimplify[sol];*)
(*tSol1=t/.res[[1]];pSol1={x,y,z}/.res[[1]];*)
(*tSol2=t/.res[[2]];pSol2={x,y,z}/.res[[2]];*)
(*{{tSol1,pSol1},{tSol2,pSol2}}*)
(*];*)
(*$Assumptions={(p0|p1)\[Element]Vectors[3,Reals],(x|y|z|t)\[Element]Reals}*)
(*crossing/.p0->{1,2,3}//TableForm*)


(* ::Input:: *)
(*grad=Grad[(shapeEq),{x,y,z}]*)


(* ::Input:: *)
(*normVect=grad/.Thread[{x,y,z}->crossing[[1]][[2]]]*)


(* ::Input:: *)
(*FullSimplify[normVect=Normalize[grad]/.bx->b\[Rho]/.by->b\[Rho],b\[Rho]>0&&bz>0]*)


(* ::Input:: *)
(*reflect[\[Alpha]_,\[Nu]_]:=Module[{\[Alpha]1},*)
(*\[Alpha]1=\[Alpha]-2*\[Nu]*Dot[\[Alpha],\[Nu]];*)
(*Return[\[Alpha]1]*)
(*];*)
(*reflect[\[Alpha],+\[Nu]]-reflect[\[Alpha],-\[Nu]]//TensorExpand*)


(* ::Subtitle::Closed:: *)
(*RUMENTA*)


(* ::Input:: *)
(*TableForm@Sort@Names["`Global`"]*)


(* ::Input:: *)
(*TableForm@Names["Global`*"]*)


(* ::Input:: *)
(*eZ={0,0,1};*)
(*eX={1,0,0};*)
(*mat=RotationMatrix[\[Alpha],-eX];*)
(*MatrixForm[mat]*)
(*dir[\[Theta]_,\[Phi]_]={Sin[\[Theta]]Cos[\[Phi]],Sin[\[Theta]]Sin[\[Phi]],Cos[\[Theta]]};*)
(*Simplify[dir[\[Theta],\[Phi]] . dir[\[Theta],\[Phi]]]*)
(*dir1[\[Theta]_,\[Phi]_,\[Alpha]_]=mat . dir[\[Theta],\[Phi]];*)
(*MatrixForm[dir1[\[Theta],\[Phi],\[Alpha]]]*)
(*CosThe1=dir1[\[Theta],\[Phi],\[Alpha]] . eZ*)
(*dir1Sph[\[Theta]_,\[Phi]_,\[Alpha]_]=ToSphericalCoordinates[dir1[\[Theta],\[Phi],\[Alpha]]]//FullSimplify*)
(*Cos[dir1Sph[\[Theta],\[Phi],\[Alpha]][[2]]]-(Cos[\[Alpha]] Cos[\[Theta]]-Sin[\[Alpha]] Sin[\[Theta]] Sin[\[Phi]])*)
(*Tan@FullSimplify[ArcTan[dir[\[Theta],\[Phi]][[1]],dir[\[Theta],\[Phi]][[2]]],0<\[Theta]<Pi&&0<=\[Phi]<2Pi]*)
(*Tan@ArcTan[Cos[\[Phi]],Sin[\[Phi]]]*)
(*FullSimplify[TrigToExp[ArcTan[Cos[\[Phi]] Sin[\[Theta]],Sin[\[Theta]] Sin[\[Phi]]]],0<\[Theta]<Pi&&0<=\[Phi]<2Pi]*)
(*rule=ArcTan[Cos[\[Phi]],Sin[\[Phi]]]->\[Phi];*)
(*FullSimplify[dir1Sph[0,\[Phi],Pi/2],0<\[Theta]<Pi&&0<=\[Phi]<2Pi]/.rule*)
(*dir1Sph[0,Pi/2,Pi/2]*)
