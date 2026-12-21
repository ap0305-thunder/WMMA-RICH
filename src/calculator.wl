(* ::Package:: *)

(* ===== RICH managed source =====
   Name: calculator
   Role: interactive-top-level
   Context: calculator`
   Version symbol: calculator`Private`versionTAG
*)
calculator`Private`versionTAG = "v.08-08-2026";

(* Derived textually from validation/native-sources/calculator-native.wl,
   produced by Wolfram Save As. The SETUP and CALCULATOR Title sections are
   selected; CALCULATOR BODY and every later interactive section are excluded.
   Wolfram expressions are neither parsed nor reserialized. *)

(* ::Title::Initialization::Closed:: *)
(*---... SETUP*)


(* ::Subtitle::Closed:: *)
(*PREAMBLE*)


(* ::Input::Initialization:: *)
(* Docked-cell navigation is owned by myNotebookInit` and installed below. *)


(* ::Input::Initialization:: *)
$trackedContext=$Context;
$trackedPath=$ContextPath;

$Post=Function[expr,
If[$Context=!=$trackedContext,
debugPrint["Changed Context to: ",$Context];(*2026-12-01: printed only with debugPrintEnabledFlag*)
$trackedContext=$Context
];
If[$ContextPath=!=$trackedPath,
debugPrint["Changed ContextPath to: ",$ContextPath];
$trackedPath=$ContextPath];
expr];


(* ::Subtitle::Closed:: *)
(*COMMON NOTEBOOK SETUP*)


(* ::Subsubtitle::Closed:: *)
(*bootstrap*)


(* ::Input::Initialization:: *)
(* Explicit load tracking is owned by myNotebookInit` during managed project loading. *)


(* ::Input::Initialization:: *)
ClearLoadLog[]
(* $LoadLog *)
(* Dataset[$LoadLog]*)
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


(* ::Input::Initialization:: *)
(* ::Section::Initialization::*)
(*Notebook bootstrap (WL 14.3)*)
(* The common notebook bootstrap is owned by LoadProject.wl. *)


(* ::Input::Initialization:: *)
(*cellStylesScannerPalette*)


(* ::Input::Initialization:: *)
(* Portable project paths and the legacy $dir... compatibility aliases are
   initialized by LoadProject.wl. *)


(* ::Subsubtitle::Initialization::Closed:: *)
(*BASE OPTIONS*)


(* ::Input::Initialization:: *)
If[!TrueQ[Global`$RICHProjectManagedLoad],myNotebookInit`loadMyFile["cellStyleDataRules.m"]]


(* ::Input::Initialization:: *)
(*2026-12-01: nb[], nbFileName, nbFileDirectory and nbFileBaseName are those of myNotebookInit.wl (their copies here are removed)*)


(* ::Input::Initialization:: *)
$HistoryLength=100;
SetOptions[EvaluationNotebook[],Background->LightGreen];
SetOptions[EvaluationNotebook[],Magnification->3/4];
SetOptions[EvaluationNotebook[],WindowMargins->{{0,Automatic},{Automatic,0}}];
SetOptions[EvaluationNotebook[],WindowSize->{Scaled[3/4],Scaled[1.0]}];
SetOptions[EvaluationNotebook[],WindowTitle->myNotebookInit`safeNotebookWindowTitle[]];(* 2026-12-21: the file name and its folder; was " ------- " <> the base name *)
SetOptions[EvaluationNotebook[],StyleDefinitions->If[StringQ[Global`$RICHProjectStyleDefinitions],Global`$RICHProjectStyleDefinitions,FileNameJoin[{ParentDirectory[NotebookDirectory[]],"myStyle.nb"}]]];


(* ::Subsubtitle::Initialization::Closed:: *)
(*DETECT AND LOG SOME PROPERTIES OF THIS NOTEBOOK*)


(* ::Input::Initialization:: *)
(*2026-12-01: the inventory of the cell styles of this notebook is myNotebookInit`prettyPrintedCellStyleNumber, printed here only with $RICHVerboseLoad = True*)
If[TrueQ[Global`$RICHVerboseLoad],myNotebookInit`prettyPrintedCellStyleNumber];


(* ::Subsubtitle::Closed:: *)
(*END*)


(* ::Input::Initialization:: *)


(* ::Subtitle::Initialization::Closed:: *)
(*THIS NOTEBOOK INITIALIZATION*)


(* ::Subsubtitle::Initialization::Closed:: *)
(*INIT*)


(* ::Input::Initialization:: *)
theTimeStamp=timeStamp;
t0=AbsoluteTime[];(*2026-12-01: the "Start running" lines printed while loading are removed*)
thisTimeStamp:=theTimeStamp<>"--"<>ToString[Round[1000000*(1000000+(AbsoluteTime[]-t0))]]


(* ::Subsubtitle::Initialization::Closed:: *)
(*MY LIBRARIES*)


(* ::Input::Initialization:: *)
(**************************************************************************************************)
(* my personal stuff *)
(**************************************************************************************************)


(* ::Input::Initialization:: *)
(**************************************************************************************************)
(* rich *)
(**************************************************************************************************)
checkNewCreatedSymbols[]
If[!TrueQ[Global`$RICHProjectManagedLoad],myNotebookInit`loadMyFile["RICH.wl",DirectoryName[$InputFileName]]]
checkNewCreatedSymbols[]


(* ::Subsubtitle::Initialization::Closed:: *)
(*stuff specific to this notebook*)


(* ::Section::Initialization:: *)
(*functions*)


(* ::Section::Initialization::Closed:: *)
(*mathematica options*)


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
(**)
(*FrontEndExecute[FrontEndToken[nb,"SelectAll"]];*)
(*FrontEndTokenExecute["SelectionCloseAllGroups"];*)
(*FrontEndTokenExecute["SelectionOpenAllGroups"]*)
(**)


(* ::Input::Initialization:: *)
Cells[CellStyle->{"MSG","Message"}]
(*Cells[CellStyle\[Rule]{"Print","Output"}]*)


(* ::Input::Initialization:: *)
(*bigBanner[" killStop "];killStop*)


(* ::Title::Initialization::Closed:: *)
(*---... CALCULATOR*)


(* ::Subtitle::Initialization::Closed:: *)
(*>>> INIT FAKE PACKAGE*)


(* ::Input::Initialization:: *)
BeginPackage["calculator`",{"myNotebookInit`","base`","statDataAnal`","rich`"}]
(**)
(**)
Begin["`Private`"] (* Begin Private Context *)
(**)
showContextInfo[]
(**)

(**)
End[]; (* End Private Context *)
(**)
showContextInfo[]
(**)
(**)
EndPackage[];


(* ::Subtitle::Initialization:: *)
(*<<< END FAKE PACKAGE*)


(* ::Subtitle::Initialization::Closed:: *)
(*DEFINITIONS FOR THIS NOTEBOOK*)


(* ::Section::Initialization::Closed:: *)
(*symbolics for variables to use in this notebook*)


(* ::Input::Initialization:: *)
checkNewCreatedSymbols[]
(**)
Notation`AutoLoadNotationPalette=False;(*BEFORE LOADING Notations!*)
(*Notation`AutoLoadNotationPalette=True;*)(*BEFORE LOADING Notations!*)
Needs["Notation`"];
Off[Symbolize::bsymbexs];(*FIX 2026-10-28: only after Needs["Notation`"]; before it, this line created Global`Symbolize and Notation` printed a shadowing message*)
(**)
ClearNotations[](*clears all notations,symbolizations,and infix notations*)
(**)
(*FIX 2026-10-28: Symbolize statements use ParsedBoxWrapper (the documented form outside notebooks); NotationTemplateTag[...] text gave Symbolize::noboxtag*)
Symbolize[ParsedBoxWrapper[SubscriptBox["n", "s"]]]
Symbolize[ParsedBoxWrapper[SubscriptBox["n", "\[Sigma]"]]]
Symbolize[ParsedBoxWrapper[SubscriptBox["f", "\[Sigma]"]]]
Symbolize[ParsedBoxWrapper[SubscriptBox["\[Lambda]", "1"]]]
Symbolize[ParsedBoxWrapper[SubscriptBox["\[Lambda]", "2"]]]
Symbolize[ParsedBoxWrapper[SubscriptBox["\[Delta]\[Theta]", "R"]]]
Symbolize[ParsedBoxWrapper[SubsuperscriptBox["\[Sigma]", "R", "\[Infinity]"]]]
Symbolize[ParsedBoxWrapper[SubscriptBox["\[ScriptCapitalF]", "\[Lambda]"]]]
Symbolize[ParsedBoxWrapper[SubscriptBox["\[ScriptCapitalD]", "\[Lambda]"]]]
Symbolize[ParsedBoxWrapper[SubscriptBox["\[ScriptCapitalF]", "\[Theta]"]]]
Symbolize[ParsedBoxWrapper[SubscriptBox["\[ScriptCapitalD]", "\[Theta]"]]]
(**)
FullForm[NotationTemplateTag[Subscript[n, s]]]
FullForm[NotationTemplateTag[Subscript[n, \[Sigma]]]]
FullForm[NotationTemplateTag[Subscript[f, \[Sigma]]]]
FullForm[NotationTemplateTag[Subscript[\[Lambda], 1]]]
FullForm[NotationTemplateTag[Subscript[\[Lambda], 2]]]
FullForm[NotationTemplateTag[Subscript[\[Delta]\[Theta], R]]]
FullForm[NotationTemplateTag[\!\(\*SubsuperscriptBox[\(\[Sigma]\), \(R\), \(\[Infinity]\)]\)]]
FullForm[NotationTemplateTag[Subscript[\[ScriptCapitalF], \[Lambda]]]]
FullForm[NotationTemplateTag[Subscript[\[ScriptCapitalD], \[Lambda]]]]
FullForm[NotationTemplateTag[Subscript[\[ScriptCapitalF], \[Theta]]]]
FullForm[NotationTemplateTag[Subscript[\[ScriptCapitalD], \[Theta]]]]
(**)
FullForm[Subscript[n, s]]
FullForm[Subscript[n, \[Sigma]]]
FullForm[Subscript[f, \[Sigma]]]
FullForm[Subscript[\[Lambda], 1]]
FullForm[Subscript[\[Lambda], 2]]
FullForm[Subscript[\[Delta]\[Theta], R]]
FullForm[\!\(\*SubsuperscriptBox[\(\[Sigma]\), \(R\), \(\[Infinity]\)]\)]
FullForm[Subscript[\[ScriptCapitalF], \[Lambda]]]
FullForm[Subscript[\[ScriptCapitalD], \[Lambda]]]
FullForm[Subscript[\[ScriptCapitalF], \[Theta]]]
FullForm[Subscript[\[ScriptCapitalD], \[Theta]]]
(*2026-12-01: the test prints of the symbolized subscripts are removed*)
(**)
On[Symbolize::bsymbexs];
checkNewCreatedSymbols[]


(* ::Section::Initialization::Closed:: *)
(*MISCELLANEA DEFINITIONS*)


(* ::Input::Initialization::"Tags"-><|"NoVariables" -> <|"Module" -> <||>|>|>:: *)
(*2026-12-01: debugPrintD is the one of base.wl (its copy here is removed)*)


(* ::Input::Initialization:: *)
fullRationalize=Rationalize[#,0]&;


(* ::Input::Initialization:: *)
(*ClearAll[thisDataPlotInset];*)
(**)


(* ::Subtitle::Initialization:: *)
(*OPTIONS FOR THIS NOTEBOOK*)


(* ::Subtitle::Initialization::Closed:: *)
(*RICH SPECIFIC FOR THIS NOTEBOOK*)


(* ::Subsubtitle::Initialization::Closed:: *)
(*SETUP for RICH*)


(* ::Input::Initialization:: *)
(*2026-12-01: \[Lambda]MinRef and \[Lambda]MaxRef are set (and protected) in RICH.wl only; their copy here is removed*)
(**)


(* ::Subsubtitle::Initialization::Closed:: *)
(*CALC/PREPARE data needed by this notebook*)


(* ::Section::Initialization::Closed:: *)
(*sensors*)


(* ::Input::Initialization:: *)
Names["*EnergyData*"]//TableForm
Names["*label*"]//TableForm
Names["*nRefr*"]//TableForm
Names["*theRef*"]//TableForm
Names["*refrI*"]//TableForm


(* ::Input::Initialization:: *)
allSensorsPDEEnergyData={LAPPDTMEnergyData,MAPMT22EnergyData,MPPCHPKEnergyData,SIPMFBKEnergyData};
allSensorsPDEWavLenData={
Map[{\[Lambda][#[[1]]],#[[2]]}&,LAPPDTMEnergyData],
Map[{\[Lambda][#[[1]]],#[[2]]}&,MAPMT22EnergyData],
Map[{\[Lambda][#[[1]]],#[[2]]}&,MPPCHPKEnergyData],
Map[{\[Lambda][#[[1]]],#[[2]]}&,SIPMFBKEnergyData]
};
Interpolation/@allSensorsPDEEnergyData


(* ::Input::Initialization:: *)
legend=SwatchLegend[{Orange,Blue,Yellow,Green},{"LAPPDTMEnergyData","MAPMT22EnergyData","MPPCHPKEnergyData","SIPMFBKEnergyData"},LegendMarkers->Graphics[{Rectangle[]}],LegendLabel->"sensors",LegendFunction->(Framed[#,RoundingRadius->5]&),LegendMargins->5];


(* ::Input::Initialization:: *)
(*2026-12-01: printed (and exported) only with $RICHVerboseLoad = True*)
If[TrueQ[Global`$RICHVerboseLoad],
plot=Print[ListLinePlot[{Style[LAPPDTMEnergyData,Orange],Style[MAPMT22EnergyData,Blue],Style[MPPCHPKEnergyData,Yellow],Style[SIPMFBKEnergyData,Green]},
PlotRange->{{eneMin,eneMax},{0,0.7}},
PlotLegends->legend,
GridLines->Automatic,Epilog->{},AxesLabel->labelEffVsEv]];
exportGraphicsToPDF[plot,"allSensorsPDEEnergyData","","",False];
];
(**)


(* ::Input::Initialization:: *)
If[TrueQ[Global`$RICHVerboseLoad],
plot=Print[ListLinePlot[{Style[allSensorsPDEWavLenData[[1]],Orange],Style[allSensorsPDEWavLenData[[2]],Blue],Style[allSensorsPDEWavLenData[[3]],Yellow],Style[allSensorsPDEWavLenData[[4]],Green]},
PlotRange->{{\[Lambda][eneMin],\[Lambda][eneMax]},{0,0.7}},
PlotLegends->legend,
GridLines->Automatic,Epilog->{},AxesLabel->labelEffVsNm]];
exportGraphicsToPDF[plot,"allSensorsPDEWavLenData","","",False];
];


(* ::Section::Initialization::Closed:: *)
(*all radiators info: to check/update (now only the standard LHCb/RICH rads)*)


(* ::Input::Initialization:: *)
(*fixed data calculated by calcAllRadiators*)
(**)
theWavLen1={200.0,200.0,200.0,200.0,200.0};
theWavLen2={700.0,700.0,700.0,700.0,700.0};
theWavLenMean={346.3,347.7,345.4,347.4,350.2};
theWavLenMedian={305.4,307.2,304.4,306.9,310.3};
nRefrAtTheWavLen1={1.0015657,1.0005187,1.0005132,1.5505055,1.0308707};
nRefrAtTheWavLenMedian={1.0014367,1.0004890,1.0004633,1.4859271,1.0304975};
nRefrAtTheWavLenMean={1.0014173,1.0004845,1.0004558,1.4773295,1.0304414};
nRefrAtTheWavLen2={1.0013682,1.0004729,1.0004373,1.4552925,1.0302885};
(**)
(*===================================================================================*)
(*DETECTOR SETUP // TO BE CHECKED LATER FOR SPECIFIC APPLICATIONS*)
(*===================================================================================*)
debugPrintD@theWavLen1;
debugPrintD@theWavLen2;
debugPrintD@theWavLenMean;
debugPrintD@theWavLenMedian;
debugPrintD@nRefrAtTheWavLen1;
debugPrintD@nRefrAtTheWavLen2;
debugPrintD@nRefrAtTheWavLenMean;
debugPrintD@nRefrAtTheWavLenMedian;
(**)


(* ::Section::Closed:: *)
(*momentum related things*)


(* ::Input::Initialization:: *)
(* momentum thr and asymptotic number of photons *)
debugPrintD@momentumCherenkovThreshold[m,n];
Plot[{Sin[thetaChrTheMax[n]]^2},{n,1.0001,1.0027},PlotRange->All,PlotLegends->"Expressions",GridLines->Automatic]
Plot[{momentumCherenkovThreshold[m,n]/m},{n,1.0001,1.0027},PlotRange->All,PlotLegends->"Expressions",GridLines->Automatic]


(* ::Subtitle:: *)
(*END INITIALIZATION CELLS*)

myNotebookInit`endEvalPrintOut[];

myNotebookInit`packageBanner["END calculator"];
