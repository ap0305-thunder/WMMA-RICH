(* ::Package::"Tags"-><|"NoVariables" -> <|"Module" -> <|Enabled -> False|>|>|>:: *)

(* ::Text::Initialization:: *)
(*This notebook does all the calculations on optics for a RICH detector, based on OpticaEM.*)


(* ::Input::Initialization:: *)
versionTAG="v_16-06-2026";


(* ::Input::Initialization:: *)
(*$NewSymbol=Function[{name,context},If[name==="s",Print["Symbol 's' created in context: ",context,"\n",Stack[_]]]]*)
(**)
(*$NewSymbol=.;$NewSymbol=If[#2=="Global`",Print[" Context: ",#2," new symbol: ",#1]]&;*)
(**)


(* ::Title::Initialization:: *)
(*---... SETUP*)


(* ::Subtitle:: *)
(*INITIALIZATION FOR ALL NOTEBOOKS*)


(* ::Input:: *)
(*(*CreatePalette[*)
(*Column[*)
(*{*)
(**)
(*Button["The safest buttons are the first two. The generated-cell buttons are stronger and may remove cells created intentionally by code.", Method -> "Queued"],*)
(**)
(*Button["Delete ordinary Output cells", *)
(*NotebookDelete   @ Cells[EvaluationNotebook[], CellStyle -> "Output"], Method -> "Queued"*)
(*  ], *)
(*Button["Delete Output / Print / Message / Graphics / Echo", *)
(*NotebookDelete   @ Cells[EvaluationNotebook[], CellStyle -> {"Output", "Print", "Message",*)
(*   "MSG", "Graphics", "Picture", "Echo"}], Method -> "Queued"], *)
(*Button[  "Delete all GeneratedCell -> True cells",*)
(* NotebookDelete @ Cells[EvaluationNotebook[  ], GeneratedCell -> True], Method -> "Queued"], *)
(*Button["Delete all output-like + generated cells",*)
(*   NotebookDelete @ DeleteDuplicates @ Join[Cells[EvaluationNotebook[],*)
(*   CellStyle -> {"Output", "Print", "Message", "MSG", "Graphics", "Picture",*)
(*   "Echo"}], Cells[EvaluationNotebook[], GeneratedCell -> True]], Method*)
(*   -> "Queued"],*)
(* Button["Show remaining cell styles",*)
(* CreateDialog[Column[  {"Remaining cell styles:", Dataset @ SortBy[Tally[CurrentValue[#, CellStyle*)
(*  ]& /@ Cells[EvaluationNotebook[]]], First]}], WindowTitle -> "Notebook Cell Styles"*)
(*  ], Method -> "Queued"]}*)
(*, Spacings -> 1*)
(*],*)
(* WindowTitle -> "Notebook Cleanup"*)
(*  ];*)*)


(* ::Subsubtitle:: *)
(*INIT*)


(* ::Input::Initialization:: *)
(*Off[Unset::norep];*)(*for superClearSet complaints...*)


(* ::Input::Initialization:: *)

(*Notebook bootstrap (WL 14.3)*)
Module[{dir,pkg},
dir=Quiet@NotebookDirectory[];
If[!StringQ[dir],dir=$HomeDirectory];(*unsaved notebook fallback*)
pkg=FileNameJoin[{dir,"myNotebookInit.wl"}];
If[!FileExistsQ[pkg],
MessageDialog["Missing myNotebookInit.wl at:\n"<>pkg];Return[$Failed];,
Print[" OK found myNotebookInit.wl at :        "<>pkg];
];
Get[pkg];
Print@Column[{
Button["Save a versioned copy",myNotebookInit`saveVersionedCopy[myNotebookInit`versionTAG,$dirSave],Method->"Queued"],Button["Save a txt copy",With[{out=myNotebookInit`saveNotebookTextCopy[]},If[StringQ[out],Print["Saved: ",out]]],Method->"Queued"],Button["List init code (prints)",Print/@myNotebookInit`listInitializationCells[],Method->"Queued"],Button["Highlight init cells",myNotebookInit`selectInitializationCells[],Method->"Queued"],Button["Mark ALL Input cells as initialization",myNotebookInit`markInputCellsAsInitialization[True],Method->"Queued"],Button["Clear initialization on Input cells",myNotebookInit`markInputCellsAsInitialization[False],Method->"Queued"],Button["Delete all empty cells",myNotebookInit`deleteAllEmptyCellsInNotebook,Method->"Queued"],Button["Export all Output cells to PNG (notebook dir)",myNotebookInit`saveAsPngAllOutputCells[],Method->"Queued"],Button["Export all Output cells to PDF (notebook dir)",myNotebookInit`saveAsPdfAllOutputCells[],Method->"Queued"],Button["??? Show diagnostics",myNotebookInit`showDiagnostics[],Method->"Queued"],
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


(* ::Subsubtitle::Initialization:: *)
(*BASE OPTIONS*)


(* ::Input::Initialization:: *)

(*Once[*)myNotebookInit`loadMyFile["cellStyleDataRules.m"](*,"Notebook"]*);
(*Once[*)myNotebookInit`loadMyFile["myDockedCells.wl"](*,"Notebook"]*);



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


(* ::Subsubtitle::Initialization:: *)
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
(* output/print cells *)
If[Length@Cells[CellStyle->"Output"]>0,Echo@Cells[CellStyle->"Output"];Print[      "Length@Cells[CellStyle->Output]  ",       Length@Cells[CellStyle->"Output"]      ]];
If[Length@Cells[CellStyle->"Print"]>0,Echo@Cells[CellStyle->"Print"];Print[     "Length@Cells[CellStyle->Print]  ",Length@Cells[CellStyle->"Print"]    ]];
(**)


(* ::Input::Initialization:: *)
(* Cells type inventory for this notebook *)
prettyPrintedCellStyleNumber;
(**)


(* ::Subsubtitle:: *)
(*END ALL NOTEBOOK INITIALIZATION*)


(* ::Input::Initialization:: *)
endEvalPrintOut[]


(* ::Input::Initialization:: *)
Print["*==================================================================================================*"];
Print["*||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||*"];
Print["***--- optics END ALL NOTEBOOK INITIALIZATION ---***"];
Print["*VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV*"];
Print["*==================================================================================================*"];


(* ::Subtitle::Initialization:: *)
(*INITIALIZATION SPECIFIC FOR THIS NOTEBOOK*)


(* ::Subsubtitle::Initialization:: *)
(*INIT*)


(* ::Input::Initialization:: *)
Print[" ************************************************************************************************* "];
Print[" Start running  ",theTimeStamp=timeStamp];
Print[" t0=AbsoluteTime[]   ",t0=AbsoluteTime[]];
Print[" ************************************************************************************************* "];
thisTimeStamp:=theTimeStamp<>"--"<>ToString[Round[1000000*(1000000+(AbsoluteTime[]-t0))]]


(* ::Subsubtitle::Initialization:: *)
(*notes to remember*)


(* ::Subsubtitle::Initialization:: *)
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
(*Once[*)
(*Quiet[loadMyFile[...],{SomeSymbol::somemsg}];*)
(*Quiet[*)
myNotebookInit`loadMyFile["RICH.m",NotebookDirectory[]]

(*,{General::newsym}];*)
(*,"KernelSession"];*)
checkNewCreatedSymbols[]


(* ::Subsubtitle::Initialization:: *)
(*stuff specific to this notebook*)


(* ::Section::Initialization:: *)
(*functions*)


(* ::Input::Initialization:: *)
ClearAll[clearAllProtected];
clearAllProtected[x_]:=Module[{},
Unprotect[x];
ClearAll[x];
Return[]
];
SetAttributes[clearAllProtected,HoldAll];
SetAttributes[clearAllProtected,Listable];


(* ::Input::Initialization:: *)
(*fff[x_]:=Sort[DeleteDuplicates[
Select[
First[StringSplit[#,"$"]]&/@x
,
StringTake[#,1]&/@x=="a"
]
]];(*TO DO BETTER WITH TEMPORARY ATTRIBUTE*)
tentativeListOfOpticsVariables=fff/@tentativeListOfOpticsVariables
TableForm[Transpose@{tentativeListOfOpticsVariables,ToExpression[tentativeListOfOpticsVariables]}(*,TableAlignments->Center*)]

fff["acrossPriMir$"]*)


(* ::Section::Initialization:: *)
(*options*)


(* ::Input::Initialization:: *)
SetOptions[{LogPlot,Plot,Graphics,ListPlot,Histogram},Ticks->{Automatic,Automatic}];
SetOptions[{LogPlot,Plot,Graphics,ListPlot,Histogram},AxesOrigin->{0,0}];
SetOptions[{LogPlot,Plot,(*Graphics,*)ListPlot,Histogram},Frame->True];
SetOptions[{Graphics},AspectRatio->Automatic];
SetOptions[TableForm,TableAlignments->Center](*works?????*);


(* ::Subsubtitle::Initialization:: *)
(*loading other packages*)


(* ::Section::Initialization:: *)
(*authorTools*)


(* ::Input::Initialization:: *)
(*<<AuthorTools`OpenAuthorTool[]*)


(* ::Subtitle::Initialization:: *)
(*END ALL SETUP*)


(* ::Subsubtitle::Initialization:: *)
(*END*)


(* ::Input::Initialization:: *)
(**)
(*NotebookDelete[Cells[nb,CellStyle\[Rule]{"Output"}]];*)
(*NotebookDelete[Cells[nb,GeneratedCell\[Rule]True]];*)
(*FrontEndExecute[FrontEndToken["DeleteGeneratedCells"]]*)
(**)
bigBanner[" FINISHING INITIALIZATION "];
(**)
(*FrontEndExecute[FrontEndToken[nb,"SelectAll"]];*)
(*FrontEndTokenExecute["SelectionCloseAllGroups"];*)
(*FrontEndTokenExecute["SelectionOpenAllGroups"]*)
(**)


(* ::Input::Initialization:: *)
endEvalPrintOut[];


(* ::Input::Initialization:: *)
(*bigBanner[" killStop "];killStop*)


(* ::Title::Initialization:: *)
(*---... OPTICS*)


(* ::Subtitle::Initialization:: *)
(*INIT BASE*)


(* ::Input::Initialization:: *)
(*!@#$%I CANT GET THE PACKAGE TO WORK DUE TO SHADOWING WITH OPTICA EM:TO FIX!!!*)
(*BeginPackage["rich`optica`",{"Global`","rich`","base`","base`StatDataAnal`"}];*)
bigBanner[" loading optica "];

(*f::usage="text", \[Ellipsis]*)



(* ::Subsubtitle::Initialization:: *)
(*EllipseFit*)


(* ::Input::Initialization:: *)
Options[EllipseFit]={TimeConstraint->1,WorkingPrecision:>MachinePrecision};

SyntaxInformation[EllipseFit]={"ArgumentsPattern"->{_,_,OptionsPattern[]}};

EllipseFit[data_?(MatrixQ[#,NumericQ]&),{x0_Symbol,y0_Symbol},opts:OptionsPattern[]]/;And[CheckArguments[EllipseFit[data,{x0,y0},opts],2],Context[x0]=!="System`",Context[y0]=!="System`",(2===Part[Dimensions@data,2]),(0===Max@Abs@Im@Flatten@data),(3<Length@Union@data)]:=Module[{machinePrec,exactData,x,y,d1,d2,s1,s2,m,mInverse,t,ev,discriminates,a,b,c,d,e,f},
If[Precision@data===MachinePrecision,
{exactData,machinePrec}={False,True};
{x,y}=Transpose[Developer`ToPackedArray@N@data];
d1=Developer`ToPackedArray@{x^2,x y,y^2};
d2=Developer`ToPackedArray@{x,y,ConstantArray[1.0,Length@x]},
(* else *)
{exactData,machinePrec}={Precision[data]===\[Infinity],False};
{x,y}=Transpose@data;
d1={x^2,x y,y^2};
d2={x,y,ConstantArray[1,Length@x]}
];
s1=d1 . Transpose[d1];
{s2,m}={d1 . #,d2 . #}&[Transpose[d2]];
mInverse=Quiet[Check[Inverse[m],$Failed,{Inverse::sing,Inverse::luc}],{Inverse::sing,Inverse::luc}];
If[mInverse===$Failed,ResourceFunction["ResourceFunctionMessage"][EllipseFit::sing];$Failed,
(* else *)
t=-mInverse . Transpose[s2];
Which[
(* Test 1 *)machinePrec,
ev=Eigenvectors[{{0,0,0.5},{0,-1.0,0},{0.5,0,0}} . (s1+s2 . t)],
(* Test 2 *)exactData && \[Infinity]===OptionValue@WorkingPrecision,
ev=Eigenvectors[{{0,0,1/2},{0,-1,0},{1/2,0,0}} . (s1+s2 . t)],
(* Test 3 *)True,
TimeConstrained[ev=Eigenvectors[{{0,0,1/2},{0,-1,0},{1/2,0,0}} . (s1+s2 . t)],OptionValue@TimeConstraint,
ev=Quiet[Eigenvectors[N[{{0,0,1/2},{0,-1,0},{1/2,0,0}} . (s1+s2 . t),OptionValue@WorkingPrecision]],N::meprec];
ev=N[ev,OptionValue@WorkingPrecision]
]
];
discriminates=Function[{a,b,c},b^2-4 a c]@@@ev;
If[FreeQ[discriminates,_?Negative],ResourceFunction["ResourceFunctionMessage"][EllipseFit::none];$Failed,
(* else *)
{a,b,c}=First[Pick[ev,Quiet[Negative@discriminates,N::meprec]]];
{a,b,c}={a,b,c}/.(_?(#==0.0&)->0);(* Change values like 0.0``200 to Integer 0. *)
{d,e,f}=Quiet[t . {a,b,c},N::meprec]/.(_?(#==0.0&)->0);(* Change values like 0.0``200 to Integer 0. *);
f+d*x0+a*x0^2+e*y0+b*x0*y0+c*y0^2==0
]
]
];

invalidMatrix[data_]:=With[{flattened=Flatten@data},Or[{0}=!=Union@Im[flattened],False===And@@NumericQ/@flattened]];

invalidData[data_]:=Or[False===MatrixQ[data],2=!=Last@Dimensions@data,invalidMatrix@data];

notSymbolPair[e_]:=If[Or[List=!=Head@e,2=!=Length@e],
True,
(* else *)
With[{x=First@e,y=Last@e},
If[Or[Symbol=!=Head@x,Symbol=!=Head@y],
True,
(* else *)
Or["System`"===Context[x],"System`"===Context[y]]
]]];

EllipseFit[data:{{_,_}..},{_,_},___?(OptionQ[{#}&])]/;MatrixQ[data]&&(Length@Union@data<4)&&ResourceFunction["ResourceFunctionMessage"][EllipseFit::err1]:="This side never evaluates.";

EllipseFit[data_,{_,_},___?(OptionQ[{#}&])]/;invalidData[data]&&ResourceFunction["ResourceFunctionMessage"][EllipseFit::err2]:="This side never evaluates.";

EllipseFit[_,_?notSymbolPair,___?(OptionQ[{#}&])]/;ResourceFunction["ResourceFunctionMessage"][EllipseFit::err3]:="This side never evaluates.";

EllipseFit[_?(MatrixQ[#,NumericQ]&),{_,_},arg__]/;(False===OptionQ[{arg}])&&ResourceFunction["ResourceFunctionMessage"][EllipseFit::err4]:="This side never evaluates.";

EllipseFit::err1="EllipseFit was given an invalid list of data because the data contained fewer then four disticnt {x,y} coordinates.";

EllipseFit::err2="EllipseFit was given an invalid list of data. The data must have the form {{x1,y1},{x2,y2},...{xn,yn}} where each xi and yi are real numeric values.";

EllipseFit::err3="EllipseFit was give an invalid expression as a second argument. The second argument must have the form {x,y} where x and y are Symbols not in the System context.";

EllipseFit::err4="EllipseFit was used where one or more argument after the second argument was not an option. EllipseFit is not defined in this case.";

EllipseFit::sing="EllipseFit was unable to find a solution due to the need to invert a singular or nearly singular matrix.";

EllipseFit::none="EllipseFit was unable to find an ellipse to approximate the data.";

(*2026-12-17: EllipseProperties (Wolfram Function Repository; doRingFits of optics.nb uses it) is loaded here, once and quietly. Its first call in a kernel creates the symbols Global`i (rich` exports i) and text: that raised the harmless messages Global`i::shdw and text::shdw in the middle of an optics.nb run. Quiet also keeps the loading silent when the function cannot be loaded (offline before its first download): doRingFits then skips the ellipse.*)
Quiet[ResourceFunction["EllipseProperties"][\[FormalX]^2/4+\[FormalY]^2==1,{\[FormalX],\[FormalY]}]];


(* ::Subsubtitle::Initialization:: *)
(*GENERAL DEFINITIONS FOR THIS NOTEBOOK*)


(* ::Input::Initialization:: *)
(*TO FINISH*)

(*checkNewCreatedSymbolsWithOpt[how_:"short"] := (
  names1 = Names["Global`*"];
  If[how \[NotEqual] "short",
    Print["\n ALL SYMBOLS ", Complement[names1, names0]]
  ];
  If[how \[NotEqual] "noTemporary",
namesListPos=ResourceFunction["SelectPositions"][names1,ContainsAny[Attributes[#],{Temporary}]&];
names2=Delete[names1,namesListPos];

    Print["\n ALL SYMBOLS ", Complement[names2, names0]]
  ];



  Print["\n NEW SYMBOLS SINCE LAST CALL of checkNewCreatedSymbols \n ",     Complement[names1, namesSave], "\n"];

  namesSave = names1;


)*)


(* ::Section::Initialization:: *)
(*MISCELLANEA DEFINITIONS*)


(* ::Subsubtitle::Initialization:: *)
(*GENERAL OPTIONS FOR THIS NOTEBOOK*)


(* ::Section::Initialization:: *)
(*MISCELLANEA OPTIONS*)


(* ::Subtitle::Initialization:: *)
(*OPTICA setup*)


(* ::Input::Initialization:: *)
(**)
(* TAPULLO : still needed? *)
(* $OpticaSystemProtection *)
Unprotect[$OpticaSystemProtection];
(**)
openOpticaEMDocumentation:=
KernelExecute[
NotebookOpen[
FileNameJoin[{
$AddOnsDirectory(*$UserBaseDirectory*),"Autoload","OpticaDocumentation","Documentation","English","Tutorials","OpticaDocumentationOverview.nb"
}]
]
];
(*openOpticaEMDocumentation*)
(**)
printD@$VersionNumber;
(*FIX 2026-11-07 (review 6): Optica used to be loaded only for an exact list of Wolfram versions (12.3, 14.1, 14.2, 14.3, 15.0); any other version skipped it with a banner and the ray tracing failed later. OpticaEM is now loaded for every version >= 14.1, and loading stops if Optica is not available.*)
opticaLoadResult=$Failed;
Which[
$VersionNumber==12.3,
bigBanner[" MATHEMATICA VERSION 12.3: OK for OpticaSE ! "];
bigBanner[" ACTIVATING OpticaSE "];
Off[General::stop];
Off[$RecursionLimit::reclim2];
Off[Complement::heads];
Off[Join::incpt];
opticaLoadResult=Once[Needs["OpticaSE`OpticaSE`"],"KernelSession"];
On[Join::incpt];
On[Complement::heads];
On[$RecursionLimit::reclim2];
On[General::stop];
Print[$OpticaHome];
Print[$OpticaVersion];
Print[$OpticaBuildDate];
Print[TableForm[Names["$Optica*"]]];
Print@Column@$ContextPath;
printD@Column@Contexts["*Optica*"];
$ContextPath =DeleteDuplicates@Prepend[$ContextPath,"OpticaSE`OpticaSE`"];
$ContextPath =DeleteDuplicates@Prepend[$ContextPath,"OpticaTools`"];
Print@Column@$ContextPath,
$VersionNumber>=14.1,
bigBanner[" MATHEMATICA VERSION "<>ToString[$VersionNumber]<>": ACTIVATING OpticaEM "];
opticaLoadResult=Once[Needs["OpticaEM`OpticaEM`"],"KernelSession"];
Print[$OpticaHome];
Print[$OpticaVersion];
Print[$OpticaBuildDate];
Print[TableForm[Names["$Optica*"]]];
Print@Column@$ContextPath;
printD@Column@Contexts["*Optica*"];
$ContextPath =DeleteDuplicates@Prepend[$ContextPath,"OpticaEM`OpticaEM`"];
$ContextPath =DeleteDuplicates@Prepend[$ContextPath,"OpticaTools`"];
Print@Column@$ContextPath,
True,
bigBanner[" MATHEMATICA VERSION "<>ToString[$VersionNumber]<>": NO OPTICA RELEASE FOR THIS VERSION "]
];
If[opticaLoadResult===$Failed||(!MemberQ[$Packages,"OpticaEM`OpticaEM`"]&&!MemberQ[$Packages,"OpticaSE`OpticaSE`"]),
bigBanner[" OPTICA NOT LOADED (Wolfram "<>ToString[$VersionNumber]<>"): the optics code cannot run - stopping "];
Abort[]
];
(*2026-12-23: printed sources, components and systems are static.
Optica makes everything it displays clickable (a click selects the element), with a Dynamic background colour: one live element
per source and per mirror, 136 for the source focus of RICH1. The front end interrupts the kernel to redraw them, and during a long step
(ray trace) it waited in vain: "The kernel is not responding to a Dynamic evaluation".
Optica's display function FormatHandler[element, what is shown] now returns only what is shown: same look, no Dynamic; lost: the selection with a click.
Only the display changes, not the calculations. To have the clicks back: comment this block and quit the kernel.*)
opticaDisplayNames=Join[Names["OpticaEM`FormatHandler"],Names["OpticaEM`*`FormatHandler"]];
If[opticaDisplayNames==={},Print[" Optica's FormatHandler not found: printed sources and components stay live (Dynamic) "]];
Scan[ToExpression[#,InputForm,Function[opticaDisplay,Unprotect[opticaDisplay];ClearAll[opticaDisplay];opticaDisplay[_,shown_]:=shown;Protect[opticaDisplay],HoldAll]]&,opticaDisplayNames];


(* ::Section::Initialization:: *)
(*Optica HELP*)


(* ::Subsection::Initialization:: *)
(*open OpticaEM main help page*)


(* ::Input::Initialization:: *)
openOpticaEMDocumentation:=KernelExecute[NotebookOpen[
FileNameJoin[{StringDrop[$OpticaHome,-8],"OpticaDocumentation","Documentation","English","Tutorials","OpticaDocumentationOverview.nb"}]
]
];
?openOpticaEMDocumentation


(* ::Subsection::Initialization:: *)
(*detailed Optica HELP*)


(* ::Input::Initialization:: *)
TableForm[{{ComponentFunctions,ShortHandFunctions}},TableAlignments->Center]


TableForm[{{SourceFunctions,OpticaFunctions},{EMFunctions,BuildingBlockFunctions}},TableAlignments->Center]



(*NearFieldFunctions
FarFieldFunctions
*)




(* ::Subtitle::Initialization:: *)
(*MISCELLANEOUS RICH FUNCTIONS - OPTICS/ANA/SIM*)


(* ::Subsubtitle::Initialization:: *)
(*general*)


(* ::Input::Initialization:: *)
(*(*--------------------------------------------------------------------------------*)
(* !@#$% IF Module:= IT DOES NOT WORK !!! *)
myFocalSurfaceAnalyze[points3DOnTheFS_,points2DOnTheFS_,pointsTiltOnTheFS_,tilt_]:=Module[{
sizeFSTrnsvrs,sizeFSThrdDim,
areaFS,numSensors,
resThetaProj,resTheta,
theDirScreenInCentralPlane,pointsTiltProjOnTheFS,
uuu,vvv,
trnsvrsMagnification,thrdDimMagnification,
zPDACenter,xPDACenter,
finalRaysDir
},
(* !@#$% changed for a split PD: pass all data and only do calculations here *)
If [Length@points3DOnTheFS \[LessEqual]0 || Length@points2DOnTheFS\[LessEqual] 0,bigBanner[" ERROR ON myFocalSurfaceAnalyze - Returning "];Return[]];
(* improve: tilt screen can be determined by points3DOnTheFS *)
zPDACenter=Median[Transpose[points3DOnTheFS][[1]]];
xPDACenter=Median[Transpose[points3DOnTheFS][[2]]];
Histogram[Transpose[points2DOnTheFS][[1]],100,AspectRatio\[Rule]1/2];
Histogram[Transpose[points2DOnTheFS][[2]],100,AspectRatio\[Rule]1/2];
sizeFSTrnsvrs=Max[Transpose[points2DOnTheFS][[1]]]-Min[Transpose[points2DOnTheFS][[1]]];
sizeFSThrdDim=Max[Transpose[points2DOnTheFS][[2]]]-Min[Transpose[points2DOnTheFS][[2]]];
areaFS=sizeFSTrnsvrs*sizeFSThrdDim/1000000;
numSensors=sizeFSTrnsvrs*sizeFSThrdDim/sensorPitch^2;
(**)
resThetaProj={};resTheta={};
theDirScreenInCentralPlane={Cos[tilt*Degree],Sin[tilt*Degree],0};
finalRaysDir=Mean[ArcTan[Transpose[pointsTiltOnTheFS][[2]]/Transpose[pointsTiltOnTheFS][[1]]]]/Degree;
If[Length[pointsTiltOnTheFS]>0,
AppendTo[resTheta,1000*ArcCos[pointsTiltOnTheFS.theDirScreenInCentralPlane]],
Print["zero length pointsTiltOnTheFS  "]
];
If[Length[pointsTiltOnTheFS]>0,pointsTiltProjOnTheFS=Transpose[{Transpose[pointsTiltOnTheFS][[1]],Transpose[pointsTiltOnTheFS][[2]],ConstantArray[0,Length[pointsTiltOnTheFS]]}];
uuu=Map[Normalize,pointsTiltProjOnTheFS];
vvv=Table[Cross[theDirScreenInCentralPlane,uuu[[k]]],{k,1,Length[uuu]}];
AppendTo[resThetaProj,1000*ArcSin[Transpose[vvv][[3]]]],
Print["zero length pointsTiltOnTheFS"]
];
trnsvrsMagnification=sizeFSTrnsvrs/(2*halfOpenAngleMRad);
thrdDimMagnification=sizeFSThrdDim/(2*halfOpenAngleMRad);
resThetaProj=Flatten[resThetaProj];
resTheta=Flatten[resTheta];
Print[Histogram[resThetaProj,ChartElementFunction\[Rule]"FadingRectangle",ChartStyle\[Rule]Orange,PlotLabel\[Rule]"resThetaProj (mrad)",AspectRatio\[Rule]1/2,Frame->True]];
Print[Histogram[resTheta,ChartElementFunction\[Rule]"FadingRectangle",ChartStyle\[Rule]Orange,PlotLabel\[Rule]"resTheta (mrad)",AspectRatio\[Rule]1/2,Frame->True]];
Print["   zPDACenter                                                       ",nf1[zPDACenter]];
Print["   xPDACenter                                                       ",nf1[xPDACenter]];
Print["   finalRaysDir in plane z-x (degrees)                              ",nf1[finalRaysDir]];
Print["   Mean resThetaProj         (mrad)                                 ",nf1[Mean[resThetaProj]]];
Print["   Median resThetaProj       (mrad)                                 ",nf1[Median[resThetaProj]]];
Print["   Mean resTheta             (mrad)                                 ",nf1[Mean[resTheta]]];
Print["   Median resTheta           (mrad)                                 ",nf1[Median[resTheta]]];
Print["   Estimated size PD-plane local z-Trnsvrs coordinate (mm)          ",nf1[sizeFSTrnsvrs]];
Print["   Estimated size PD-plane ThrdDim (mm)                            ",nf1[sizeFSThrdDim]];
Print["   Estimated area of the PD-plane (m**2)                            ",nf1[areaFS]];
Print["   Estimated number of sensors (one half detector)                  ",nf1[numSensors]];
Print["   Assumed Nominal Sensor Pitch                                     ",nf1[sensorPitch]];
Print["   Transverse Magnification (mm/mrad) - meaningful for single trace ",nf3[trnsvrsMagnification]];
Print["   ThrdDim Magnification   (mm/mrad) - meaningful for single trace ",nf3[thrdDimMagnification]];
Print["   Average Magnification    (mm/mrad) - meaningful for single trace ",nf3[average[trnsvrsMagnification,thrdDimMagnification]]]
];*)


(* ::Subsubtitle::Initialization:: *)
(*ANALITICAL GEOMETRY*)


(* ::Input::Initialization:: *)
(*=========================================================================*)
(* swap coordinates for the FS view *)
(*=========================================================================*)
(**)
?swap(* already defined *)
ClearAll[swapTheXYCoords];
swapTheXYCoords[v_]:=Module[{},If[Length[v]!=2,Return[Print["ERROR swapTheXYCoords "]],Return[  (1.0)*     {v[[2]],v[[1]]}]]];
Attributes[swapTheXYCoords]


(* ::Input::Initialization:: *)
(*--------------------------------------------------------------------------------*)
dist[z1_,x1_,z2_,x2_]:=Sqrt[(z1-z2)^2+(x1-x2)^2];


(* ::Input::Initialization:: *)
(*--------------------------------------------------------------------------------*)
AngCoeff[z1_,x1_,z2_,x2_]:=(x2-x1)/(z2-z1);


(* ::Input::Initialization:: *)
(*--------------------------------------------------------------------------------*)
dirVect[z1_,x1_,z2_,x2_]:={(z2-z1),(x2-x1)}/dist[z1,x1,z2,x2];


(* ::Input::Initialization:: *)
(*--------------------------------------------------------------------------------*)
dirVectOrth[z1_,x1_,z2_,x2_]:={-(x2-x1),(z2-z1)}/dist[z1,x1,z2,x2];


(* ::Input::Initialization:: *)
(*--------------------------------------------------------------------------------*)
average[t1_,t2_]:=(t1+t2)/2;


(* ::Input::Initialization:: *)
(*--------------------------------------------------------------------------------*)
midPoint[z1_,x1_,z2_,x2_]:={average[z1,z2],average[x1,x2]};


(* ::Input::Initialization:: *)
(*--------------------------------------------------------------------------------*)
reflect0[z0_,y0_,axis_,za_,ya_]:=Module[{uvp,t,s,zp,yp,w,zap,yap,sol},
uvp={-axis[[2]],axis[[1]]};
zp=z0+t*uvp[[1]];
yp=y0+t*uvp[[2]];
zap=za+s*axis[[1]];
yap=ya+s*axis[[2]];
sol=Solve[{zp==zap,yp==yap},{s,t}];
w={zp,yp}/.sol[[1]];
reflectedPoint=2*w-{z0,y0};
];


(* ::Input::Initialization:: *)
(*--------------------------------------------------------------------------------*)
(* 2026-12-29: reflect[x0,y0,dirAxis,xAxis,yAxis] moved to base.wl, where it is one function with the reflect of geometricalOptics.wl *)


(* ::Input::Initialization:: *)
(*--------------------------------------------------------------------------------*)
(*garbage*)
(*reflect3D[point_,planeAxis_]:=Module[{k,pp,tSol,pointIntersect},
pp=point+t*planeAxis;
k=-Dot[secMirNorm3D,{zSecMirLMin,xSecMirLMin,0}];
tSol=-k-Dot[point,planeAxis];
pointIntersect=pp/.t\[Rule]tSol;
point+2*(pointIntersect-point)
];*)


(* ::Input::Initialization:: *)
(*--------------------------------------------------------------------------------*)
angles[p_,q_,d_,radius_]:=Module[{alpha},
alpha=N[ArcCos[resX[p,q,d,radius][[2]]],wp]//Chop;
beta=N[sumAB[p,q,d]-alpha,wp]//Chop;
];


(* ::Input::Initialization:: *)
(*--------------------------------------------------------------------------------*)
circumference[z0_,y0_,radius_,z_,y_]:=(z-z0)^2+(y-y0)^2-radius^2;


(* ::Input::Initialization:: *)

tiltAroundVertexMatrix[\[Alpha]_]={{Cos[\[Alpha]],-Sin[\[Alpha]]},{Sin[\[Alpha]],Cos[\[Alpha]]}};


doCalcSphereCenter[zc0_,xc0_,zMir_,xMir_,tiltMir_]:=Module[{centerMirrorTemp,vrtxTemp,centerMir},
centerMirrorTemp={zc0+zMir,xc0+xMir};
vrtxTemp={zMir,xMir};
centerMir=vrtxTemp+tiltAroundVertexMatrix[tiltMir] . (centerMirrorTemp-vrtxTemp);
Return[centerMir]
];



(* ::Subsubtitle::Initialization:: *)
(*SPECIFIC GEOMETRY OF RICH (NEED REFRESHING)*)


(* ::Input::Initialization:: *)
(*=========================================================================*)
(**)
(*=========================================================================*)
Clear[doCalcPlaneSidewiseCoords];
doCalcPlaneSidewiseCoords[z_,x_,\[Alpha]_,l_,d_:0]:=
Module[{zxCoords},
Print["\n >>>>>>>>>>>>>>>>>>>>> plane coordinates sidewise calc and report // BEGIN "];
zxCoords=(*tiltTheViewRotTra3DZ0@*)Map[{z,x}+#*{Sin[\[Alpha]],-Cos[\[Alpha]]}&,{-l/2,+l/2}];
(*Print@zxCoords;*)
If[zxCoords[[1]][[1]]> zxCoords[[2]][[1]],zxCoords={zxCoords[[2]],zxCoords[[1]]};Print["points swapped to get p4z < p3z "],Print[" p4z < p3z"] ];
Print[" plane edges (P4)  : "," *** along z (beam) = ",nf3@N@zxCoords[[1]][[1]]," *** transverseCoordinate / radial from beam = ",nf3@N@zxCoords[[1]][[2]]];Print[" plane center  C   : "," *** along z (beam) = ",nf3@N@z,          " *** transverseCoordinate / radial from beam = ",nf3@N@x];Print[" plane edges (P3)  : "," *** along z (beam) = ",nf3@N@zxCoords[[2]][[1]]," *** transverseCoordinate / radial from beam = ",nf3@N@zxCoords[[2]][[2]]];
Print[" plane tilt (with respect to the beam-line :=: positive z-axis) DEGREES: ",nf1[\[Alpha]/Degree//N]," RADIANS: ",nf1[\[Alpha]//N]];
Print[" plane Transverse size       : ",nf1[l]," ----- plane ThrdDim size :     ",nf1[d]];
Print[" <<<<<<<<<<<<<<<<<<<<< plane coordinates sidewise calc and report // END \n"];
Return[N@{{zxCoords[[1]],1.0*{z,x},zxCoords[[2]]},{-d/2,+d/2}}]
];


(* ::Input::Initialization:: *)
(*--------------------------------------------------------------------------------*)
(* 2026-12-28: showTracedSystem[system, options]: ShowSystem for the result of either trace (DrawSystem or TurboPlot): same plot, same options.
   Why: for a TurboTrace result, ShowSystem with the options ShowLabels or ShowEngine draws only a few rays, and only up to the primary mirror.
   So here these two options are left out for TurboTrace, and the names of the components are taken from a plot of the optics without rays
   (myOptics, myBoundary of the run). PlotType->Surface gives a list of plots, one per surface: they are put one over the other, as DrawSystem does *)
showTracedSystem[system_,options___]:=Module[{turboOptions,plot,opticsOnly},
If[Head[system]===TurboSystem,
turboOptions=DeleteCases[Flatten[{options}],(ShowLabels->_)|(ShowEngine->_)];
plot=ShowSystem[system,Sequence@@turboOptions];
If[ListQ[plot],plot=Show[Cases[plot,_Graphics|_Graphics3D,Infinity],PlotRange->(PlotRange/.Append[turboOptions,PlotRange->All])]];
If[(ShowLabels/.Append[Flatten[{options}],ShowLabels->False])===True,
opticsOnly=ShowSystem[{myOptics,myBoundary},options];
plot=Show[opticsOnly,plot]
],
plot=ShowSystem[system,options]
];
plot
];


(* ::Input::Initialization:: *)
(*--------------------------------------------------------------------------------*)
calcSphericalPrimaryMirror[size_,tilt_,radius_,thetaMinPriMir_,p2z$local_]:=Module[{p,q,sol,iSol,halfAnglePriMir,sagittaPriMir,antiSagittaPriMir,
crossPriMir,
(*centerPriMir,centerPriMir3D,vrtxPriMir,zVrtxPriMir,xVrtxPriMir,*)
zPriMirMinVar,
xPriMirMinVar,
zPriMirMaxVar,
xPriMirMaxVar,
lhcbTiltAngle
},
printD@size;
printD@tilt;
printD@radius;
printD@thetaMinPriMir;
printD@p2z$local;
zPriMirMinVar=Cos[thetaMinPriMir]*p;
xPriMirMinVar=Sin[thetaMinPriMir]*p;
zPriMirMaxVar=p2z$local;
xPriMirMaxVar=q;
sol=N@Solve[{
dist[zPriMirMinVar,xPriMirMinVar,zPriMirMaxVar,xPriMirMaxVar]==size,-1/AngCoeff[zPriMirMinVar,xPriMirMinVar,zPriMirMaxVar,xPriMirMaxVar]==Tan[tilt]},
{p,q}];
(* 2026-12-28: the equations have two solutions, with the chord in opposite directions (two opposite mirrors): take the one with
   the transverse coordinate increasing from P1 to P2. Before, the first one of Solve was taken: for thetaMinPriMir small but not 0 it could
   be the mirror turned around (0 hits, found with the Gauss RICH1 geometry) *)
iSol=SelectFirst[Range[Length[sol]],TrueQ[((xPriMirMaxVar-xPriMirMinVar)/.sol[[#]])>0]&,1];
zPriMirMin=zPriMirMinVar/.sol[[iSol]];
xPriMirMin=xPriMirMinVar/.sol[[iSol]];
zPriMirMax=zPriMirMaxVar/.sol[[iSol]];
xPriMirMax=xPriMirMaxVar/.sol[[iSol]];
zPriMir=(zPriMirMin+zPriMirMax)/2;
xPriMir=(xPriMirMin+xPriMirMax)/2;
(*Determine the axis of the SM*)
dirVectPriMir={zPriMirMax-zPriMirMin,xPriMirMax-xPriMirMin}/dist[zPriMirMin,xPriMirMin,zPriMirMax,xPriMirMax];
dirVectPriMirAxis={xPriMirMax-xPriMirMin,-(zPriMirMax-zPriMirMin)}/dist[zPriMirMin,xPriMirMin,zPriMirMax,xPriMirMax];
halfAnglePriMir=ArcSin[dist[zPriMirMin,xPriMirMin,zPriMirMax,xPriMirMax]/2/radius];
sagittaPriMir=radius*(1-Cos[halfAnglePriMir]);
antiSagittaPriMir=radius*(Cos[halfAnglePriMir]);
crossPriMir={zPriMir,xPriMir};
centerPriMir=crossPriMir-antiSagittaPriMir*dirVectPriMirAxis;
centerPriMir3D=Flatten[{centerPriMir,0}];
vrtxPriMir=crossPriMir+sagittaPriMir*dirVectPriMirAxis;
zVrtxPriMir=vrtxPriMir[[1]];
xVrtxPriMir=vrtxPriMir[[2]];
lhcbTiltAngle=ArcSin[centerPriMir[[2]]/radius];
Print[" SPHERICAL MIRROR ================================================================================================ "];
Print[" Spherical mirror ROC : ",radius];
Print[" P1 *** {z} Spherical mirror min : ",nf1[zPriMirMin]," ----- {transverseCoordinate} Spherical mirror min : ",nf1[xPriMirMin]];
Print[" {z} Spherical mirror Vrtx: ",nf1[zVrtxPriMir]," ----- {transverseCoordinate} Spherical mirror Vrtx: ",nf1[xVrtxPriMir]];
Print[" P2 *** {z} Spherical mirror max : ",nf1[zPriMirMax]," ----- {transverseCoordinate} Spherical mirror max : ",nf1[xPriMirMax]];
Print[" Tilt Spherical mirror (with respect to the beam-line :=: negative z-axis) DEGREES: ",nf1[180-tiltPriMir/Degree//N]," RADIANS: ",nf1[180Degree-tiltPriMir//N]];
Print[" Tilt Spherical mirror (LHCb convention) DEGREES: ",nf1[lhcbTiltAngle/Degree]," RADIANS: ",nf1[lhcbTiltAngle]];
Print[" COC Spherical mirror                   {z,transverseCoordinate} : ",nf1[centerPriMir]];
Print[" Vrtx Spherical mirror                  {z,transverseCoordinate} : ",nf1[vrtxPriMir]];Print[" Center of the Sagitta Spherical mirror {z,transverseCoordinate} : ",nf1[crossPriMir]];
Print[" Spherical mirror width : ",nf1[sizeTrnsvrsPriMir]," ------ Spherical mirror ThrdDim : ",nf1[sizeThrdDimPriMir]];
(*printD@zPriMirMinVar;
printD@xPriMirMinVar;
printD@zPriMirMaxVar;
printD@xPriMirMaxVar;
printD[sol];
printD@zPriMirMin;
printD@xPriMirMin;
printD@zPriMirMax;
printD@xPriMirMax;
printD@zPriMir;
printD@xPriMir;
printD@dirVectPriMir;
printD@dirVectPriMirAxis;
printD@halfAnglePriMir;
printD@sagittaPriMir;
printD@antiSagittaPriMir;
printD@crossPriMir;
printD@centerPriMir;
printD@centerPriMir3D;
printD@vrtxPriMir;
printD@zVrtxPriMir;
printD@xVrtxPriMir;
printD@lhcbTiltAngle;*)
Return[]
];


(* ::Input::Initialization:: *)
(*--------------------------------------------------------------------------------*)
(* e` un tapullamento... da fare per ogni specchio piano...... *)
(*--------------------------------------------------------------------------------*)
calcFlatSecMirFromLowerAngle[size_,tilt_,thetaMinSecMir_,p4z$local_]:=Module[{p,q,sol,
zSecMirMinVar,xSecMirMinVar,zSecMirMaxVar,xSecMirMaxVar,
zSecMirMin,xSecMirMin,zSecMirMax,xSecMirMax,zSecMir,xSecMir,
thetaMinSecMir2
},
bigBanner[" BEWARE: IT IS OLD !!! ??? it works.... compare with: doCalcPlaneSidewiseCoords"];
bigBanner[" DO NOT USE FOR SPLIT OPTICS WHERE YOU DO NOT NEED TO PUT THE H- FLAT MIRROR AS LOW AS POSSIBLE "];
zSecMirMinVar=p4z$local;
xSecMirMinVar=q;
zSecMirMaxVar=Cos[thetaMinSecMir]*p;
xSecMirMaxVar=Sin[thetaMinSecMir]*p;
sol=N@Solve[{
dist[zSecMirMinVar,xSecMirMinVar,zSecMirMaxVar,xSecMirMaxVar]==size
,
1/AngCoeff[zSecMirMinVar,xSecMirMinVar,zSecMirMaxVar,xSecMirMaxVar]==-Tan[tilt]
},{p,q}
];
zSecMirMin=zSecMirMinVar/.sol[[2]];
xSecMirMin=xSecMirMinVar/.sol[[2]];
zSecMirMax=zSecMirMaxVar/.sol[[2]];
xSecMirMax=xSecMirMaxVar/.sol[[2]];
zSecMir=(zSecMirMin+zSecMirMax)/2/.sol[[2]];
xSecMir=(xSecMirMin+xSecMirMax)/2/.sol[[2]];
secMirNorm3D=Normalize[{-(xSecMirMax-xSecMirMin),+(zSecMirMax-zSecMirMin),0}];
thetaMinSecMir2=ArcTan[xSecMirMax/zSecMirMax];
miniBanner[" Flat mirror "];
Print[" Flat mirror ROC : ",radiusSecMir];
Print[" P4 *** {z} Flat mirror min     : ",nf1[zSecMirMin]," ----- {transverseCoordinate} Flat mirror min     : ",nf1[xSecMirMin]];
Print["        {z} Flat mirror center  : ",nf1[zSecMir],       " ----- {transverseCoordinate} Flat mirror center  : ",nf1[xSecMir]];
Print[" P3 *** {z} Flat mirror max     : ",nf1[zSecMirMax]," ----- {transverseCoordinate} Flat mirror max     : ",nf1[xSecMirMax]];
Print[" thetaMinSecMir (imposed): ",thetaMinSecMir," thetaMinSecMir (calculated) DEGREES: ",thetaMinSecMir2/Degree," ===>>> RADIANS: ",thetaMinSecMir2];
Print[" Tilt Flat mirror (with respect to the beam-line :=: positive z-axis) DEGREES: ",nf1[tiltSecMir/Degree//N]," RADIANS: ",nf1[tiltSecMir//N]];
Print[" Flat mirror width :     ",nf1[sizeTrnsvrsSecMir]," ----- Flat mirror ThrdDim :     ",nf1[sizeThrdDimSecMir]];
Return[{zSecMir,xSecMir,zSecMirMin,xSecMirMin,zSecMirMax,xSecMirMax}]
];


(* ::Input::Initialization:: *)
(*--------------------------------------------------------------------------------*)
calcFS[zCc_,xCc_,radius_,tilt_]:=Module[{alpha,beta,gamma},
diffXCcIp=xCc;
diffZCcIp=-zCc;
CHToIPToCcAngle=ArcTan[diffXCcIp/diffZCcIp];
betaVrtx=CHToIPToCcAngle-tilt;
gamma[alpha_]:=ArcSin[(Sqrt[diffZCcIp^2+diffXCcIp^2]/radius)*Sin[alpha+CHToIPToCcAngle]];
nu[alpha_]:=ArcSin[2*Sin[gamma[alpha]]]-gamma[alpha];
beta[alpha_]:=alpha+CHToIPToCcAngle-gamma[alpha];
tau[alpha_]:=nu[alpha]+beta[alpha]-CHToIPToCcAngle;
edgeParaFSNear[[1]]=(radius/2)*Cos[tau[0]]+zCc;
edgeParaFSNear[[2]]=(radius/2)*Sin[tau[0]]+xCc;
edgeParaFSAway[[1]]=(radius/2)*Cos[tau[trnsvrsAcc]]+zCc;
edgeParaFSAway[[2]]=(radius/2)*Sin[tau[trnsvrsAcc]]+xCc;
Print[" CHToIPToCcAngle   ",nf1[CHToIPToCcAngle],"   --- betaVrtx   ",nf1[betaVrtx]];
miniBanner[" \n PD-PLANE ========================================================================= "];
Print[" P8 *** {z} PD-PLANE center  : ",nf1[zScreen]," ----- {transverseCoordinate} PD-PLANE center  : ",nf1[xScreen]];
(*Print[" Tilt PD-PLANE (with respect to the beam-line :=: negative z-axis) DEGREES : ",nf1[tiltScreen/Degree//N]," RADIANS: ",nf1[tiltScreen//N]];*)
Print[" PD-PLANE width :     ",nf1[sizeTrnsvrsScreen]," ----- PD-PLANE ThrdDim :     ",nf1[sizeThrdDimScreen]]
];


(* ::Subsubtitle::Initialization:: *)
(*Quartic solution to back - tracing*)


(* ::Input::Initialization:: *)
wp=50;
sumAB[p_,q_,d_]=ArcCos[(p^2+q^2-d^2)/(2 p q)];
eq1=Sin[\[Alpha]](radius/p-Cos[\[Beta]])-Sin[\[Beta]](radius/q-Cos[\[Alpha]])/.\[Beta]->sumAB[p,q,d]-\[Alpha]//TrigExpand//FullSimplify;
eq1=Sin[\[Alpha]](radius/p-Cos[\[Beta]])-Sin[\[Beta]](radius/q-Cos[\[Alpha]])/.\[Beta]->sumAB[p,q,d]-\[Alpha]//TrigExpand;
eq2=Sin[\[Alpha]]^2+Cos[\[Alpha]]^2-1;
eq2bis=eq2/.{Cos[\[Alpha]]->X,Sin[\[Alpha]]->Y};
eq1bis=eq1/.{Sin[\[Alpha]]^2->1-X^2,Cos[\[Alpha]]->X,Sin[\[Alpha]]->Y};
solY=Solve[eq1bis==0,{Y},WorkingPrecision->wp][[1]];
eq2tris=eq2bis/.solY;

solX=Solve[eq2tris==0,X,WorkingPrecision->wp];
resX[p_,q_,d_,radius_]=N[X/.solX,wp];
resY[p_,q_,d_,radius_]=N[Y/.solY/.solX,wp];




(* ::Subsubtitle::Initialization:: *)
(*SIMULATION/ANALYSIS/TRACING*)


(* ::Input::Initialization:: *)
(*--------------------------------------------------------------------------------*)
trackGen[num_,minAcc_,maxYAcc_,maxXAcc_]:=Module[{\[Theta],\[Phi],zeta,radius,theta0X,theta0Y},
zSphe[radius_,\[Theta]_,\[Phi]_]=radius*Cos[\[Theta]];
xSphe[radius_,\[Theta]_,\[Phi]_]=radius*Sin[\[Theta]]*Cos[\[Phi]];
ySphe[radius_,\[Theta]_,\[Phi]_]=radius*Sin[\[Theta]]*Sin[\[Phi]];
xRect[zeta_,thetaX_,thetaY_]=zeta*Tan[thetaX];
yRect[zeta_,thetaX_,thetaY_]=zeta*Tan[thetaY];
thetaX={};
thetaY={};
phi=RandomReal[{0,+\[Pi]},num];
theta=RandomReal[{minAcc,Sqrt[maxYAcc^2+maxXAcc^2]},num];
(*Print[Histogram[phi]];
Print[Histogram[theta]];*)theta0X=ArcTan[xSphe[1,theta,phi]/zSphe[1,theta,phi]];
theta0Y=ArcTan[ySphe[1,theta,phi]/zSphe[1,theta,phi]];
Do[If[Abs[theta0Y[[k]]]>maxYAcc||Abs[theta0X[[k]]]>maxXAcc,Null,AppendTo[thetaX,theta0X[[k]]];AppendTo[thetaY,theta0Y[[k]]];],{k,1,num}];
angle=Transpose[{thetaX,thetaY}];
Length[angle];
Print[Graphics[Point[angle],GridLines->Automatic,Axes->True]];];


(* ::Input::Initialization:: *)

(*--------------------------------------------------------------------------------*)
localTrackUnitVectors[trackDir_]:=Module[{w,theTrackDir},
theTrackDir=Normalize[trackDir];
localPerpUnitVector=Normalize[Cross[theTrackDir,{0,0,1}]];
(*The following w must be the same expression as above!!!*)
(*w=Normalize[Cross[Normalize[{theTrackDir[[1]],theTrackDir[[2]],0}],{0,0,1}]];*)
(*Print[Norm[w-localPerpUnitVector]];*)
localThirdUnitVector=Normalize[Cross[localPerpUnitVector,theTrackDir]];
Return[{localPerpUnitVector,localThirdUnitVector}]
];


(* ::Input::Initialization:: *)
(*--------------------------------------------------------------------------------*)
execBackTracing[re_,rd_,rc_,rv_]:=Module[{p,q,d,gamma1,gamma2,gammap,gammaq,unitPerp,unitCE,unit3,rvRec,err,trackPhotonPlaneUnitVector,trackUnitVector,projXLocal,projYLocal},
p=Norm[rd-rc];
q=Norm[re-rc];
d=Norm[rd-re];
angles[p,q,d,radiusPriMir];
gamma1=ArcTan[Sin[alpha]/(radiusPriMir/q-Cos[alpha])];
gamma2=ArcTan[Sin[beta]/(radiusPriMir/p-Cos[beta])];
gammaq=ArcCos[(radiusPriMir^2+Norm[rv-re]^2-q^2)/(2*radiusPriMir*Norm[rv-re])];
gammap=ArcCos[(radiusPriMir^2+Norm[rv-rd]^2-p^2)/(2*radiusPriMir*Norm[rv-rd])];
unitPerp=Normalize[Cross[re-rc,rd-rc]];
unitCE=Normalize[re-rc];
unit3=Normalize[Cross[unitPerp,unitCE]];
rvRec=unitCE*radiusPriMir*Cos[alpha]+unit3*radiusPriMir*Sin[alpha]+rc;
err=Norm[rv-rvRec];
(*Print["Err:    ",err];*)trackPhotonPlaneUnitVector=Normalize[Cross[trackDir,rvRec-re]];
{localPerpUnitVector,localThirdUnitVector}=localTrackUnitVectors[trackDir];
projXLocal=Dot[trackPhotonPlaneUnitVector,localPerpUnitVector];
projYLocal=Dot[trackPhotonPlaneUnitVector,localThirdUnitVector];
AppendTo[resChThe,VectorAngle[rvRec-re,trackDir]];
AppendTo[resChPhi,ArcTan[projXLocal,projYLocal]];
(*OLD CASINO BUGS*)(*trackUnitVector=Normalize[Cross[Normalize[{trackDir[[1]],trackDir[[2]],0}],{0,0,1}]];
Print[trackPhotonPlaneUnitVector];
Print[trackUnitVector];
Print[" A :",trackUnitVector];
Print[" B :",N[Cross[trackDir,{0,0,1}],30]];
projYPrime=Dot[trackPhotonPlaneUnitVector,{0,0,1}];
projXPrime=Dot[trackPhotonPlaneUnitVector,trackUnitVector];
trackDir2=trackDir;
trackPhotonPlaneUnitVector2=trackPhotonPlaneUnitVector;
trackUnitVector2=trackUnitVector;
trackUnitVector2BIS=Normalize[Cross[trackDir,{0,0,1}]];
third=-Normalize[Cross[trackDir,trackUnitVector2BIS]];
projXPrime2=Dot[trackPhotonPlaneUnitVector,trackUnitVector];
projXPrime2BIS=Dot[trackPhotonPlaneUnitVector,trackUnitVector2BIS];
projYPrime2=Dot[trackPhotonPlaneUnitVector,{0,0,1}];
projYPrime2BIS=Dot[trackPhotonPlaneUnitVector,third];*)
];


(* ::Input::Initialization:: *)
(*--------------------------------------------------------------------------------*)
ClearAll[myFocalSurfaceAnalyze];
myFocalSurfaceAnalyze[points3DOnTheFS_,points2DOnTheFS_,pointsTiltOnTheFS_,tilt_(* RADIANS *),sensorPitch_:1]:=Module[{
sizeFSTrnsvrs,sizeFSThrdDim,areaFS,numSensors,resThetaProj,resTheta,
(*theDirScreenInCentralPlane,*)
pointsTiltProjOnTheFS,vvv,uuu,
trnsvrsMagnification,thrdDimMagnification,zPDACenter,xPDACenter,finalRaysDir
},
(*!@#$% changed for a split PD:pass all data and only do calculations here*)If[Length@points3DOnTheFS<=0||Length@points2DOnTheFS<=0,bigBanner[" ERROR ON myFocalSurfaceAnalyze - Returning "];Return[]];
(*improve:tilt screen can be determined by points3DOnTheFS*)
zPDACenter=Median[Transpose[points3DOnTheFS][[1]]];
xPDACenter=Median[Transpose[points3DOnTheFS][[2]]];
Histogram[Transpose[points2DOnTheFS][[1]],100,AspectRatio->1/2];
Histogram[Transpose[points2DOnTheFS][[2]],100,AspectRatio->1/2];
sizeFSTrnsvrs=Max[Transpose[points2DOnTheFS][[1]]]-Min[Transpose[points2DOnTheFS][[1]]];
sizeFSThrdDim=Max[Transpose[points2DOnTheFS][[2]]]-Min[Transpose[points2DOnTheFS][[2]]];
areaFS=sizeFSTrnsvrs*sizeFSThrdDim/1000000;
numSensors=sizeFSTrnsvrs*sizeFSThrdDim/sensorPitch^2;
(**)
resThetaProj={};resTheta={};
(*theDirScreenInCentralPlane={Cos[tilt],Sin[tilt],0};*)
finalRaysDir=Mean[ArcTan[Transpose[pointsTiltOnTheFS][[2]]/Transpose[pointsTiltOnTheFS][[1]]]]/Degree;
If[Length[pointsTiltOnTheFS]>0,
AppendTo[resTheta,1000*ArcCos[pointsTiltOnTheFS . {Cos[tilt],Sin[tilt],0}]];
pointsTiltProjOnTheFS=Transpose[{Transpose[pointsTiltOnTheFS][[1]],Transpose[pointsTiltOnTheFS][[2]],ConstantArray[0,Length[pointsTiltOnTheFS]]}];
uuu=Map[Normalize,pointsTiltProjOnTheFS];
vvv=Table[Cross[{Cos[tilt],Sin[tilt],0},uuu[[k]]],{k,1,Length[uuu]}];
AppendTo[resThetaProj,1000*ArcSin[Transpose[vvv][[3]]]],Print["zero length pointsTiltOnTheFS"];
Remove[uuu]
,
Print["zero length pointsTiltOnTheFS  "]
];
(**)
trnsvrsMagnification=sizeFSTrnsvrs/(2*halfOpenAngleMRad);
thrdDimMagnification=sizeFSThrdDim/(2*halfOpenAngleMRad);
resThetaProj=Flatten[resThetaProj];
resTheta=Flatten[resTheta];
Print[Histogram[resThetaProj,ChartElementFunction->"FadingRectangle",ChartStyle->Orange,PlotLabel->"resThetaProj (mrad)",AspectRatio->1/2,Frame->True]];
Print[Histogram[resTheta,ChartElementFunction->"FadingRectangle",ChartStyle->Orange,PlotLabel->"resTheta (mrad)",AspectRatio->1/2,Frame->True]];
Print["   zPDACenter                                                       ",nf1[zPDACenter]];
Print["   xPDACenter                                                       ",nf1[xPDACenter]];
Print["   finalRaysDir in plane z-x (degrees)                              ",nf1[finalRaysDir]];
Print["   Mean resThetaProj         (mrad)                                 ",nf1[Mean[resThetaProj]]];
Print["   Median resThetaProj       (mrad)                                 ",nf1[Median[resThetaProj]]];
Print["   Mean resTheta             (mrad)                                 ",nf1[Mean[resTheta]]];
Print["   Median resTheta           (mrad)                                 ",nf1[Median[resTheta]]];
Print["   Estimated size PD-plane local z-Trnsvrs coordinate (mm)          ",nf1[sizeFSTrnsvrs]];
Print["   Estimated size PD-plane ThrdDim (mm)                             ",nf1[sizeFSThrdDim]];
Print["   Estimated area of the PD-plane (m**2)                            ",nf1[areaFS]];
Print["   Estimated number of sensors (one half detector)                  ",nf1[numSensors]];
Print["   Assumed Nominal Sensor Pitch                                     ",nf1[sensorPitch]];
Print["   Transverse Magnification (mm/mrad) - meaningful for one single particle ray-tracing ",nf3[trnsvrsMagnification]];
Print["   ThrdDim Magnification    (mm/mrad) - meaningful for one single particle ray-tracing ",nf3[thrdDimMagnification]];
Print["   Average Magnification    (mm/mrad) - meaningful for one single particle ray-tracing ",nf3[average[trnsvrsMagnification,thrdDimMagnification]]];
miniBanner["For full PDA magnfication use (maxPos-asyRngRadius)/trackAngle"];
Print[{"zPDACenter","xPDACenter","sizeFSTrnsvrs","sizeFSThrdDim","Median[resThetaProj]","Median[resTheta]"}];
Return[{zPDACenter,xPDACenter,sizeFSTrnsvrs,sizeFSThrdDim,Median[resThetaProj],Median[resTheta]}];
];



(* ::Input::Initialization:: *)
(*--------------------------------------------------------------------------------*)
cherenkovPhotonsRandomGenerate[nTot_,partMass_,partMomentum_,thetaY_,thetaX_,chromatic_:0,phiMin_:0,phiMax_:2\[Pi],zeta_:0]:=Module[
{t,x0,y0,z0,d,photonEnergies,rWaveLength,rChZet,rChThe,rChPhi,rStart,photonDir,trackDir,idCntBlwThrMax,idCntBlwThr,localPerpUnitVector,localThirdUnitVector},
(*================================================================================================*)
(*                                                                                                         *)
(* Generate the TRUE photons                                                                               *)
(*                                                                                                         *)
(*================================================================================================*)
(*--------------------------------------------------------------------------------*)
(* zeta *)
(* !@#$% to setup carefully different options *)
Print[" >>>>>>>>>>>> Photon random generation "];
Print[" zBoxMin = ",zBoxMin];
Print[" zeta    = ",zeta];
Print[" zBoxMax = ",zBoxMax];
If[(zeta>=0)&&(zeta>zBoxMin)
,
Print[" \n Doing random zeta"];
rChZet=RandomReal[{zBoxMin,zeta},nTot]
,
Print[" \n Skipping random zeta"];
rChZet=Array[zeta&,nTot]
];
rStart=Transpose[{rChZet,rChZet*Tan[thetaY],rChZet*Tan[thetaX]}];
trackDir=Normalize[{1,Tan[thetaY],Tan[thetaX]}];
{localPerpUnitVector,localThirdUnitVector}=localTrackUnitVectors[trackDir];
debugPrint[" z_c = ",Round@rChZet];
zetaMax=zeta;
zetaMin=zBoxMin;
Print[" zetaMin = ",nf@zetaMin];
Print[" zetaMax = ",nf@zetaMax];
Print[" <<<<<<< END random zeta "];
(*--------------------------------------------------------------------------------*)
(* theta *)
If[chromatic==1
,
Print[" \n Doing chromaticity"];
photonEnergies=generatePhotonEnergy[nTot];(* !@#$% TAPULLO ??? *)
rWaveLength=\[Lambda][photonEnergies];
rChThe=chrnkvAngle[partMass,partMomentum,rWaveLength];
,
Print[" \n Skipping chromaticity"];
photonEnergies=Array[\[Epsilon][theWavLen]&,nTot];
rWaveLength=Array[theWavLen&,nTot];
rChThe=Array[chrnkvAngle[partMass,partMomentum,theWavLen]&,nTot]
];
debugPrint["  \[Lambda]  = ",Round@rWaveLength];
debugPrint[" \[Theta]_c = ",nf[rChThe,7,4]];
Print[" <<<<<<< END chromaticity "];
(*--------------------------------------------------------------------------------*)
(* phi *)
If[phiMin<phiMax
,
Print[" \n Doing random phi"];
rChPhi=RandomReal[{phiMin,phiMax},nTot]
,
Print[" \n Skipping random phi"];
d=(phiMax-phiMin)/nTot;
rChPhi=Table[k+d/2,{k,0,nTot-1}]
];
debugPrint[" \[Phi]_c = ",nf[rChPhi,7,4]];
Print[" <<<<<<< END random phi "];
photonDir={};
idCntBlwThr=0;
idCntBlwThrMax=5;
Do[
If[rChThe[[j]]==0
,
idCntBlwThr=idCntBlwThr+1;
exception[idCntBlwThr,idCntBlwThrMax," \[Theta]_C = 0 "]
];
AppendTo[photonDir,Cos[rChThe][[j]]*trackDir+Sin[rChThe][[j]]*(Cos[rChPhi][[j]]*localPerpUnitVector+Sin[rChPhi][[j]]*localThirdUnitVector)]
,{j,1,nTot}
];
(*debugPrint[" tilt = ",TableForm@nf@photonDir];*)
(*myTrack:=Move[SingleRay[],{zBoxMin,zBoxMin*Tan[thetaY],zBoxMin*Tan[thetaX]},trackDir];*)
(* !@#$% BEWARE: Optica wants waveln in microns *)
(* Save true values for later *)
exportTrueChPhi=rChPhi;
exportTrueChThe=rChThe;
exportTrueChZet=rChZet;
Return[CustomRays[{{RayStart,rStart},{RayTilt,photonDir},{WaveLength,N[rWaveLength/1000]}}]]
];



(* ::Input::Initialization:: *)

(*--------------------------------------------------------------------------------*)
doExecBackTracingSimul[method_,poisson_,pixel_,chromaticity_,theZeta_]:=Module[{backTracingSimulResults,resTThrdDim,resTTrnsvrs,resNTot,resNDet},
(*================================================================================================*)
(*                                                                                                          *)
bigBanner[" MAIN LOOP for backtracing - START "];
(*                                                                                                          *)
(*================================================================================================*)
resNTot={};resNDet={};resTThrdDim={};resTTrnsvrs={};
(*--------------------------------------------------------------------------------*)
(* START LOOP for creating tracks *)
(*--------------------------------------------------------------------------------*)
(*
nTrnsvrs=2;
nThrdDim=2;
Do[
tTrnsvrs=minAcc+(trnsvrsAcc-minAcc)*jTrnsvrs/(nTrnsvrs-1);
tThrdDim=(thrdDimAcc-minAcc)*jThrdDim/(nThrdDim-1);
tTrnsvrs=minThetaTrsvrsTrack+(trnsvrsAcc)*jTrnsvrs/(nTrnsvrs-1);
tThrdDim=(thrdDimAcc)*jThrdDim/(nThrdDim-1);
AppendTo[resTThrdDim,tThrdDim];
AppendTo[resTTrnsvrs,tTrnsvrs];
,{jThrdDim,0,nThrdDim-1}
,{jTrnsvrs,0,nTrnsvrs-2}
];
*)
(*--------------------------------------------------------------------------------*)
(* END LOOP for creating tracks *)
(*--------------------------------------------------------------------------------*)
(*--------------------------------------------------------------------------------*)
(* single test track *)
(*--------------------------------------------------------------------------------*)
(**)
bigBanner[" Start SIMULATE ONE TRACK "];
(**)
Print[" New Track at ****** ","tThrdDim   ",tThrdDim,"   --- tTrnsvrs   ",tTrnsvrs];
(*--------------------------------------------------------------------------------*)
(* back-tracking *)
(*--------------------------------------------------------------------------------*)
backTracingSimul[method,poisson,numGenPho,tTrnsvrs,tThrdDim,pixel,chromaticity,theZeta];
backTracingSimulResults=Transpose[{resTThrdDim,resTTrnsvrs,resNTot,resNDet}];
bigBanner[" End SIMULATE ONE TRACK "];
Print[" Summary results for loop with:"];
Print[" pixel        : ",pixel];
Print[" chromaticity : ",chromaticity];
Print[" theZeta      : ",theZeta];
(*
Transpose[{resTThrdDim,resTTrnsvrs,trackLength}]//TableForm;
ListPlot3D[Transpose[{resTThrdDim,resTTrnsvrs,trackLength}],Mesh\[Rule]8,InterpolationOrder\[Rule]0,ColorFunction\[Rule]"SouthwestColors"];
Print[nf1[res]];
*)
Return[backTracingSimulResults]
];


(* ::Input::Initialization:: *)
(*--------------------------------------------------------------------------------*)
backTracingSimul[method_,poisson_,numGenPho_,thetaY_,thetaX_,pixel_,chromatic_,theZeta_]:=Module[{
opticalSystemLHCbRICHTheTrack,
nTot,nDet,tTracedSystem,rPD,rv,rStartTrack,rMidTra,rStrTra,rEndTra,myTrack,thetaHalfRange,tracedPointsFS,
rStrPho,rEndPriMirPho,tracedTrack,tracedTruePhotons,tracedPointsFS2D,tracedPointsFSDigitized},
(*================================================================================================*)
(*                                                                                                         *)
(* Generate the TRUE photons                                                                               *)
(*                                                                                                         *)
(*================================================================================================*)
(* global ! *)
resChThe={};
resChPhi={};
resChZet={};
trackLength={};
resNTot={};
resNDet={};
bestFitTrack={};
(*--------------------------------------------------------------------------------*)
(* Determine the geometry of the track as if it were a photon *)
(*--------------------------------------------------------------------------------*)
bigBanner[ " Create the TRACK geometry "];
trackDir=Normalize[{1,Tan[thetaY],Tan[thetaX]}];
(* The track starts from *)
If[theZeta==0,
rStartTrack={0,0,0}
,
If[theZeta>0,
rStartTrack={theZeta,theZeta*Tan[thetaY],theZeta*Tan[thetaX]}
,
rStartTrack={zBoxMin,zBoxMin*Tan[thetaY],zBoxMin*Tan[thetaX]}
];
];
myTrack:=Move[SingleRay[],rStartTrack,trackDir];
opticalSystemLHCbRICHTheTrack={myTrack,myOptics,myBoundary};
tracedTrack=AnalyzeSystem[opticalSystemLHCbRICHTheTrack,DefaultStyle->{AbsoluteThickness[5],AbsolutePointSize[5]}];
rStrTra=Flatten[ReadRays[tracedTrack,RayStart,onThePriMirror]];
rEndTra=Flatten[ReadRays[tracedTrack,RayEnd,onThePriMirror]];
AppendTo[trackLength,Norm[rEndTra-rStrTra]];
rMidTra=Map[Mean,Transpose[{rStrTra,rEndTra}]];
If[debugPrintEnabledFlag==True,
Print[" myTrack     = ",myTrack];
Print[" rStartTrack = ",rStartTrack," must be rStrTra==rStartTrack "];
Print[" rStrTra     = ",rStrTra," must be rStrTra==rStartTrack "];
Print[" rMidTra     = ",rMidTra];
Print[" rEndTra     = ",rEndTra];
Print[" <<<<<<< END generate one track "]
];
(*--------------------------------------------------------------------------------*)
(* Generate the true Cherenkov photons *)
(*--------------------------------------------------------------------------------*)
bigBanner[ " Generate the TRUE photons "];
Print["   poisson =   ",poisson," (1 = poissonized)          AVERAGE numGenPho =   ",numGenPho];
bigBanner[" Start generate the TRUE photons "];
If[poisson==1
,
(* Poissonize the numGenPho *)
nTot=RandomVariate[PoissonDistribution[numGenPho]];
Print[" Generate nTot = ",nTot,"        Poisson true photons - from Poissonization of numGenPho "];
If[nTot>0
,
myTrueCherenkovPhotons=cherenkovPhotonsRandomGenerate[nTot,partMass,partMomentum,thetaY,thetaX,chromatic,0,2\[Pi],rEndTra[[1]]]
,
Print[" ZERO number of generated photons - STOP "];
killStop
]
,
(* Do not Poissonize the numGenPho *)
nTot=numGenPho;
Print[" Generate nTot = ",nTot,"        exact true photons (no Poissonization) "];
myTrueCherenkovPhotons=cherenkovPhotonsRandomGenerate[nTot,partMass,partMomentum,thetaY,thetaX,chromatic,0,2\[Pi],rEndTra[[1]]]
];
debugPrint[" myTrueCherenkovPhotons as generated = ",TableForm@myTrueCherenkovPhotons];

(*--------------------------------------------------------------------------------*)
(* Trace the true Cherenkov photons *)
(*--------------------------------------------------------------------------------*)
opticalSystemLHCbRICHTruePhotons={myTrueCherenkovPhotons,myOptics,myBoundary};
tracedTruePhotons=AnalyzeSystem[opticalSystemLHCbRICHTruePhotons
(*,ColorView -> Red*)
];
tracedPointsFS=ReadRays[tracedTruePhotons,RayEnd,onTheFS];
rStrPho=ReadRays[tracedTruePhotons,RayStart,onThePriMirror];
rEndPriMirPho=ReadRays[tracedTruePhotons,RayEnd,onThePriMirror];
Print[Graphics3D[Point[Join[rEndPriMirPho,rEndPriMirPho]]]];
rv=ReadRays[tracedTruePhotons,RayEnd,onThePriMirror];

(*--------------------------------------------------------------------------------*)
(* Pixelization on the FS of the true Cherenkov photons *)
(*--------------------------------------------------------------------------------*)
tracedPointsFS2D=ReadRays[tracedTruePhotons,SurfaceCoordinates,onTheFS];
If[pixel>0
,
rPD=tracedPointsFSDigitized=pixelize[tracedPointsFS2D,pixel];
Print[" \n Doing pixelization"]
,
rPD=tracedPointsFS;
Print[" \n Skipping pixelization"]
];
(*--------------------------------------------------------------------------------*)
(* OLD: single spherical mirror: deprecated *)
(*--------------------------------------------------------------------------------*)
(*If[method\[Equal]"singleSphericalMirrorExactBackTracing"
,
Print[" Doing the only-one-spherical-mirror exact back-trace "];
(*OLD:exact for one spherical mirror only*)
If[theZeta\[Equal]-1
,
(*!@#$% you cant call again execBackTracing HERE!!!*)
Do[execBackTracing[tracedPointsEP[[j]],reflect3D[rPD[[j]],Normalize[secMirNorm3D]],centerPriMir3D,rv[[j]]],{j,1,Length[rPD]}];
Print["NOT Doing emission point error: assume true emission point "]
,
Do[execBackTracing[rStartTrack,reflect3D[rPD[[j]],Normalize[secMirNorm3D]],centerPriMir3D,rv[[j]]],{j,1,Length[rPD]}]]
];
*)
(*--------------------------------------------------------------------------------*)
(* NEW: totally general but quite slow... reconstruct true photons via forward tracking *)
(*--------------------------------------------------------------------------------*)
If[method=="generalBackTrace"
,
(*Print[" Doing the general back-trace "];*)
(*Print[" thetaX     ",thetaX];*)
(*Print[" thetaY     ",thetaY];*)
(*Print[" rStartTrack       = ",rStartTrack];*)
(*Print[" First@rStartTrack = ",First@rStartTrack];*)
Do[
(* !@#$% fix rStartTrack !*)
doExecGeneralForwardTrace[First@rStartTrack,thetaY,thetaX,rPD[[j]]]
,{j,1,Length[rPD]}
]
];
nDet=Length[tracedPointsFS];
Print[" number of generated photons           : ",nTot];
Print[" number of detected photons on the PDA : ",nDet];
If[nTot!=nDet,bigBanner[" WARNING: nTot\[NotEqual]nDet "]];
AppendTo[resNTot,nTot];
AppendTo[resNDet,nDet];
bigBanner[" "];
bigBanner[" END single track analysis - SUMMARY RESULTS "];
(*--------------------------------------------------------------------------------*)
(* Results *)
(*--------------------------------------------------------------------------------*)
thetaHalfRange=0.020;
Print[Histogram[resChPhi]];
Print[Histogram[resChPhi,{-\[Pi],+\[Pi],0.1},
AxesLabel->{" \!\(\*SubscriptBox[\(\[Phi]\), \(c\)]\) (rad) ",""},
Axes->{True,False}]
];
Print[Histogram[resChThe]];
Print[Histogram[resChThe,{halfOpenAngle -thetaHalfRange,halfOpenAngle +thetaHalfRange,0.001},
AxesLabel->{" \!\(\*SubscriptBox[\(\[Theta]\), \(c\)]\) (rad) ",""},
Axes->{True,False}]
];
Print[ListPlot[Transpose[{resChPhi,resChThe}],
AxesLabel->{" \!\(\*SubscriptBox[\(\[Phi]\), \(c\)]\) (rad) "," \!\(\*SubscriptBox[\(\[Theta]\), \(c\)]\) (rad) "},
Axes->{True,True},
AxesOrigin->{0,halfOpenAngle},
PlotRange->{{-\[Pi],+\[Pi]},{halfOpenAngle -thetaHalfRange,halfOpenAngle +thetaHalfRange}},
GridLines->Automatic]
];
Print[Histogram3D[Transpose[{resChPhi,resChThe}]]];
Print[Histogram[resChZet]];
Print[Histogram[resChThe,{zBoxMin,zBoxMax,10},
AxesLabel->{" z (mm) ",""},
Axes->{True,False}]
];
Print[ListPlot[Transpose[{resChZet,resChPhi}],
AxesLabel->{" z (mm) "," \!\(\*SubscriptBox[\(\[Phi]\), \(c\)]\) (rad) "},
Axes->{True,True},
AxesOrigin->{zBoxCen,0},
PlotRange->{{zBoxMin,zBoxMax},{-\[Pi],+\[Pi]}},
Filling->Axis,
FillingStyle->{Thickness[0.005]},
GridLines->Automatic]
];
Print[ListPlot[Transpose[{resChZet,resChThe}],
AxesLabel->{" z (mm) "," \!\(\*SubscriptBox[\(\[Theta]\), \(c\)]\) (rad) "},
Axes->{True,True},
AxesOrigin->{zBoxCen,halfOpenAngle},
PlotRange->{{zBoxMin,zBoxMax},{halfOpenAngle -thetaHalfRange,halfOpenAngle +thetaHalfRange}},
Filling->Axis,
FillingStyle->{Thickness[0.005]},
GridLines->Automatic]
];
];


(* ::Input::Initialization:: *)
(*--------------------------------------------------------------------------------*)
doExecGeneralForwardTrace[zetaStartTrack_,thetaY_,thetaX_,target3D_]:=Module[{newPhi,newThe,newZet},
(*================================================================================================*)
(*                                                                                                         *)
(* Do backtrace via multipe forwardtraces                                                                  *)
(*                                                                                                         *)
(*================================================================================================*)
bestFitTestForwardTraceCherenkovPhotonThr=0.5; (* mm ! *)
bestFitPhoton={};
bigBanner[" Start general back-trace for one given photon emitted by a given track "];
Print[" zetaMin = ",zetaMin];
Print[" zetaMax = ",zetaMax];
(*--------------------------------------------------------------------------------*)
(* Scan independently theta and phi: slower but SAFER *)
(*--------------------------------------------------------------------------------*)
newThe=halfOpenAngle/1000;
newPhi=0;
newZet=(zetaMax+zetaMin)/2;
Print[" Starting phi for photon (rad) : ",nf1[reduceAngle[newPhi]]," +/- ",dPhi0];
Print[" Starting the for photon (rad) : ",nf1[newThe],                              " +/- ",dThe0];
Print[" Starting zet for photon (mm)  : ",nf1[newZet],                              " +/- ",dZet0];

bestFitTestForwardTraceCherenkovPhoton=1000000000; (* huge fake starting error *)

Print[" --- newPhi = ",nf1[newPhi]," --- newThe = ",nf1[newThe]," --- newZet = ",nf1[newZet]];
   (* Scan for phi, at the reference theta *)
If[bestFitTestForwardTraceCherenkovPhoton>bestFitTestForwardTraceCherenkovPhotonThr,
{newPhi,newThe,newZet}=forwardTrace[zetaStartTrack,thetaY,thetaX,   newPhi,newThe,newZet,   nPhi1,0,0,   dPhi1,0,0,   target3D]
,Print[" Target goal reached: stop iterating .... "];
];
Print[" --- newPhi = ",nf1[newPhi]," --- newThe = ",nf1[newThe]," --- newZet = ",nf1[newZet]];
   (* At newPhi, scan along theta *)
If[bestFitTestForwardTraceCherenkovPhoton>bestFitTestForwardTraceCherenkovPhotonThr,
{newPhi,newThe,newZet}=forwardTrace[zetaStartTrack,thetaY,thetaX,   newPhi,newThe,newZet,   0,nThe1,0,   0,dThe1,0,   target3D]
,Print[" Target goal reached: stop iterating .... "];
];
Print[" --- newPhi = ",nf1[newPhi]," --- newThe = ",nf1[newThe]," --- newZet = ",nf1[newZet]];
   (* At newThe, rescan for phi *)
If[bestFitTestForwardTraceCherenkovPhoton>bestFitTestForwardTraceCherenkovPhotonThr,
{newPhi,newThe,newZet}=forwardTrace[zetaStartTrack,thetaY,thetaX,   newPhi,newThe,newZet,   nPhi2,0,0,   dPhi2,0,0,   target3D]
,Print[" Target goal reached: stop iterating .... "];
];
Print[" --- newPhi = ",nf1[newPhi]," --- newThe = ",nf1[newThe]," --- newZet = ",nf1[newZet]];

   (* At newPhi, scan along theta *)
If[bestFitTestForwardTraceCherenkovPhoton>bestFitTestForwardTraceCherenkovPhotonThr,
{newPhi,newThe,newZet}=forwardTrace[zetaStartTrack,thetaY,thetaX,   newPhi,newThe,newZet,   0,nThe2,0,   0,dThe2,0,   target3D]
,Print[" Target goal reached: stop iterating .... "];
];
Print[" --- newPhi = ",nf1[newPhi]," --- newThe = ",nf1[newThe]," --- newZet = ",nf1[newZet]];
   (* At newThe and newPhi, scan for z *)
If[bestFitTestForwardTraceCherenkovPhoton>bestFitTestForwardTraceCherenkovPhotonThr,
{newPhi,newThe,newZet}=forwardTrace[zetaStartTrack,thetaY,thetaX,   newPhi,newThe,newZet,   0,0,nZet1,   0,0,dZet1,   target3D]
,Print[" Target goal reached: stop iterating .... "];
];
Print[" --- newPhi = ",nf1[newPhi]," --- newThe = ",nf1[newThe]," --- newZet = ",nf1[newZet]];
   (* At newThe and newPhi, scan for z *)
If[bestFitTestForwardTraceCherenkovPhoton>bestFitTestForwardTraceCherenkovPhotonThr,
{newPhi,newThe,newZet}=forwardTrace[zetaStartTrack,thetaY,thetaX,   newPhi,newThe,newZet,   0,0,nZet2,   0,0,dZet2,   target3D]
,Print[" Target goal reached: stop iterating .... "];
];
Print[" --- newPhi = ",nf1[newPhi]," --- newThe = ",nf1[newThe]," --- newZet = ",nf1[newZet]];

(* Hypercube scan  *)
If[bestFitTestForwardTraceCherenkovPhoton>bestFitTestForwardTraceCherenkovPhotonThr,
{newPhi,newThe,newZet}=forwardTrace[zetaStartTrack,thetaY,thetaX,   newPhi,newThe,newZet,   nPhi3,nThe3,nZet3,   dPhi3,dThe3,dZet3,   target3D]
,Print[" Target goal reached: stop iterating .... "];
];


Print[" --- newPhi = ",nf1[newPhi]," --- newThe = ",nf1[newThe]," --- newZet = ",nf1[newZet]];
If[bestFitTestForwardTraceCherenkovPhoton>bestFitTestForwardTraceCherenkovPhotonThr,
Print[" WARNING: bestFitTestForwardTraceCherenkovPhoton too LARGE ",bestFitTestForwardTraceCherenkovPhoton]
];

bigBanner[" ===>>> results for one single photon reconstruction "];

Print[" Estimated phi for photon (rad) : ",nf1[reduceAngle[newPhi]]," +/- ",dPhi2];
Print[" Estimated the for photon (rad) : ",nf1[newThe]," +/- ",dThe2];
Print[" Estimated zet for photon (mm)  : ",nf1[newZet]," +/- ",dZet2];

AppendTo[resChPhi,reduceAngle[newPhi]];
AppendTo[resChThe,newThe];
AppendTo[resChZet,newZet];
AppendTo[bestFitTrack,bestFitPhoton];

];


(* ::Input::Initialization:: *)
(*--------------------------------------------------------------------------------*)
forwardTrace[zetaStartTrack_,alphaY_,alphaX_,phi0_,the0_,zet0_,nPhi_,nThe_,nZet_,dPhi_,dThe_,dZet_,rPD_]:=Module[
{gridPhiTheZet,rTilt,rEmis,r0,trackDir,rForwardTraced,errorTestForwardTraceCherenkovPhoton,jbest,zetaPhotonEmission,localPerpUnitVector,localThirdUnitVector,numGridPoints,myTrack,myTestCherenkovPhotons,opticalSystemLHCbRICHTestPhotons,tracedTestPhotons,phiSol,theSol,zetSol},
(*================================================================================================*)
(*                                                                                                          *)
(* Do forwardtrace // !@#$% I should also scan in z!                                                       *)
(*                                                                                                          *)
(*================================================================================================*)
Print[" Target point on the FS: rPD = ",rPD];
(*================================================================================================*)
(* Canonical order: {phi,the,zet} *)
(*================================================================================================*)
gridPhiTheZet=
Flatten[N[Table[
{phi0+iPhi*dPhi,the0+iThe*dThe,zet0+iZet*dZet},
{iPhi,-nPhi,+nPhi},
{iThe,-nThe,+nThe},
{iZet,-nZet,+nZet}
]]
,2];
Print[" numGridPoints = ",numGridPoints=(2nPhi+1)*(2nThe+1)*(2nZet+1)];
debugPrint[" gridPhiTheZet = ",nicePrint[TableForm@gridPhiTheZet,10,5]];

(*--------------------------------------------------------------------------------*)
(* Geometry of the track - recalculate *)
(*--------------------------------------------------------------------------------*)
trackDir=Normalize[{1,Tan[alphaY],Tan[alphaX]}];
debugPrint[" trackDir = ",trackDir];
{localPerpUnitVector,localThirdUnitVector}=localTrackUnitVectors[trackDir];
debugPrint[" localPerpUnitVector = ",localPerpUnitVector];
debugPrint[" localThirdUnitVector = ",localThirdUnitVector];
myTrack:=Move[SingleRay[],{zetaStartTrack,zetaStartTrack*Tan[alphaY],zetaStartTrack*Tan[alphaX]},trackDir];
debugPrint[" myTrack = ",myTrack];
bigBanner[" Generate test photons "];
(*--------------------------------------------------------------------------------*)
(* Generate test photons *)
(*--------------------------------------------------------------------------------*)
rEmis={};
rTilt={}; 
Do[
zetaPhotonEmission=gridPhiTheZet[[j]][[3]];
AppendTo[rEmis,{zetaPhotonEmission,zetaPhotonEmission*Tan[alphaY],zetaPhotonEmission*Tan[alphaX]}];
AppendTo[rTilt,
Cos[gridPhiTheZet[[j]][[2]]]*trackDir+Sin[gridPhiTheZet[[j]][[2]]]*(Cos[gridPhiTheZet[[j]][[1]]]*localPerpUnitVector+Sin[gridPhiTheZet[[j]][[1]]]*localThirdUnitVector)]
,{j,1,Length[gridPhiTheZet]}
];
debugPrint[" zetaPhotonEmission ",zetaPhotonEmission];
debugPrint[" rEmis ",rEmis];
debugPrint[" rTilt ",rTilt];
myTestCherenkovPhotons=CustomRays[{{RayStart,rEmis},{RayTilt,rTilt}}];
debugPrint[" myTestCherenkovPhotons = ",myTestCherenkovPhotons];
(*--------------------------------------------------------------------------------*)
(* Trace this set of test photons *)
(*--------------------------------------------------------------------------------*)
opticalSystemLHCbRICHTestPhotons= {myTestCherenkovPhotons,myOptics,myBoundary};
tracedTestPhotons=AnalyzeSystem[opticalSystemLHCbRICHTestPhotons];
rForwardTraced=ReadRays[tracedTestPhotons,RayEnd,onTheFS];
debugPrint[" rForwardTraced ",rForwardTraced];
(*--------------------------------------------------------------------------------*)
(* Calculate some raw goodness *)
(*--------------------------------------------------------------------------------*)
errorTestForwardTraceCherenkovPhoton=Norm[rPD-#]&/@rForwardTraced;
(*debugPrint[" rForwardTraced ",rForwardTraced];*)
debugPrint[" errorTestForwardTraceCherenkovPhoton ",nf@errorTestForwardTraceCherenkovPhoton];
bestFitTestForwardTraceCherenkovPhoton=Min[errorTestForwardTraceCherenkovPhoton];
jbest=First[Flatten[Position[errorTestForwardTraceCherenkovPhoton,bestFitTestForwardTraceCherenkovPhoton],1]];
(* !@#$% makes sense only if 1-dim *)
If[jbest==1||jbest==Length[gridPhiTheZet],Print[" Warning, minimum at the limit ..... makes sense only if 1-dim ",
"   nThe = ",nThe,
"   nPhi = ",nPhi,
"   nZet = ",nZet
]];
phiSol=gridPhiTheZet[[jbest]][[1]];
theSol=gridPhiTheZet[[jbest]][[2]];
zetSol=gridPhiTheZet[[jbest]][[3]];
Print[" bestFitTestForwardTraceCherenkovPhoton = ",bestFitTestForwardTraceCherenkovPhoton];
AppendTo[bestFitPhoton,bestFitTestForwardTraceCherenkovPhoton];
If[debugPrintEnabledFlag==True,
Print[" --- >>> "];
Print[" jbest ",jbest," Lenght of grid ",Length[gridPhiTheZet]];
Print[" bestFitTestForwardTraceCherenkovPhoton = ",bestFitTestForwardTraceCherenkovPhoton];
Print[gridPhiTheZet[[jbest]]];
];
Print[" phiSol   =  ",nf1[phiSol]," dPhi     = ",dPhi];
Print[" theSol   =  ",nf1[theSol]," dThe     = ",dThe];
Print[" zetSol   =  ",nf1[zetSol]," dZet     = ",dZet];
Return[{phiSol,theSol,zetSol}]
];


(* ::Input::Initialization:: *)
(*--------------------------------------------------------------------------------*)
simul[numIter_,numPhoAlongTrack_]:=Module[{u,v,tracedPointsDir,tracedPoints},
Do[Print[" iter ",nf0[k]];
(*Print[" iter ",nf0[k]," thetaX ",nf1[thetaX[[k]]]," thetaY ",nf1[thetaY[[k]]]," twist ",nf1[twist[[k]]]];*)mySource={CherenkovPhotonsXYUniformAlongTrack[halfOpenAngle,numPhoAlongTrack,1,thetaY[[k]],thetaX[[k]]]};
opticalSystemLHCbRICH={mySource,myOptics,myBoundary};
(*tTracedSystem=TurboPlot[opticalSystemLHCbRICH,SequentialTrace\[Rule]True];*)
tTracedSystem=TurboTrace[opticalSystemLHCbRICH,SequentialTrace->True];
tracedPoints=ReadTurboRays[tTracedSystem,SurfaceCoordinates,onTheFS];
tracedPointsDir=ReadTurboRays[tTracedSystem,RayTilt,onTheFS];
If[Length[tracedPointsDir]>0,AppendTo[resTheta,ArcCos[tracedPointsDir . dirScreen]/Degree],Print["zero length tracedPointsDir - iter: ",nf0[k]];];
(*OLD SLOW tracedPointsDir=ReadTurboRays[tTracedSystem,{RayTilt[[1]],RayTilt[[2]],0},onTheFS];*)If[Length[tracedPointsDir]>0,tracedPointsDir=Transpose[{Transpose[tracedPointsDir][[1]],Transpose[tracedPointsDir][[2]],ConstantArray[0,Length[tracedPointsDir]]}];
u=Map[Normalize,tracedPointsDir];
v=Table[Cross[dirScreen,u[[k]]],{k,1,Length[u]}];
AppendTo[resThetaProj,ArcSin[Transpose[v][[3]]]/Degree],Print["zero length tracedPointsDir"];];
numPho=Length[tracedPoints];
If[Length[tracedPoints]>1,sizeSpotTrnsvrs=Max[Transpose[tracedPoints][[1]]]-Min[Transpose[tracedPoints][[1]]];
sizeSpotThrdDim=Max[Transpose[tracedPoints][[2]]]-Min[Transpose[tracedPoints][[2]]];
sizeSpotTrnsvrsRMS=StandardDeviation[Transpose[tracedPoints][[1]]];
sizeSpotThrdDimRMS=StandardDeviation[Transpose[tracedPoints][[2]]];
maxDist=Sqrt[sizeSpotTrnsvrs^2+sizeSpotThrdDim^2];
maxDistRMS=Sqrt[sizeSpotTrnsvrsRMS^2+sizeSpotThrdDimRMS^2];
maxTrnsvrs=Max[maxTrnsvrs,Transpose[tracedPoints][[1]]];
minTrnsvrs=Min[minTrnsvrs,Transpose[tracedPoints][[1]]];
maxThrdDim=Max[maxThrdDim,Transpose[tracedPoints][[2]]];
minThrdDim=Min[minThrdDim,Transpose[tracedPoints][[2]]],sizeSpotTrnsvrs=0;
sizeSpotThrdDim=0;
sizeSpotTrnsvrsRMS=0;
sizeSpotThrdDimRMS=0;
maxDist=0;
maxDistRMS=0;
maxTrnsvrs=0;
minTrnsvrs=0;
maxThrdDim=0;
minThrdDim=0;
Print["zero length tracedPoints"]];
AppendTo[resSizeSpotTrnsvrs,sizeSpotTrnsvrsRMS];
AppendTo[resSizeSpotThrdDim,sizeSpotThrdDimRMS];
AppendTo[resNumPho,numPho];
AppendTo[resMaxDist,maxDist];
AppendTo[resMaxDistRMS,maxDistRMS],{k,1,numIter}]
];


(* ::Input::Initialization:: *)
(*--------------------------------------------------------------------------------*)
doSimul[numIters_]:=Module[{},Print[myOptics//ColumnForm];
(*(*Choose thetaX and thetaY,use the below*)thetaY=Table[minAcc+k*(maxThetaTrnsvrs-minAcc)/numIters,{k,0,numIters}];
thetaX=Table[minAcc+k*(maxThetaThrdDim-minAcc)/numIters,{k,0,numIters}];
twist=Array[0 Degree&,Min[Length[thetaX],Length[thetaY]]];*)(*Random tracks,use the below*)trackGen[numIters,minAcc,maxYAcc,maxXAcc];
twist=RandomReal[{0,360},Min[Length[thetaX],Length[thetaY]]];
Print["Length[thetaX]: ",Length[thetaX]," thetaX ",thetaX];
Print["Length[thetaY]: ",Length[thetaY]," thetaY ",thetaY];
Print["Length[twist]:  ",Length[twist]," twist ",twist];
dirScreen={Cos[tiltScreen],Sin[tiltScreen],0};
resThetaProj={};resNumPho={};resMaxDist={};resMaxDistRMS={};resTheta={};resSizeSpotTrnsvrs={};resSizeSpotThrdDim={};
maxTrnsvrs=-100000;maxThrdDim=-100000;minTrnsvrs=+100000;minThrdDim=+100000;
simul[Min[Length[thetaX],Length[thetaY]],numPhoAlongTrack];
Print[myOptics//ColumnForm];
Print[" resNumPho :     ",Median[Flatten[resNumPho]]//N," +/- ",StandardDeviation[Flatten[resNumPho]]/Sqrt[Length[resNumPho]-1]//N];
Print[" eff       :     ",eff=Median[Flatten[resNumPho]]/numPhoAlongTrack//N];
Print[" resThetaProj :  ",Median[Flatten[resThetaProj]]," +/- ",StandardDeviation[Flatten[resThetaProj]]/Sqrt[Length[resThetaProj]-1]];
Print[" resTheta     :  ",Median[Flatten[resTheta]]," +/- ",StandardDeviation[Flatten[resTheta]]/Sqrt[Length[resTheta]-1]];
Print[" resMaxDist :    ",Median[Flatten[resMaxDist]]," +/- ",StandardDeviation[Flatten[resMaxDist]]/Sqrt[Length[resMaxDist]-1]];
Print[" resMaxDistRMS : ",Median[Flatten[resMaxDistRMS]]," +/- ",StandardDeviation[Flatten[resMaxDistRMS]]/Sqrt[Length[resMaxDistRMS]-1]];
Print[" minTrnsvrs : ",minTrnsvrs,"----- maxTrnsvrs : ",maxTrnsvrs,"----- Trnsvrs Size : ",maxTrnsvrs-minTrnsvrs];
Print[" minThrdDim : ",minThrdDim,"----- maxThrdDim : ",maxThrdDim,"----- ThrdDim Size : ",maxThrdDim-minThrdDim];
Print[" resSizeSpotTrnsvrs : ",Median[resSizeSpotTrnsvrs]," +/- ",StandardDeviation[Flatten[resSizeSpotTrnsvrs]]/Sqrt[Length[resSizeSpotTrnsvrs]-1]];
Print[" resSizeSpotThrdDim : ",Median[resSizeSpotThrdDim]," +/- ",StandardDeviation[Flatten[resSizeSpotThrdDim]]/Sqrt[Length[resSizeSpotThrdDim]-1]];
Histogram[Flatten[resNumPho],40];
Histogram[Flatten[resThetaProj],40];
Histogram[Flatten[resTheta],40];
Histogram[Flatten[resMaxDist],40];
Histogram[Flatten[resMaxDistRMS],40];
Histogram[Flatten[resSizeSpotTrnsvrs],40];
Histogram[Flatten[resSizeSpotThrdDim],40];
deltaTiltScreen=Median[Flatten[resThetaProj]];
Print["systemResults    ",systemResults//ColumnForm]];



(* ::Subsubtitle::Initialization::"Tags"-><|"UnusedVariable" -> <|"Module" -> <||>|>|>:: *)
(*Light sources for OPTICA*)


(* ::Input::Initialization::"Tags"-><|"UnusedVariable" -> <|"Module" -> <||>|>|>:: *)
(**************************************************************************************************)
lightGrid[gridSize_,gridPoints_,thetaY_,thetaX_]:=Module[{t,x0,y0,z0,zeta},
zeta=zFrstEmission;
x0=zeta*Tan[thetaX];y0=zeta*Tan[thetaY];z0=zeta;
MoveDirected[DistortionGrid[gridSize,gridPoints],{1.*z0,1.*y0,1.*x0},{0.8*z0,0.8*y0,0.8*x0}]];


(* ::Input::Initialization::"Tags"-><|"UnusedVariable" -> <|"Module" -> <||>|>|>:: *)
(**************************************************************************************************)
(* BOX *)
(**************************************************************************************************)
z0Step:=zBoxMin//N;
z1Step:=zBoxMin+(zBoxMax-zBoxMin)*1/4//N;
z2Step:=zBoxMin+(zBoxMax-zBoxMin)*2/4//N;
z3Step:=zBoxMin+(zBoxMax-zBoxMin)*3/4//N;
z4Step:=zBoxMax//N;
zBoxCen:=(zBoxMin+zBoxMax)/2;


(* ::Input::Initialization::"Tags"-><|"UnusedVariable" -> <|"Module" -> <||>|>|>:: *)
(**************************************************************************************************)
(*EMIT AT FIXED 'quarters' of track length*)
(**************************************************************************************************)
CherenkovPhotonsXY:={
chrPhoXYAtZ[halfOpenAngle,trnsvrsAcc,+thrdDimAcc,z0Step,numPhoInAzimuth],
chrPhoXYAtZ[halfOpenAngle,trnsvrsAcc,0,z0Step,numPhoInAzimuth],
chrPhoXYAtZ[halfOpenAngle,trnsvrsAcc,-thrdDimAcc,z0Step,numPhoInAzimuth],chrPhoXYAtZ[halfOpenAngle,(minAcc+trnsvrsAcc)/2,+thrdDimAcc,z0Step,numPhoInAzimuth],chrPhoXYAtZ[halfOpenAngle,(minAcc+trnsvrsAcc)/2,0,z0Step,numPhoInAzimuth],chrPhoXYAtZ[halfOpenAngle,(minAcc+trnsvrsAcc)/2,-thrdDimAcc,z0Step,numPhoInAzimuth],chrPhoXYAtZ[halfOpenAngle,minAcc,+thrdDimAcc,z0Step,numPhoInAzimuth],
chrPhoXYAtZ[halfOpenAngle,minAcc,0,z0Step,numPhoInAzimuth],
chrPhoXYAtZ[halfOpenAngle,minAcc,-thrdDimAcc,z0Step,numPhoInAzimuth],
(*chrPhoXYAtZ[halfOpenAngle,0,+minAcc,z0Step,numPhoInAzimuth],*)
(*chrPhoXYAtZ[halfOpenAngle,0,-minAcc,z0Step,numPhoInAzimuth],*)
chrPhoXYAtZ[halfOpenAngle,trnsvrsAcc,+thrdDimAcc,z1Step,numPhoInAzimuth],
chrPhoXYAtZ[halfOpenAngle,trnsvrsAcc,0,z1Step,numPhoInAzimuth],
chrPhoXYAtZ[halfOpenAngle,trnsvrsAcc,-thrdDimAcc,z1Step,numPhoInAzimuth],chrPhoXYAtZ[halfOpenAngle,(minAcc+trnsvrsAcc)/2,+thrdDimAcc,z1Step,numPhoInAzimuth],chrPhoXYAtZ[halfOpenAngle,(minAcc+trnsvrsAcc)/2,0,z1Step,numPhoInAzimuth],chrPhoXYAtZ[halfOpenAngle,(minAcc+trnsvrsAcc)/2,-thrdDimAcc,z1Step,numPhoInAzimuth],chrPhoXYAtZ[halfOpenAngle,minAcc,+thrdDimAcc,z1Step,numPhoInAzimuth],
chrPhoXYAtZ[halfOpenAngle,minAcc,0,z1Step,numPhoInAzimuth],
chrPhoXYAtZ[halfOpenAngle,minAcc,-thrdDimAcc,z1Step,numPhoInAzimuth],
(*chrPhoXYAtZ[halfOpenAngle,0,+minAcc,z1Step,numPhoInAzimuth],*)
(*chrPhoXYAtZ[halfOpenAngle,0,-minAcc,z1Step,numPhoInAzimuth],*)
chrPhoXYAtZ[halfOpenAngle,trnsvrsAcc,+thrdDimAcc,z2Step,numPhoInAzimuth],
chrPhoXYAtZ[halfOpenAngle,trnsvrsAcc,0,z2Step,numPhoInAzimuth],
chrPhoXYAtZ[halfOpenAngle,trnsvrsAcc,-thrdDimAcc,z2Step,numPhoInAzimuth],chrPhoXYAtZ[halfOpenAngle,(minAcc+trnsvrsAcc)/2,+thrdDimAcc,z2Step,numPhoInAzimuth],chrPhoXYAtZ[halfOpenAngle,(minAcc+trnsvrsAcc)/2,0,z2Step,numPhoInAzimuth],chrPhoXYAtZ[halfOpenAngle,(minAcc+trnsvrsAcc)/2,-thrdDimAcc,z2Step,numPhoInAzimuth],chrPhoXYAtZ[halfOpenAngle,minAcc,+thrdDimAcc,z2Step,numPhoInAzimuth],
chrPhoXYAtZ[halfOpenAngle,minAcc,0,z2Step,numPhoInAzimuth],
chrPhoXYAtZ[halfOpenAngle,minAcc,-thrdDimAcc,z2Step,numPhoInAzimuth],
(*chrPhoXYAtZ[halfOpenAngle,0,+minAcc,z2Step,numPhoInAzimuth],*)
(*chrPhoXYAtZ[halfOpenAngle,0,-minAcc,z2Step,numPhoInAzimuth],*)
chrPhoXYAtZ[halfOpenAngle,trnsvrsAcc,+thrdDimAcc,z3Step,numPhoInAzimuth],
chrPhoXYAtZ[halfOpenAngle,trnsvrsAcc,0,z3Step,numPhoInAzimuth],
chrPhoXYAtZ[halfOpenAngle,trnsvrsAcc,-thrdDimAcc,z3Step,numPhoInAzimuth],chrPhoXYAtZ[halfOpenAngle,(minAcc+trnsvrsAcc)/2,+thrdDimAcc,z3Step,numPhoInAzimuth],chrPhoXYAtZ[halfOpenAngle,(minAcc+trnsvrsAcc)/2,0,z3Step,numPhoInAzimuth],chrPhoXYAtZ[halfOpenAngle,(minAcc+trnsvrsAcc)/2,-thrdDimAcc,z3Step,numPhoInAzimuth],chrPhoXYAtZ[halfOpenAngle,minAcc,+thrdDimAcc,z3Step,numPhoInAzimuth],
chrPhoXYAtZ[halfOpenAngle,minAcc,0,z3Step,numPhoInAzimuth],
chrPhoXYAtZ[halfOpenAngle,minAcc,-thrdDimAcc,z3Step,numPhoInAzimuth]
(*chrPhoXYAtZ[halfOpenAngle,0,+minAcc,z3Step,numPhoInAzimuth],*)
(*chrPhoXYAtZ[halfOpenAngle,0,-minAcc,z3Step,numPhoInAzimuth]*)
};


(* ::Input::Initialization::"Tags"-><|"UnusedVariable" -> <|"Module" -> <||>|>|>:: *)
(**************************************************************************************************)
rayFan[size_,thetaY_,thetaX_,zeta_,numRays_]:=Module[{t,x0,y0,z0},x0=zeta*Tan[thetaX];y0=zeta*Tan[thetaY];z0=zeta;
trackDir=Normalize[{z0,y0,x0}];
MoveDirected[GridOfRays[{size,size},NumberOfRays->numRays,RayLineRGB->Red],{1.*z0,1.*y0,1.*x0},{0.8*z0,0.8*y0,0.8*x0}]
];



(* ::Input::Initialization::"Tags"-><|"UnusedVariable" -> <|"Module" -> <||>|>|>:: *)
(**************************************************************************************************)
CherenkovPhotonsXYUniformAlongTrack[halfOpenAngle_,numPhoAlongTrack_,numPhoInAzimuth_,thetaY_,thetaX_,startSrc_:0,endSrc_:1,twist_:0]:=Module[{deltaZ},
deltaZ=(zLastEmission-zFrstEmission)/numPhoAlongTrack;
Table[chrPhoXYAtZ[halfOpenAngle,thetaY,thetaX,zFrstEmission+(k-1)*deltaZ,numPhoInAzimuth,startSrc,endSrc,twist],{k,1,numPhoAlongTrack}]
];



(* ::Input::Initialization::"Tags"-><|"UnusedVariable" -> <|"Module" -> <||>|>|>:: *)
(**************************************************************************************************)
(* 2026-12-18: the rays travel in the radiator gas of the run, not in Optica's default Air medium.
   Optica's Air (0 C, 760 mmHg) is defined only from 0.3 microns: the chr photons at 201 nm gave
   ModelRefractiveIndex::WaveLength, and Optica used the Air index at 300 nm (1.000282), while the gas
   (C4F10) has 1.0016 at 201 nm. The medium matters only where rays refract (the quartz window of
   LHCb22Upg1): about 1 to 3 microns on the hits.
   radiatorGasOptica is an Optica medium (as fusedSilicaMalitson of the window): its index is the run's
   own theRefrIndex[lambda in nm], the global copy of the radiator index that calcRICHYield sets for the run
   (RICH.wl: the radiator at its pressure and temperature; chrnkvAngle uses it too for the Cherenkov angle of
   the cones), read when the rays are traced. Optica gives the wavelength in microns, hence the 1000.
   FIX 2026-12-18 (same day): the first version read refrIndex, which is local to calcRICHYield (refrIndex$nnn):
   it stayed unevaluated in optics.nb, so the rays were traced with n = 1, with a message for each cone.
   theRefrIndex is not set before calcRICHYield runs: then n = 1, and chrPhoXYAtZ gives a message when it
   builds the cones. The message is not given here: a message inside Optica's ray trace made the trace run
   away in memory (tested). *)
ClearAll[radiatorGasOpticaIndex];
radiatorGasOpticaIndex::noindex="theRefrIndex[`1`] = `2` is not a gas refractive index (has calcRICHYield run?): n = 1 is used.";
radiatorGasOpticaIndex[lamNm_?NumericQ]:=Module[{n=N[theRefrIndex[lamNm]]},
If[TrueQ[n>=1],n,1.]
];
With[{wasProtected=MemberQ[Attributes[ModelRefractiveIndex],Protected]},
Unprotect[ModelRefractiveIndex];
ModelRefractiveIndex[radiatorGasOptica]=Function[radiatorGasOpticaIndex[1000.*(WaveLength/.#)]];
If[wasProtected,Protect[ModelRefractiveIndex]]
];
ClearAll[chrPhoXYAtZ];
chrPhoXYAtZ[thetaCher_,thetaX_,thetaY_,zeta_,numRays_,startSrc_:0,endSrc_:1,twist_:0,wl_:defaultWavLen,id_:1234567890]:=Module[{t,x0,y0,z0},
x0=zeta*Tan[thetaX];
y0=zeta*Tan[thetaY];
z0=zeta;
(*debugPrint[" {z0,y0,x0} =   ",z0,"   ",y0,"   ",x0];*)
trackDir=Normalize[{z0,y0,x0}];
(*2026-12-29: the index must be the one of this run: calculator.nb in the same kernel changes it (detectors.wl). The full name is needed: detectors.wl is loaded after this file*)
RICHDetectors`RICHCheckGasIndex[];
(*2026-12-18: check here, when the cones are built, that the radiator index of the run is set (see radiatorGasOptica above)*)
If[!TrueQ[N[theRefrIndex[1000.*wl]]>=1],Message[radiatorGasOpticaIndex::noindex,1000.*wl,N[theRefrIndex[1000.*wl]]]];
MoveDirected[
ConeOfRays[
2*thetaCher,
NumberOfRays->numRays,
RayLineRGB->Red,
SourceOffset->startSrc,
SourceFraction->(endSrc-startSrc),
WaveLength->wl,
SourceID->id,
(*2026-12-18: the ray starts in the radiator gas (OpticalMedium) and goes back to it when it leaves a component, as the quartz window (IntrinsicMedium). Both are needed: with IntrinsicMedium alone the ray starts in Air*)
OpticalMedium->radiatorGasOptica,
IntrinsicMedium->radiatorGasOptica
]
,{z0,y0,x0},{0.5*z0,0.5*y0,0.5*x0},TwistAngle->twist,SideOfObject->Before
]
];


(* ::Input::Initialization::"Tags"-><|"UnusedVariable" -> <|"Module" -> <||>|>|>:: *)
(**************************************************************************************************)
ClearAll[CherenkovPhotonsXYTrack];
CherenkovPhotonsXYTrack[halfOpenAngle_,numPhoAlongTrack_,numPhoInAzimuth_,thetaY_,thetaX_,startSrc_:0,endSrc_:1,twist_:0,wl_:defaultWavLen,id0_:1234567890]:=Module[{deltaZ,rEnt,rOFS,rStr,rMid,rEnd,w1,w2,y,zStart,theFirstZ,theLastZ,id},
(* Photons are emitted inside the full box. Some photon is emitted after the optics: no way because I would need to put surfaces here! *)
If[(startSrc<0||startSrc>1)||(endSrc<0||endSrc>1)||(startSrc>endSrc),
Print[" ERROR in CherenkovPhotonsXYTrack - parameters "];
killStop
];
(* 2026-12-18, docs/OPTICA_USAGE_REVIEW.md A2 (TODO 31, point 2): with id0 = 0 the id is built from the track angles only,
   so the chr source, which calls this function once per wavelength with id0 = 0, gives all the wavelengths of a track the
   same SourceID. The analysis groups the hits by SourceID and then by azimuth: in a chr run each group holds
   numPhoAlongTrack x (number of wavelengths) hits, and the focusing error is never computed (no values in the run
   summary). Gun runs (one wavelength per track) are not affected. Left as is until the chr source is reviewed. *)
If[id0==0,
id=encodeTrackId[Round[1000*thetaY],Round[1000*thetaX]],
id=id0
];
y=getTrackGeometry[thetaY,thetaX];
(*debugPrint[" get track geometry output ",y];*)
(* FIX 2026-12-18 (A3): getTrackGeometry returns Null for a track it skips. Length@Flatten@Null is 1 (Flatten[Null] stays unevaluated), so the old test let the track through: Part::partd on Null[[1]], ..., and some photons from a wrong geometry. *)
(* 2026-12-22: a skipped track returns Nothing, not Null: it leaves no entry in the source. The Null left in mySource gave
   tens of messages in ManipulateSystem (docs/OPTICA_USAGE_REVIEW.md). The traced rays are the same (tested: Optica
   ignored the Null). *)
If[!ListQ[y]||Length@Flatten@y<1,Print[" ERROR in CherenkovPhotonsXYTrack - geometry - RETURN "];Return[Nothing]];
(*If[Length@Flatten@y<1,Print[" ERROR in CherenkovPhotonsXYTrack - geometry - RETURN "];Return[]];*)
zStart=zFrstEmission;
rStr=y[[1]];
rEnt:={zStart,zStart*Tan[thetaY],zStart*Tan[thetaX]};
rEnd=y[[2]];
rOFS=y[[3]];
rMid:=(rEnt+rEnd)/2;
AppendTo[trackAngles,{thetaY,thetaX}];
AppendTo[trackImprintOnTheFS,rOFS];
(*FIX 2026-11-07: keep the 2D track footprint on the PDA (surface coordinates), keyed by track id: ring centre used by doEvalOpticsPerformance for the non-split optics*)
If[!AssociationQ[trackImprintOnTheFS2D],trackImprintOnTheFS2D=<||>];
AssociateTo[trackImprintOnTheFS2D,Round[id]->y[[4]]];
AppendTo[trackPathLength,Norm[rEnt-rEnd]];
AppendTo[trackMidPath,rMid];
AppendTo[allREnd,rEnd];
(* w1,w2: a little margin to emit just after the entrance and before the end which is on the mirror...*)
(* 2026-12-21 (owner): w1 added, the margin after the entrance (before, w: the margin before the end only). The
   emission points are zStart + w1 + (k-1) deltaZ, k = 1 .. numPhoAlongTrack: from zStart + w1 to rEnd[[1]] - w2,
   evenly; with one point, the middle of the track. *)
w1=(rEnd[[1]]-zStart)/1000;
w2=(rEnd[[1]]-zStart)/1000;
If[numPhoAlongTrack>1,
	deltaZ=(rEnd[[1]]-(w1+w2)-zStart)/(numPhoAlongTrack-1)
];
If[numPhoAlongTrack==1,
	deltaZ=(rEnd[[1]]-(w1+w2)-zStart)/2;
	zStart=zFrstEmission+deltaZ
];
(* 2026-12-21: the first and the last emission z (for the debug printout; not used elsewhere). Local, and written
   without "/. k->": a global k with a value would have spoiled it; theLastZ was computed before deltaZ was set *)
theFirstZ=w1+zStart;
theLastZ=w1+zStart+(numPhoAlongTrack-1)*deltaZ;
(* 2026-12-21 (owner): the debug printout back on (only with debugPrintEnabledFlag, False by default) *)
If[debugPrintEnabledFlag==True,
Print[" r Str     = ",rStr];
Print[" r Ent     = ",rEnt];
Print[" r Mid     = ",rMid];
Print[" r End     = ",rEnd];
Print[" r OFS     = ",rOFS];
Print[" first, last emission z = ",N[{theFirstZ,theLastZ}]]
];
Table[
chrPhoXYAtZ[halfOpenAngle,thetaX,thetaY,
w1+zStart+(k-1)*deltaZ,
numPhoInAzimuth,startSrc,endSrc,twist,wl+k/1000,id](*Add a tiny 0.1 wl to every successive emission point to mark emission point in the results*)
,{k,1,numPhoAlongTrack}
]
];


(* ::Input::Initialization:: *)
(*--------------------------------------------------------------------------------*)
(* Determine the geometry of the track from the PV at rStartTrack=={0,0,0} as if it were a photon *)
(*--------------------------------------------------------------------------------*)
(* 2026-12-28: the optics for the rays that must cross the flat mirror (the tracks, and the helper rays of the paraxial matrices).
   The absorbing backs of the flat mirrors (SEC-MIR-BACK, FTDR optics; 2026-12-29: SEC-MIR-BACK-L and SEC-MIR-BACK-H, split optics) are
   moved far away; they stay in the list, so the component numbers are the same. Any other component is returned as it is *)
ClearAll[opticsWithoutMirrorBack];
opticsWithoutMirrorBack[optics_]:=If[ListQ[optics],
Map[If[FreeQ[#,"SEC-MIR-BACK"|"SEC-MIR-BACK-L"|"SEC-MIR-BACK-H"],#,Move[#,{-100000.,-100000.}]]&,optics],optics];
ClearAll[getTrackGeometry];
(* FIX 2026-12-18 (docs/OPTICA_USAGE_REVIEW.md, A3): getTrackGeometry checks where the points of the track are.
   Before: the track end was the end of the first segment, on whatever component, and the "FS point" (the ring centre of
   the non-split optics) was the end of the last segment. When the track misses the primary mirror, or its reflection
   misses the photodetector plane, those points were on a wall of the box (the Boundary), with no message. Tested with
   Optica: a ray that misses the screen ends on the Boundary, and that is its last segment.
   Now:
   - the segments of the track are read in one ReadRays call, in order along the ray, so that the quantities stay aligned:
     {start point, end point, 2D coordinates on the surface where the segment ends, number of that component};
   - the first segment must end on a primary mirror. If it does not, the emission points would be spread up to a wrong
     point: the track is skipped (WARNING printed). The function returns Null, as for its other errors, and
     CherenkovPhotonsXYTrack then returns Nothing, so the track leaves no entry in the source (2026-12-22);
   - the FS point is the end of the segment that ends on a focal surface (the PDA absorbs, so it is the last segment when
     the track reaches it). If no segment does, the track is kept, because its photons may still reach the PDA, but there
     is no ring centre from the track: the FS points are returned as {} and Missing["NotOnTheFS"] (WARNING printed), and
     doEvalOpticsPerformance skips the track in the non-split optics, where it uses this ring centre;
   - the component numbers come from the selectors of the run: onThePriMirror and onTheFS (definition files), or, for the
     split optics, the L and H ones (onThePriMirrorL/H and onTheFSL/H, set in the SPLIT optics INIT cell of optics.nb).
     If they are not defined, the check is not done (WARNING printed) and the old points are used;
   - the track is traced once: tracedTrack= (it was tracedTrack:=, which traced the track again at every ReadRays). *)
(* 2026-12-18: these three warnings are printed with Print, not issued with Message: they are only warnings, and in the
   notebook a Message cell shows as an error (owner's request). The old message texts are kept below, commented out. *)
(*getTrackGeometry::notOnPriMirror="track at (thetaY, thetaX) = (`1`, `2`) rad: its first segment ends on component `3`, not on a primary mirror (components `4`): the track is skipped.";*)
(*getTrackGeometry::notOnFS="track at (thetaY, thetaX) = (`1`, `2`) rad: its reflection reaches no focal surface (components `3`; it ends on component `4`): no ring centre from this track.";*)
(*getTrackGeometry::noComponents="the `1` component numbers are not known (`2` not defined): where the track ends is not checked.";*)
(* the component numbers in a list of selectors: {{ComponentNumber->5,SurfaceNumber->1},{ComponentNumber->6,SurfaceNumber->1}}
   gives {5,6}; a selector that is not defined stays a symbol and gives nothing *)
ClearAll[trackGeometryComponentNumbers];
trackGeometryComponentNumbers[selectors_List]:=DeleteDuplicates@Cases[selectors,HoldPattern[ComponentNumber->c_?NumericQ]:>Round[c],{2}];
getTrackGeometry[theta0Y_,theta0X_,localDebugPrintFlag_:False,opticalsystem_:myOptics]:=Module[
{rStartTrack,thetaX,thetaY,rStrTra,rEndTra,rOnTheFS,rOnTheFS2D,numHits,opticalSystemLHCbRICHTheTrack,uvL,uvH,
segments,priComponents,fsComponents,segmentsOnTheFS(*FIX 2026-12-18 (A3)*)},
(**)
getTrackGeometry::noPointOnFS= "WARNING on track geometry - no point on the FS (might be ok)";
(**)
Once[bigBanner[" WARNING : ONLY for high-momentum track this ring center is correct "],PersistenceTime->3600];
Once[miniBanner[ " getTrackGeometry - a straigth track as a photon to determine the ring center on the FS "],PersistenceTime->3600];
Once[miniBanner[ " !@#$% selection to be improved; also check for correctness when resonate or not "],PersistenceTime->3600];
(**)
thetaY=1.0*theta0Y;(*must be real!*)
thetaX=1.0*theta0X;(*must be real!*)
trackDir=Normalize[{1,Tan[thetaY],Tan[thetaX]}];
(* The track starts from : rStartTrack *)
rStartTrack={0.,0.,0.};
myTrack:=Move[SingleRay[],rStartTrack,trackDir];
AppendTo[allTracks,myTrack];
opticalSystemLHCbRICHTheTrack:={myTrack,opticsWithoutMirrorBack[opticalsystem],myBoundary};(*2026-12-28: a track crosses the flat mirror*)
(* TurboPlot found strange results: normal, it fails because of scout rays;
use PropagateSystem with careful seq/non-seq; it will be fast as it is one photon only *)
(* FIX 2026-12-18 (A3): traced once (=); with := every ReadRays below traced the track again *)
tracedTrack=PropagateSystem[opticalSystemLHCbRICHTheTrack,SequentialTrace->True,DefaultStyle->{AbsoluteThickness[5],AbsolutePointSize[5]}];
(*tracedTrack:=PropagateSystem[opticalSystemLHCbRICHTheTrack,SequentialTrace->True,DefaultStyle->{AbsoluteThickness[5],AbsolutePointSize[5]}];*)
(**)
allHits=Flatten[ReadRays[tracedTrack]];


(*
uvL=ReadRays[tracedTrack,SurfaceCoordinates,onTheFSL];
uvH=ReadRays[tracedTrack,SurfaceCoordinates,onTheFSH];
*)

If[localDebugPrintFlag==True,
Print[" straight track from : ",rStartTrack];
Print[" thetaX = ",thetaX];
Print[" thetaY = ",thetaY];
Print[" Number of calculated virtual hits from the track ",numHits=Length@allHits];


rayDump[tracedTrack];
Print@AnalyzeSystem[tracedTrack]
];
(**)
(* FIX 2026-12-18 (A3): the segments of the track, in order along the ray, read in one call so that they stay aligned:
   {RayStart, RayEnd, SurfaceCoordinates, ComponentNumber} of each segment *)
segments=ReadRays[tracedTrack,{RayStart,RayEnd,SurfaceCoordinates,ComponentNumber}];
If[Length@segments<1,Print[" ERROR on track geometry - no start point "];Return[]];
rStrTra=segments[[1,1]];
(*rStrTra=Flatten[ReadRays[tracedTrack,RayStart,{IntersectionNumber->1,GenerationNumber->1}]];*)
(*If[Length@rStrTra<1,Print[" ERROR on track geometry - no start point "];Return[]];*)
If[(* use only \[Equal], not === to avoid difference integer/float (OR something better) *)
checkEqualRealNumbers[Norm[rStartTrack-rStrTra],0,1000],
debugPrint[" OK on track geometry: rStartTrack == rStrTra ",localDebugPrintFlag],
Print[" ERROR on track geometry : rStartTrack =!= rStrTra "];
Return[]
];
(**)
rEndTra=segments[[1,2]];
(*rEndTra=Flatten[ReadRays[tracedTrack,RayEnd,{IntersectionNumber->1,GenerationNumber->1}]];*)
(* FIX 2026-12-18 (A3): the components where the track must end, from the selectors of the run *)
If[whichOptics=="LHCb35Upg2Split",
priComponents=trackGeometryComponentNumbers[{onThePriMirrorL,onThePriMirrorH}];
fsComponents=trackGeometryComponentNumbers[{onTheFSL,onTheFSH}],
priComponents=trackGeometryComponentNumbers[{onThePriMirror}];
fsComponents=trackGeometryComponentNumbers[{onTheFS}]
];
(* the track end must be on a primary mirror: otherwise the emission points would be spread up to a wrong point *)
If[priComponents==={},
(*Message[getTrackGeometry::noComponents,"primary-mirror",If[whichOptics=="LHCb35Upg2Split","onThePriMirrorL/H","onThePriMirror"]],*)
Print[" WARNING on track geometry - the primary-mirror component numbers are not known (",If[whichOptics=="LHCb35Upg2Split","onThePriMirrorL/H","onThePriMirror"]," not defined): where the track ends is not checked "],
If[!MemberQ[priComponents,Round[segments[[1,4]]]],
(*Message[getTrackGeometry::notOnPriMirror,thetaY,thetaX,Round[segments[[1,4]]],priComponents];*)
Print[" WARNING on track geometry - track at (thetaY, thetaX) = (",thetaY,", ",thetaX,") rad: its first segment ends on component ",Round[segments[[1,4]]],", not on a primary mirror (components ",priComponents,"): the track is skipped "];
Return[]
]
];
(* the FS point: the end of the segment that ends on a focal surface *)
If[fsComponents==={},
(*Message[getTrackGeometry::noComponents,"focal-surface",If[whichOptics=="LHCb35Upg2Split","onTheFSL/H","onTheFS"]];*)
Print[" WARNING on track geometry - the focal-surface component numbers are not known (",If[whichOptics=="LHCb35Upg2Split","onTheFSL/H","onTheFS"]," not defined): where the track ends is not checked "];
segmentsOnTheFS={Last@segments},
segmentsOnTheFS=Select[segments,MemberQ[fsComponents,Round[#[[4]]]]&]
];
If[segmentsOnTheFS==={},
(*Message[getTrackGeometry::notOnFS,thetaY,thetaX,fsComponents,Round[segments[[-1,4]]]];*)
Print[" WARNING on track geometry - track at (thetaY, thetaX) = (",thetaY,", ",thetaX,") rad: its reflection reaches no focal surface (components ",fsComponents,"; it ends on component ",Round[segments[[-1,4]]],"): no ring centre from this track "];
rOnTheFS={};
rOnTheFS2D=Missing["NotOnTheFS"],
rOnTheFS=segmentsOnTheFS[[1,2]];
rOnTheFS2D=segmentsOnTheFS[[1,3]]
];
(*rOnTheFS=(*Flatten[ReadRays[tracedTrack,SurfaceCoordinates,onTheFS]]*)Last@ReadRays[tracedTrack,RayEnd];*)
(*rOnTheFS2D=Last@ReadRays[tracedTrack,SurfaceCoordinates];*)
(*If[Length@rOnTheFS<1,Message[getTrackGeometry::noPointOnFS]];*)
If[localDebugPrintFlag==True,
Print[" myTrack                     = ",myTrack];
Print[" rStartTrack                 = ",rStartTrack," must be rStrTra==rStartTrack "];
Print[" rStrTra                     = ",rStrTra," must be rStrTra==rStartTrack "];
Print[" rEndTra (first segment)     = ",rEndTra];
Print[" rEndTra (first segment)     = ",rEndTra];
Print[" rOnTheFS (FS point)         = ",rOnTheFS];
If[whichOptics=="LHCb35Upg2Split",(*FIX 2026-11-07: L/H only for the split optics*)
Print[" rOnTheFSL2D (FS point)       = ",uvL=ReadRays[tracedTrack,SurfaceCoordinates,onTheFSL]];
Print[" rOnTheFSH2D (FS point)       = ",uvH=ReadRays[tracedTrack,SurfaceCoordinates,onTheFSH]];
];
Print[" rOnTheFS2D (FS point)       = ",rOnTheFS2D];
];

(*FIX 2026-11-07: the L/H check below exists only for the split optics (onTheFSL/onTheFSH are not defined otherwise)*)
If[whichOptics=="LHCb35Upg2Split",
Print[" rOnTheFSL2D (FS point)       = ",uvL=ReadRays[tracedTrack,SurfaceCoordinates,onTheFSL]];
Print[" rOnTheFSH2D (FS point)       = ",uvH=ReadRays[tracedTrack,SurfaceCoordinates,onTheFSH]];Print[" rOnTheFS2D (FS point)       = ",rOnTheFS2D];
If[Join[uvL,uvH]==={}||rOnTheFS2D!=First@Join[uvL,uvH],(*FIX 2026-12-18 (A3): no First of an empty list when the track reaches neither focal surface*)Print[" guai "];
Print[" rOnTheFSL2D (FS point)       = ",uvL];
Print[" rOnTheFSH2D (FS point)       = ",uvH];,Print[" pronti "]];
];

Return[{rStrTra,rEndTra,rOnTheFS,rOnTheFS2D}]
];


(* ::Input::Initialization::"Tags"-><|"UnusedVariable" -> <|"Module" -> <||>|>|>:: *)
Unprotect[offsetTrackId,scaleTrackId];
Clear[encodeTrackId,decodeTrackId];
offsetTrackId=1000000000;
scaleTrackId=1000;
Protect[offsetTrackId,scaleTrackId];
(**************************************************************************************************)
decodeTrackId[w_,offset_:offsetTrackId,scale_:scaleTrackId]:=Module[{z,t1,t2,t3},
z=w-offset;(*Print[z];*)
t1=Quotient[z,scale*scale];(*Print[t1];*)
t2=Quotient[Mod[z,scale*scale],scale];(*Print[t2];*)
t3=Mod[Mod[z,scale*scale],scale];(*Print[t3];*)
Return[{t1,t2,t3}]
];
(**************************************************************************************************)
encodeTrackId[t1_Integer,t2_Integer,t3_Integer:0,offset_:offsetTrackId,scale_:scaleTrackId]:=Module[{z},
miniBanner["so far only positive input: beware when using angles"];
If[t1<0||t1>scale,Print[" ERROR - encodeTrackId : t1 ",t1];Return[1234567890]];
If[t2<0||t2>scale,Print[" ERROR - encodeTrackId : t2 ",t2];Return[1234567890]];
If[t3<0||t3>scale,Print[" ERROR - encodeTrackId : t3 ",t3];Return[1234567890]];
z=offset+t1+scale*t2+scale*scale*t3;
debugPrint[" TrackId encoded into : ",z];
Return[z]
];
encodeTrackId[100,57,7];
decodeTrackId[%];


(* ::Subsubtitle::Initialization:: *)
(*pixels*)


(* ::Input::Initialization:: *)
(*--------------------------------------------------------------------------------*)
digitize[x_,y_,pixelSize_,offset_]:=Module[{center},
xd=pixelSize*Floor[x/pixelSize]+pixelSize/2//N;
yd=pixelSize*Floor[y/pixelSize]+pixelSize/2//N];


(* ::Input::Initialization:: *)
(*--------------------------------------------------------------------------------*)
pixelize[tracedPointsFS_,pixelSize_]:=Module[{x,y,res,tracedPointsFSDigitized,centerScreen},
tracedPointsFSDigitized={};
res={};
unitVectorScreen={Cos[tiltScreen],Sin[tiltScreen],0};
eX={-Sin[tiltScreen],+Cos[tiltScreen],0};
eY={0,0,1};
centerScreen={zScreen,xScreen,0};
x=Transpose[tracedPointsFS][[1]];
y=Transpose[tracedPointsFS][[2]];
digitize[x,y,pixelSize,0];
Do[AppendTo[tracedPointsFSDigitized,centerScreen+xd[[j]]*eX+yd[[j]]*eY],{j,1,Length[tracedPointsFS]}];
(*plt1=Graphics3D[Style[Point[tracedPointsFSDigitized],Green]];
plt2=Graphics3D[Style[Point[tracedPointsFS],Red]];
Show[plt1,plt2];
Histogram[xd];
Histogram[xd-x];
Histogram[yd];
Histogram[yd-y];
Transpose[{xd,yd}];
Dot[unitVectorScreen,centerScreen];
Print[Max[Map[Norm,tracedPointsFSDigitized-tracedPointsFS]]*Sqrt[2]];
Do[AppendTo[res,Norm[tracedPointsFSDigitized[[j]]-tracedPointsFS[[j]]]*Sqrt[2]],{j,1,Length[tracedPointsFS]}];
Print[Histogram[res]];*)
Return[tracedPointsFSDigitized]
];


(* ::Subtitle::Initialization:: *)
(*OPTICS DEFINITIONS - many historical as of 2024 - but don't delete as some may be called by others*)


(* ::Subsubtitle::Initialization:: *)
(*general*)


(* ::Input::Initialization:: *)
execDoCalc:=Module[{},
miniBanner[" INIT execDoCalc "];
Print[" RICH is : ",iRICH];

centerPriMirRefl={0,0};
edgeParaFSNear={0,0};
edgeParaFSAway={0,0};
edgeParaFSNearRefl={0,0};
edgeParaFSAwayRefl={0,0};
Print[" *LEGENDA ========================================================================================== "];
Print[" transverseCoordinate == perpendicular to beam-line, towards the PD-PLANE, that is : "];
Print["                         y, for vertical RICH // vertical "];
Print["                         x, for horizontal RICH // horizontal "];
Print[" thrdDim == perpendicular to beam-line and perpendicular to transverseCoordinate, that is :"];
Print["                         x, for vertical RICH "];
Print["                         y, for horizontal RICH "];
(*--------------------------------------------------------------------------------------------------------*)
(*to calcluate spherical mirro from known points*)
(*calcSphericalPrimaryMirrorOld[sizeTrnsvrsPriMir,tiltPriMir,radiusPriMir];*)
(*calcSphericalPrimaryMirror[sizeTrnsvrsPriMir,tiltPriMir,radiusPriMir,thetaMinPriMir,p2z];*)
(*--------------------------------------------------------------------------------------------------------*)
ecnf0=
{zSecMir,xSecMir,zSecMirMin,xSecMirMin,zSecMirMax,xSecMirMax}=calcFlatSecMirFromLowerAngle[sizeTrnsvrsSecMir,tiltSecMir,theThetaMinSecMir,p4z];
(*ecnf0=calcFlatSecMirFromLowerAngle[sizeTrnsvrsSecMir,tiltSecMir,theThetaMinSecMir,p4z];*)
Print["{zSecMir,xSecMir,zSecMirMin,xSecMirMin,zSecMirMax,xSecMirMax}",{zSecMir,xSecMir,zSecMirMin,xSecMirMin,zSecMirMax,xSecMirMax}];

zSecMirCen=ecnf0[[1]];
xSecMirCen=ecnf0[[2]];
zSecMirMin=ecnf0[[3]];
xSecMirMin=ecnf0[[4]];
zSecMirMax=ecnf0[[5]];
xSecMirMax=ecnf0[[6]];


(*--------------------------------------------------------------------------------------------------------*)
calcFS[centerPriMir[[1]],centerPriMir[[2]],radiusPriMir,Abs[\[Pi]-tiltPriMir]];
(*--------------------------------------------------------------------------------------------------------*)
reflect0[centerPriMir[[1]],centerPriMir[[2]],dirVect[zSecMirMin-zSecMirMax,xSecMirMin-xSecMirMax],zSecMir,xSecMir];
centerPriMirRefl[[1]]=reflectedPoint[[1]];
centerPriMirRefl[[2]]=reflectedPoint[[2]];
reflect0[edgeParaFSNear[[1]],edgeParaFSNear[[2]],dirVect[zSecMirMin-zSecMirMax,xSecMirMin-xSecMirMax],zSecMir,xSecMir];
edgeParaFSNearRefl[[1]]=reflectedPoint[[1]];
edgeParaFSNearRefl[[2]]=reflectedPoint[[2]];
reflect0[edgeParaFSAway[[1]],edgeParaFSAway[[2]],dirVect[zSecMirMin-zSecMirMax,xSecMirMin-xSecMirMax],zSecMir,xSecMir];
edgeParaFSAwayRefl[[1]]=reflectedPoint[[1]];
edgeParaFSAwayRefl[[2]]=reflectedPoint[[2]];
(*--------------------------------------------------------------------------------------------------------*)
miniBanner[" END execDoCalc "];
Return[]
];


(* ::Subsubtitle::Initialization:: *)
(*calc - calc the p points*)


(* ::Section::Initialization:: *)
(*Geometry of Rich1 according to DW survey*)


(* ::Input::Initialization::"Tags"-><|"PrefixPlus" -> <||>|>:: *)
calc2009RealRich1Geometry:=Module[{tt,ll,z,radius,sol},
miniBanner[" INIT calc2009RealRich1Geometry "];
radius=2710;
radiusPriMir=radius;
zc=average[-672.8,-671.8];
yc=average[+841.2,+840.8];
cc={zc,yc};
(**)

p1y=0;
sol=Solve[circumference[zc,yc,radius,z,p1y]==0,z];
p1z=z/.sol[[2]];
p1={p1z,p1y};
p2y=600;
sol=Solve[circumference[zc,yc,radius,z,p2y]==0,z];
p2z=z/.sol[[2]];
p2={p2z,p2y};
theTiltPriMir=180+ArcTan[-1/AngCoeff[p1z,p1y,p2z,p2y]]/Degree;
p3z=average[+1333.7,+1335.4];
p3y=average[+0349.0,+0351.3];
p3={p3z,p3y};
ll=800;
tt=average[0.2502,0.2506];
p4z=p3z+ll*Cos[\[Pi]/2+tt];
p4y=p3y+ll*Sin[\[Pi]/2+tt];
theTiltSecMir=ArcTan[-1/AngCoeff[p4z,p4y,p3z,p3y]]/Degree;
theThetaMinSecMir=ArcTan[p3y/p3z];
p8z=average[1491.125,1491.075];
p8y=average[1182.325,1182.75];
p8={p8z,p8y};
theTiltScreen=average[average[ArcSin[.8866],ArcSin[.8867]],average[ArcCos[.4624],ArcCos[.4623]]]/Degree;
miniBanner[" END calc2009RealRich1Geometry "];
Return[]
]


(* ::Section::Initialization:: *)
(*Geometry of Rich1 according to LHCb - 2004 - 121*)


(* ::Input::Initialization:: *)
calc2009Rich1Geometry:=Module[{z,radius,sol},
miniBanner[" INIT calc2009Rich1Geometry "];
radius=2700;
radiusPriMir=radius;
zc=-684.4;
yc=+837.9;
cc={zc,yc};
(**)

p1y=0;
sol=Solve[circumference[zc,yc,radius,z,p1y]==0,z];
p1z=z/.sol[[2]];
p1={p1z,p1y};
p2y=600;
sol=Solve[circumference[zc,yc,radius,z,p2y]==0,z];
p2z=z/.sol[[2]];
p2={p2z,p2y};
theTiltPriMir=180+ArcTan[-1/AngCoeff[p1z,p1y,p2z,p2y]]/Degree;
p3z=1310.0;
p3y=350.0;
p3={p3z,p3y};
p4y=1100.0;
p4z=1118.5;
p4={p4z,p4y};
theTiltSecMir=ArcTan[-1/AngCoeff[p4z,p4y,p3z,p3y]]/Degree;
theThetaMinSecMir=ArcTan[p3y/p3z];
p7z=1231.7;
p7y=1317.7;
p7={p7z,p7y};
p8z=1482.3;
p8y=1187.4;
p8={p8z,p8y};
p9z=1733.8;
p9y=1056.7;
p9={p9z,p9y};
theTiltScreen=ArcTan[-1/AngCoeff[p7z,p7y,p9z,p9y]]/Degree;
miniBanner[" END calc2009Rich1Geometry "];
Return[]
]


(* ::Section::Initialization:: *)
(*Geometry of Rich2 according to LHCb - 2002 - 009*)


(* ::Input::Initialization:: *)
calc2009Rich2Geometry:=Module[{z,y,radius,sol},
miniBanner[" INIT calc2009Rich2Geometry "];
radius=8600;
radiusPriMir=radius;
zc=3291.0;
yc=3270.0;
cc={zc,yc};
(**)

p1y=0;
sol=Solve[circumference[zc,yc,radius,z,p1y]==0,z];
p1z=z/.sol[[2]];
p1={p1z,p1y};
p2z=11705;
sol=Solve[circumference[zc,yc,radius,p2z,y]==0,y];
p2y=y/.sol[[1]];
p2={p2z,p2y};
theTiltPriMir=180+ArcTan[-1/AngCoeff[p1z,p1y,p2z,p2y]]/Degree;
(*p3z=(2848-1234)*Tan[.185]+9578;*)
p3z=9880;
p3y=1234.0;
p3={p3z,p3y};
p4y=2848.0;
p4z=9578.0;
p4={p4z,p4y};
theTiltSecMir=ArcTan[-1/AngCoeff[p4z,p4y,p3z,p3y]]/Degree;
theThetaMinSecMir=ArcTan[p3y/p3z];
p8z=10761.0;
p8y=3892.0;
p8={p8z,p8y};
p7=p8+{Cos[\[Pi]/2-1.065],-Sin[\[Pi]/2-1.065]}*682/2;
p9=p8-{Cos[\[Pi]/2-1.065],-Sin[\[Pi]/2-1.065]}*682/2;
p7z=p7[[1]];
p7y=p7[[2]];
p9z=p9[[1]];
p9y=p9[[2]];
theTiltScreen=1.065/Degree;
miniBanner[" END calc2009Rich2Geometry "];
Return[]
]


(* ::Subtitle:: *)
(*OLD layouts*)


(* ::Subsubtitle:: *)
(*OLD layouts still needed for LS2/2022*)


(* ::Section::Initialization:: *)
(*protected code*)


(* ::Input::Initialization:: *)
(**************************************************************************************************)
(* DEFAULT PARAMETES - POSSIBLY TO BE REDEFINED LATER *)
(* All input angles in radians. Note that Optica requires input tilt data in Degrees:CONVERT! *)
(**************************************************************************************************)

setBoundaryParametersOLD:=Module[{},
miniBanner[" INIT setBoundaryParametersOLD "];
Print[" RICH is : ",iRICH];
(**)
theSensorPitch=1; (* mm *)
thetaMinPriMir=0.0;
radiusSecMir=0.0;
pixelSize=3;
(**)
If[(iRICH!=1)&&(iRICH!=2)&&(iRICH!=9),killStop];
(**************************************************************************************************)
(**)
If[iRICH==1,(*+/- 300 mrad acceptance real-HOR*)
minZ=985.0;
maxZ=2170.0;
minAcc=25.0/1000.0;
maxYAcc:=trnsvrsAcc;(*X<->Y swapped between the two riches*)
maxXAcc:=thrdDimAcc;(*X<->Y swapped between the two riches*)
minThetaTrsvrsTrack=0.050;
(**)
(*use 1000mm path length*)
];
(**************************************************************************************************)
(**)
If[iRICH==2,(*+/- 120 mrad acceptance real-HOR*)
minZ=9450;(*ok with LHCb-PUB-2016-XXX EDMS 1685891 13th May 2016*)
maxZ=11900;(*ok with LHCb-PUB-2016-XXX EDMS 1685891 13th May 2016*)
minAcc=15.0/1000.0;
maxXAcc:=trnsvrsAcc;(*X<->Y swapped between the two riches*)
maxYAcc:=thrdDimAcc;(*X<->Y swapped between the two riches*)
minThetaTrsvrsTrack=0.030;
(**)
(*use 2000mm path length*)
l000z=(11245-9450);
l000:=l000z;
l120z=(11705-9450);
l120:=l120z/Cos[.12];
printD@l000;
printD@l120;
printD@Mean[{l000,l120}];
];
(**)
miniBanner[" END setBoundaryParametersOLD "];
Return[]
];




(* ::Input::Initialization:: *)

(*--------------------------------------------------------------------------------------------------------*)
setData2022Rich1:=Module[{},
(*--------------------------------------------------------------------------------------------------------*)
(*bigBanner[" I DONT LIKE ----- INIT setData2022Rich1 - NEW TO CHECK "];
bigBanner[" changed structure wrt setData2022Rich1/setData2022Rich2 : probably was better.... "];*)
printD@iRICH;
setBoundaryParametersOLD;
Print[" New vertical Rich1 - final official version presented on 17-06-2013 - "];
Print[" Fine-Tuned from RICH1-Optical-Layout-EDMS-1390002-v2-CF160401-1050.pdf on Oct. 14th, 2020 "];
(* OK *)zBoxMin=985;
(* OK *)zBoxMax=2245;
(* OK *)p2z=2145.001;
(* OK *)p4z=1099.242;
(* OK *)thrdDimAcc=0.300;
(* OK *)trnsvrsAcc=0.250;
(* OK *)minAcc=0.025;
(* OK *)thrdDimMinAcc=minAcc;
(* OK *)trnsvrsMinAcc=minAcc;
(* OK *)thetaMinSecMir=trnsvrsAcc;theThetaMinSecMir=thetaMinSecMir(*duplicate info... why ? cleanup*);
(* IT IS INPUT! OK *)sizeTrnsvrsPriMir=650.;
(* OK *)sizeTrnsvrsSecMir=883.;
(* OK *)sizeTrnsvrsScreen=621.5+200;
(* OK *)sizeThrdDimPriMir=1500.0;
(* OK *)sizeThrdDimSecMir=1489.0;
(* OK *)sizeThrdDimScreen=1500.0;
(* OK *)radiusPriMir=3650;
(* OK *)tiltPriMir=+170.3Degree;
(* OK *)tiltSecMir=0.25656*180/Pi Degree;
(* OK *)tiltScreen=(90-0.561996*180/Pi)Degree;
(* OK *)zScreen=1641.417;
(* OK *)xScreen=1407.716;
PDADepth=300; (* Rough Estimate // Graphics Only *)
(*Print[" INFO: deltaSphMirr = 30 is just a bit more than enough ... "];deltaSphMirr=0;Print[" deltaSphMirr = ",deltaSphMirr];*)
execDoCalc;
miniBanner[" END setData2022Rich1 "];
Return[]
];

(*
(*----------------------------------------------------------------------------------------------------------------------*)
setData2022Rich1:=Module[{},
(*--------------------------------------------------------------------------------------------------------*)
miniBanner[" INIT setData2022Rich1 - Setting default data for Rich1-2022 "];
miniBanner[" TEMPORARILY SWITCHED-OFF BY PUTTING DATA BY HAND .... TO FIX "];
printD@iRICH;

setData2022Rich1NewToCheck;(*TEMPORARY*)
(**)
(*setData2009Rich1;*) (* NO!!! RICH1 has changed *)
(*execDoCalc;*)(*no: called already by setData2009Rich1*)


miniBanner[" END setData2022Rich1 "];
Return[]
];*)


(* ::Input::Initialization:: *)
(*--------------------------------------------------------------------------------------------------------*)
(*--------------------------------------------------------------------------------------------------------*)
setData2009Rich2:=Module[{},
(*--------------------------------------------------------------------------------------------------------*)
(*Current RICH2 from LHCb 2002-009*)
(*Print[" Current RICH2 from LHCb 2002-009 - EDR "];*)
miniBanner[" INIT setData2009Rich2 "];
printD@iRICH;
setBoundaryParametersOLD;
calc2009Rich2Geometry;
halfOpenAngle=0.0313*(180/\[Pi]);
sizeThrdDimPriMir=2500.;
sizeThrdDimSecMir=2000.;
sizeThrdDimScreen=1500.;
zBoxMin=9578.0;
zBoxMax=11705.0;
thrdDimAcc=100/1000.0;
trnsvrsAcc=120/1000.0;
sizeTrnsvrsPriMir=dist[p1z,p1y,p2z,p2y];
sizeTrnsvrsSecMir=dist[p3z,p3y,p4z,p4y];
sizeTrnsvrsScreen=dist[p7z,p7y,p9z,p9y];
thetaMinSecMir=theThetaMinSecMir;
xScreen=p8y;
zScreen=p8z;
tiltPriMir=theTiltPriMir Degree;
tiltSecMir=theTiltSecMir Degree;
tiltScreen=theTiltScreen Degree;
Print[" deltaSphMirr=0 ... "];
deltaSphMirr=0;
PDADepth=20;
execDoCalc;
miniBanner[" END setData2009Rich2 "];
Return[]
];


(* ::Input::Initialization:: *)
(*----------------------------------------------------------------------------------------------------------------------*)
setData2022Rich2:=Module[{},
(*--------------------------------------------------------------------------------------------------------*)
miniBanner[" INIT setData2022Rich2 - Setting default data for Rich2-2022 "];
printD@iRICH;
setData2009Rich2; (* RICH2 has NOT changed *)
(*execDoCalc;*)(*no: called already by setData2009Rich2*)
miniBanner[" END setData2022Rich2 "];
Return[]
];


(* ::Input::Initialization:: *)
(*--------------------------------------------------------------------------------------------------------*)
setDataReal2002Rich1:=Module[{},
(*--------------------------------------------------------------------------------------------------------*)
(*Current RICH1 from DW survey*)
(*Print[" Current RICH1 from DW survey and LHCb DB "];*)
miniBanner[" INIT setDataReal2002Rich1 "];
printD@iRICH;
setBoundaryParametersOLD;
calc2009RealRich1Geometry;
zBoxMin=1118.5;
zBoxMax=2005.1;
thrdDimAcc=300/1000.0;
trnsvrsAcc=250/1000.0;
sizeTrnsvrsPriMir=dist[p1z,p1y,p2z,p2y];
sizeTrnsvrsSecMir=dist[p3z,p3y,p4z,p4y];
sizeTrnsvrsScreen=1000;
thetaMinSecMir=theThetaMinSecMir;
xScreen=p8y;
zScreen=p8z;
tiltPriMir=theTiltPriMir Degree;
tiltSecMir=theTiltSecMir Degree;
tiltScreen=theTiltScreen Degree;
execDoCalc;
miniBanner[" END setDataReal2002Rich1 "];
Return[]
];


(* ::Input::Initialization:: *)
(*--------------------------------------------------------------------------------------------------------*)
setData2009Rich1:=Module[{},
(*--------------------------------------------------------------------------------------------------------*)(*Current RICH1 from LHCb 2004-121*)
(*Print[" Current RICH1 from LHCb 2004-121 - EDR "];*)
miniBanner[" INIT setData2009Rich1 "];
printD@iRICH;
setBoundaryParametersOLD;
calc2009Rich1Geometry;
zBoxMin=1118.5;
zBoxMax=2005.1;
thrdDimAcc=300/1000.0;
trnsvrsAcc=250/1000.0;
sizeTrnsvrsPriMir=dist[p1z,p1y,p2z,p2y];
sizeTrnsvrsSecMir=dist[p3z,p3y,p4z,p4y];
sizeTrnsvrsScreen=dist[p7z,p7y,p9z,p9y];
thetaMinSecMir=theThetaMinSecMir;
xScreen=p8y;
zScreen=p8z;
tiltPriMir=theTiltPriMir Degree;
tiltSecMir=theTiltSecMir Degree;
tiltScreen=theTiltScreen Degree;
execDoCalc;
miniBanner[" END setData2009Rich1 "];
Return[]
];


(* ::Subsubtitle::Initialization:: *)
(*OLD layout but good but no more useful*)


(* ::Section:: *)
(*protected code*)


(* ::Input::Initialization:: *)
(*(*--------------------------------------------------------------------------------------------------------*)*)
(*setDataHorizontalRich1:=Module[{},*)
(*(*--------------------------------------------------------------------------------------------------------*)*)
(*miniBanner[" INIT setDataHorizontalRich1 - HORIZONTAL!!! "];*)
(*printD@iRICH;*)
(*setBoundaryParametersOLD;*)
(*(*New horizontal RICH1*)*)
(*zBoxMin=1090;*)
(*zBoxMax=2085;*)
(*thrdDimAcc=250/1000.0;*)
(*trnsvrsAcc=300/1000.0;*)
(*(*HORIZONTAL!!!*)*)
(*maxYAcc:=thrdDimAcc;*)
(*maxXAcc:=trnsvrsAcc;*)
(*thetaMinSecMir=trnsvrsAcc;*)
(*sizeTrnsvrsPriMir=750;*)
(*sizeTrnsvrsSecMir=900;*)
(*sizeTrnsvrsScreen=1200;*)
(*radiusPriMir=3800;*)
(*xScreen=1668;*)
(*(*zScreen=(zBoxMin+zBoxMax)/2;*)*)
(*zScreen=(minZ+maxZ)/2;*)
(*tiltPriMir=+170Degree;*)
(*tiltSecMir=+16Degree;*)
(*tiltScreen=+62 Degree;*)
(*execDoCalc;*)
(*miniBanner[" END setDataHorizontalRich1 "];*)
(*Return[]*)
(*];*)


(* ::Input::Initialization:: *)
(*(*--------------------------------------------------------------------------------------------------------*)*)
(*setDataNewVerticalRich1A:=Module[{},*)
(*(*--------------------------------------------------------------------------------------------------------*)*)
(*setBoundaryParametersOLD;*)
(*(*New vertical RICH1 A -first official version rich2019-*)*)
(*Print[" New vertical Rich1 A - first official version rich2019 - "];*)
(*deltaZBoxMin=0;*)
(*deltaZBoxMax=0;*)
(*zBoxMin=1118.5+deltaZBoxMin;*)
(*zBoxMax=2005.1+deltaZBoxMax;*)
(*p2z=zBoxMax;*)
(*p4z=zBoxMin;*)
(*thirdDimAcc=300/1000.0;*)
(*trnsvrsAcc=250/1000.0;*)
(*thetaMinSecMir=trnsvrsAcc;*)
(*sizeTrnsvrsPriMir=570;*)
(*sizeTrnsvrsSecMir=850;*)
(*sizeTrnsvrsScreen=1500;*)
(*radiusPriMir=3800;*)
(*xScreen=1600;*)
(*(*zScreen=(zBoxMin+zBoxMax)/2;*)*)
(*zScreen=(minZ+maxZ)/2;*)
(*tiltPriMir=+166Degree;*)
(*tiltSecMir=+16Degree;*)
(*xScreen=1569.7265;*)
(*xScreen=1569.7265+200-125;*)
(*zScreen=1626.7100;*)
(*tiltScreen=67.5929 Degree;*)
(*(*v7C*)*)
(*Rh1PlaneUpgradeFocalPlaneShift=100;*)
(*Rh1PhDetTopAngleFromVert=ArcCos[0.928981];*)
(*xScreen=xScreen+Rh1PlaneUpgradeFocalPlaneShift*Sin[Rh1PhDetTopAngleFromVert]+Rh1PlaneUpgradeFocalPlaneShift*Cos[Rh1PhDetTopAngleFromVert];*)
(*zScreen=zScreen-Rh1PlaneUpgradeFocalPlaneShift*Cos[Rh1PhDetTopAngleFromVert]+Rh1PlaneUpgradeFocalPlaneShift*Sin[Rh1PhDetTopAngleFromVert];*)
(*tiltScreen=ArcCos[0.370127];*)
(*execDoCalc;*)
(*];*)
(*(*--------------------------------------------------------------------------------------------------------*)*)


(* ::Input::Initialization:: *)
(*(*--------------------------------------------------------------------------------------------------------*)*)
(*setDataNewVerticalRich1B:=Module[{},*)
(**)
(*setBoundaryParametersOLD;*)
(*(*--------------------------------------------------------------------------------------------------------*)(*New vertical RICH1 B -work-*)*)
(*Print[" New vertical Rich1 B - work - "];*)
(*deltaZBoxMin=-100;*)
(*deltaZBoxMax=100;*)
(*zBoxMin=1118.5+deltaZBoxMin;*)
(*zBoxMax=2005.1+deltaZBoxMax;*)
(*p2z=zBoxMax;*)
(*p4z=zBoxMin+100;*)
(*thirdDimAcc=300/1000.0;*)
(*trnsvrsAcc=250/1000.0;*)
(*thetaMinSecMir=trnsvrsAcc;*)
(*sizeTrnsvrsPriMir=650.;*)
(*sizeTrnsvrsSecMir=900.;*)
(*sizeTrnsvrsScreen=1500.;*)
(*radiusPriMir=3800;*)
(*(*PDA*)xScreen=1600;*)
(*zScreen=(minZ+maxZ)/2;*)
(*(*Tilts*)tiltPriMir=+166Degree;*)
(*tiltSecMir=+16Degree;*)
(*tiltScreen=70 Degree;*)
(*(*ReCalculated*)tiltScreen=66.9 Degree;*)
(*zScreen=1633.1;*)
(*xScreen=1682.3;*)
(*(*TEST*)tiltPriMir=+168.5 Degree;*)
(*tiltSecMir=12 Degree;*)
(*tiltScreen=53 Degree;*)
(*zScreen=1751;*)
(*xScreen=1563;*)
(*tiltScreen=57 Degree;*)
(*execDoCalc;*)
(*];*)
(*(*--------------------------------------------------------------------------------------------------------*)*)


(* ::Input::Initialization:: *)
(*(*--------------------------------------------------------------------------------------------------------*)*)
(*setDataNewVerticalRich1C:=Module[{},*)
(**)
(*setBoundaryParametersOLD;*)
(*(*--------------------------------------------------------------------------------------------------------*)(*New vertical RICH1 C-final official version presented on 17-06-2013-*)*)
(*Print[" New vertical Rich1 C - final official version presented on 17-06-2013 - "];*)
(*zBoxMin=1080;*)
(*zBoxMax=2150;*)
(*p2z=2145;*)
(*p4z=1100;*)
(*thirdDimAcc=300/1000.0;*)
(*trnsvrsAcc=250/1000.0;*)
(*thetaMinSecMir=trnsvrsAcc;*)
(*sizeTrnsvrsPriMir=650.;*)
(*sizeTrnsvrsSecMir=880.;*)
(*sizeTrnsvrsScreen=650.;*)
(*radiusPriMir=3800;*)
(*(*PDA*)*)
(*xScreen=1600;*)
(*zScreen=(minZ+maxZ)/2;*)
(*(*Tilts*)*)
(*tiltPriMir=+170Degree;*)
(*tiltSecMir=+16Degree;*)
(*tiltScreen=61. Degree;*)
(*(*Tuned*)*)
(*tiltSecMir=14.5 Degree;*)
(*tiltScreen=57.3 Degree;*)
(*zScreen=1694.705;*)
(*xScreen=1492.335;*)
(*PDADepth=270;*)
(*Print[" PATCHING Sajan ... (normal average incidence for zero polar angle tracks)"];*)
(*tiltScreen=tiltScreen+1.5 Degree;*)
(*Print[" INFO: deltaSphMirr = 30 is just a bit more than enough ... "];*)
(*deltaSphMirr=0;*)
(*Print[" deltaSphMirr = ",deltaSphMirr];*)
(*execDoCalc;*)
(*];*)
(*(*--------------------------------------------------------------------------------------------------------*)*)


(* ::Input::Initialization:: *)
(*(*--------------------------------------------------------------------------------------------------------*)*)
(*setDataNewVerticalRich1D:=Module[{},*)
(**)
(*setBoundaryParametersOLD;*)
(*(*--------------------------------------------------------------------------------------------------------*)(*New vertical RICH1 D*)*)
(*Print[" New vertical Rich1 D "];*)
(*zBoxMin=1080;*)
(*zBoxMax=2150;*)
(*p2z=2145;*)
(*p4z=1100;*)
(*thirdDimAcc=300/1000.0;*)
(*trnsvrsAcc=250/1000.0;*)
(*thetaMinSecMir=trnsvrsAcc;*)
(*sizeTrnsvrsPriMir=650.;*)
(*sizeTrnsvrsSecMir=880.;*)
(*sizeTrnsvrsScreen=1500.;*)
(*radiusPriMir=3600;*)
(*(*PDA*)*)
(*xScreen=1600;*)
(*zScreen=(minZ+maxZ)/2;*)
(*(*Tilts*)*)
(*tiltPriMir=+170Degree;*)
(*tiltSecMir=+16Degree;*)
(*tiltScreen=61. Degree;*)
(*(*Tuned*)*)
(*tiltSecMir=14.5 Degree;*)
(*tiltScreen=57.4 Degree;*)
(*zScreen=1694.705-100*Cos[tiltScreen];*)
(*xScreen=1492.335-100*Sin[tiltScreen];*)
(*PDADepth=370;*)
(*execDoCalc;*)
(*];*)
(*(*--------------------------------------------------------------------------------------------------------*)*)


(* ::Input::Initialization:: *)
(*(*--------------------------------------------------------------------------------------------------------*)*)
(*setDataNewVerticalRich1E:=Module[{},*)
(**)
(*setBoundaryParametersOLD;*)
(**)
(*(*New vertical RICH1 E-spherical second mirror-*)*)
(*Print[" New vertical Rich1 E - spherical second mirror - "];*)
(*zBoxMin=1080;*)
(*zBoxMax=2150;*)
(*p2z=2145;*)
(*p4z=1100;*)
(*thirdDimAcc=300/1000.0;*)
(*trnsvrsAcc=250/1000.0;*)
(*thetaMinSecMir=trnsvrsAcc;*)
(*sizeTrnsvrsPriMir=650.;*)
(*sizeTrnsvrsSecMir=880.;*)
(*sizeTrnsvrsScreen=800.;*)
(*radiusPriMir=3000;*)
(*radiusSecMir=-10000;*)
(*(*PDA*)*)
(*zScreen=1486;*)
(*xScreen=1202;*)
(*(*Tilts*)*)
(*tiltPriMir=+170Degree;*)
(*tiltSecMir=14.5 Degree;*)
(*tiltScreen=57.5 Degree;*)
(*PDADepth=370;*)
(*execDoCalc;*)
(*];*)
(*(*--------------------------------------------------------------------------------------------------------*)*)
(**)


(* ::Subtitle::Initialization:: *)
(*END BASE*)


(* ::Input::Initialization:: *)
(*!@#$%I CANT GET THE PACKAGE TO WORK DUE TO SHADOWING WITH OPTICA EM:TO FIX!!!*)
(*Begin["`Private`"];*) (* Begin Private Context *) 
(*End[]; *)(* End Private Context *)
(*EndPackage[];*)


(* ::Subsubtitle:: *)
(*end notebook initialization cells*)


(* ::Input::Initialization:: *)
endEvalPrintOut[];


(* ::Title:: *)
(*OPTICAL SYSTEM DESIGN*)


(* ::Subtitle:: *)
(*SYSTEM DEFINITION*)


(* ::Subsubtitle:: *)
(*help*)


(* ::Text:: *)
(*{RayParameters[Source]={SourceID,SourceDescription,SourceTransformation,RaySourceNumber,WaveFrontID}},*)
(*{RayParameters[Geometry]={RotationMatrix,TranslationVector,RayStart,RayEnd,RayTilt,PhaseTilt,WaveTilt,RayLength,OpticalLength,PhaseShift}},*)
(*{RayParameters[Field]={Polarization,Intensity,IntensityScale,WaveLength}},*)
(*{RayParameters[Environment]={IntrinsicMedium,OpticalMedium,RefractiveIndex,Temperature,Tension}},*)
(*{RayParameters[Surface]={SurfaceID,SurfaceCoordinates,OffAxis,SurfaceBoundary,SurfaceNormalMatrix}},*)
(*{RayParameters[Position]={ComponentNumber,SurfaceNumber,SurfaceID,IntersectionNumber,GenerationNumber,ConfinedPosition,ConfinedNumber,UnconfinedPosition,UnconfinedPath,LastSegment}},*)
(*{RayParameters[Increment]={SurfaceIncrement,ComponentIncrement,UnconfinedIncrement,InternalDirectionChange}},*)
(*{RayParameters[RenderSystem]={RayLabels,RayLabelPositions,RayLineRGB,RayLineStyle,RayLineThickness,RayPointRGB,RayPointSize,RayPointStyle}},*)
(*{RayParameters[Rest]={DiffractionMismatch,DiffractionOrderNumber,NewAuthorizedOptions}},*)
(*{RayParameters[SurfacePlot]={RotationMatrix,TranslationVector,RayStart,RayEnd,RayTilt,PhaseTilt,WaveTilt,RayLength,OpticalLength,PhaseShift,Polarization,Intensity,IntensityScale,WaveLength,SurfaceID,SurfaceCoordinates,OffAxis,SurfaceBoundary,SurfaceNormalMatrix,RayLabels,RayLabelPositions,RayLineRGB,RayLineStyle,RayLineThickness,RayPointRGB,RayPointSize,RayPointStyle}},*)
(*{RayParameters[Plot]={RotationMatrix,TranslationVector,RayStart,RayEnd,RayTilt,PhaseTilt,WaveTilt,RayLength,OpticalLength,PhaseShift,Polarization,Intensity,IntensityScale,WaveLength,RayLabels,RayLabelPositions,RayLineRGB,RayLineStyle,RayLineThickness,RayPointRGB,RayPointSize,RayPointStyle}},*)
(*{RayParameters[ReportedParameters]={Automatic}},*)
(*{RayParameters[]={Source,Geometry,Field,Environment,Surface,Position,Increment,RenderSystem,Rest,SurfacePlot,Plot,ReportedParameters}},*)
(*{RayParameters["Scalars"]={AttenuationIndex,ComponentIncrement,ComponentNumber,Conductivity,DeflectionID,DiffractionMismatch,DiffractionOrderNumber,DirectionChange,ForwardDirection,GenerationNumber,GratingStrength,Intensity,IntensityScale,InternalDirectionChange,IntersectionNumber,IntrinsicMedium,LastSegment,MismatchCutOff,PhaseMismatch,OpticalLength,PhaseShift,OpticalMedium,RayLength,RayLineThickness,RayNumber,RayPointSize,RaySlot,ReferenceOrder,RefractiveIndex,RelativePermeability,RelativePermittivity,SourceID,SurfaceIncrement,SurfaceNumber,SurfaceID,Temperature,UnconfinedIncrement,WaveFrontID,WaveLength,WaveTiltUpdate}},*)
(*{RayParameters["Vectors"]={ConfinedNumber,ConfinedPosition,HoleOffset,OffAxis,PhaseTilt,Polarization,RayEnd,RayLabels,RayLineRGB,RayPointRGB,RayStart,RayTilt,SurfaceCoordinates,SurfaceTranslationVector,UnconfinedPosition,WaveFrontID,WaveTilt}},*)
(*{RayParameters["Matrices"]={HoleBoundary,MaterialRotationMatrix,RayCurve,RayLabelPositions,RaySourceNumber,RotationMatrix,SurfaceBoundary,SurfaceNormalMatrix,SurfaceRotationMatrix,Tension,UnconfinedPath}},*)
(*{RayParameters["VariousRank"]={NewAuthorizedOptions,RayHistory,RayLineStyle,RayPointStyle,SourceTransformation}}*)


(* ::Text:: *)
(*OPTICS TO DO:*)
(*parabolic focuses exactly one direction; average angle in rich is function of theta; change the local parabola continuously to follow that*)


(* ::Text:: *)
(*Seen this way, you seem to watch a parabolic mirror focusing, reversing the ray paths.*)
(*So, this tells you how to shape the parabolic mirror, so that the BCO is in the focus.... APPROXIMATELY.....*)
(*Is the r/2 on-axis the optimal emission point is SOME SENSE?*)


(* ::Subsubtitle:: *)
(*INIT*)


(* ::Section:: *)
(**** DEFINE RUN OPTIONS*)


(* ::Input:: *)
(**)
(*(******************""********************************************************************************)*)
(*Unprotect[addTag,iRICH,numQuantiles,propagateSystemYes,resonate,theSensor,simulateCherenkovLightYield,sourceType,tagString,turboTraceYes,whichOptics,opticsVersion(*,debugPrintEnabledFlag*)];*)
(*ClearAll[addTag,iRICH,numQuantiles,propagateSystemYes,resonate,theSensor,simulateCherenkovLightYield,sourceType,tagString,turboTraceYes,whichOptics,opticsVersion,debugPrintEnabledFlag];*)
(**)
(**)
(**)
(*(**)*)
(*(**************************************************************************************************)*)
(*debugPrintEnabledFlag=False;(*initialize here*)*)
(*printD@debugPrintEnabledFlag;*)
(*(**************************************************************************************************)*)
(*(**)*)
(*tagString:="RICH"<>ToString[iRICH]<>"_"<>sourceType<>"_"<>whichOptics<>"_"<>opticsVersion<>"_"<>addTag;*)
(*(*printD@tagString;*)(*not yet all defined*)*)
(*(**************************************************************************************************)*)
(*addTag="splitCheck";*)
(*(**************************************************************************************************)*)
(*(**)*)
(*(* SET THE RICH HERE! LATER, DEFINE WHICH SYSTEM FOR THIS RICH *)*)
(*(* Use other numbers for other systems: aerogel, test-beam.... *)*)
(*(**)*)
(*(**************************************************************************************************)*)
(*(* WHICH DETECTOR *)*)
(*iRICH=0;*)
(*iRICH=1;*)
(*(*iRICH=2;*)*)
(*(*iRICH=3;*)(* aerogel *)*)
(*(*iRICH=9;*)(* aladdin *)*)
(*Print["   for RICH: ",iRICH];*)
(*(**)*)
(*(**************************************************************************************************)*)
(*(* OPTICS CHOICE FOR THE CHOSEN RICH *)*)
(*(*whichOptics="null";*)*)
(*(*whichOptics="LHCb22Upg1";*)*)
(*whichOptics="LHCb35Upg2Split";*)
(*(*whichOptics="LHCb35Upg2FTDR";*)*)
(*(*whichOptics="ALADDIN";*)*)
(*If[(ValueQ[whichOptics]&&StringQ[whichOptics]&&StringLength[whichOptics]>0)==False,whichOptics="null"];*)
(*printD@whichOptics;*)
(*(**)*)
(*(**************************************************************************************************)*)
(*(*opticsVersion*)*)
(*(*opticsVersion="null";*)*)
(*(*opticsVersion="Ale";*)*)
(*opticsVersion="butterfly";*)
(*(*opticsVersion="Eli";*)*)
(*(*opticsVersion="Rob";*)*)
(*(*opticsVersion="zero";*)*)
(*If[(ValueQ[opticsVersion]&&StringQ[opticsVersion]&&StringLength[opticsVersion]>0)==False,opticsVersion="null"];*)
(*printD@opticsVersion;*)
(*(**************************************************************************************************)*)
(*(*options*)*)
(*simulateCherenkovLightYield=True;(*False is broken*)*)
(*turboTraceYes=False;*)
(*propagateSystemYes=True;*)
(*(**)*)
(*(**************************************************************************************************)*)
(*(*OPTICA OPTIONS*)*)
(*(*resonate=True;*)*)
(*resonate=False;*)
(*(**)*)
(*(**************************************************************************************************)*)
(*(*Sensor type*) (*NEW*)*)
(*theSensor = "MAPMT22";*)
(*(*theSensor = "MPPCHPK"; *)*)
(*(**)*)
(*(**************************************************************************************************)*)
(*(*SOURCE TYPE*)*)
(*(*sourceType="chr";*)*)
(*(*sourceType="grd";*)*)
(*(*sourceType="line";*)*)
(*sourceType="gun";*)
(*(**)*)
(*(**************************************************************************************************)*)
(*numQuantiles=7;*)
(*(**************************************************************************************************)*)
(*(**)*)
(**)
(*(**************************************************************************************************)*)
(*(**************************************************************************************************)*)
(*(**************************************************************************************************)*)
(**)
(**)
(*(**************************************************************************************************)*)
(*(**************************************************************************************************)*)
(*(**************************************************************************************************)*)
(**)
(**)
(**)
(*Protect[addTag,iRICH,numQuantiles,propagateSystemYes,resonate,theSensor,simulateCherenkovLightYield,sourceType,tagString,turboTraceYes,whichOptics,opticsVersion(*,debugPrintEnabledFlag*)];*)
(*(**)*)
(*printD@tagString;*)
(*(**)*)


(* ::Input:: *)
(*checkNewCreatedSymbols[]*)


(* ::Section:: *)
(*set thisTimeStamp TAG for output file names*)


(* ::Input:: *)
(*(**)*)
(*thisTimeStamp=timeStamp;*)
(*Print[" thisTimeStamp tag for this run ",thisTimeStamp];*)
(*(**)*)


(* ::Section:: *)
(*variables management *)


(* ::Subsection:: *)
(*superClearSet*)


(* ::Input:: *)
(**)


(* ::Input:: *)
(*Map[Unprotect,*)
(*Complement[Join[Names["tiltQuartz*"],Names["tiltPriMir*"],Names["tiltSecMir*"],Names["tiltTerMir*"],Names["tiltScreen*"]],*)
(*Names["tilt*Var*"]]];*)
(*Map[Unprotect,*)
(*Complement[Join[Names["zQuartz*"],Names["zPriMir*"],Names["zSecMir*"],Names["zTerMir*"],Names["zScreen*"]],*)
(*Names["z*Var*"]]];*)
(*Map[Unprotect,*)
(*Complement[Join[Names["xQuartz*"],Names["xPriMir*"],Names["xSecMir*"],Names["xTerMir*"],Names["xScreen*"]],*)
(*Names["x*Var*"]]];*)
(*Map[Unprotect,*)
(*Complement[Join[Names["sizeQuartz*"],Names["sizePriMir*"],Names["sizeSecMir*"],Names["sizeTerMir*"],Names["sizeScreen*"]],*)
(*Names["size*Var*"]]];*)
(*(**)*)
(**)
(*If[debugPrintEnabledFlag==True,*)
(*(**)*)
(*bigBanner[" START SUPER-SETTING VARIABLES "];*)
(*(**)*)
(**)
(*(**)
(*superClearSet[*)
(*  xVar_,*)
(*  short_: True,*)
(*  xVal_: "n/a",*)
(*  pad_: 21,*)
(*  numDigits_: 3,*)
(*  resetMonitoring_: False] :=*)
(**)*)
(*(*superClearSet[plot,True,"",1,1,True];*)*)
(**)
(**)
(*(*DO NOT DO ON wxyzVar symbols *)*)
(*(**)*)
(*(**)*)
(*(*superClearSet[p2z];superClearSet[p4z];!@#$%check*)*)
(*(*superClearSet[debugPrintEnabledFlag];*)(*NOOOOOOOOOOOOOO*)*)
(*    superClearSet[antiSagittaPriMir];*)
(*	superClearSet[apertPriMirH];*)
(*	superClearSet[apertPriMirL];*)
(*	superClearSet[apertScreenH];*)
(*	superClearSet[apertScreenL];*)
(*	superClearSet[apertSecMirH];*)
(*	superClearSet[apertSecMirL];*)
(*	superClearSet[areaFS];*)
(*	superClearSet[betaVrtx];*)
(*	superClearSet[bigBox];*)
(*	superClearSet[centerPriMir3D];*)
(*	superClearSet[centerPriMirRefl];*)
(*	superClearSet[centerPriMir];*)
(*	superClearSet[centerScreen];*)
(*	superClearSet[crossPriMir];*)
(*	superClearSet[deltaTiltScreen];*)
(*	superClearSet[dirScreen];*)
(*	superClearSet[dirTheScreen2HPara];*)
(*	superClearSet[dirTheScreen2HPerp];*)
(*	superClearSet[dirTheScreen2LPara];*)
(*	superClearSet[dirTheScreen2LPerp];*)
(*	superClearSet[dirVectPriMirAxis];*)
(*	superClearSet[dirVectPriMir];*)
(*	superClearSet[dirVectScreenHAngleDegree];*)
(*	superClearSet[dirVectScreenH];*)
(*	superClearSet[dirVectScreenLAngleDegree];*)
(*	superClearSet[dirVectScreenL];*)
(*	superClearSet[dirVectSecMirAngleDegree];*)
(*	superClearSet[dirVectSecMir];*)
(*	superClearSet[eff];*)
(*	superClearSet[elev2DPnt];*)
(*	superClearSet[elevAngle];*)
(*	superClearSet[elevateCoordSystDegree];*)
(*	superClearSet[halfAnglePriMir];*)
(*	superClearSet[maxThrdDim];*)
(*	superClearSet[maxTrnsvrs];*)
(*	superClearSet[minAcc];*)
(*	superClearSet[minThrdDim];*)
(*	superClearSet[minTrnsvrs];*)
(*	superClearSet[numSensors];*)
(*	superClearSet[numStepsThrdDim];*)
(*	superClearSet[numStepsTrnsvrs];*)
(*	superClearSet[onTheBox];*)
(*	superClearSet[onTheFSH];*)
(*	superClearSet[onTheFSL];*)
(*	superClearSet[onTheFS];*)
(*	superClearSet[onThePriMirrorH];*)
(*	superClearSet[onThePriMirrorL];*)
(*	superClearSet[onThePriMirror];*)
(*	superClearSet[onTheQuartzPlateBackH];*)
(*	superClearSet[onTheQuartzPlateBackL];*)
(*	superClearSet[onTheQuartzPlateBack];*)
(*	superClearSet[onTheQuartzPlateFronH];*)
(*	superClearSet[onTheQuartzPlateFronL];*)
(*	superClearSet[onTheQuartzPlateFron];*)
(*	superClearSet[onTheSecMirrorH];*)
(*	superClearSet[onTheSecMirrorL];*)
(*	superClearSet[onTheSecMirror];*)
(*	superClearSet[onTheTerMirrorH];*)
(*	superClearSet[onTheTerMirrorL];*)
(*	superClearSet[onTheTerMirror];*)
(*	superClearSet[rEndPriMirPho];*)
(*	superClearSet[radiusPriMir];*)
(*	superClearSet[radiusSecMir];*)
(*	superClearSet[resMaxDistRMS];*)
(*	superClearSet[resMaxDist];*)
(*	superClearSet[resSizeSpotThrdDim];*)
(*	superClearSet[resSizeSpotTrnsvrs];*)
(*	superClearSet[resThetaProj];*)
(*	superClearSet[resTheta];*)
(*	superClearSet[resTiltDegree];*)
(*	superClearSet[sagittaPriMir];*)
(*	superClearSet[sizeFSThrdDim];*)
(*	superClearSet[sizeFSTrnsvrs];*)
(*	superClearSet[sizeThrdDimPriMir0];*)
(*	superClearSet[sizeThrdDimPriMirH];*)
(*	superClearSet[sizeThrdDimPriMirL];*)
(*	superClearSet[sizeThrdDimPriMir];*)
(*	superClearSet[sizeThrdDimScreen0];*)
(*	superClearSet[sizeThrdDimScreenH];*)
(*	superClearSet[sizeThrdDimScreenL];*)
(*	superClearSet[sizeThrdDimScreenT];*)
(*	superClearSet[sizeThrdDimScreen];*)
(*	superClearSet[sizeThrdDimSecMir0];*)
(*	superClearSet[sizeThrdDimSecMirH];*)
(*	superClearSet[sizeThrdDimSecMirL];*)
(*	superClearSet[sizeThrdDimSecMir];*)
(*	superClearSet[sizeThrdDimTerMir];*)
(*	superClearSet[sizeTrnsvrsPriMirH2];*)
(*	superClearSet[sizeTrnsvrsPriMirH];*)
(*	superClearSet[sizeTrnsvrsPriMirL];*)
(*	superClearSet[sizeTrnsvrsPriMir];*)
(*	superClearSet[sizeTrnsvrsScreenH];*)
(*	superClearSet[sizeTrnsvrsScreenL];*)
(*	superClearSet[sizeTrnsvrsScreenT];*)
(*	superClearSet[sizeTrnsvrsScreen];*)
(*	superClearSet[sizeTrnsvrsSecMirH];*)
(*	superClearSet[sizeTrnsvrsSecMirL];*)
(*	superClearSet[sizeTrnsvrsSecMir];*)
(*	superClearSet[sizeTrnsvrsTerMir];*)
(*	superClearSet[theThetaMinSecMir];*)
(*	superClearSet[theTiltPriMir];*)
(*	superClearSet[theTiltScreen];*)
(*	superClearSet[theTiltSecMir];*)
(*	superClearSet[theTrackOrigin];*)
(*	superClearSet[thetaMinPriMirL];*)
(*	superClearSet[thetaMinPriMir];*)
(*	superClearSet[thetaMinSecMir2];*)
(*	superClearSet[thetaMinSecMir];*)
(*	superClearSet[thickPriMir];*)
(*	superClearSet[thickSecMir];*)
(*	superClearSet[thrdDimAcc];*)
(*	superClearSet[thrdDimMinAcc];*)
(*	superClearSet[tiltPriMirHDegree];*)
(*	superClearSet[tiltPriMirH];*)
(*	superClearSet[tiltPriMirLDegree];*)
(*	superClearSet[tiltPriMirL];*)
(*	superClearSet[tiltPriMir];*)
(*	superClearSet[tiltQuartzPlate];*)
(*	superClearSet[tiltScreenAddToQuartzPlateDegrees];*)
(*	superClearSet[tiltScreenDegree];*)
(*	superClearSet[tiltScreenHDegree];*)
(*	superClearSet[tiltScreenH];*)
(*	superClearSet[tiltScreenLDegree];*)
(*	superClearSet[tiltScreenL];*)
(*	superClearSet[tiltScreenTDegree];*)
(*	superClearSet[tiltScreenT];*)
(*	superClearSet[tiltScreen];*)
(*	superClearSet[tiltSecMirHDegree];*)
(*	superClearSet[tiltSecMirH];*)
(*	superClearSet[tiltSecMirLDegree];*)
(*	superClearSet[tiltSecMirL];*)
(*	superClearSet[tiltSecMir];*)
(*	superClearSet[tiltTerMirDegree];*)
(*	superClearSet[tiltTerMir];*)
(*	superClearSet[tiltTheViewRotTra2D];*)
(*	superClearSet[tiltTheViewRotTra3DZ0];*)
(*	superClearSet[tilt];*)
(*	superClearSet[trnsvrsAcc];*)
(*	superClearSet[trnsvrsMinAcc];*)
(*	superClearSet[unitVectorScreen];*)
(*	superClearSet[vrtxPriMir];*)
(*	superClearSet[vrtxSecMir];*)
(*	superClearSet[xFSFitted];*)
(*	superClearSet[xPriMirH];*)
(*	superClearSet[xPriMirL];*)
(*	superClearSet[xPriMirMax];*)
(*	superClearSet[xPriMirMin];*)
(*	superClearSet[xPriMir];*)
(*	superClearSet[xScreenHBot2];*)
(*	superClearSet[xScreenHBot];*)
(*	superClearSet[xScreenHCen2];*)
(*	superClearSet[xScreenHCen];*)
(*	superClearSet[xScreenHTop2];*)
(*	superClearSet[xScreenHTop];*)
(*	superClearSet[xScreenH];*)
(*	superClearSet[xScreenLBot2];*)
(*	superClearSet[xScreenLBot];*)
(*	superClearSet[xScreenLCen2];*)
(*	superClearSet[xScreenLCen];*)
(*	superClearSet[xScreenLTop2];*)
(*	superClearSet[xScreenLTop];*)
(*	superClearSet[xScreenL];*)
(*	superClearSet[xScreenT];*)
(*	superClearSet[xScreen];*)
(*	superClearSet[xSecMirH];*)
(*	superClearSet[xSecMirLCen];*)
(*	superClearSet[xSecMirLMax];*)
(*	superClearSet[xSecMirLMin];*)
(*	superClearSet[xSecMirL];*)
(*	superClearSet[xSecMirMax];*)
(*	superClearSet[xSecMirMin];*)
(*	superClearSet[xSecMir];*)
(*	superClearSet[xTransl];*)
(*	superClearSet[xVrtxPriMir];*)
(*	superClearSet[xVrtxSecMir];*)
(*	superClearSet[yc];*)
(*	superClearSet[zBoxMaxYMin];*)
(*	superClearSet[zBoxMax];*)
(*	superClearSet[zBoxMinYMin];*)
(*	superClearSet[zBoxMin];*)
(*	superClearSet[zBoxYMax];*)
(*	superClearSet[zFSFitted];*)
(*	superClearSet[zFrstCentralEdgePrimaryMirror];*)
(*	superClearSet[zFrstEmission];*)
(*	superClearSet[zLastEmission];*)
(*	superClearSet[zMax];*)
(*	superClearSet[zMin];*)
(*	superClearSet[zPriMirH];*)
(*	superClearSet[zPriMirL];*)
(*	superClearSet[zPriMirMax];*)
(*	superClearSet[zPriMirMin];*)
(*	superClearSet[zPriMir];*)
(*	superClearSet[zScreenBot2];*)
(*	superClearSet[zScreenBot];*)
(*	superClearSet[zScreenCen2];*)
(*	superClearSet[zScreenCen];*)
(*	superClearSet[zScreenHBot2];*)
(*	superClearSet[zScreenHBot];*)
(*	superClearSet[zScreenHCen2];*)
(*	superClearSet[zScreenHCen];*)
(*	superClearSet[zScreenHTop2];*)
(*	superClearSet[zScreenHTop];*)
(*	superClearSet[zScreenH];*)
(*	superClearSet[zScreenLBot2];*)
(*	superClearSet[zScreenLBot];*)
(*	superClearSet[zScreenLCen2];*)
(*	superClearSet[zScreenLCen];*)
(*	superClearSet[zScreenLTop2];*)
(*	superClearSet[zScreenLTop];*)
(*	superClearSet[zScreenL];*)
(*	superClearSet[zScreenT];*)
(*	superClearSet[zScreenTop2];*)
(*	superClearSet[zScreenTop];*)
(*	superClearSet[zScreen];*)
(*	superClearSet[zSecMirH];*)
(*	superClearSet[zSecMirLCen];*)
(*	superClearSet[zSecMirLMax];*)
(*	superClearSet[zSecMirLMin];*)
(*	superClearSet[zSecMirL];*)
(*	superClearSet[zSecMirMax];*)
(*	superClearSet[zSecMirMin];*)
(*	superClearSet[zSecMir];*)
(*	superClearSet[zTransl];*)
(*	superClearSet[zVrtxPriMir];*)
(*	superClearSet[zVrtxSecMir];*)
(*	superClearSet[zc];*)
(*(**************************************************************************************************)*)
(*(**)*)
(*bigBanner[" END SUPER-SETTING VARIABLES "];*)
(*(**)*)
(*,*)
(*clearAllProtected[{antiSagittaPriMir,areaFS,betaVrtx,bigBox,centerPriMir,centerPriMir3D,centerPriMirRefl,centerScreen,crossPriMir,debugPrintEnabledFlag,deltaTiltScreen,dirScreen,dirTheScreen2HPara,dirTheScreen2HPerp,dirTheScreen2LPara,dirTheScreen2LPerp,dirVectPriMir,dirVectPriMirAxis,dirVectScreenL,dirVectScreenLAngleDegree,dirVectSecMir,dirVectSecMirAngleDegree,eff,elev2DPnt,elevAngle,elevateCoordSystDegree,halfAnglePriMir,maxThrdDim,maxTrnsvrs,minAcc,minThrdDim,minTrnsvrs,numSensors,numStepsThrdDim,numStepsTrnsvrs,onTheBox,onTheFS,onTheFSH,onTheFSL,onThePriMirror,onThePriMirrorH,onThePriMirrorL,onTheQuartzPlateBack,onTheQuartzPlateBackH,onTheQuartzPlateBackL,onTheQuartzPlateFron,onTheQuartzPlateFronH,onTheQuartzPlateFronL,onTheSecMirror,onTheSecMirrorH,onTheSecMirrorL,onTheTerMirror,onTheTerMirrorH,onTheTerMirrorL,rEndPriMirPho,radiusPriMir,radiusSecMir,resMaxDist,resMaxDistRMS,resSizeSpotThrdDim,resSizeSpotTrnsvrs,resTheta,resThetaProj,resTiltDegree,sagittaPriMir,sizeFSThrdDim,sizeFSTrnsvrs,sizeThrdDimPriMir,sizeThrdDimPriMir0,sizeThrdDimPriMirH,sizeThrdDimPriMirL,sizeThrdDimScreen,sizeThrdDimScreen0,sizeThrdDimScreenH,sizeThrdDimScreenL,sizeThrdDimScreenT,sizeThrdDimSecMir,sizeThrdDimSecMir0,sizeThrdDimSecMirH,sizeThrdDimSecMirL,sizeThrdDimTerMir,sizeTrnsvrsPriMir,sizeTrnsvrsPriMirH,sizeTrnsvrsPriMirH2,sizeTrnsvrsPriMirL,sizeTrnsvrsScreen,sizeTrnsvrsScreenH,sizeTrnsvrsScreenL,sizeTrnsvrsScreenT,sizeTrnsvrsSecMir,sizeTrnsvrsSecMirH,sizeTrnsvrsSecMirL,sizeTrnsvrsTerMir,theThetaMinSecMir,theTiltPriMir,theTiltScreen,theTiltSecMir,theTrackOrigin,thetaMinPriMir,thetaMinPriMirL,thetaMinSecMir,thetaMinSecMir2,thickPriMir,thickSecMir,thrdDimAcc,thrdDimMinAcc,tilt,tiltPriMir,tiltPriMirH,tiltPriMirHDegree,tiltPriMirL,tiltPriMirLDegree,tiltQuartzPlate,tiltScreen,tiltScreenAddToQuartzPlateDegrees,tiltScreenDegree,tiltScreenH,tiltScreenHDegree,tiltScreenL,tiltScreenLDegree,tiltScreenT,tiltScreenTDegree,tiltSecMir,tiltSecMirH,tiltSecMirHDegree,tiltSecMirL,tiltSecMirLDegree,tiltTerMir,tiltTerMirDegree,tiltTheViewRotTra2D,tiltTheViewRotTra3DZ0,trnsvrsAcc,trnsvrsMinAcc,unitVectorScreen,vrtxPriMir,vrtxSecMir,xFSFitted,xPriMir,xPriMirH,xPriMirL,xPriMirMax,xPriMirMin,xScreen,xScreenH,xScreenHBot,xScreenHBot2,xScreenHCen,xScreenHCen2,xScreenHTop,xScreenHTop2,xScreenL,xScreenLBot,xScreenLBot2,xScreenLCen,xScreenLCen2,xScreenLTop,xScreenLTop2,xScreenT,xSecMir,xSecMirH,xSecMirL,xSecMirMax,xSecMirMin,xSecMirLCen,xSecMirLMax,xSecMirLMin,xTransl,xVrtxPriMir,xVrtxSecMir,yc,zBoxMax,zBoxMaxYMin,zBoxMin,zBoxMinYMin,zBoxYMax,zFSFitted,zFrstCentralEdgePrimaryMirror,zFrstEmission,zLastEmission,zMax,zMin,zPriMir,zPriMirH,zPriMirL,zPriMirMax,zPriMirMin,zScreen,zScreenH,zScreenHBot,zScreenHBot2,zScreenHCen,zScreenHCen2,zScreenHTop,zScreenHTop2,zScreenL,zScreenLBot,zScreenLBot2,zScreenLCen,zScreenLCen2,zScreenLTop,zScreenLTop2,zScreenT,zSecMir,zSecMirH,zSecMirL,zSecMirMax,zSecMirMin,zSecMirLCen,zSecMirLMax,zSecMirLMin,zTransl,zVrtxPriMir,zVrtxSecMir,zc}*)
(*(**)*)
(*];*)
(*(**)*)
(*];*)
(*(*huge output on change//use Clear only*)*)
(*clearAllProtected[{tracedPointsPriMir,tracedPointsPriMir1,tracedPointsPriMir2}];*)


(* ::Subsection:: *)
(*utilities for variables*)


(* ::Input:: *)
(*doResetAllVariables[]:=Module[{},*)
(*setProtection[a1,False];*)
(*setProtection[a2,False];*)
(*(*setProtection[apertPriMirH,False];*)*)
(*(*setProtection[apertPriMirL,False];*)*)
(*setProtection[b1,False];*)
(*setProtection[b2,False];*)
(*setProtection[c1,False];*)
(*setProtection[c2,False];*)
(*setProtection[deltaRadiusH,False];*)
(*setProtection[deltaRadiusL,False];*)
(*setProtection[deltaSphMirr,False];*)
(*(*ClearAll[myOpticsH];*)*)
(*(*ClearAll[myOpticsL];*)*)
(*(*ClearAll[priMirrorH,False];*)*)
(*(*ClearAll[priMirrorL,False];*)*)
(*setProtection[r3,False];*)
(*setProtection[radiusPriMirH,False];*)
(*setProtection[radiusPriMirL,False];*)
(*setProtection[rt,False];*)
(*(*ClearAll[secMirrorH,False];*)*)
(*(*ClearAll[secMirrorL,False];*)*)
(*(*ClearAll[terMirror,False];*)*)
(*(*ClearAll[thePDAH,False];*)*)
(*(*ClearAll[thePDAL,False];*)*)
(*(*ClearAll[thePDAT,False];*)*)
(*setProtection[thrdDimAcc,False];*)
(*setProtection[tiltPriMir,False];*)
(*setProtection[tiltQuartzPlate,False];*)
(*setProtection[tiltScreen,False];*)
(*setProtection[tiltScreenAddToQuartzPlateDegrees,False];*)
(*setProtection[tiltScreenH,False];*)
(*setProtection[tiltScreenL,False];*)
(*setProtection[tiltScreenT,False];*)
(*setProtection[tiltScreenTDegree,False];*)
(*setProtection[tiltSecMir,False];*)
(*setProtection[trnsvrsAcc,False];*)
(*setProtection[x01,False];*)
(*setProtection[x02,False];*)
(*setProtection[xPriMir,False];*)
(*setProtection[xPriMirMax,False];*)
(*setProtection[xPriMirMin,False];*)
(*setProtection[xQuartzPlateDist,False];*)
(*setProtection[xScreen,False];*)
(*setProtection[xScreenH,False];*)
(*setProtection[xScreenL,False];*)
(*setProtection[xSecMir,False];*)
(*setProtection[xSecMirMax,False];*)
(*setProtection[xSecMirMin,False];*)
(*setProtection[y01,False];*)
(*setProtection[y02,False];*)
(*setProtection[z01,False];*)
(*setProtection[z02,False];*)
(*setProtection[zBoxMax,False];*)
(*setProtection[zBoxMin,False];*)
(*setProtection[zPriMir,False];*)
(*setProtection[zPriMirMax,False];*)
(*setProtection[zPriMirMin,False];*)
(*setProtection[zQuartzPlateDist,False];*)
(*setProtection[zScreen,False];*)
(*setProtection[zScreenH,False];*)
(*setProtection[zScreenL,False];*)
(*setProtection[zSecMir,False];*)
(*setProtection[zSecMirMax,False];*)
(*setProtection[zSecMirMin,False];*)
(*];*)


(* ::Input:: *)
(*(**)
(*Map[Unprotect,Complement[Join[*)
(*Names["tiltQuartz*"],Names["tiltPriMir*"],Names["tiltSecMir*"],Names["tiltTerMir*"],Names["tiltScreen*"]],Names["tilt*Var*"]]];*)
(*Map[Unprotect,Complement[Join[*)
(*Names["zQuartz*"],Names["zPriMir*"],Names["zSecMir*"],Names["zTerMir*"],Names["zScreen*"]],Names["z*Var*"]]];*)
(*Map[Unprotect,Complement[Join[*)
(*Names["xQuartz*"],Names["xPriMir*"],Names["xSecMir*"],Names["xTerMir*"],Names["xScreen*"]],Names["x*Var*"]]];*)
(*Map[Unprotect,Complement[Join[*)
(*Names["sizeQuartz*"],Names["sizePriMir*"],Names["sizeSecMir*"],Names["sizeTerMir*"],Names["sizeScreen*"]],Names["size*Var*"]]];*)
(**)*)


(* ::Input:: *)
(*(*doResetAllVariables[]*)*)


(* ::Input:: *)
(*allAllAllVariables = {PDADepth,apertScreenH,apertScreenL,apertSecMirH,apertSecMirL,apertureH,apertureL,centerPriMir3DH,centerPriMir3DL,centerPriMirH,centerPriMirL,centerPriMirReflH,centerPriMirReflL,centerSecMir3DH,centerSecMir3DL,centerSecMirH,centerSecMirL,centerSecMirReflH,centerSecMirReflL,delta1PriMirHThirdDim,delta1PriMirHThrdDim,delta1PriMirHTrnsvrs,delta2PriMirHThirdDim,delta2PriMirHThrdDim,delta2PriMirHTrnsvrs,dirVectPriMirAngleDegreeH,dirVectPriMirAngleDegreeL,dirVectPriMirAxisH,dirVectPriMirAxisL,dirVectPriMirH,dirVectPriMirL,dirVectScreenAngleDegreeH,dirVectScreenAngleDegreeL,dirVectScreenAxisH,dirVectScreenAxisL,dirVectScreenH,dirVectSecMirAngleDegreeH,dirVectSecMirAngleDegreeL,dirVectSecMirAxisH,dirVectSecMirAxisL,dirVectSecMirH,dirVectSecMirL,distanceQuartzPlateFromPD,ecnfH,ecnfL,focalSurfaceNumberH,focalSurfaceNumberL,fullBackMirror,priMirrorNumberH,priMirrorNumberL,quartzPlateDist,quartzPlateNumberH,quartzPlateNumberL,quartzPlateThick,radiusPriMirH,radiusPriMirL,radiusPriMir,radiusRefToday,radiusSecMirH,radiusSecMirL,radiusSecMir,radiusTerMir,secMirrorNumberH,secMirrorNumberL,shiftThePDAH,shiftThePDAL,sizeThirdDimPriMir,sizeThirdDimPriMir0,sizeThirdDimPriMirH,sizeThirdDimPriMirL,sizeThirdDimScreen0,sizeThirdDimScreenH,sizeThirdDimScreenL,sizeThirdDimScreenT,sizeThirdDimSecMir0,sizeThirdDimSecMirH,sizeThirdDimSecMirL,sizeThirdDimTerMir,terMirrorNumberH,terMirrorNumberL,testQuartzPlate,theShiftOfThePDAH,theShiftOfThePDAL,thetaMinPriMirH,thetaMinSecMirH,thetaMinSecMirL,thirdDimAcc,tiltPriMirH,tiltPriMirL,tiltPriMir,tiltQuartzPlate,tiltScreenH,tiltScreenL,tiltScreenT,tiltScreen,tiltSecMirH,tiltSecMirL,tiltSecMir,tiltTerMir,xPriMirH,xPriMirL,xPriMir,xQuartzPlateDist,xScreenH,xScreenL,xScreenT,xScreen,xSecMirH,xSecMirL,xSecMir,xTerMir,xSecMirHCen,xSecMirHMax,xSecMirHMin,xVrtxPriMirH,xVrtxPriMirL,xVrtxSecMirH,xVrtxSecMirL,zPriMirH,zPriMirL,zPriMir,zQuartzPlateDist,zScreenH,zScreenL,zScreenT,zScreen,zSecMirH,zSecMirL,zSecMir,zTerMir,zSecMirHCen,zSecMirHMax,zSecMirHMin,zVrtxPriMirH,zVrtxPriMirL,zVrtxSecMirH,zVrtxSecMirL};*)


(* ::Input:: *)
(*allUsedVariables:=Sort@DeleteDuplicates@Flatten[allAllAllVariables];*)
(**)


(* ::Subsection:: *)
(*definitions of derived variables*)


(* ::Input:: *)
(*centerPriMir:={zc,yc};*)
(*vrtxPriMir:={zVrtxPriMir,xVrtxPriMir};*)
(*vrtxSecMir:={zVrtxSecMir,xVrtxSecMir};*)


(* ::Section:: *)
(*groups of optics variables - to be cleaned/fixed*)


(* ::Input:: *)
(*(**************************************************************************************************)*)
(*(*big mess to fix*)*)
(*(**************************************************************************************************)*)


(* ::Input:: *)
(*miniBanner["full RICH description data set"];*)
(*(**************************************************************************************************)*)
(*systemResults:={*)
(*radiusPriMir,zVrtxPriMir,xVrtxPriMir,tiltPriMir,sizeTrnsvrsPriMir,sizeThrdDimPriMir,*)
(*radiusSecMir,zSecMir,xSecMir,tiltSecMir,sizeTrnsvrsSecMir,sizeThrdDimSecMir,*)
(*zScreen,xScreen,sizeTrnsvrsScreen,sizeThrdDimScreen,*)
(*zFSFitted,xFSFitted,resTiltDegree,sizeFSTrnsvrs,sizeFSThrdDim,areaFS,numSensors,*)
(*eff,Hold@Median[Flatten[resThetaProj]],Hold@Median[Flatten[resTheta]],*)
(*Hold@Median[Flatten[resMaxDist]],Hold@Median[Flatten[resMaxDistRMS]],Hold@Median[Flatten[resSizeSpotTrnsvrs]],Hold@Median[Flatten[resSizeSpotThrdDim]],*)
(*maxTrnsvrs-minTrnsvrs,maxThrdDim-minThrdDim*)
(*};*)
(*Print@Column[systemResults,Alignment->Right];*)


(* ::Input:: *)
(*miniBanner["full optics description data set // to update for split"];*)
(**)
(*(**************************************************************************************************)*)
(*opticalSystemDesignData:=Chop@{*)
(*radiusPriMir,radiusSecMir,sizeThrdDimPriMir,sizeThrdDimScreen,sizeThrdDimSecMir,sizeTrnsvrsPriMir,sizeTrnsvrsScreen,sizeTrnsvrsSecMir,tiltPriMir,tiltSecMir,xScreen,xSecMir,zScreen,zSecMir*)
(*};*)
(*Print@Column[opticalSystemDesignData,Alignment->Right];*)


(* ::Input:: *)
(*tentativeListOfOpticsVariables=*)
(*Complement[Sort@DeleteDuplicates@Join[*)
(*Names["Global`size*Mir*"],*)
(*Names["Global`tilt*"],*)
(*(*Names["Global`x*"],*)*)
(*(*Names["Global`z*"],*)*)
(*Names["Global`radius*Mir*"],*)
(*Names["Global`*Screen"],*)
(*Names["Global`*PriMir"],*)
(*Names["Global`*SecMir"],*)
(*Names["Global`*rtx*"]*)
(*(*,Names["$*"],Names["*$"]*)*)
(*]*)
(*];*)
(*Print@Length@tentativeListOfOpticsVariables;*)
(*Print@TableForm[tentativeListOfOpticsVariables];*)
(*Head/@(Symbol/@tentativeListOfOpticsVariables)*)


(* ::Input:: *)
(*Flatten[Sort@DeleteDuplicates[First[StringSplit[#,"$"]]&/@tentativeListOfOpticsVariables]]//Column*)


(* ::Section:: *)
(**** DEFINE GLOBAL GEOMETRY PARAMETERS*)


(* ::Input:: *)
(*(**)*)
(*infoPart={};*)
(*infoPhot={};*)
(*opticalSystemLHCbRICH:={mySource,myOptics,myBoundary};*)
(*(**)*)


(* ::Input:: *)
(*setExternalParameters[]:=Module[{},*)
(**)
(*bigBanner[" start RICH = "<>ToString[iRICH]];*)
(*(**)*)
(*(*Unprotect[zBoxMax,zMax,zFrstCentralEdgePrimaryMirror,zMin,zBoxMin,zBoxMinYMin,zBoxYMax,zBoxMaxYMin,thrdDimAcc,trnsvrsAcc,minAcc,thrdDimMinAcc,trnsvrsMinAcc,thetaMinSecMir];*)*)
(*(*ClearAll[zBoxMax,zMax,zFrstCentralEdgePrimaryMirror,zMin,zBoxMin,zBoxMinYMin,zBoxYMax,zBoxMaxYMin,thrdDimAcc,trnsvrsAcc,minAcc,thrdDimMinAcc,trnsvrsMinAcc,thetaMinSecMir];*)(*superClearSet doesnot like Clear/ClearAll*)*)
(*ClearAll[resultsCalcRICHYield];*)
(**)
(*(* Keep it here and/or make sure that the parameters have been defined, in case you call it too early... *)*)
(*If[(iRICH!=1)&&(iRICH!=2)&&(iRICH!=3)&&(iRICH!=9),*)
(*bigBanner[" Choose the RICH!!!"]*)
(*(*killStop*)*)
(*,*)
(*(* RICH envelope / box *)*)
(*(*theSensorPitch=1; (* mm *)*)
(*thetaMinPriMir=0.0;*)
(*radiusSecMir=0.0;*)
(*pixelSize=3;*)*)
(*(**************************************************************************************************)*)
(*(**)*)
(*(**************************************************************************************************)*)
(*If[iRICH==1,*)
(*Print["   for RICH: ",iRICH];*)
(*(*===================================================================================================*)*)
(*minZ=985.0;*)
(*maxZ=2170.0;*)
(*(**)*)
(*(* OK *)zBoxMax=2245;*)
(*(* OK *)zMax=2145.0;(* extreme mirror edges *)*)
(*(* OK *)zFrstCentralEdgePrimaryMirror=2035.0;(* first edge primary mirror *)*)
(*(* OK *)zMin=1099.0;(* extreme mirror edges *)*)
(*(* OK *)zBoxMin=985.0;*)
(*zBoxMinYMin=383;*)
(*zBoxYMax=1408;*)
(*zBoxMaxYMin=830;*)
(*(* OK *)p2z=2145.001;*)
(*(* OK *)p4z=1099.242;*)
(*(* OK *)thrdDimAcc=0.300;*)
(*(* OK *)trnsvrsAcc=0.250;*)
(*(* OK *)minAcc=0.025;*)
(*(* OK *)thrdDimMinAcc:=minAcc;*)
(*(* OK *)trnsvrsMinAcc:=minAcc;*)
(*(* OK *)thetaMinSecMir:=trnsvrsAcc;*)
(*maxYAcc:=trnsvrsAcc;(*X<->Y swapped between the two riches*)*)
(*maxXAcc:=thrdDimAcc;(*X<->Y swapped between the two riches*)*)
(*minThetaTrsvrsTrack=0.050;*)
(*(**)*)
(*myBoundary={Boundary[{zBoxMin,0,-1000},{zBoxMax,+1900,+1000}]};*)
(*(**************************************************************************************************)*)
(*If[simulateCherenkovLightYield==True,*)
(*Once[*)
(*resultsCalcRICHYield=calcRICHYield["C4F10-980-293",\[Lambda]MinRef,\[Lambda]MaxRef,1,theSensor,nominalLengthRich1,10000,True,numQuantiles];*)
(*integratedFullYieldPerMeter=resultsCalcRICHYield[[-32]];(*to do better.... not robust with magic number*)*)
(*,*)
(*PersistenceTime->3600*)
(*];*)
(*]*)
(*];*)
(*(**************************************************************************************************)*)
(*(**)*)
(*(**************************************************************************************************)*)
(*If[iRICH==2,*)
(*Print["   for RICH: ",iRICH];*)
(*(*===================================================================================================*)*)
(*minZ=9450;(*ok with LHCb-PUB-2016-XXX EDMS 1685891 13th May 2016*)*)
(*maxZ=11900;(*ok with LHCb-PUB-2016-XXX EDMS 1685891 13th May 2016*)*)
(*(* OK *)zBoxMax=11900.0;(*11705.0*)*)
(*(* OK *)zMax=11705.0;(* extreme mirror edges *)*)
(*(* OK *)zFrstCentralEdgePrimaryMirror=11220.0;(* first edge primary mirror *)*)
(*(* OK *)zMin=9578.0;(* extreme mirror edges *)*)
(*(* OK *)zBoxMin=9450.0;(**)(*9678*)(*9578.0*);*)
(*zBoxMinYMin=1234;*)
(*zBoxYMax=3892;*)
(*zBoxMaxYMin=1500;*)
(*(* TBS *)p2z=11705;*)
(*(* TBS *)p4z=9578;*)
(*thrdDimAcc=0.100;*)
(*trnsvrsAcc=0.120;*)
(*minAcc=0.015;*)
(*(* TBC *)thrdDimMinAcc:=minAcc;*)
(*(* TBC *)trnsvrsMinAcc:=minAcc;*)
(*(* TBC *)thetaMinSecMir:=trnsvrsAcc;*)
(*maxXAcc:=trnsvrsAcc;(*X<->Y swapped between the two riches*)*)
(*maxYAcc:=thrdDimAcc;(*X<->Y swapped between the two riches*)*)
(*minThetaTrsvrsTrack=0.030;*)
(*(**)*)
(*myBoundary={Boundary[{zBoxMin,0,-2000},{zBoxMax,+5000,+2000}]};*)
(*(**************************************************************************************************)*)
(*If[simulateCherenkovLightYield==True,*)
(* Once[*)
(*resultsCalcRICHYield=calcRICHYield["C1F04-980-293",\[Lambda]MinRef,\[Lambda]MaxRef,2,theSensor,nominalLengthRich2,10000,True,numQuantiles];*)
(*integratedFullYieldPerMeter=resultsCalcRICHYield[[-32]];(*to do better.... not robust with magic number*)*)
(*,*)
(*PersistenceTime->3600*)
(*];*)
(*]*)
(*]*)
(*];*)
(*(*Protect[zBoxMax,zMax,zFrstCentralEdgePrimaryMirror,zMin,zBoxMin,zBoxMinYMin,zBoxYMax,zBoxMaxYMin,thrdDimAcc,trnsvrsAcc,minAcc,thrdDimMinAcc,trnsvrsMinAcc,thetaMinSecMir];*)*)
(*(**************************************************************************************************)*)
(*(* BOUNDARY *)*)
(*(**************************************************************************************************)*)
(*bigBanner[" zBoxMin, zBoxMax: limits of the gas radiator "];*)
(*bigBanner[" zMin, zMax: z limits allocated to RICH "];*)
(*(**)*)
(*Print[" myBoundary : ",myBoundary];*)
(**)
(*];*)
(*(**)*)
(*setExternalParameters[]*)


(* ::Input:: *)
(*(**************************************************************************************************)*)
(*(* QUANTILES *)*)
(*(**************************************************************************************************)*)
(*printD@numQuantiles;*)
(*printD@listOfEqualPureEmissionYieldWavLenSlices;*)
(*printD@listOfWavLenSlices;*)
(*printD@listQuantiles;*)


(* ::Section:: *)
(*Cherenkov*)


(* ::Input:: *)
(*(**************************************************************************************************)*)
(*(* single test particle *)*)
(*(**************************************************************************************************)*)
(*thePart="Kao";*)
(*partMass=toMass[thePart];*)
(*partMomentum=99999;(* default to large momentum to avoid below threshold *)*)
(*(*partMomentum=19;*)*)
(*partSpeed0:=betaPart[partMass,partMomentum];*)
(*partSpeed:=partSpeed0*speedOfLight;*)
(*(**************************************************************************************************)*)
(*(* photons *)*)
(*(**************************************************************************************************)*)
(*theWavLen=wavLenMean; (* reference wavelength *)*)
(*halfOpenAngleDegrees:=chrnkvAngle[partMass,partMomentum,theWavLen]/ Degree; (* reference cherenkov angle *)*)
(*halfOpenAngleMRad:=halfOpenAngleDegrees*1000*Degree*)
(*photSpeed0:=thePhotonSpeed[theWavLen]*)
(*photSpeed:=photSpeed0*speedOfLight*)
(*(**************************************************************************************************)*)
(*(**************************************************************************************************)*)
(*Print[" which RICH                               = ",iRICH];*)
(*Print[" ***=== All particles Data "];*)
(*Print["         theParts                         = ",theParts];*)
(*Print["         partMass                         = ",nf@thePartMasses];*)
(*Print["         partMomentum                     = ",nf[thePartMomenta=Array[partMomentum&,Length@theParts]]];*)
(*Print["         partMomentumThr                  = ",nf[momentumThr[thePartMasses,theRefrIndex[theWavLen]]]];*)
(*Print["         partSpeed                        = ",nf[thePartSpeeds=betaPart[thePartMasses,partMomentum]*speedOfLight,7,7]];*)
(*Print["         partBeta                         = ",nf[betaPart[SetPrecision[thePartMasses,\[Infinity]],partMomentum],7,7]];*)
(*Print["         1 - partBeta                     = ",nf[1-betaPart[thePartMasses,partMomentum],7,3,3]];*)
(*Print["         chrnkvAngle (mrad) @\[Lambda]            = ",nf[chrnkvAngle[thePartMasses,thePartMomenta,theWavLen]*1000,7,5]];*)
(*Print[" ***=== A single test particle, if any; whatever.... "];*)
(*Print["         thePart                          = ",thePart];*)
(*Print["         partMass                         = ",nf@partMass];*)
(*Print["         partMomentum                     = ",nf@partMomentum];*)
(*Print["         partMomentumThr @\[Lambda]               = ",nf@momentumThr[partMass,theRefrIndex[theWavLen]]];*)
(*Print["         partSpeed                        = ",nf@partSpeed];*)
(*Print[" ***=== Photonics "];*)
(*Print["         theWavLen                        = ",theWavLen];*)
(*Print["         theRefrIndex(theWavLen)           = ",nf[theRefrIndex[theWavLen],7,7]];*)
(*Print["         photSpeed                        = ",photSpeed];*)
(*Print["         halfOpenAngle (mrad) @\[Lambda]          = ",nf[halfOpenAngleDegrees*Degree*1000,7,7]];*)
(*Print["         halfOpenAngleDegrees @\[Lambda]          = ",nf[halfOpenAngleDegrees,7,7]];*)
(*Print["         theRefrIndex[\[Lambda]]                   = ",nf[FullSimplify@theRefrIndex[\[Lambda]],7,7]];*)
(*Print["         thePhotonSpeed[\[Lambda]]                = ",nf[FullSimplify@thePhotonSpeed[\[Lambda]],7,7]];*)
(*Print[" ***======================================================================================= "];*)
(*(**************************************************************************************************)*)
(*Print[" infoPart ",infoPart={thePart,partMass,partMomentum,partSpeed0,partSpeed}];*)
(*Print[" infoPhot ",infoPhot={theWavLen,halfOpenAngleMRad,photSpeed0,photSpeed}];*)
(*(**)*)


(* ::Section:: *)
(*full dataset*)


(* ::Input:: *)
(*bigBanner[" THE full optics description data set "];*)
(*(**)*)
(*showOpticalSystemData[x__]:=Grid[Transpose[{x,nfpm2[Symbol/@x]}],Dividers->Center,Alignment->{Right}]*)
(*(**)*)
(*opticalSystemDefVarsBase={*)
(*"addTag",*)
(*"tagString",*)
(*"iRICH",*)
(*"theSensor",*)
(*"simulateCherenkovLightYield",*)
(*"numQuantiles",*)
(*"sourceType",*)
(*"whichOptics",*)
(*"opticsVersion",*)
(*"resonate",*)
(*"propagateSystemYes",*)
(*"turboTraceYes",*)
(*"boxNumber",*)
(*(**)*)
(*"placeHolderFromGenToSplit",*)
(*(**)*)
(*"priMirrorNumber",*)
(*"secMirrorNumber",*)
(*"terMirrorNumber",*)
(*"quartzPlateNumber",*)
(*"focalSurfaceNumber",*)
(*(*PriMir*)*)
(*"radiusPriMir",*)
(*"sizeTrnsvrsPriMir",*)
(*"sizeThrdDimPriMir",*)
(*"tiltPriMir",*)
(*"zPriMir",*)
(*"xPriMir",*)
(*"xVrtxPriMir",*)
(*"zVrtxPriMir",*)
(*"dirVectPriMir",*)
(*"dirVectPriMirAxis",*)
(*"dirVectPriMirAngleDegree",*)
(*"centerPriMir",*)
(*"centerPriMir3D",*)
(*"centerPriMirRefl",*)
(*"thetaMinPriMir",*)
(*(*SecMir*)*)
(*"radiusSecMir",*)
(*"sizeTrnsvrsSecMir",*)
(*"sizeThrdDimSecMir",*)
(*"tiltSecMir",*)
(*"zSecMir",*)
(*"xSecMir",*)
(*"zVrtxSecMir",*)
(*"xVrtxSecMir",*)
(*"dirVectSecMir",*)
(*"dirVectSecMirAxis",*)
(*"dirVectSecMirAngleDegree",*)
(*"centerSecMir",*)
(*"centerSecMir3D",*)
(*"centerSecMirRefl",*)
(*"thetaMinSecMir",*)
(*(*Screen*)*)
(*"zScreen",*)
(*"xScreen",*)
(*"sizeTrnsvrsScreen",*)
(*"sizeThrdDimScreen",*)
(*"dirVectScreen",*)
(*"dirVectScreenAxis",*)
(*"dirVectScreenAngleDegree",*)
(*(*"QuartzPlate"*)*)
(*(*(*performance*)*)
(*"zPDACenter",*)
(*"xPDACenter",*)
(**)
(*"sizeFSTrnsvrs",*)
(*"sizeFSThrdDim",*)
(*"resThetaProj",*)
(*"resTheta",*)*)
(*(**)*)
(*"wxyz"*)
(*};*)
(*idPlaceHolderFromGenToSplit:=First@First@Position[opticalSystemDefVarsBase,"placeHolderFromGenToSplit"];*)
(*(**)*)
(*opticalSystemDefVarsL:=Map[#<>"L"&,opticalSystemDefVarsBase[[idPlaceHolderFromGenToSplit+1;;]]];*)
(*opticalSystemDefVarsH:=Map[#<>"H"&,opticalSystemDefVarsBase[[idPlaceHolderFromGenToSplit+1;;]]];*)
(*opticalSystemDefVars0:=Map[#<>""&,opticalSystemDefVarsBase[[;;idPlaceHolderFromGenToSplit]]];*)
(*(**)*)
(*opticalSystemDefVars:=If[(whichOptics=="LHCb35Upg2Split"),*)
(*Join[opticalSystemDefVars0,Riffle[opticalSystemDefVarsL,opticalSystemDefVarsH]],*)
(*opticalSystemDefVarsBase*)
(*];*)


(* ::Input:: *)
(*(*Print@opticalSystemDefVars;*)*)
(*Print@showOpticalSystemData[opticalSystemDefVars];*)


(* ::Input:: *)
(**)
(**)


(* ::Subsubtitle:: *)
(*OPTICS*)


(* ::Section:: *)
(*INIT*)


(* ::Input:: *)
(*Off[Solve::nongen];*)
(*Off[General::stop];*)


(* ::Input:: *)
(*bigBox=100000;*)
(*maxAccR1Ver=0.250;*)
(*maxAccR1VerSplit=0.100;*)
(*maxAccR1Hor=0.300;*)
(*maxAccR2Ver=0.100;*)
(*maxAccR2HorSplit=0.0;*)
(*maxAccR2Hor=0.120;*)


(* ::Section:: *)
(*CUSTOM SURFACES*)


(* ::Input:: *)
(*(**************************************************************************************************)*)
(*(* Custom surfaces *)*)
(*(* !@#$% BEWARE: HERE OPTICA CONVENTIONS: HIS x AXIS IS MY z !!!!! *)*)
(*(**************************************************************************************************)*)


(* ::Input:: *)
(*(**************************************************************************************************)*)
(*(* ELLIPSOID *)*)
(*(**************************************************************************************************)*)
(*(*OK*)*)
(*ClearAll[a,b,c,rad,x,y,z,x0,y0,z0];*)
(*(*rad=1;*)*)
(*solutionE=Solve[((x-x0)/a)^2+((y-y0)/b)^2+((z-z0)/c)^2==rad^2,x];*)
(*ellipse3D[a_,b_,c_,rad_,y_,z_,x0_,y0_,z0_]=x/.solutionE[[2]];*)
(*Print[ellipse3D[a,b,c,rad,y,z,x0,y0,z0]];*)
(*(**)*)


(* ::Input:: *)
(*(*===================================================================================================*)*)
(*(**)*)
(*(* PARABOLOID *)*)
(*(**)*)
(*(*===================================================================================================*)*)
(*(* PROVA PARABOLA DA FINIRE *)*)
(*(**)
(*ClearAll[a,b,c,rad,x,y,z,x0,y0,z0];*)
(*solutionP=Solve[((x-a^2)/a)^2+((y-y0)/b)^2+((z-z0)/c)^2\[Equal](a^2+k),x];*)
(*parabola3D[a_,b_,c_,rad_,y_,z_,x0_,y0_,z0_]=x/.solutionP[[2]];*)
(*Print[parabola3D[a,b,c,rad,y,z,x0,y0,z0]];*)
(*b=radius;*)
(*c=radius;*)
(*f=((x-a^2)/a)^2+((y-y0)/b)^2+((z-z0)/c)^2-(a^2+2k);*)
(*Expand[f]*)
(*Solve[f-x^2/a^2==0,x]*)
(*x/.\[VeryThinSpace]{{x\[Rule](-2 k radius^2+y^2-2 y y0+y0^2+z^2-2 z z0+z0^2)/(2 radius^2)}}*)
(*radiusPriMirL=550000;*)
(**)
(*rrr=radiusPriMirL;*)
(*{x01,y01,z01}={-rrr,0,0};(* The base surface vertex passes by the origin; then it is moved by Move *)*)
(*ClearAll[a,b,c,rad,x,y,z,x0,y0,z0];*)
(*solutionE=Solve[((x-x0)/a)^2+((y-y0)/b)^2+((z-z0)/c)^2\[Equal]rad^2,x];*)
(*ellipse3D[a_,b_,c_,rad_,y_,z_,x0_,y0_,z0_]=x/.solutionE[[2]];*)
(*Print[ellipse3D[a,b,c,rad,y,z,x0,y0,z0]];*)
(*Plot3D[ellipse3D[rrr,1,1,rrr,rt,r3,(rrr)^2,y01,z01],{rt,-bigBox,+bigBox},{r3,-bigBox,+bigBox},*)
(*AspectRatio\[Rule]Automatic,Axes->True,AxesLabel->Automatic,PlotRange->All]*)
(**)*)


(* ::Section:: *)
(*OLD*)


(* ::Subsection:: *)
(*OLD --- CURRENT LS2/RUN3 OPTICS for RICH=1*)


(* ::Input:: *)
(*(**************************************************************************************************)*)
(*(**)*)
(*If[(whichOptics=="LHCb22Upg1")&&(iRICH==1)*)
(*(**************************************************************************************************)*)
(*,*)
(*(*bigBanner[" \n\n\n POSSIBLY ADD  SECOND SET OF NEARLY FAKE MIRRORS TO HAVE THE SAME COMPONENTS AS FOR THE SPLIT OPTICS \n\n\n "];*)*)
(*bigBanner["\n",*)
(*"  component # TBD ==>>  ","PRI-MIR","\n",*)
(*"  component # TBD ==>>  ","SEC-MIR","\n",*)
(*"  component # TBD ==>>  ","TER-MIR","\n",*)
(*"  component # TBD ==>>  ","QUA-PLA","\n",*)
(*"  component # TBD ==>>  ","PD","\n",*)
(*"  component # TBD ==>>  ","BOX"*)
(*];*)
(*(**)*)
(*(* set default, update later possibly *)*)
(*(**)*)
(*Print[" debug "];*)
(*(**************************************************************************************************)*)
(*(* !@#$% TAPULLO write here instead of setData2022Rich1NewToCheck: TO FIX // see setData2022Rich1NewToCheck *)*)
(*setData2022Rich1;*)
(*(**)*)
(*sizeThirdDimPriMir=sizeThirdDimPriMirL=1500.;*)
(*sizeThirdDimSecMir=sizeThirdDimSecMirL=1500.;*)
(*sizeThirdDimScreen=sizeThirdDimScreenL=1500.;*)
(*sizeTrnsvrsPriMir=sizeTrnsvrsPriMirL=650.;*)
(*sizeTrnsvrsSecMir=sizeTrnsvrsSecMirL=883.;*)
(*sizeTrnsvrsScreen=621.5+200.;*)
(*sizeTrnsvrsScreenL=sizeTrnsvrsScreen;*)
(*tiltPriMir=+170.3Degree;*)
(*tiltSecMir=0.25656*180./Pi Degree;*)
(*tiltSecMirL=tiltSecMir;*)
(*tiltScreen=(90.-0.561996*180/Pi)Degree;*)
(*tiltScreenL=tiltScreen;*)
(*thickSecMir=10;(* random number: to check *)*)
(*thickPriMir=10;(* random number: to check *)*)
(*zScreen=zScreenL=1641.417;*)
(*xScreen=xScreenL=1407.716;*)
(*radiusPriMir=3650.;*)
(*radiusSecMir=999999.;*)
(*radiusSecMir=0.0;*)
(*zPriMir=2104.5326523;*)
(*xPriMir=317.91087325;*)
(*zSecMirL=zSecMir;*)
(*xSecMirL=xSecMir;*)
(*zVrtxPriMir=zPriMir;*)
(*xVrtxPriMir=xPriMir;*)
(*thetaMinPriMir=0.0;*)
(*(* !@#$% check/correct numbering above *)*)
(**)
(**)
(*(**)*)
(*calcSphericalPrimaryMirror[sizeTrnsvrsPriMir,tiltPriMir,radiusPriMir,thetaMinPriMir,p2z];*)
(*(**)*)
(*priMirror=Move[*)
(*SphericalMirror[{radiusPriMirVar,-radiusPriMir},{sizeTrnsvrsPriMir,sizeThirdDimPriMir},thickPriMir,*)
(*"PRI-MIR-NOW", FlatSubstrate -> False,FrontSurface->True],*)
(*{{zPriMirVar,zVrtxPriMir},{xPriMirVar,xVrtxPriMir}},{tiltPriMirVar,180+tiltPriMir/Degree}*)
(*];*)
(*(**)*)
(*secMirror=Move[*)
(*SphericalMirror[{radiusSecMirVar,radiusSecMir},{sizeTrnsvrsSecMir,sizeThirdDimSecMir},thickSecMir,*)
(*"SEC-MIR-NOW",FlatSubstrate -> False,FrontSurface->True],*)
(*{{zSecMirVar,zSecMir},{xSecMirVar,xSecMir}},{tiltSecMirVar,180+tiltSecMir/Degree}*)
(*];*)
(*(* QUARTZ PLATE *)*)
(*(* TO FIX *)*)
(*Print["Optical Medium data",SearchData[OpticalMedium->"F_SILICA"]];*)
(*testQuartzPlate=False;*)
(*quartzPlateDist:={zQuartzPlateDist,xQuartzPlateDist};*)
(**)
(*If[testQuartzPlate==True*)
(*,*)
(*(**************************************************************************************************)*)
(*distanceQuartzPlateFromPD=-300;*)
(*{zQuartzPlateDist,xQuartzPlateDist}:=distanceQuartzPlateFromPD*{Cos[tiltScreen],Sin[tiltScreen]}+{zScreen,xScreen};*)
(*quartzPlateThick=8(* !@#$% CHECK *);*)
(*tiltScreenAddToQuartzPlateDegrees=25;*)
(*,*)
(*(**************************************************************************************************)*)
(*distanceQuartzPlateFromPD=-200;*)
(*{zQuartzPlateDist,xQuartzPlateDist}:=distanceQuartzPlateFromPD*{Cos[tiltScreen],Sin[tiltScreen]}+{zScreen,xScreen};*)
(*quartzPlateThick=8;*)
(*tiltScreenAddToQuartzPlateDegrees=0*)
(*];*)
(*quartzPlate=Move[*)
(*PlanoConvexLens[0,{sizeTrnsvrsScreen,sizeThirdDimScreen},quartzPlateThick,*)
(*"QUA-WIN-NOW",Transmittance->100,OpticalMedium->"F_SILICA",DesignWaveLength->0.350],*)
(*{{zQuartzPlateDistVar,zQuartzPlateDist},{xQuartzPlateDistVar,xQuartzPlateDist}},{tiltQuartzPlateVar,tiltScreenAddToQuartzPlateDegrees+tiltQuartzPlate/Degree}*)
(*];*)
(*(*Transmittance\[Rule]0.5,Reflectance\[Rule]0.5,CurvatureDirection\[Rule]Back,SwitchDirectionOnReflection\[Rule]True*)*)
(*(**)*)
(*thePDA=Move[*)
(*Screen[{sizeTrnsvrsScreen,sizeThirdDimScreen},*)
(*"THE-PDA-NOW",Transmittance->0],*)
(*{{zScreenVar,zScreen},{xScreenVar,xScreen}},{tiltScreenVar,tiltScreen/Degree}*)
(*]*)
(**)
(**)
(**)
(*(*=========================================================================*)*)
(*(*=========================================================================*)*)
(*(* >>> moved into execDoCalc*)*)
(*(*=========================================================================*)*)
(*(*=========================================================================*)*)
(**)
(*(*=========================================================================*)*)
(*(*zSecMir,xSecMir,zSecMirMin,xSecMirMin,zSecMirMax,xSecMirMax*)*)
(*(*!@#$% mess, duplication, to cleanup......*)*)
(*(*=========================================================================*)*)
(*(**)*)
(*(*=========================================================================*)*)
(*(*zSecMir,xSecMir,zSecMirMin,xSecMirMin,zSecMirMax,xSecMirMax*)*)
(*(*!@#$% mess, duplication, to cleanup......*)*)
(*(*=========================================================================*)*)
(*(*done inside execDoCalc*)*)
(*(*duplication of data below...*)*)
(*(*ecnfL as below is the same as {zSecMir,xSecMir,zSecMirMin,xSecMirMin,zSecMirMax,xSecMirMax}*)*)
(*(*ecnf0=calcFlatSecMirFromLowerAngle[sizeTrnsvrsSecMir,tiltSecMir,theThetaMinSecMir,p4z];*)
(*{zSecMir,xSecMir,zSecMirMin,xSecMirMin,zSecMirMax,xSecMirMax}=ecnf0;*)
(*Print["{zSecMir,xSecMir,zSecMirMin,xSecMirMin,zSecMirMax,xSecMirMax}",{zSecMir,xSecMir,zSecMirMin,xSecMirMin,zSecMirMax,xSecMirMax}];*)
(*zSecMirCen=ecnf0[[1]];*)
(*xSecMirCen=ecnf0[[2]];*)
(*zSecMirMin=ecnf0[[3]];*)
(*xSecMirMin=ecnf0[[4]];*)
(*zSecMirMax=ecnf0[[5]];*)
(*xSecMirMax=ecnf0[[6]];*)*)
(*(**)
(*(*=========================================================================*)*)
(*(*zSecMir,xSecMir,zSecMirMin,xSecMirMin,zSecMirMax,xSecMirMax*)*)
(*(*!@#$% mess, duplication, to cleanup......*)*)
(*(*=========================================================================*)*)
(*(**)*)
(*(*{zSecMir,xSecMir,zSecMirMin,xSecMirMin,zSecMirMax,xSecMirMax}=calcFlatSecMirFromLowerAngle[sizeTrnsvrsSecMir,tiltSecMir,theThetaMinSecMir,p4z];(*done inside execDoCalc *)*)*)
(*(* duplication of data below... *)*)
(*(*ecnfL as below is the same as {zSecMir,xSecMir,zSecMirMin,xSecMirMin,zSecMirMax,xSecMirMax}*)*)
(*(*ecnfL=calcFlatSecMirFromLowerAngle[sizeTrnsvrsSecMir,tiltSecMir,theThetaMinSecMir,p4z];*)
(*zSecMirLCen=ecnfL[[1]];*)
(*xSecMirLCen=ecnfL[[2]];*)
(*zSecMirLMin=ecnfL[[3]];*)
(*xSecMirLMin=ecnfL[[4]];*)
(*zSecMirLMax=ecnfL[[5]];*)
(*xSecMirLMax=ecnfL[[6]];*)*)
(*(*ecnfH=ecnfL;(* patch, if needed, to avoid crash if ecnfH is undefined *)*)
(*zSecMirHCen=ecnfH[[1]];*)
(*xSecMirHCen=ecnfH[[2]];*)
(*zSecMirHMin=ecnfH[[3]];*)
(*xSecMirHMin=ecnfH[[4]];*)
(*zSecMirHMax=ecnfH[[5]];*)
(*xSecMirHMax=ecnfH[[6]];*)*)
(*(*=========================================================================*)*)
(*(* Set the same ecnfL as ecnfH ..... as a shortcut*)*)
(*(*=========================================================================*)*)
(*(**)*)
(*(*zSecMir,xSecMir,zSecMirMin,xSecMirMin,zSecMirMax,xSecMirMax*)*)
(*ecnfL=doCalcPlaneSidewiseCoords[zSecMir,xSecMir,tiltSecMir,sizeTrnsvrsSecMir,sizeThirdDimSecMir];*)
(*zSecMirLMin=ecnfL[[1]][[1]][[1]];*)
(*xSecMirLMin=ecnfL[[1]][[1]][[2]];*)
(*zSecMirLCen=ecnfL[[1]][[2]][[1]];*)
(*xSecMirLCen=ecnfL[[1]][[2]][[2]];*)
(*zSecMirLMax=ecnfL[[1]][[3]][[1]];*)
(*xSecMirLMax=ecnfL[[1]][[3]][[2]];*)
(*(*zSecMir,xSecMir,zSecMirMin,xSecMirMin,zSecMirMax,xSecMirMax*)*)
(*ecnfH=ecnfL;(* Tapullo if needed to avoid crash if ecnfH is undefined *)*)
(*zSecMirHMin=ecnfH[[1]][[1]][[1]];*)
(*xSecMirHMin=ecnfH[[1]][[1]][[2]];*)
(*zSecMirHCen=ecnfH[[1]][[2]][[1]];*)
(*xSecMirHCen=ecnfH[[1]][[2]][[2]];*)
(*zSecMirHMax=ecnfH[[1]][[3]][[1]];*)
(*xSecMirHMax=ecnfH[[1]][[3]][[2]];*)*)
(*(**)*)
(**)
(**)
(*(*reflect0[centerPriMir[[1]],centerPriMir[[2]],dirVect[zSecMirMin-zSecMirMax,xSecMirMin-xSecMirMax],zSecMir,xSecMir];*)
(*centerPriMirRefl={0,0};*)
(*centerPriMirRefl[[1]]=reflectedPoint[[1]];*)
(*centerPriMirRefl[[2]]=reflectedPoint[[2]];*)*)
(**)
(**)
(*(*=========================================================================*)*)
(*(*=========================================================================*)*)
(*(* <<< moved into execDoCalc*)*)
(*(*=========================================================================*)*)
(*(*=========================================================================*)*)
(**)
(**)
(**)
(*(**)*)
(*];*)


(* ::Subsection:: *)
(*OLD --- CURRENT LS2/RUN3 OPTICS for RICH=2*)


(* ::Input:: *)
(*(**************************************************************************************************)*)
(*(**)*)
(*If[(whichOptics=="LHCb22Upg1")&&(iRICH==2)*)
(*(**************************************************************************************************)*)
(*,*)
(*bigBanner["\n",*)
(*"  component # TBD ==>>  ","PRI-MIR","\n",*)
(*"  component # TBD ==>>  ","SEC-MIR","\n",*)
(*"  component # TBD ==>>  ","TER-MIR","\n",*)
(*"  component # TBD ==>>  ","QUA-PLA","\n",*)
(*"  component # TBD ==>>  ","PD","\n",*)
(*"  component # TBD ==>>  ","BOX"*)
(*];*)
(*(**)*)
(*setData2022Rich2;*)
(*thickSecMir=10;(* random number: to check *)*)
(*thickPriMir=10;(* random number: to check *)*)
(*calcSphericalPrimaryMirror[sizeTrnsvrsPriMir,tiltPriMir,radiusPriMir,thetaMinPriMir,p2z];*)
(*(**)*)
(*priMirror=Move[*)
(*SphericalMirror[{radiusPriMirVar,-radiusPriMir},{sizeTrnsvrsPriMir,sizeThirdDimPriMir},thickPriMir,*)
(*"PRI-MIR-NOW"(*, FlatSubstrate -> False*),FrontSurface->True],(*FlatSubstrate -> False gives errors*)*)
(*{{zPriMirVar,zVrtxPriMir},{xPriMirVar,xVrtxPriMir}},{tiltPriMirVar,180+tiltPriMir/Degree}*)
(*];*)
(*(**)*)
(*secMirror=Move[*)
(*SphericalMirror[{radiusSecMirVar,radiusSecMir},{sizeTrnsvrsSecMir,sizeThirdDimSecMir},thickSecMir,*)
(*"SEC-MIR-NOW"(*,FlatSubstrate -> False*),FrontSurface->True],(*FlatSubstrate -> False gives errors*)*)
(*{{zSecMirVar,zSecMir},{xSecMirVar,xSecMir}},{tiltSecMirVar,180+tiltSecMir/Degree}*)
(*];*)
(*(* QUARTZ PLATE // TO FIX/check (wavlen model) *)*)
(*Print["Optical Medium data",SearchData[OpticalMedium->"F_SILICA"]];*)
(*testQuartzPlate=False;*)
(*quartzPlateDist:={zQuartzPlateDist,xQuartzPlateDist};*)
(*tiltQuartzPlate=0;*)
(*If[testQuartzPlate==True*)
(*,*)
(*(**************************************************************************************************)*)
(*distanceQuartzPlateFromPD=-300;*)
(*{zQuartzPlateDist,xQuartzPlateDist}=distanceQuartzPlateFromPD*{Cos[tiltScreen],Sin[tiltScreen]}+{zScreen,xScreen};(*set delayed does not work*)*)
(*quartzPlateThick=8(* !@#$% CHECK *);*)
(*tiltScreenAddToQuartzPlateDegrees=25;*)
(*,*)
(*(**************************************************************************************************)*)
(*distanceQuartzPlateFromPD=-200;*)
(*{zQuartzPlateDist,xQuartzPlateDist}=distanceQuartzPlateFromPD*{Cos[tiltScreen],Sin[tiltScreen]}+{zScreen,xScreen};(*set delayed does not work*)*)
(*quartzPlateThick=8;*)
(*tiltScreenAddToQuartzPlateDegrees=0*)
(*];*)
(*quartzPlate=Move[*)
(*PlanoConvexLens[0,{sizeTrnsvrsScreen,sizeThirdDimScreen},quartzPlateThick,*)
(*"QUA-WIN-NOW",Transmittance->100,OpticalMedium->"F_SILICA",DesignWaveLength->0.350],*)
(*{{zQuartzPlateDistVar,zQuartzPlateDist},{xQuartzPlateDistVar,xQuartzPlateDist}},{tiltQuartzPlateVar,tiltScreenAddToQuartzPlateDegrees+tiltScreen/Degree}(*here tiltScreen!*)*)
(*];*)
(*(*Transmittance\[Rule]0.5,Reflectance\[Rule]0.5,CurvatureDirection\[Rule]Back,SwitchDirectionOnReflection\[Rule]True*)*)
(*(**)*)
(*thePDA=Move[*)
(*Screen[{sizeTrnsvrsScreen,sizeThirdDimScreen},*)
(*"THE-PDA-NOW",Transmittance->0],*)
(*{{zScreenVar,zScreen},{xScreenVar,xScreen}},{tiltScreenVar,tiltScreen/Degree}*)
(*]*)
(*];*)


(* ::Section:: *)
(*NON -SPLIT (monolithic) OPTICS (including LS2/RUN3 OPTICS @ 2022)*)


(* ::Subsection:: *)
(*INIT*)


(* ::Input:: *)
(*If[((whichOptics=="LHCb22Upg1")||(whichOptics=="FTDR"))&&((iRICH==1)||(iRICH==2)),*)
(*Unprotect[onThePriMirror,onTheSecMirror,onTheTerMirror,onTheQuartzPlateFron,onTheQuartzPlateBack,onTheFS,onTheBox];*)
(*printD@resonate;*)
(*If[resonate==True*)
(*,*)
(*(*==================================================================================================*)*)
(*(* resonate == True *)*)
(*priMirrorNumber=1;*)
(*secMirrorNumber=1;*)
(*quartzPlateNumber=1;*)
(*focalSurfaceNumber=2;*)
(*boxNumber=3;*)
(*terMirrorNumber=0;*)
(*priMirrorSurfNumber=1;*)
(*secMirrorSurfNumber=2;*)
(*quartzPlateSurfNumberFron=3;*)
(*quartzPlateSurfNumberBack=4;*)
(*focalSurfaceSurfNumber=1;*)
(*terMirrorSurfNumber=0;*)
(*(**)*)
(*myOptics:={Resonate[{priMirror,secMirror,quartzPlate}],thePDA}(* with PDA in resonate.. strange traces appear *)*)
(*,*)
(*(*==================================================================================================*)*)
(*(* resonate == False *)*)
(*priMirrorNumber=1;*)
(*secMirrorNumber=2;*)
(*quartzPlateNumber=3;*)
(*focalSurfaceNumber=4;*)
(*boxNumber=5;*)
(*terMirrorNumber=0;*)
(*priMirrorSurfNumber=1;*)
(*secMirrorSurfNumber=1;*)
(*quartzPlateSurfNumberFron=1;*)
(*quartzPlateSurfNumberBack=2;*)
(*focalSurfaceSurfNumber=1;*)
(*terMirrorSurfNumber=0;*)
(*(**)*)
(*myOptics:={priMirror,secMirror,quartzPlate,thePDA}*)
(*];*)
(**)
(*(**************************************************************************************************)*)
(*(* Sequential tracking follows the numbering here.... *)*)
(*(* If you use Resonate the component numbering changes!!! some functions may stop working *)*)
(*(* Boundary is the last one *)(**************************************************************************************************)*)
(*(**)*)
(*(* Do not use surface here!!! for composite components I am looking for different surfaces *)*)
(*(* It means, just put the component when resonate, it will have different surface numbers... Here default, later redefine for resonate *)*)
(*(**)*)
(*onThePriMirror:={ComponentNumber->priMirrorNumber,SurfaceNumber->priMirrorSurfNumber};*)
(*onTheSecMirror:={ComponentNumber->secMirrorNumber,SurfaceNumber->secMirrorSurfNumber};onTheTerMirror:={ComponentNumber->terMirrorNumber,SurfaceNumber->terMirrorSurfNumber};*)
(*onTheQuartzPlateFron:={ComponentNumber->quartzPlateNumber,SurfaceNumber->quartzPlateSurfNumberFron};*)
(*onTheQuartzPlateBack:={ComponentNumber->quartzPlateNumber,SurfaceNumber->quartzPlateSurfNumberBack};*)
(*onTheFS:={ComponentNumber->focalSurfaceNumber,SurfaceNumber->focalSurfaceSurfNumber};*)
(*onTheBox:={ComponentNumber->boxNumber};*)
(*(**)*)
(*theTrackOrigin:={ComponentNumber->priMirrorNumber,SurfaceNumber->1};*)
(*(**)*)
(*Protect[onThePriMirror,onTheSecMirror,onTheTerMirror,onTheQuartzPlateFron,onTheQuartzPlateBack,onTheFS,onTheBox];*)
(*];*)


(* ::Subsection:: *)
(*LHCb22Upg1*)


(* ::Subsubsection:: *)
(*rich1*)


(* ::Input:: *)
(*If[(whichOptics=="LHCb22Upg1")&&(iRICH==1),*)
(*Print@checkNewCreatedSymbols[];*)
(*If[opticsVersion=="Ale",*)
(**)
(*loadMyFile["optics-def-LHCb22Upg1-rich1.wl"];*)
(*];*)
(*Print@checkNewCreatedSymbols[];*)
(*];*)


(* ::Subsubsection:: *)
(*rich2*)


(* ::Input:: *)
(*If[(whichOptics=="LHCb22Upg1")&&(iRICH==2),*)
(*Print@checkNewCreatedSymbols[];*)
(*If[opticsVersion=="Ale",*)
(**)
(*loadMyFile["optics-def-LHCb22Upg1-rich2.wl"];*)
(*];*)
(*Print@checkNewCreatedSymbols[];*)
(*];*)


(* ::Subsection:: *)
(*FTDR optics*)


(* ::Subsubsection:: *)
(*rich1- missing*)


(* ::Input:: *)
(*If[(whichOptics=="LHCb35Upg2FTDR")&&(iRICH==1),*)
(*Print@checkNewCreatedSymbols[];*)
(*If[opticsVersion=="Eli",*)
(**)
(*loadMyFile["optics-def-LHCb35Upg2FTDR-rich1.wl"];*)
(*];*)
(*Print@checkNewCreatedSymbols[];*)
(*];*)


(* ::Subsubsection:: *)
(*rich2*)


(* ::Input:: *)
(*If[(whichOptics=="LHCb35Upg2FTDR")&&(iRICH==2),*)
(*Print@checkNewCreatedSymbols[];*)
(*If[opticsVersion=="Eli",*)
(**)
(*loadMyFile["optics-def-LHCb35Upg2FTDR-rich2.wl"];*)
(*];*)
(*Print@checkNewCreatedSymbols[];*)
(*];*)


(* ::Section:: *)
(*SPLIT optics*)


(* ::Subsection:: *)
(*INIT*)


(* ::Input:: *)
(*If[(whichOptics=="LHCb35Upg2Split")*)
(*,*)
(*Unprotect[onThePriMirrorL,onThePriMirrorH,onTheSecMirrorL,onTheSecMirrorH,onTheTerMirrorL,onTheTerMirrorH,onTheQuartzPlateFronL,onTheQuartzPlateBackL,onTheQuartzPlateFronH,onTheQuartzPlateBackH,onTheFSL,onTheFSH,onTheBox];*)
(*(**)*)
(*onThePriMirrorL={ComponentNumber->1,SurfaceNumber->1};*)
(*onThePriMirrorH={ComponentNumber->2,SurfaceNumber->1};*)
(*onTheSecMirrorL={ComponentNumber->3,SurfaceNumber->1};*)
(*onTheSecMirrorH={ComponentNumber->4,SurfaceNumber->1};*)
(*onTheFSL={ComponentNumber->5,SurfaceNumber->1};*)
(*onTheFSH={ComponentNumber->6,SurfaceNumber->1};*)
(*onTheBox={ComponentNumber->7};*)
(*(**)*)
(*Protect[onThePriMirrorL,onThePriMirrorH,onTheSecMirrorL,onTheSecMirrorH,onTheTerMirrorL,onTheTerMirrorH,onTheQuartzPlateFronL,onTheQuartzPlateBackL,onTheQuartzPlateFronH,onTheQuartzPlateBackH,onTheFSL,onTheFSH,onTheBox];*)
(*(**)*)
(*];*)


(* ::Subsection:: *)
(*rich1*)


(* ::Input:: *)
(*If[((whichOptics=="LHCb35Upg2Split")&&(iRICH==1)),*)
(*Print@checkNewCreatedSymbols[];*)
(*If[opticsVersion=="Ale",*)
(*Print["Ale"];*)
(*loadMyFile["optics-def-LHCb35Upg2Split-rich1.wl"];*)
(*Print@checkNewCreatedSymbols[];*)
(*];*)
(*If[opticsVersion=="Eli",*)
(*Print["Eli"];*)
(*loadMyFile["optics-def-LHCb35Upg2Split-rich1_E-v3-11-9.wl"];*)
(*Print@checkNewCreatedSymbols[];*)
(*];*)
(*If[opticsVersion=="butterfly",*)
(*Print["butterfly"];*)
(*loadMyFile["optics-def-LHCb35Upg2Split-rich1-butterfly.wl"];*)
(*];*)
(*];*)


(* ::Subsection:: *)
(*rich2*)


(* ::Input:: *)
(*If[((whichOptics=="LHCb35Upg2Split")&&(iRICH==2)),*)
(*Print@checkNewCreatedSymbols[];*)
(*If[opticsVersion=="Ale",*)
(*loadMyFile["optics-def-LHCb35Upg2Split-rich2.wl"];*)
(*Print@checkNewCreatedSymbols[];*)
(*];*)
(*If[opticsVersion=="Eli",*)
(*loadMyFile["optics-def-LHCb35Upg2Split-rich2_E-v8-09-1.wl"];*)
(*Print@checkNewCreatedSymbols[];*)
(*];*)
(*];*)


(* ::Input:: *)
(*If[((whichOptics=="LHCb35Upg2Split")&&(iRICH==2)),*)
(*Print@checkNewCreatedSymbols[];*)
(*If[opticsVersion=="Ale",*)
(**)
(*loadMyFile["optics-def-LHCb35Upg2Split-rich2.wl"];*)
(*Print@checkNewCreatedSymbols[];*)
(*];*)
(*If[opticsVersion=="Eli",*)
(*loadMyFile["optics-def-LHCb35Upg2Split-rich2_E-v8-09-1.wl"];*)
(*Print@checkNewCreatedSymbols[];*)
(*];*)
(*];*)


(* ::Section:: *)
(*full tests test - non evaluatable by default*)


(* ::Input:: *)
(*Unprotect[debugPrintEnabledFlag];*)
(*debugPrintEnabledFlag=True;*)
(*If[debugPrintEnabledFlag==True,Print@checkNewCreatedSymbols[];];*)
(*Unprotect[iRICH,whichOptics,opticsVersion,tagString,debugPrintEnabledFlag];*)
(*allAllUsedVariables={};*)
(*iRICH=1;*)
(*opticsVersion="Ale";*)
(*(*If[debugPrintEnabledFlag==True,AppendTo[allAllUsedVariables,*)checkNewCreatedSymbols[](*];];*)*)
(*whichOptics="LHCb22Upg1";*)
(*loadMyFile["optics-def-LHCb22Upg1-rich1.wl"];exportOpticalSystemDefVars[];*)
(*opticsVersion="Eli";*)
(*(*If[debugPrintEnabledFlag==True,AppendTo[allAllUsedVariables,*)checkNewCreatedSymbols[](*];];*)*)
(*whichOptics="LHCb35Upg2FTDR";*)
(*loadMyFile["optics-def-LHCb35Upg2FTDR-rich1.wl"];exportOpticalSystemDefVars[];*)
(*opticsVersion="Ale";*)
(*(*If[debugPrintEnabledFlag==True,AppendTo[allAllUsedVariables,*)checkNewCreatedSymbols[](*];];*)*)
(*whichOptics="LHCb35Upg2Split";*)
(*loadMyFile["optics-def-LHCb35Upg2Split-rich1.wl"];exportOpticalSystemDefVars[];*)
(*opticsVersion="Eli";*)
(*(*If[debugPrintEnabledFlag==True,AppendTo[allAllUsedVariables,*)checkNewCreatedSymbols[](*];];*)*)
(*loadMyFile["optics-def-LHCb35Upg2Split-rich1_E-v3-11-8.wl"];exportOpticalSystemDefVars[];*)
(*iRICH=2;*)
(*opticsVersion="Ale";*)
(*(*If[debugPrintEnabledFlag==True,AppendTo[allAllUsedVariables,*)checkNewCreatedSymbols[](*];];*)*)
(*whichOptics="LHCb22Upg1";*)
(*loadMyFile["optics-def-LHCb22Upg1-rich2.wl"];exportOpticalSystemDefVars[];*)
(*opticsVersion="Eli";*)
(*(*If[debugPrintEnabledFlag==True,AppendTo[allAllUsedVariables,*)checkNewCreatedSymbols[](*];];*)*)
(*whichOptics="LHCb35Upg2FTDR";*)
(*loadMyFile["optics-def-LHCb35Upg2FTDR-rich2.wl"];exportOpticalSystemDefVars[];*)
(*opticsVersion="Ale";*)
(*(*If[debugPrintEnabledFlag==True,AppendTo[allAllUsedVariables,*)checkNewCreatedSymbols[](*];];*)*)
(*whichOptics="LHCb35Upg2Split";*)
(*loadMyFile["optics-def-LHCb35Upg2Split-rich2.wl"];exportOpticalSystemDefVars[];*)
(*opticsVersion="Eli";*)
(*loadMyFile["optics-def-LHCb35Upg2Split-rich2_E-v8-09-1.wl"];*)
(*checkNewCreatedSymbols[];*)
(*exportOpticalSystemDefVars[];*)
(*opticsVersion="";*)


(* ::Subsubtitle:: *)
(*LIGHT *)


(* ::Section:: *)
(*INIT*)


(* ::Input:: *)
(*(*********************************************************************************************************************)*)
(*(* 25-(250/300H) mrad; 15-(100/120H) mrad; *)*)
(*(*********************************************************************************************************************)*)


(* ::Input:: *)
(*(*********************************************************************************************************************)*)
(*(* SOURCE *)*)
(*(*********************************************************************************************************************)*)
(*(**)*)
(*Unprotect[listOfWavLenSim,listOfThetaCSim];*)
(*Clear[listOfWavLenSim,listOfThetaCSim];*)
(**)
(*trkAE[w_]:=Round[1000*w];*)
(**)
(*defaultWavLen=0.333333;*)
(*(* Random *)*)
(*(*listOfWavLenSim:=waveln[generatePhotonEnergy[numRandomPhotons]];*)*)
(*(* fixed given wavelengths *)*)
(*(*listOfWavLenSim=N@{300,349,418,523,700};*)*)
(*(*listOfWavLenSim=N@{301,theWavLen,699};*)*)
(*listOfWavLenSim=Sort@Round[*)
(*Join[{First@listOfEqualPureEmissionYieldWavLenSlices},{Last@listOfEqualPureEmissionYieldWavLenSlices},MovingAverage[listOfEqualPureEmissionYieldWavLenSlices,2]]*)
(*,0.1];*)
(*listOfWavLenSim=listOfWavLenSim;(*Drop[Drop[listOfWavLenSim,+1],-1];*)*)
(*listOfThetaCSim=Round[tC[1,\[Epsilon][listOfWavLenSim]],0.1];(*chr angle for beta=1*)*)
(**)
(*printD@numQuantiles;*)
(*printD@Length@listOfWavLenSim;*)
(*printD@listOfWavLenSim;*)
(*printD@nf@theRefrIndex[\[Lambda]];*)
(*printD@listOfThetaCSim; *)
(*(**)*)
(*Protect[listOfWavLenSim,listOfThetaCSim];*)
(*(**)*)
(*(*predefined z steps equal for all particle tracks to be used with chrPhoXYAtZ*)*)
(*zFrstEmission:=zMin;(*==zBoxMin as of now...*)(* =985mm for rich1 || ==9450 for rich2 *)(*data from 2016 EDR*)*)
(*zLastEmission:=zFrstCentralEdgePrimaryMirror;(* refined by some of the light source codes.... *)*)
(*z1:=N[zFrstEmission];*)
(*z2:=N[zFrstEmission+(1/4)*(zLastEmission-zFrstEmission)];*)
(*z3:=N[zFrstEmission+(2/4)*(zLastEmission-zFrstEmission)];*)
(*z4:=N[zFrstEmission+(3/4)*(zLastEmission-zFrstEmission)];*)
(*z5:=N[zLastEmission];*)
(*d1:=N[(maxThrdDim-minThrdDim)/numStepsThrdDim];*)
(*d2:=N[(maxTrnsvrs-minTrnsvrs)/numStepsTrnsvrs];*)
(*(**)*)
(*allREnd={};*)
(*trackAngles={};*)
(*trackImprintOnTheFS={};*)
(*trackMidPath={};*)
(*trackPathLength={};*)
(*allTracks={};*)


(* ::Section:: *)
(*SINGLE PARTICLE CHERENKOV EMISSION*)


(* ::Input:: *)
(*(*FIX 2026-12-17: every track has its own id (before, all had the default 1234567890 and the analysis saw one track): the last argument 0 makes CherenkovPhotonsXYTrack encode the id from the track angles; the encodeTrackId[...,333] that was the third argument of Map (misplaced bracket) is now the id of its track; the 3 tracks at -dTheta3 are commented out (owner's choice): encodeTrackId takes angles from 0 to 1000 mrad only*)*)
(*(*********************************************************************************************************************)*)
(*(* Realistic SINGLE track *)*)
(*(*********************************************************************************************************************)*)
(**)
(*If[sourceType=="chr"&&detectorFamily=="LHCb",*)
(*(* Many single probe tracks *)*)
(*Clear[mySource];*)
(*(**)*)
(*(*numbers of photons*)*)
(*numPhoAlongTrack=3;*)
(*numPhoInAzimuth=8;(*2026-12-18: 3 and 8 (2026-12-17: 5 and 12; before: 3 and 4). doRingFits fits an ellipse only to rings with at least 5 azimuth directions. The ray-trace time (AnalyzeSystem) grows about as the square of the total number of rays in the trace: 12 tracks x 7 wavelengths x 5 x 12 = 5040 rays took hours; 3 x 8 gives 2016 rays*)*)
(*numRandomPhotons=3;*)
(*numRandRings=13;*)
(*(**)*)
(*(*various geometrical paramenters for the rays*)*)
(*twistDegree=0;(*twist in Degrees!!!*)*)
(*(**)*)
(*If[iRICH==1,*)
(*plRangeTrackAngles={{-.300,+.300},{-.300,+.300}};*)
(*maxAccLong:=maxAccR1Ver;*)
(*maxAccLongSplit:=maxAccR1VerSplit;*)
(*maxAccLate:=maxAccR1Hor;*)
(*dThetaTEdgeSplit=0.100;*)
(*dThetaTCenL:=(5/10)*dThetaT;*)
(*dThetaTCenH:=dThetaTCenL+0.050;*)
(*minDThetaT=0.025; *)
(*numStepT=2;*)
(*numStep3=2;*)
(*dThetaT=0.250; (* >0 *)(*T:=vertical*)*)
(*dTheta3=0.300 (* +/- 0 *)*)
(*];*)
(*If[iRICH==2,(* for rich2 thetaY is transverse *)*)
(*plRangeTrackAngles={{-.120,+.120},{-.120,+.120}};*)
(*maxAccLong:=maxAccR2Hor;*)
(*maxAccLongSplit:=maxAccR2HorSplit;*)
(*maxAccLate:=maxAccR2Ver;*)
(*dThetaTEdgeSplit=0.050;*)
(*dThetaTCenL:=(5/10)*dThetaT;*)
(*dThetaTCenH:=dThetaTCenL+0.050;*)
(*minDThetaT=0.025; *)
(*numStepT=2;*)
(*numStep3=2;*)
(*dThetaT=0.120; (* >0 *)(*T:=horizontal*)*)
(*dTheta3=0.100 (* +/- 0 *)*)
(*];*)
(*(**)*)
(*(*trackAngles={{0.2,0.2}};*)*)
(*(*trackAngles=DeleteDuplicates@Round[Transpose[{RandomReal[{(*0.030,0.038*) 0.02,0.06},numRandRings],RandomReal[{0.0,+0.099},numRandRings]}],0.001];*)
(*Print@Graphics[{PointSize[Large],Point/@trackAngles},PlotRange->All,AspectRatio->Automatic];*)*)
(*(**)*)
(*thisChrAngle=chrnkvAngle[1.,99999.,400.];*)
(*(**)*)
(*(*********************************************************************************************************************)*)
(*(*mySource=mySourceTestSplitReco;*)*)
(*(*mySource=mySourceScanTest;*)*)
(*mySource=mySourceScanPDA;*)
(*(*********************************************************************************************************************)*)
(*(**)*)
(*(*mySourceTestSplitReco=CherenkovPhotonsXYTrack[thisChrAngle/Degree,numPhoAlongTrack,numPhoInAzimuth,#[[1]],#[[2]],0,1,twistDegree,0.333,0]&/@trackAngles;*)*)
(*(**)*)
(*mySourceScanPDA={*)
(*(*Map[CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,#]/Degree,numPhoAlongTrack,numPhoInAzimuth,0.0*dThetaT,-dTheta3,0,1,twistDegree,#/1000]&,listOfWavLenSim],*)*)
(*Map[CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,#]/Degree,numPhoAlongTrack,numPhoInAzimuth,0.0*dThetaT,1*0          ,0,1,twistDegree,#/1000,0]&,listOfWavLenSim],*)
(*Map[CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,#]/Degree,numPhoAlongTrack,numPhoInAzimuth,0.0*dThetaT,+dTheta3,0,1,twistDegree,#/1000,0]&,listOfWavLenSim],*)
(*(*Map[CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,#]/Degree,numPhoAlongTrack,numPhoInAzimuth,0.5*dThetaT,-dTheta3,0,1,twistDegree,#/1000]&,listOfWavLenSim],*)*)
(*Map[CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,#]/Degree,numPhoAlongTrack,numPhoInAzimuth,0.5*dThetaT,1*0          ,0,1,twistDegree,#/1000,0]&,listOfWavLenSim],*)
(**)
(**)
(*Map[CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,#]/Degree,numPhoAlongTrack,numPhoInAzimuth,0.30*dThetaT,+dTheta3*0.1,0,1,twistDegree,#/1000,0]&,listOfWavLenSim],*)
(*Map[CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,#]/Degree,numPhoAlongTrack,numPhoInAzimuth,0.40*dThetaT,+dTheta3*0.2,0,1,twistDegree,#/1000,0]&,listOfWavLenSim],*)
(*Map[CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,#]/Degree,numPhoAlongTrack,numPhoInAzimuth,0.50*dThetaT,+dTheta3*0.3,0,1,twistDegree,#/1000,0]&,listOfWavLenSim],*)
(*Map[CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,#]/Degree,numPhoAlongTrack,numPhoInAzimuth,0.50*dThetaT,+dTheta3*0.5,0,1,twistDegree,#/1000,encodeTrackId[trkAE[0.50*dThetaT],trkAE[+dTheta3*0.5],333]]&,listOfWavLenSim*)
(*]*)
(*,*)
(*Map[CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,#]/Degree,numPhoAlongTrack,numPhoInAzimuth,0.70*dThetaT,+dTheta3*0.5,0,1,twistDegree,#/1000,0]&,listOfWavLenSim]*)
(*,*)
(*Map[CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,#]/Degree,numPhoAlongTrack,numPhoInAzimuth,0.80*dThetaT,+dTheta3*0.6,0,1,twistDegree,#/1000,0]&,listOfWavLenSim]*)
(*,*)
(*Map[CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,#]/Degree,numPhoAlongTrack,numPhoInAzimuth,0.90*dThetaT,+dTheta3*0.7,0,1,twistDegree,#/1000,0]&,listOfWavLenSim]*)
(**)
(*,*)
(*(*Map[CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,#]/Degree,numPhoAlongTrack,numPhoInAzimuth,1.0*dThetaT,-dTheta3,0,1,twistDegree,#/1000]&,listOfWavLenSim],*)*)
(*Map[CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,#]/Degree,numPhoAlongTrack,numPhoInAzimuth,1.0*dThetaT,1*0          ,0,1,twistDegree,#/1000,0]&,listOfWavLenSim],*)
(*Map[CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,#]/Degree,numPhoAlongTrack,numPhoInAzimuth,1.0*dThetaT,+dTheta3,0,1,twistDegree,#/1000,0]&,listOfWavLenSim]*)
(*};*)
(*(*********************************************************************************************************************)*)
(*(*********************************************************************************************************************)*)
(*(*ConeOfRays[{0.21/Degree,35}/3, NumberOfRays->199, MonteCarlo -> False,BirthPoint->{0,0,0}]*)*)
(*(*********************************************************************************************************************)*)
(*(*********************************************************************************************************************)*)
(*(*GridOfRays[{1000,1000},NumberOfRays\[Rule]15,BirthPoint->{0,0,0}]*)*)
(*(*********************************************************************************************************************)*)
(*(*********************************************************************************************************************)*)
(**)
(*(**)*)
(*(*Print@mySource;*)*)
(*opticalSystemLHCbRICHChr={mySource,myOptics,myBoundary};*)
(*opticalSystemLHCbRICH=opticalSystemLHCbRICHChr;*)
(*opticalSystemLHCbRICHL={mySource,myOpticsL,myBoundary};*)
(*opticalSystemLHCbRICHH={mySource,myOpticsH,myBoundary};*)
(*];*)


(* ::Section:: *)
(*PARTICLE GUNS - several types*)


(* ::Input:: *)
(*(*FIX 2026-12-19: Position[list,_?crit,{1},Heads->False] instead of ResourceFunction[SelectPositions][list,crit], the same positions; the resource function is loaded from the Wolfram Function Repository over the network, and once stalled for 14 min (owner's request)*)*)
(*(*********************************************************************************************************************)(* Particle GUNs *)*)
(*(*********************************************************************************************************************)*)
(*(*track image // always use the same number of azimuth photons in the same track or groupbyazimuth will not work*)*)
(*(*********************************************************************************************************************)*)
(**)
(*If[sourceType=="gun",*)
(*Clear[mySource,*)
(*mySourceFakeTheBeamLine,*)
(*mySourceRadPathLengthScan,*)
(*mySourceFocusSpread,*)
(*mySourceChromFocusSpread*)
(*];*)
(*(**)*)
(*printD@listOfWavLenSim;*)
(*minWavLenSim=Round[Min[listOfWavLenSim]/1000,0.001];*)
(*medWavLenSim=Round[Median[listOfWavLenSim]/1000,0.001];*)
(*maxWavLenSim=Round[Max[listOfWavLenSim]/1000,0.001];*)
(*printD@listOfThetaCSim;*)
(*printD[nf3@{minWavLenSim,medWavLenSim,maxWavLenSim}];*)
(*minThetaCSim=Round[Min[listOfThetaCSim]/1000/Degree,0.001];*)
(*medThetaCSim=Round[Median[listOfThetaCSim]/1000/Degree,0.001];*)
(*maxThetaCSim=Round[Max[listOfThetaCSim]/1000/Degree,0.001];*)
(*printD[nf3@{minThetaCSim,medThetaCSim,maxThetaCSim}];*)
(*(**)*)
(*(*********************************************************************************************************************)*)
(*(* acceptance *)*)
(*(*********************************************************************************************************************)*)
(*(* Maximum acceptance for both in the REAL earth horizontal, due to magnetic field sweep *)
(*but what the hell care for rich1 whose integrated magnetic field is about zero???*)*)
(*(*********************************************************************************************************************)*)
(*If[iRICH==1,(* ??? use max XY acceptance, most elab work selecting in acceptance *)*)
(**)
(*minAcc=0.020;(*minAcc=0.025;*)(*force a fake approximate common value*)*)
(**)
(*numStepsThrdDim=2;*)
(*minThrdDim=0;*)
(*maxThrdDim=.300;(* real HOR -> X(LHCb) // orthogonal to direction of the two halves of the RICH === thrdDim *)*)
(**)
(*numStepsTrnsvrs=2;*)
(*minTrnsvrs=0;*)
(*maxTrnsvrs=.250;*)
(*(* real VER -> Y(LHCb) // along the direction of the two halves of the RICH === trnsvrs *)*)
(**)
(*theThetaBaseThrdDim=Table[k,{k,0,1000*maxThrdDim,1000*maxThrdDim/numStepsThrdDim}];(*HOR//graphics=OK*)*)
(**)
(*theThetaBaseTrnsvrs=Table[k,{k,0,1000*maxTrnsvrs,1000*maxTrnsvrs/numStepsTrnsvrs}];*)
(*(*VER//graphics=OK*)*)
(**)
(*];*)
(*If[iRICH==2,(* ??? use max XY acceptance, most elab work selecting in acceptance *)*)
(**)
(*minAcc=0.020;(*minAcc=0.015;*)(*force a fake approximate common RICH1/RICH2 value*)*)
(**)
(*numStepsThrdDim=5;*)
(*minThrdDim=0;*)
(*maxThrdDim=.100;(* real VER -> Y(LHCb) // orthogonal to direction of the two halves of the RICH === thrdDim *)*)
(**)
(*numStepsTrnsvrs=5;*)
(*minTrnsvrs=0;*)
(*maxTrnsvrs=.120;(* real HOR -> X(LHCb) // along the direction of the two halves of the RICH === trnsvrs *)*)
(**)
(*theThetaBaseThrdDim=Table[k,{k,0,1000*maxThrdDim,1000*maxThrdDim/numStepsThrdDim}];(*check  HOR//graphics=OK*)*)
(**)
(*theThetaBaseTrnsvrs=Table[k,{k,0,1000*maxTrnsvrs,1000*maxTrnsvrs/numStepsTrnsvrs}];*)
(*(*check VER//graphics=OK*)*)
(**)
(*];*)
(**)
(*printD@z1;printD@z2;printD@z3;printD@z4;printD@z5;printD@d1;printD@d2;*)
(*(**)*)
(*(*********************************************************************************************************************)*)
(*(* MANAGE AND DISPLAY PARTICLE GUN TRACK DIRECTIONS *)*)
(*(*********************************************************************************************************************)*)
(*(*X<->Y swapped between the two riches???? CHECK*)*)
(*(**)
(*theThetas:=(* +0.001/1000: To fake ConeOfRays to use 3D directions also for directions aligend with coordinate planes *)*)
(*Flatten[Table[({i1,i2}/1000)+0.001/1000,{i1,minThrdDim,maxThrdDim,d1},{i2,minTrnsvrs,maxTrnsvrs,d2}],1];*)
(**)*)
(*theThetas:=N@Flatten[Outer[{#1,#2}&,theThetaBaseThrdDim/1000,theThetaBaseTrnsvrs/1000],1];*)
(*printD@TableForm@nf3@theThetas;*)
(*printD@Dimensions[theThetas];*)
(*printD@Sort@Map[Norm,N@theThetas];*)
(*Print@ListPlot[Sort@Map[Norm,N@theThetas],Filling->Axis,Mesh->All,Joined->True];*)
(*tmp1=Position[theThetas,_?(((Norm[#]<(minAcc+1/1000))||(#[[1]]>maxThrdDim)||(#[[2]]>maxTrnsvrs))&),{1},Heads->False];*)
(*Print[" Selected Positions TO DELETE ",tmp1];*)
(*theThetas=N[Delete[theThetas,tmp1]];*)
(*theThetas=Sort[Sort[theThetas,(#1[[2]]>#2[[2]])&],(#1[[1]]<#2[[1]])&];*)
(*printD@TableForm@nf3@theThetas;*)
(*plot=Graphics[{PointSize[0.06],Red,Point[(*swapTheXYCoords/@*)theThetas]},*)
(*(*AxesLabel->{" ThrdDim/Ortho == {HOR if RICH1}||{VER if RICH2}","Trnsvers/Along"},*)*)
(*PlotLabel->*)
(*" Grid of track angles (mrad) \n ascissa: ThrdDim/Ortho == {HOR if RICH1}||{VER if RICH2} \n ordinate: Trnsvers/Along ",*)
(*Epilog->{},*)
(*AspectRatio->Automatic,*)
(*PlotRange->{{0,maxThrdDim},{0,maxTrnsvrs}}*)
(*];*)
(*Print@plot;*)
(*exportGraphicsToPDF[plot,"gridOfTracks","-optics-",tagString,True,$dirOut];*)
(*(**)*)
(*(*********************************************************************************************************************)*)
(*(* GENERAL SETTINGS *)*)
(*(*********************************************************************************************************************)*)
(*numPhoAlongTrack=3;*)
(*(*change name: numPhoInAzimuth->numBunchesOfPhoInAzimuth*)*)
(*numPhoInAzimuth=24;(*always use the same number in the same track or groupbyazimuth will not work*)*)
(*azimuthAngleTwist=N[(1.5\[Pi]/2)/Degree];*)
(*(**)*)
(*(*********************************************************************************************************************)*)
(*(**)*)
(*mySourceFakeTheBeamLine:={*)
(*(*always appende to the end*)*)
(*(*Use srcNum=wl=999: it is not a real photon and wl is only relevant for the quartz*)*)
(*chrPhoXYAtZ[N[minAcc/Degree],0,0,zFrstEmission,numPhoInAzimuth,0,1,0,999./1000,encodeTrackId[0,0,999]],*)
(*chrPhoXYAtZ[N[minAcc/Degree],0,0,zLastEmission,numPhoInAzimuth,0,1,0,999./1000,encodeTrackId[0,0,999]]*)
(*};*)
(*(**)*)
(*(*********************************************************************************************************************)*)
(*(**)*)
(*mySourceRadPathLengthScan:=Table[{*)
(*CherenkovPhotonsXYTrack[medThetaCSim,1,1,*)
(*theThetas[[j]][[2]],*)
(*theThetas[[j]][[1]],*)
(*0,1,*)
(*RandomReal[{0,360}],(*just randomize the single azimuth, not critical*)*)
(*medWavLenSim,*)
(*encodeTrackId[*)
(*trkAE[theThetas[[j]][[2]]],*)
(*trkAE[theThetas[[j]][[1]]],*)
(*0]*)
(*]}*)
(*,{j,1,Length@theThetas}];*)
(*(**)*)
(*(*********************************************************************************************************************)*)
(*(**)*)
(*mySourceFocusSpread:={*)
(*(*********************************************************************************************************************)*)
(*(*OK*)(*SCAN WITH PREFIXED ZETA EMISSIONS calculated on the real track path *)*)
(*(*********************************************************************************************************************)*)
(*Table[{*)
(*CherenkovPhotonsXYTrack[medThetaCSim,numPhoAlongTrack,numPhoInAzimuth,*)
(*theThetas[[j]][[2]],*)
(*theThetas[[j]][[1]],*)
(*0,1,*)
(*0,*)
(*medWavLenSim,*)
(*encodeTrackId[*)
(*trkAE[theThetas[[j]][[2]]],*)
(*trkAE[theThetas[[j]][[1]]],*)
(*0]*)
(*]}*)
(*,{j,1,Length@theThetas}]*)
(*};*)
(*(**)*)
(*(*********************************************************************************************************************)*)
(*(**)*)
(*mySourceChromFocusSpread:={*)
(*(*********************************************************************************************************************)*)
(*(*OK*)(*SCAN WITH PREFIXED ZETA EMISSIONS*)*)
(*(*********************************************************************************************************************)*)
(*Table[{*)
(*chrPhoXYAtZ[maxThetaCSim,theThetas[[j]][[1]],theThetas[[j]][[2]],z1,numPhoInAzimuth,0,1,0,+0.001+maxWavLenSim,encodeTrackId[trkAE[theThetas[[j]][[1]]],trkAE[theThetas[[j]][[2]]],1]],*)
(*chrPhoXYAtZ[medThetaCSim,theThetas[[j]][[1]],theThetas[[j]][[2]],z1,numPhoInAzimuth,0,1,0,+0.001+medWavLenSim,encodeTrackId[trkAE[theThetas[[j]][[1]]],trkAE[theThetas[[j]][[2]]],2]],*)
(*chrPhoXYAtZ[minThetaCSim,theThetas[[j]][[1]],theThetas[[j]][[2]],z1,numPhoInAzimuth,0,1,0,+0.001+minWavLenSim,*)
(*encodeTrackId[trkAE[theThetas[[j]][[1]]],trkAE[theThetas[[j]][[2]]],3]],*)
(*chrPhoXYAtZ[maxThetaCSim,theThetas[[j]][[1]],theThetas[[j]][[2]],z2,numPhoInAzimuth,0,1,0,+0.002+maxWavLenSim,encodeTrackId[trkAE[theThetas[[j]][[1]]],trkAE[theThetas[[j]][[2]]],1]],*)
(*chrPhoXYAtZ[medThetaCSim,theThetas[[j]][[1]],theThetas[[j]][[2]],z2,numPhoInAzimuth,0,1,0,+0.002+medWavLenSim,encodeTrackId[trkAE[theThetas[[j]][[1]]],trkAE[theThetas[[j]][[2]]],2]],*)
(*chrPhoXYAtZ[minThetaCSim,theThetas[[j]][[1]],theThetas[[j]][[2]],z2,numPhoInAzimuth,0,1,0,+0.002+minWavLenSim,*)
(*encodeTrackId[trkAE[theThetas[[j]][[1]]],trkAE[theThetas[[j]][[2]]],3]],*)
(*chrPhoXYAtZ[maxThetaCSim,theThetas[[j]][[1]],theThetas[[j]][[2]],z3,numPhoInAzimuth,0,1,0,+0.003+maxWavLenSim,encodeTrackId[trkAE[theThetas[[j]][[1]]],trkAE[theThetas[[j]][[2]]],1]],*)
(*chrPhoXYAtZ[medThetaCSim,theThetas[[j]][[1]],theThetas[[j]][[2]],z3,numPhoInAzimuth,0,1,0,+0.003+medWavLenSim,encodeTrackId[trkAE[theThetas[[j]][[1]]],trkAE[theThetas[[j]][[2]]],2]],*)
(*chrPhoXYAtZ[minThetaCSim,theThetas[[j]][[1]],theThetas[[j]][[2]],z3,numPhoInAzimuth,0,1,0,+0.003+minWavLenSim,*)
(*encodeTrackId[trkAE[theThetas[[j]][[1]]],trkAE[theThetas[[j]][[2]]],3]],*)
(*chrPhoXYAtZ[maxThetaCSim,theThetas[[j]][[1]],theThetas[[j]][[2]],z4,numPhoInAzimuth,0,1,0,+0.004+maxWavLenSim,encodeTrackId[trkAE[theThetas[[j]][[1]]],trkAE[theThetas[[j]][[2]]],1]],*)
(*chrPhoXYAtZ[medThetaCSim,theThetas[[j]][[1]],theThetas[[j]][[2]],z4,numPhoInAzimuth,0,1,0,+0.004+medWavLenSim,encodeTrackId[trkAE[theThetas[[j]][[1]]],trkAE[theThetas[[j]][[2]]],2]],*)
(*chrPhoXYAtZ[minThetaCSim,theThetas[[j]][[1]],theThetas[[j]][[2]],z4,numPhoInAzimuth,0,1,0,+0.004+minWavLenSim,*)
(*encodeTrackId[trkAE[theThetas[[j]][[1]]],trkAE[theThetas[[j]][[2]]],3]],*)
(*chrPhoXYAtZ[maxThetaCSim,theThetas[[j]][[1]],theThetas[[j]][[2]],z5,numPhoInAzimuth,0,1,0,+0.005+maxWavLenSim,encodeTrackId[trkAE[theThetas[[j]][[1]]],trkAE[theThetas[[j]][[2]]],1]],*)
(*chrPhoXYAtZ[medThetaCSim,theThetas[[j]][[1]],theThetas[[j]][[2]],z5,numPhoInAzimuth,0,1,0,+0.005+medWavLenSim,encodeTrackId[trkAE[theThetas[[j]][[1]]],trkAE[theThetas[[j]][[2]]],2]],*)
(*chrPhoXYAtZ[minThetaCSim,theThetas[[j]][[1]],theThetas[[j]][[2]],z5,numPhoInAzimuth,0,1,0,+0.005+minWavLenSim,encodeTrackId[trkAE[theThetas[[j]][[1]]],trkAE[theThetas[[j]][[2]]],3]]*)
(*}*)
(*,{j,1,Length@theThetas}]*)
(*};*)
(*(*********************************************************************************************************************)(*(*OK*)(*TEST*)(*********************************************************************************************************************)*)
(*CherenkovPhotonsXYTrack[0.029/Degree,numPhoAlongTrack,numPhoInAzimuth,0.025,0.025,0,1,azimuthAngleTwist],*)
(*CherenkovPhotonsXYTrack[0.030/Degree,numPhoAlongTrack,numPhoInAzimuth,0.025,0.025,0,1,azimuthAngleTwist],*)
(*CherenkovPhotonsXYTrack[0.031/Degree,numPhoAlongTrack,numPhoInAzimuth,0.025,0.025,0,1,azimuthAngleTwist],*)
(*CherenkovPhotonsXYTrack[0.029/Degree,numPhoAlongTrack,numPhoInAzimuth,0.250,0.250,0,1,azimuthAngleTwist],*)
(*CherenkovPhotonsXYTrack[0.030/Degree,numPhoAlongTrack,numPhoInAzimuth,0.250,0.250,0,1,azimuthAngleTwist],*)
(**)*)
(*(*********************************************************************************************************************)(*(*OK*)(*TEST*)(*********************************************************************************************************************)*)
(*CherenkovPhotonsXYTrack[0.052/Degree,numPhoAlongTrack,numPhoInAzimuth,0.025,0.025,0,1,azimuthAngleTwist,defaultWavLen,encodeTrackId[trkAE[0.025],trkAE[0.025],333]]*)
(*,*)
(*CherenkovPhotonsXYTrack[0.052/Degree,numPhoAlongTrack,numPhoInAzimuth,0.250,0.250,0,1,azimuthAngleTwist,defaultWavLen,encodeTrackId[trkAE[0.250],trkAE[0.250],333]]*)
(**)*)
(*(*********************************************************************************************************************)*)
(*(*(*OK*)(*FOR CHROMATIC ERROR*)*)
(*(*********************************************************************************************************************)*)
(*Table[*)
(*CherenkovPhotonsXYTrack[*)
(*(listOfThetaCSim[[i]]/1000)/Degree,*)
(*numPhoAlongTrack,numPhoInAzimuth,*)
(*theThetas[[j]][[1]],theThetas[[j]][[2]],*)
(*0,1,azimuthAngleTwist,*)
(*listOfWavLenSim[[i]]/1000,*)
(*encodeTrackId[Round[1000*theThetas[[j]][[1]]],Round[1000*theThetas[[j]][[2]]],2]*)
(*]*)
(*,{i,1,Length@listOfWavLenSim}*)
(*,{j,1,Length@theThetas}*)
(*];*)
(**)*)
(*(**)*)
(*(*********************************************************************************************************************)*)
(*(**)*)
(*(*choose the source*)*)
(*(*mySource=mySourceRadPathLengthScan;*)*)
(*(*numPhoAlongTrack=;*)(*!@#$% MUST BE CHECK CORRECT HERE*)*)
(*(*numPhoInAzimuth=;*)(*!@#$% MUST BE CHECK CORRECT HERE*)*)
(*(*mySource=mySourceRadPathLengthScan;*)*)
(*mySource=mySourceFocusSpread;*)
(*(*AppendTo[mySource,mySourceFakeTheBeamLine];*)*)
(*(**)*)
(*(*********************************************************************************************************************)*)
(*(**)*)
(*(*<<<*)*)
(*(*Print@mySource;*)*)
(*opticalSystemLHCbRICHGun:={mySource,myOptics,myBoundary};*)
(*opticalSystemLHCbRICH:=opticalSystemLHCbRICHGun;*)
(*printD@iRICH;*)
(*printD@listOfWavLenSim;*)
(*printD@Length@listOfWavLenSim;*)
(*printD@N@theThetas;*)
(*printD@Dimensions@mySource;*)
(*printD@Dimensions@Flatten@mySource;*)
(*printD@sourceType;*)
(*Print["\n",nfPad[TableForm@Flatten@N@mySource,6,5]]*)
(*];*)


(* ::Section:: *)
(*LINE SOURCE AS FOR PER RAYLEIGH SCATTERING*)


(* ::Input:: *)
(*(*********************************************************************************************************************)*)
(*(* Line of light near PDA *)*)
(*(* !@#$% MUST ADD NON-PERPENDICULAR EMISSIONS *)*)
(*(*********************************************************************************************************************)*)
(*(*sourceType="line";*)*)
(*If[sourceType=="line",*)
(*Clear[mySource];*)
(*distanceLineFromPD=-50;*)
(*lineDist:=distanceLineFromPD*{Cos[tiltScreenL],Sin[tiltScreenL]}+{zScreenL,xScreenL};*)
(*directionAnglesLineLight=Union[Table[j,{j,0,180,10}],Table[j,{j,190,320,4}],Table[j,{j,330,359,30}]];*)
(*(*mySource=Table[Move[LineOfRays[1000,NumberOfRays->11,MonteCarlo->True],{lineDist[[1]],lineDist[[2]]},i,90],{i,0,360,5}]*)*)
(*(*mySource=Map[Move[LineOfRays[1000,NumberOfRays->11,MonteCarlo->True],{lineDist[[1]],lineDist[[2]]},#1,90]&,directionAnglesLineLight];*)*)
(*lenghtOfLine=1000;*)
(*(*mySource=Move[LineOfRays[1000,NumberOfRays->11,MonteCarlo->True],{lineDist[[1]],lineDist[[2]]},#1,90];*)*)
(*mySourceLine=Map[*)
(*Move[LineOfRays[lenghtOfLine,NumberOfRays->11,MonteCarlo->True],{lineDist[[1]],lineDist[[2]]},#1,90]&*)
(*,directionAnglesLineLight];*)
(*mySource=mySourceLine;*)
(*Print@mySource;*)
(*opticalSystemLHCbRICHLine={mySource,myOptics};*)
(*opticalSystemLHCbRICH:=opticalSystemLHCbRICHLine;*)
(*];*)


(* ::Section:: *)
(*RECTANGULAR GRID*)


(* ::Input:: *)
(*(*********************************************************************************************************************)*)
(*(* Rectangular Grid *)*)
(*(*********************************************************************************************************************)*)
(*If[sourceType=="grd",*)
(*Clear[mySource];*)
(*mySource={*)
(*(*WedgeOfRays[30 , NumberOfRays->30, MonteCarlo -> True,BirthPoint->{0,0,0},TwistAngle->-90]*)*)
(*(*GridOfRays[{1000,1000},NumberOfRays\[Rule]5,BirthPoint->{0,0,0}]*)*)
(*(*Move[Rotate[ConeOfRays[{0.20/Degree,35},NumberOfRays\[Rule]100,BirthPoint->{0,0,0}],0.1],{0,0},8],*)
(*Move[Rotate[ConeOfRays[{0.15/Degree,35},NumberOfRays\[Rule]100,BirthPoint->{0,0,0}],0.1],{0,0},8],*)
(*Move[Rotate[ConeOfRays[{0.10/Degree,35},NumberOfRays\[Rule]100,BirthPoint->{0,0,0}],0.1],{0,0},8],*)*)
(*Move[Rotate[ConeOfRays[{0.05/Degree,35},NumberOfRays->100,BirthPoint->{0,0,0}],0.1],{0,0},8]*)
(*};*)
(*Print@mySource;*)
(*opticalSystemLHCbRICHGrid={mySource,myOptics};*)
(*opticalSystemLHCbRICH:=opticalSystemLHCbRICHGrid;*)
(*];*)
(*(**)*)


(* ::Section:: *)
(*SOURCE - OLD - CORRUPTED - TO CHECK IF SOME SOURCES ARE WORTH COPYING.....*)


(* ::Text:: *)
(*CORRUPTED CELL....................*)
(*(**)
(*,*)
(*Map[*)
(*(* twist in Degrees!!! *)CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,#]/Degree,numPhoAlongTrack,numPhoInAzimuth,1*dThetaTEdgeSplit,0,0,1,twistDegree,#/1000]&,listOfWavLenSim]*)
(*,*)
(*Map[*)
(*(* twist in Degrees!!! *)CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,#]/Degree,numPhoAlongTrack,numPhoInAzimuth,1*dThetaTEdgeSplit,+dTheta3,0,1,twistDegree,#/1000]&,listOfWavLenSim]*)
(**)*)
(*(*<<<*)*)
(*(**)
(*,*)
(*(* large angle *)*)
(*(*********************************************************************************************************************)*)
(*(*>>>*)*)
(*Map[*)
(*(* twist in Degrees!!! *)CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,#]/Degree,numPhoAlongTrack,numPhoInAzimuth,2*dThetaTEdgeSplit,-dTheta3,0,1,twistDegree,#/1000]&,listOfWavLenSim]*)
(*,*)
(*Map[*)
(*(* twist in Degrees!!! *)CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,#]/Degree,numPhoAlongTrack,numPhoInAzimuth,2*dThetaTEdgeSplit,0,0,1,twistDegree,#/1000]&,listOfWavLenSim]*)
(*,*)
(*Map[*)
(*(* twist in Degrees!!! *)CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,#]/Degree,numPhoAlongTrack,numPhoInAzimuth,2*dThetaTEdgeSplit,+dTheta3,0,1,twistDegree,#/1000]&,listOfWavLenSim]*)
(*(*<<<*)*)
(**)*)
(*(* my transverseCoordinate for RICH1-vertical is vertical: range 0-250 mrad; first slot in CherenkovPhotonsXYTrack *)*)
(*(* my thirdDim for RICH1-vertical is horizontal: range 0-300 mrad; second slot in CherenkovPhotonsXYTrack *)*)
(*(**)
(*mySource={*)
(*CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,theWavLen]/Degree,numPhoAlongTrack,numPhoInAzimuth,1.5*dThetaT+1*minDThetaT,0*dTheta3]*)
(*};*)
(**)*)
(*(**)
(*mySource={*)
(*(**)
(*CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,theWavLen]/Degree,numPhoAlongTrack,numPhoInAzimuth,2.5*dThetaT+1*minDThetaT,+1*dTheta3],CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,theWavLen]/Degree,numPhoAlongTrack,numPhoInAzimuth,   0*dThetaT+1*minDThetaT,0*dTheta3],CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,theWavLen]/Degree,numPhoAlongTrack,numPhoInAzimuth,2.5*dThetaT+1*minDThetaT,-1*dTheta3],*)
(*CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,theWavLen]/Degree,numPhoAlongTrack,numPhoInAzimuth,dThetaTCenH,+1*dTheta3],CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,theWavLen]/Degree,numPhoAlongTrack,numPhoInAzimuth,dThetaTCenH, 0*dTheta3],CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,theWavLen]/Degree,numPhoAlongTrack,numPhoInAzimuth,dThetaTCenH,-1*dTheta3],CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,theWavLen]/Degree,numPhoAlongTrack,numPhoInAzimuth,dThetaTCenL,+1*dTheta3],CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,theWavLen]/Degree,numPhoAlongTrack,numPhoInAzimuth,dThetaTCenL, 0*dTheta3],CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,theWavLen]/Degree,numPhoAlongTrack,numPhoInAzimuth,dThetaTCenL,-1*dTheta3],*)
(*CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,theWavLen]/Degree,numPhoAlongTrack,numPhoInAzimuth,0*dThetaT+1*minDThetaT,+1*dTheta3],CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,theWavLen]/Degree,numPhoAlongTrack,numPhoInAzimuth,0*dThetaT+1*minDThetaT, 0*dTheta3],CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,theWavLen]/Degree,numPhoAlongTrack,numPhoInAzimuth,0*dThetaT+1*minDThetaT,-1*dTheta3],*)
(*CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,theWavLen]/Degree,numPhoAlongTrack,numPhoInAzimuth,0,0]*)
(**)*)
(*};*)
(**)*)
(*(**)
(*(*********************************************************************************************************************)*)
(*(* set of single tracks *)*)
(*(*********************************************************************************************************************)*)
(*mySource:={*)
(*Table[CherenkovPhotonsXYTrack[chrnkvAngle[partMass,partMomentum,theWavLen]/Degree,numPhoAlongTrack,numPhoInAzimuth,k,0],{k,minDThetaT,dThetaT,(dThetaT-minDThetaT)/numStepT}]*)
(*}*)
(**)*)
(*(**)
(*(*********************************************************************************************************************)*)
(*(* Realistic Cherenkov single track *)*)
(*(*********************************************************************************************************************)*)
(*numRandomPhotons=1000;*)
(*stepAngleT=0.265;*)
(*stepAngle3=0.250;*)
(*mySource={*)
(*cherenkovPhotonsRandomGenerate[numRandomPhotons,partMass=toMass["Muo"],partMomentum,stepAngleT,stepAngle3,1,0,2\[Pi],0],*)
(*cherenkovPhotonsRandomGenerate[numRandomPhotons,partMass=toMass["Pio"],partMomentum,stepAngleT,stepAngle3,1,0,2\[Pi],0],*)
(*cherenkovPhotonsRandomGenerate[numRandomPhotons,partMass=toMass["Kao"],partMomentum,stepAngleT,stepAngle3,1,0,2\[Pi],0]*)
(*};*)
(**)*)
(*(*********************************************************************************************************************)*)
(*(* Realistic Cherenkov tracks *)*)
(*(* Acceptance uniform scan *)*)
(*(* very inefficient choice of source *)*)
(*(*********************************************************************************************************************)*)
(*(* often the cell quits the kernel from here on *)*)
(*(*********************************************************************************************************************)*)
(*(**)
(*debugPrintEnabledFlag=True;*)
(*numRandomPhotons=1;*)
(*numPhoAlongTrack=3; (*!@#$% to fix end of track on mirror??? no... *)*)
(*numPhoInAzimuth=2;*)
(*(**)*)
(*If[numRandomPhotons>0*)
(*,*)
(*listOfWavLenSim=waveln[generatePhotonEnergy[numRandomPhotons]]*)
(*,*)
(*antiCl=1/(2*30);*)
(*numGeneratedPhotonsForWaveLengthBand=10000;*)
(*listOfWavLenSim=waveln[generatePhotonEnergy[numGeneratedPhotonsForWaveLengthBand]];*)
(*debugPrint[Histogram[listOfWavLenSim]];*)
(*q=Quantile[listOfWavLenSim,{0.+antiCl,1/2,1.-antiCl}];*)
(*lLo=q[[1]];*)
(*lMi=q[[2]];*)
(*lHi=q[[3]];*)
(*listOfWavLenSim={lLo,lMi,lHi};*)
(*numRandomPhotons=Length@listOfWavLenSim;*)
(*debugPrint[" median   q= ",nf1[0.5],               "         = ",nf1[q[[2]]]];*)
(*debugPrint[" quantile q= ",nf1[0.+antiCl],"         = ",nf1[lLo]];*)
(*debugPrint[" quantile q= ",nf1[1.-antiCl],"         = ",nf1[lHi]];*)
(*Clear[q]*)
(*];*)
(*(**)*)
(*generateSequence[xMin_,xMax_,n_]:=Module[{},*)
(*If[n<1||xMin>xMax,Return[{}],*)
(*If[n==1&&xMin<=xMax,Return[{(xMin+xMax)/2}],*)
(*Return[DeleteDuplicates[Table[xMin+i*(xMax-xMin)/(n-1),{i,0,n-1}]]]*)
(*]*)
(*]*)
(*];*)
(*(**)*)
(*numStepsT=3;*)
(*numSteps3=3;*)
(*minDThetaT=0.025+0.010;*)
(*minDTheta3=0.0;*)
(*minDTheta3=minDThetaT;*)
(*maxDThetaT=0.250-0.015;*)
(*maxDTheta3=0.300-0.065;*)
(*thetaTList=generateSequence[minDThetaT,maxDThetaT,numStepsT];*)
(*theta3List=generateSequence[minDTheta3,maxDTheta3,numSteps3];*)
(*(* for an unbiased scan in "3" shoud use the symmetric interval to look at unbiased plots!!! *)*)
(*(**)*)
(**)*)
(*(**)
(*(* !@#$% PASS WavLen to OPTICA!!!! *)*)
(*mySource={};*)
(*trackImprintOnTheFS={};*)
(*Do[*)
(*Do[*)
(*bigBanner["NEW"];*)
(*Do[AppendTo[mySource,CherenkovPhotonsXYTrack[*)
(*chrnkvAngle[partMass,partMomentum,Evaluate[listOfWavLenSim[[i]]]]/Degree,*)
(*numPhoAlongTrack,numPhoInAzimuth,thetaTList[[jT]],thetaTList[[j3]],0,1*)
(*(*,twist=k*)*)
(*]*)
(*];*)
(*Print[" \[Theta]3 = ",nf1[N[theta3List[[j3]]]]," --- \[Theta]T = ",nf1[N[thetaTList[[jT]]]]]*)
(*,{i,1,numRandomPhotons}*)
(*];*)
(*,{jT,1,Length@thetaTList}*)
(*];*)
(*,{j3,1,Length@theta3List}*)
(*];*)
(**)*)


(* ::Subsubtitle:: *)
(*summary data export*)


(* ::Input:: *)
(*exportOpticalSystemDefVars[]:=(Export["opticalSystemDefVars-"<>tagString<>timeStamp<>".txt",*)
(*StringRiffle[ToString/@Transpose[{opticalSystemDefVars,nf2@ToExpression[opticalSystemDefVars]}],"\n"]*)
(*,"Text"*)
(*];(*checkNewCreatedSymbols[]*));*)
(**)
(*exportOpticalSystemDefVars[]*)


(* ::Subsubtitle:: *)
(*RayTracing DEBUG*)


(* ::Input:: *)
(*(*Print@Column@Sort@Options[Ray];*)*)
(*ClearAll[rayDump];*)
(*rayDump[sys_]:=Module[{dump},*)
(*dump=ReadRays[sys,{*)
(*SourceID,RaySourceNumber,ComponentNumber,ComponentNumberPrevious,SurfaceNumber,SurfaceNumberPrevious,ComponentIncrement,*)
(*SurfaceIncrement,RayStartPrevious,RayEndPrevious,RayStart,RayEnd,RayLengthPrevious,RayLength,*)
(*OpticalLengthPrevious,OpticalLength,IntersectionNumber,GenerationNumber,SurfaceCoordinates}*)
(*];*)
(*Return@Print@TableForm[nf1[(*Transpose@*)dump],TableAlignments->Right,TableHeadings->{None,{*)
(*"SourceID","RaySourceNumber","ComponentNumber","ComponentNumberPrevious","SurfaceNumber","SurfaceNumberPrevious","ComponentIncrement",*)
(*"SurfaceIncrement","RayStartPrevious","RayEndPrevious","RayStart","RayEnd","RayLengthPrevious","RayLength",*)
(*"OpticalLengthPrevious","OpticalLength","IntersectionNumber","GenerationNumber","SurfaceCoordinates"}*)
(*}]*)
(*];*)
(*(*rayDump[analyzedSystem];*)*)
(*(*rayDump[turboTracedSystem];*)*)
(*rayDump[tracedTrack];*)


(* ::Subtitle:: *)
(*System pre - processing*)


(* ::Section:: *)
(*FULL DETAILED VERBOSE SUMMARY - to cleanup*)


(* ::Input:: *)
(*(*On[Solve::nongen];*)*)
(*On[General::stop];*)


(* ::Input:: *)
(*bigBanner[" SUMMARY "];*)
(*Print[" whichRICH   = ",iRICH];*)
(*Print[" whichOptics = ",whichOptics];*)
(*Print[" resonate    = ",resonate];*)
(*(**)*)
(*printD[priMirrorNumber];*)
(*printD[secMirrorNumber];*)
(*printD[terMirrorNumber];*)
(*printD[quartzPlateNumber];*)
(*printD[focalSurfaceNumber];*)
(*printD[boxNumber];*)
(*(**)*)
(*Print[" myOptics : ",myOptics//TableForm];*)
(*Print[" length of myOptics (NOT the number of optical components if resonate==True) : ",Length@myOptics];*)
(*(**)*)
(*miniBanner[" component by component printout "];*)
(*If[debugPrintEnabledFlag==True,*)
(*Do[Print[  " component #  ",i,   "\n",         myOptics[[i]]               ],{i,1,Length@myOptics}]*)
(*];*)
(*(**)*)
(*infoSys={};*)
(*AppendTo[infoSys,{whichOptics,resonate,myOptics}];*)
(*Print[TableForm@infoSys];*)


(* ::Input:: *)
(*(**)*)
(*(*Off[ModelRefractiveIndex::WaveLength];(* to fix for quartz window *)*)*)
(*(**)*)


(* ::Input:: *)
(*(*Print[opticalSystemLHCbRICH];*)*)
(*Print[" BEWARE: Length@mySource; it is NOT the number of sources !!! : Length@mySource=",Length@mySource];*)
(*debugPrint[" mySource : ",TableForm@nf[First@mySource,7,3,5]];*)


(* ::Input:: *)
(*Clear[opticalSystemLHCbRICHSave];*)
(*opticalSystemLHCbRICHSave=opticalSystemLHCbRICH;*)
(*(* shortcut *)*)
(*Clear[optSys];*)
(*optSys:=opticalSystemLHCbRICH;*)
(**)


(* ::Input:: *)
(*(* BARE *)*)
(*ShowSystem[opticalSystemLHCbRICH,ShowRange->All,ImageSize->Medium,PlotLabel->"BARE SYSTEM"];*)


(* ::Input:: *)
(*(**)
(*opticalSystemLHCbRICHGrid=opticalSystemLHCbRICH;*)
(*FindABCDMatrix[opticalSystemLHCbRICHGrid]*)
(*opticalSystemParameters=FindLensParameters[opticalSystemLHCbRICHGrid,ABCDConstruction->Full3D]*)
(*FocalLength/.%*)
(*opticalSystemParameters=FindLensParameters[opticalSystemLHCbRICHGrid,FindImagePoint->True]*)
(*ImagePoint/.%*)
(*PupilFunction[opticalSystemLHCbRICHGrid]*)
(*SymbolicTrace[opticalSystemLHCbRICHGrid,{{y,0,500}},SymbolicRefractiveModels->{Air->1}]*)
(**)*)


(* ::Input:: *)
(*(**)
(*mySource=DeleteCases[mySource,x_/;x\[Equal]Null];*)
(*debugPrint["numRandomPhotons = ",numRandomPhotons];*)
(*trackImprintOnTheFS=DeleteDuplicates[trackImprintOnTheFS];*)
(*printD[trackImprintOnTheFS];*)
(*mySourceAdd={};*)
(**)*)
(*(*mySource=AppendTo[mySource,mySourceAdd]*)*)
(*(*debugPrintEnabledFlag=False;*)*)
(*(*Print[" mySource                      : ",mySource];*)*)
(*(*Print@AnalyzeSystem[tracedTrack];*)*)


(* ::Input:: *)
(*printD@Length[opticalSystemLHCbRICH];*)
(*printD@Dimensions@opticalSystemLHCbRICH;*)
(*printD@Dimensions@opticalSystemLHCbRICH[[1]];*)
(*(*FIX 2026-12-18: the source is not printed in full: in the chr run of 2026-12-17 this printout was 9.8 MB of text (and 9.5 MB the one in RAY-TRACING), and it grows with the number of photons. One line with the numbers of cones and rays instead; the old line is kept, commented out*)*)
(*(*printD@TableForm@nf1@opticalSystemLHCbRICH[[1]];*)*)
(*Print["opticalSystemLHCbRICH[[1]], the source: ",Count[opticalSystemLHCbRICH[[1]],_ConeOfRays,Infinity]," cones of rays, ",Total[Cases[opticalSystemLHCbRICH[[1]],(NumberOfRays->n_?NumericQ):>n,Infinity]]," rays in all; not printed in full (too large)"];*)
(*printD@Dimensions@opticalSystemLHCbRICH[[2]];*)
(*printD@TableForm@nf1@opticalSystemLHCbRICH[[2]];*)


(* ::Input:: *)
(*TableForm[Transpose[{opticalSystemDefVars,Symbol/@opticalSystemDefVars}],TableAlignments->Center]*)
(*Grid[Transpose[{opticalSystemDefVars,Symbol/@opticalSystemDefVars}],Frame->All]*)
(**)


(* ::Subsubtitle:: *)
(*END*)


(* ::Input:: *)
(*endEvalPrintOut[];*)


(* ::Title:: *)
(*OPTICS ANALYSIS*)


(* ::Subtitle:: *)
(*RAY-TRACING*)


(* ::Subsubtitle:: *)
(*PREAMBLE - to always exec before ray-tracing*)


(* ::Input:: *)
(*myGrid:=Apply[myGridSkel,MapAt[Min[#]&,MapAt[Max[#]&,MapAt[Min[#]&,MapAt[Max[#]&,Transpose[Flatten@{plotRange2DFull}],4],3],2],1]];*)
(*(**)*)
(*Max[1.1*(           Select[      Symbol/@Names["*sizeThrdDim*"]         ,NumericQ]        )/2]*)
(*Max[1.1*(          Select[Symbol/@Names["*sizeTrnsvrs*"]       ,NumericQ]        )]*)
(*0.9*{zMin,zBoxMin}*)
(*1.1*{zMax,zBoxMax}*)
(*(**)*)
(*If[iRICH==1,*)
(*plotRange2D={{500,+2500},{-500,+2000}};*)
(*plotRange2DFull={{-100,+2500},{-500,+2000}};*)
(*plotRange3D={{900,02500},{-1000,2000},{-2000,+2000}};*)
(*plotTitleString:="TOP-view R1^ HOR-look-left"<>tagString;*)
(*plRangeAllHits={{-1000,+1000},{-500,+500}};(*the two r1/r2 pda planes are basically equal sizes*)*)
(*plAxesLabel={"z (mm) beam enter LHCb","y (mm) REAL zenith","x (mm) real horizontal"};*)
(*plViewPoint=Top*)
(*];*)
(*(**)*)
(*If[iRICH==2,*)
(*plotRange2D={{+9000,+12000},{-500,+4500}};*)
(*plotRange2DFull={{-100,12000},{-500,4500}};*)
(*plotRange3D={{8620,12876},{0,5000},{-1650,+1650}};*)
(*plotTitleString:="TOP-view R2< VER-look-nadi"<>tagString;*)
(*plRangeAllHits={{-1000,+1000},{-500,+500}};(*the two r1/r2 pda planes are basically equal sizes*)*)
(*plAxesLabel={"z (mm) beam enter LHCb","x (mm) real horizontal","y (mm) REAL zenith"};*)
(*plViewPoint=Top*)
(*];*)
(*(**)*)
(*printD@plotTitleString;*)
(*printD@plotRange2D;*)
(*printD@Transpose@plotRange3D;*)
(*printD@myBoundary;*)
(*(**)*)
(*bigBanner[" SWTCHING OFF errors : Compile::cptype, Compile::part "];*)
(*Off[Compile::cptype](*as compiled fails and non compiled functions are then used... ignored it so far*)*)
(*Off[Compile::part](*as compiled fails and non compiled functions are then used... ignored it so far*)*)


(* ::Input:: *)
(**)


(* ::Input:: *)
(*printD@propagateSystemYes;*)
(*printD@turboTraceYes;*)
(*If[(propagateSystemYes==True)||(turboTraceYes==True),*)
(*OpticalLayout[opticalSystemLHCbRICH,ImageSize->Full];*)
(*Do[*)
(*bigBanner[" optical system printout "];*)
(*If[i==1,(*FIX 2026-12-18: the source is not printed in full (9.5 MB of text in the chr run of 2026-12-17, more with more photons): one line with the numbers of cones and rays*)*)
(*Print["opticalSystemLHCbRICH[[1]], the source: ",Count[opticalSystemLHCbRICH[[1]],_ConeOfRays,Infinity]," cones of rays, ",Total[Cases[opticalSystemLHCbRICH[[1]],(NumberOfRays->n_?NumericQ):>n,Infinity]]," rays in all; not printed in full (too large)"],*)
(*Print@opticalSystemLHCbRICH[[i]]*)
(*]*)
(*,{i,1,Length@opticalSystemLHCbRICH}*)
(*];*)
(*printD[Options@OpticalLayout];*)
(*bigBanner[" Keep this plot to show extrapolated rays to visualize focusing "];*)
(*pl=OpticalLayout[opticalSystemLHCbRICH,PlotType->TopView,PlotLabel->"OPTICAL LAYOUT",PlotRange->plotRange2D];*)
(*Show[pl,ImageSize->Medium](*use this workaround to manage ImageSize with OpticalLayout*)*)
(*];*)


(* ::Input:: *)
(**)


(* ::Input:: *)
(*(*to fix*)*)
(*(*If[(whichOptics=="LHCb35Upg2Split")*)
(*,*)
(*plL=OpticalLayout[opticalSystemLHCbRICHL,PlotType->TopView,PlotLabel\[Rule]"OPTICAL LAYOUT L",PlotRange->plotRange2D];*)
(*Print@Show[plL,ImageSize->Medium];(*use this workaround to manage ImageSize with OpticalLayout*)*)
(*plH=OpticalLayout[opticalSystemLHCbRICHH,PlotType->TopView,PlotLabel\[Rule]"OPTICAL LAYOUT H",PlotRange->plotRange2D];*)
(*Print@Show[plH,ImageSize->Medium];(*use this workaround to manage ImageSize with OpticalLayout*)*)
(*]*)*)


(* ::Subsubtitle:: *)
(*ANALYZESYSTEM*)


(* ::Input:: *)
(*(****************************************************************************************************************)*)
(*(* ANALYZESYSTEM  (-->>propagatesystem with rays) // AnalyzeSystem==DrawSystem *)*)
(*(****************************************************************************************************************)*)
(*(**)*)
(*If[propagateSystemYes==True,*)
(*(****************************************************************************************************************)*)
(*analyzedSystem=AnalyzeSystem[opticalSystemLHCbRICH,*)
(*Axes->True,*)
(*AxesEdge->{Automatic,Automatic,None},*)
(*AxesOrigin->{0,0,0},*)
(*AxesLabel->{Style[(mm),Bold],Style[(mm),Bold],Style[(mm),Bold]},*)
(*(*ColorView\[Rule]SourceID,*)*)
(*Frame->True,*)
(*FrameTicks->Automatic,*)
(*PlotLabel->Style[tagString,Large,Bold,Blue],*)
(*(*PlotRange->Join[plotRange2D,{-2000,+2000}],*)*)
(*SequentialTrace->False*)
(*];*)
(*printD[Head@analyzedSystem];*)
(*(****************************************************************************************************************)*)
(*plot1=ShowSystem[analyzedSystem,*)
(*AspectRatio->Automatic,*)
(*Axes->True,*)
(*AxesEdge->{Automatic,Automatic,None},*)
(*AxesLabel->{Style[(mm),Bold],Style[(mm),Bold],Style[(mm),Bold]},*)
(*AxesOrigin->{0,0,0},*)
(*AxesStyle->Thick,*)
(*Background->White,*)
(*ColorView->SourceID,*)
(*Frame->True,*)
(*FrameBox->True,*)
(*FrameStyle->Directive[Black,12],*)
(*FrameTicks->Automatic,*)
(*GraphicDesign->Solid,*)
(*GridLines->myGrid,*)
(*ImageSize->Large,*)
(*LabelStyle->Directive[Background->White,FontFamily->"Helvetica",Bold,12],*)
(*OutputType->StandardGraphics,(*necessary to output a graphics object*)*)
(*PlotLabel->Style[tagString,Large,Bold,Blue],*)
(*PlotRange->plotRange3D,*)
(*PlotType->Full3D,*)
(*SequentialTrace->False,*)
(*ShowLabels->False,*)
(*(*ShowRange->{1,2,3,4,5,6},*)*)
(*Epilog->{(**)
(*Style[Point[{centerPriMir[[1]],centerPriMir[[2]]}],Blue,PointSize[.03]],*)
(*Style[Point[{0,0}],Blue,PointSize[.03]],*)
(*Style[Arrow[{{centerPriMir[[1]],centerPriMir[[2]]},{centerPriMir[[1]],centerPriMir[[2]]+1000}}],Blue,Thickness[.005]],*)
(*Style[Arrow[{{centerPriMir[[1]],centerPriMir[[2]]},{centerPriMir[[1]]+2000,centerPriMir[[2]]}}],Blue,Thickness[.005]],*)
(*Style[InfiniteLine[{{0,0},1000{Cos[elevAngle Degree],Sin[elevAngle Degree]}}],Blue,Thickness[.002]],*)
(*Style[Circle[{centerPriMir[[1]],centerPriMir[[2]]},radiusPriMir,{-1/2,0.9}],Blue],*)
(*Style[Circle[{centerPriMir[[1]],centerPriMir[[2]]},Sqrt[centerPriMir[[1]]^2+centerPriMir[[2]]^2],{-1/2,1}],Blue],*)
(*Style[Point[pnt1BCO[[1;;2]]],Yellow,PointSize[.06]],*)
(*Style[Point[pnt1Ini[[1;;2]]],Yellow,PointSize[.03]],*)
(*Style[Point[pnt1End[[1;;2]]],Yellow,PointSize[.03]],*)
(*Style[Arrow[{pnt1BCO[[1;;2]],pnt1Ini[[1;;2]]}],Orange,Thickness[.005]],*)
(*Style[Arrow[{pnt1BCO[[1;;2]],pnt1End[[1;;2]]}],Orange,Thickness[.005]]*)*)
(*}*)
(*];(*suppress the long output: [[1]] ray tracing; [[2]] sources; [[3]] optics; [[4]] graphics; [[5]] options*)*)
(*printD[Head@plot1];*)
(*Print@Show@plot1;*)
(*exportGraphicsToPDF[plot1,"RayTrace3DView","-optics-",tagString,True,$dirOut];*)
(*];*)
(**)


(* ::Input:: *)
(*(****************************************************************************************************************)*)
(*(* OTHER PLOTS *)*)
(*(****************************************************************************************************************)*)
(*(**)*)
(*If[propagateSystemYes==True,*)
(*(****************************************************************************************************************)*)
(*plot2=ShowSystem[analyzedSystem,*)
(*AspectRatio->Automatic,*)
(*ColorView->SourceID,*)
(*GraphicDesign->Solid,*)
(*OutputType->StandardGraphics,(*necessary to output a graphics object*)*)
(*PlotLabel->Style[tagString,Large,Bold,Blue],*)
(*PlotRange->plotRange2D,*)
(*PlotType->TopView,*)
(*ShowLabels->True,*)
(*ShowEngine->{(*AddLabels->{{"PIPP","xxxxxxxx"},{{1000,1000},{1200,1200}}},*)*)
(*ShowComponentOrientation,*)
(*ShowRayOrientation,*)
(*ShowSurfaceEllipse,*)
(*ShowEllipse,*)
(*ShowSurfacePlot,*)
(*ShowValue,*)
(*ShowText,*)
(*LabelSurfaces,*)
(*ShowSelectedPoints,*)
(*ShowSnapGrid,*)
(*ShowSurfaceOrientation,*)
(*ShowGaussian}*)
(*];(*suppress the long output: [[1]] ray tracing; [[2]] sources; [[3]] optics; [[4]] graphics no output; [[5]] options*)*)
(*printD[Head@plot2];*)
(*Print@Show@plot2;*)
(*exportGraphicsToPDF[plot2,"RayTrace2DView","-optics-",tagString,True,$dirOut];*)
(*(****************************************************************************************************************)*)
(*plot3=ShowSystem[analyzedSystem,*)
(*PlotRange->{{-1000,+1000},{-1000,+1000}},*)
(*AspectRatio->Automatic,*)
(*ColorView->SourceID,*)
(*GraphicDesign->Solid,*)
(*OutputType->StandardGraphics,(*necessary to output a graphics object*)*)
(*PlotLabel->Style[tagString,Large,Bold,Blue],(*PlotLabel\[Rule]"DETECTION POINT",*)*)
(*PlotType->Surface,*)
(*(*RayChoice\[Rule]{SurfaceNumber\[Rule]{All}},*)*)
(*ShowRange->All(*ShowRange\[Rule]onTheFS,*)(* !@#$% onTheFS is wrong // to fix *)*)
(*];(*suppress the long output: [[1]] ray tracing; [[2]] sources; [[3]] optics; [[4]] graphics no output; [[5]] options*)*)
(*printD[Head@plot3];*)
(*Print@Rotate[Show@plot3,\[Pi]/2];*)
(*exportGraphicsToPDF[plot3,"RayTraceSurfaceHitsView","-optics-",tagString,True,$dirOut]*)
(*]*)


(* ::Subsubtitle:: *)
(*TURBOPLOT*)


(* ::Input:: *)
(*(****************************************************************************************************************)*)
(*(* TURBOTRACE (-->>turboplot with turborays) // uses complied functions -->> gives error, disable *)*)
(*(****************************************************************************************************************)*)
(*(**)*)
(*If[turboTraceYes==True,*)
(*turboTracedSystem=TurboPlot[opticalSystemLHCbRICH,*)
(*ScoutRays->True,*)
(*ScoutTrace -> True,*)
(*SequentialTrace->False,  *)
(*Frame->True,*)
(*FrameTicks->Automatic,*)
(*Axes->True,*)
(*ColorView->SourceID,*)
(**)
(*(*PlotType -> Surface,ReportedSurfaces -> Automatic ,*)*)
(*(*ShowRange\[Rule]Range[onTheFS],*)*)
(*(*ShowRange\[Rule]All,*)*)
(*GraphicDesign->Solid,*)
(*LabelStyle->Directive[Blue,Bold],*)
(*AxesLabel->plAxesLabel,*)
(*ViewPoint->plViewPoint,*)
(*PlotLabel->Style[plotTitleString,Medium,Bold,Blue],*)
(*ImageSize->Large*)
(*]*)
(*];*)
(**)


(* ::Subsubtitle:: *)
(*SYSTEM GRAPHICS*)


(* ::Section:: *)
(*PRELIMINARY CALCULATIONS*)


(* ::Section:: *)
(*NEW --- SIDE VIEW WITH GRID - ALL OPTICS*)


(* ::Input:: *)
(*If[iRICH==1,*)
(*maxAccTransv=maxAccR1Ver;*)
(*(* RICH envelope / box *)*)
(*zBoxMinYMin=300;*)
(*zBoxYMax=1900;*)
(*zBoxMaxYMin=830;*)
(*];*)
(*If[iRICH==2,*)
(*maxAccTransv=maxAccR2Hor;*)
(*(* RICH envelope / box *)*)
(*(*zBoxMinYMin=300;*)
(*zBoxYMax=1900;*)
(*zBoxMaxYMin=830;*)*)
(*];*)


(* ::Subsection:: *)
(*NEW CLEANED UPGRADED VERSION // FOR all optics*)


(* ::Input:: *)
(*(*=========================================================================*)(*CLEAN DETAILED SIDE VIEW FOR NO-SUFFIX/L/H OPTICS*)(*=========================================================================*)ClearAll[optSym,optValueQ,optValue,optCentrePoint,screenPoints,secondaryMirrorEdgePoints,virtualScreenPoints,screenDirectionAxes,oneOpticsSetEpilog,commonDetailedSideViewEpilog,detailedSideViewEpilog,plotDetailedSideView,exportDetailedSideView];*)
(**)
(*(*----------------------------------------------------------------------*)*)
(*(*Symbol handling*)*)
(*(*----------------------------------------------------------------------*)*)
(**)
(*optSym[name_String,suffix_String:""]:=ToExpression[name<>suffix];*)
(*optValueQ[name_String,suffix_String:""]:=ToExpression[name<>suffix,InputForm,ValueQ];*)
(*optValue[name_String,suffix_String:""]:=ToExpression[name<>suffix];*)
(*optCentrePoint[name_String,suffix_String:""]:={optValue["z"<>name,suffix],optValue["x"<>name,suffix]};*)
(**)
(*(*----------------------------------------------------------------------*)*)
(*(*Per-set screen geometry*)*)
(*(*----------------------------------------------------------------------*)*)
(**)
(*screenPoints[suffix_String:""]:=Module[{zScreen,xScreen,sizeTrnsvrsScreen,tiltScreen,half,cen,top,bot},zScreen=optValue["zScreen",suffix];*)
(*xScreen=optValue["xScreen",suffix];*)
(*sizeTrnsvrsScreen=optValue["sizeTrnsvrsScreen",suffix];*)
(*tiltScreen=optValue["tiltScreen",suffix];*)
(*half=sizeTrnsvrsScreen/2;*)
(*cen={zScreen,xScreen};*)
(*top={zScreen-half Sin[tiltScreen],xScreen+half Cos[tiltScreen]};*)
(*bot={zScreen+half Sin[tiltScreen],xScreen-half Cos[tiltScreen]};*)
(*<|"Centre"->cen,"Top"->top,"Bottom"->bot|>];*)
(**)
(*secondaryMirrorEdgePoints[suffix_String:""]:=Module[{zSecMir,xSecMir,sizeTrnsvrsSecMir,tiltSecMir,half,p1,p2},If[And[optValueQ["zSecMir"<>suffix<>"Min",""],optValueQ["xSecMir"<>suffix<>"Min",""],optValueQ["zSecMir"<>suffix<>"Max",""],optValueQ["xSecMir"<>suffix<>"Max",""]],p1={optValue["zSecMir"<>suffix<>"Min",""],optValue["xSecMir"<>suffix<>"Min",""]};*)
(*p2={optValue["zSecMir"<>suffix<>"Max",""],optValue["xSecMir"<>suffix<>"Max",""]};*)
(*{p1,p2},zSecMir=optValue["zSecMir",suffix];*)
(*xSecMir=optValue["xSecMir",suffix];*)
(*sizeTrnsvrsSecMir=optValue["sizeTrnsvrsSecMir",suffix];*)
(*tiltSecMir=optValue["tiltSecMir",suffix];*)
(*half=sizeTrnsvrsSecMir/2;*)
(*{{zSecMir,xSecMir}-half {Sin[tiltSecMir],-Cos[tiltSecMir]},{zSecMir,xSecMir}+half {Sin[tiltSecMir],-Cos[tiltSecMir]}}]*)
(*];*)
(**)
(*virtualScreenPoints[suffix_String:""]:=Module[{scr,secEdges,secCentre,dirSec,cen2,top2,bot2},scr=screenPoints[suffix];*)
(*secEdges=secondaryMirrorEdgePoints[suffix];*)
(*secCentre=optCentrePoint["SecMir",suffix];*)
(*dirSec=dirVect[secEdges[[1,1]],secEdges[[1,2]],secEdges[[2,1]],secEdges[[2,2]]];*)
(*cen2=reflect[scr["Centre"][[1]],scr["Centre"][[2]],dirSec,secCentre[[1]],secCentre[[2]]];*)
(*top2=reflect[scr["Top"][[1]],scr["Top"][[2]],dirSec,secCentre[[1]],secCentre[[2]]];*)
(*bot2=reflect[scr["Bottom"][[1]],scr["Bottom"][[2]],dirSec,secCentre[[1]],secCentre[[2]]];*)
(*<|"Centre"->cen2,"Top"->top2,"Bottom"->bot2|>];*)
(**)
(*screenDirectionAxes[suffix_String:""]:=Module[{virt,para,perp},virt=virtualScreenPoints[suffix];*)
(*para=Normalize[virt["Top"]-virt["Bottom"]];*)
(*(*90-degree rotation in the {z,x} side-view plane*)perp={-para[[2]],para[[1]]};*)
(*<|"Parallel"->para,"Perpendicular"->perp|>];*)
(**)
(*(*----------------------------------------------------------------------*)*)
(*(*Per-optics-set epilog*)*)
(*(*----------------------------------------------------------------------*)*)
(**)
(*oneOpticsSetEpilog[suffix_String:"",col_:Blue,screenCol_:Green]:=Module[{scr,virt,axes,secCentre,secEdges,priCentre,priCentreRefl,radiusPri,maxAng,setLabel,virtualPriObjects},scr=screenPoints[suffix];*)
(*virt=virtualScreenPoints[suffix];*)
(*axes=screenDirectionAxes[suffix];*)
(*secCentre=optCentrePoint["SecMir",suffix];*)
(*secEdges=secondaryMirrorEdgePoints[suffix];*)
(*priCentre=optValue["centerPriMir",suffix];*)
(*radiusPri=optValue["radiusPriMir",suffix];*)
(*maxAng=If[ValueQ[maxAccTransv],maxAccTransv,0.250];*)
(*setLabel=If[suffix==="","NOMINAL",suffix];*)
(*virtualPriObjects=If[optValueQ["centerPriMir"<>suffix<>"Refl",""],priCentreRefl=optValue["centerPriMir"<>suffix<>"Refl",""];*)
(*{{Yellow,PointSize[0.025],Point[{priCentreRefl[[1]],priCentreRefl[[2]]}]},{Orange,Dashed,Thickness[0.0025],Circle[{priCentreRefl[[1]],priCentreRefl[[2]]},radiusPri/2,{1.05 Pi,1.2 Pi}]}},{}];*)
(*Join[{(*Label*){Black,Text[Style[setLabel,13,Bold],scr["Centre"],{-1.2,-1.2}]},(*Real screen points*){screenCol,PointSize[0.010],Point[scr["Centre"]]},{screenCol,PointSize[0.010],Point[scr["Top"]]},{screenCol,PointSize[0.010],Point[scr["Bottom"]]},(*Virtual screen points*){screenCol,PointSize[0.010],Point[virt["Centre"]]},{screenCol,PointSize[0.010],Point[virt["Top"]]},{screenCol,PointSize[0.010],Point[virt["Bottom"]]},(*Real focal surface*){Darker[screenCol],Thickness[0.005],Line[{scr["Bottom"],scr["Top"]}]},(*Virtual focal surface*){Darker[screenCol],DotDashed,Thickness[0.005],Line[{virt["Bottom"],virt["Top"]}]},{screenCol,Dashed,Thickness[0.001],InfiniteLine[{virt["Bottom"],virt["Top"]}]},(*Line containing conceptual screen*){col,DotDashed,Thickness[0.0025],Line[{virt["Centre"]-1500/2 axes["Parallel"],virt["Centre"]+1500/2 axes["Parallel"]}]},(*Real-to-virtual construction lines*){Black,Dashed,Thickness[0.0005],Line[{scr["Centre"],virt["Centre"]}]},{Black,Dashed,Thickness[0.0005],Line[{scr["Top"],virt["Top"]}]},{Black,Dashed,Thickness[0.0005],Line[{scr["Bottom"],virt["Bottom"]}]},(*COC-based screen axes*){col,Thickness[0.005],Arrow[{{priCentre[[1]],priCentre[[2]]},{priCentre[[1]],priCentre[[2]]}+1000 axes["Perpendicular"]}]},{col,Thickness[0.005],Arrow[{{priCentre[[1]],priCentre[[2]]},{priCentre[[1]],priCentre[[2]]}+1000 axes["Parallel"]}]},{col,DotDashed,Thickness[0.003],InfiniteLine[{{priCentre[[1]],priCentre[[2]]},{priCentre[[1]],priCentre[[2]]}+4000 axes["Perpendicular"]}]},{col,DotDashed,Thickness[0.003],InfiniteLine[{{priCentre[[1]],priCentre[[2]]},{priCentre[[1]],priCentre[[2]]}+4000 axes["Parallel"]}]},(*Parallel to maximum accepted transverse angle*){Black,Dashed,Thickness[0.0005],Line[{{priCentre[[1]],priCentre[[2]]},{priCentre[[1]],priCentre[[2]]}+10000 {Cos[maxAng],Sin[maxAng]}}]},(*Primary mirror reference circles*){col,Circle[{priCentre[[1]],priCentre[[2]]},radiusPri,{-1/2,0.9}]},{col,Circle[{priCentre[[1]],priCentre[[2]]},Sqrt[priCentre[[1]]^2+priCentre[[2]]^2],{-1/2,1}]},{Darker[screenCol],Dashed,Thickness[0.005],Circle[{priCentre[[1]],priCentre[[2]]},radiusPri,{-0.5,1.0}]},(*Primary mirror focal sphere*){Orange,Dashed,Thickness[0.0025],Circle[{priCentre[[1]],priCentre[[2]]},radiusPri/2,{-0.5,+1.0}]},(*Secondary mirror centre and edges*){Black,PointSize[0.010],Point[secCentre]},{Black,PointSize[0.010],Point[secEdges]},{Black,Thickness[0.004],Line[secEdges]},(*COC*){Yellow,PointSize[0.025],Point[{priCentre[[1]],priCentre[[2]]}]},{col,Thickness[0.005],Circle[{priCentre[[1]],priCentre[[2]]},50]}},virtualPriObjects]*)
(*];*)
(**)
(*(*----------------------------------------------------------------------*)*)
(*(*Common epilog,independent of L/H/no-suffix*)*)
(*(*----------------------------------------------------------------------*)*)
(**)
(*commonDetailedSideViewEpilog[]:=Module[{maxAng,elev,richBox},maxAng=If[ValueQ[maxAccTransv],maxAccTransv,0.250];*)
(*elev=If[ValueQ[elevAngle],elevAngle,0];*)
(*richBox={{zBoxMin,0},{zBoxMin,zBoxYMax},{zBoxMax,zBoxYMax},{zBoxMax,0}};*)
(*{(*Floor/half-plane*){Black,Opacity[0.25],Polygon[{{zBoxMin,-100},{zBoxMax,-100},{zBoxMax,0},{zBoxMin,0}}]},(*RICH envelope/box*){Black,Thickness[0.010],Line[{{zBoxMin,zBoxMinYMin},{zBoxMin,zBoxYMax}}]},{Black,Thickness[0.010],Line[{{zBoxMin,zBoxYMax},{zBoxMax,zBoxYMax}}]},{Black,Thickness[0.010],Line[{{zBoxMax,zBoxYMax},{zBoxMax,zBoxMaxYMin}}]},{Opacity[0.15],Polygon[richBox]},(*Real earth floor for RICH1*){Black,Thickness[0.005],Line[{{zBoxMin,0},{zBoxMax,0}}]},(*Track-angle guide lines*){Black,DotDashed,Thickness[0.003],InfiniteLine[{{0,0},10000 {Cos[maxAng],Sin[maxAng]}}]},{Black,DotDashed,Thickness[0.003],InfiniteLine[{{0,0},10000 {Cos[0.000],Sin[0.000]}}]},(*Track-angle acceptance shade*){Green,Opacity[0.25],Thickness[0.003],Annulus[{0,0},{0.9 zBoxMin,1.1 zBoxMax},{0.0+elev Degree,maxAng+elev Degree}]},(*BCO*){Red,Thickness[0.020],Circle[{0,0},50]}}*)
(*];*)
(**)
(*(*----------------------------------------------------------------------*)*)
(*(*Combined epilog*)*)
(*(*----------------------------------------------------------------------*)*)
(**)
(*detailedSideViewEpilog[suffixes_List]:=Module[{colours,screenColours,perSetObjects},colours=Association[""->Blue,"L"->Blue,"H"->RGBColor[0.55,0.25,0.85]];*)
(*screenColours=Association[""->Green,"L"->Green,"H"->Darker[Green]];*)
(*perSetObjects=Join@@Table[oneOpticsSetEpilog[suffix,Lookup[colours,suffix,Blue],Lookup[screenColours,suffix,Green]],{suffix,suffixes}];*)
(*Join[commonDetailedSideViewEpilog[],perSetObjects]*)
(*];*)
(**)
(*(*----------------------------------------------------------------------*)*)
(*(*Main plot function*)*)
(*(*----------------------------------------------------------------------*)*)
(**)
(*Options[plotDetailedSideView]:={PlotRange->plotRange2DFull,ImageSize->Full};*)
(**)
(*plotDetailedSideView[suffixes_List:{""},OptionsPattern[]]:=Module[{epilog,plot},*)
(*epilog=detailedSideViewEpilog[suffixes];*)
(*If[(propagateSystemYes==True)||(turboTraceYes==True)*)
(*,*)
(*plot=ShowSystem[analyzedSystem,*)
(*AspectRatio->Automatic,Axes->True,AxesLabel->{"z (mm)","transverse/radial (mm)"},AxesStyle->Thick,Background->White,ColorView->SourceID,Frame->True,FrameStyle->Directive[Black,15],FrameTicks->True,GraphicDesign->Wire,GridLines->myGrid,ImageSize->OptionValue[ImageSize],LabelStyle->Directive[Background->White,FontFamily->"Helvetica",Bold,16],OutputType->StandardGraphics,PlotRange->OptionValue[PlotRange],PlotType->TopView,SequentialTrace->False,ShowLabels->False,Epilog->epilog*)
(*];*)
(*plot*)
(*,*)
(*Print[" no system to show"];*)
(*];*)
(*];*)
(**)
(*(*----------------------------------------------------------------------*)*)
(*(*Export helper*)*)
(*(*----------------------------------------------------------------------*)*)
(**)
(*exportDetailedSideView[suffixes_List,file_String]:=Module[{plot},*)
(*plot=plotDetailedSideView[suffixes];*)
(*Export[file,plot,"PDF"];*)
(*plot*)
(*];*)


(* ::Input:: *)
(*exportDetailedSideView[{"L","H"},"optics-geometry.pdf"]*)


(* ::Input:: *)
(**)


(* ::Input:: *)
(*(*Split optics: L and H together*)*)
(*plotSplit=plotDetailedSideView[{"L","H"}];*)
(*Print[plotSplit];*)


(* ::Section:: *)
(*OLD -- "ELEVATED" GRAPHICS*)


(* ::Input:: *)
(*(****************************************************************************************************************)*)
(*(****************************************************************************************************************)*)
(*(* TO REDO BETTER............ ONLY USE elevateCoordSystFlag=False *)*)
(*elevateCoordSystFlag=False;*)
(*(****************************************************************************************************************)*)
(*(****************************************************************************************************************)*)
(**)
(*(****************************************************************************************************************)*)
(*(* ALL ROT and TRA geometric transformations *)*)
(*(****************************************************************************************************************)*)
(*(**)*)
(*zTransl=0.0;*)
(*xTransl=0.0;*)
(*If[elevateCoordSystFlag==True,*)
(*(*elevAngle=elevateCoordSystDegree;*)(* in degrees !!! *)*)
(*bigBanner[" not fully implemented STOP "];killStop*)
(*,*)
(*elevAngle=0.0*)
(*];*)
(*printD@zTransl;*)
(*printD@xTransl;*)
(*printD@elevAngle;*)
(**)
(**)
(*opticalSystemLHCbRICHElevated:=Move[opticalSystemLHCbRICHSave,{zTransl,xTransl},elevAngle ];*)
(*pntBCO={0,0,0};*)
(*pntIni={zBoxMin,0,0};*)
(*pntEnd={zBoxMax,0,0};*)
(*(*pnt1BCO=Flatten[{tiltTheViewRotTra2D[pntBCO[[1;;2]]],0}];*)
(*pnt1Ini=Flatten[{tiltTheViewRotTra2D[pntIni[[1;;2]]],0}];*)
(*pnt1End=Flatten[{tiltTheViewRotTra2D[pntEnd[[1;;2]]],0}];*)*)
(*(*pnt1BCO=tiltTheViewRotTra3DZ0[pntBCO];*)
(*pnt1Ini=tiltTheViewRotTra3DZ0[pntIni];*)
(*pnt1End=tiltTheViewRotTra3DZ0[pntEnd];*)*)
(*(****************************************************************************************************************)*)
(*(****************************************************************************************************************)*)
(*(*NON ELEVATED GRAPHICS IS OK*)*)
(*(****************************************************************************************************************)*)
(*(****************************************************************************************************************)*)
(*opticalSystemLHCbRICHElevatedBIS=Rotate[opticalSystemLHCbRICH(*Save*),elevAngle,{0,0,1},{centerPriMir[[1]],centerPriMir[[2]],0} ];*)
(**)
(*(*tagString=tagString<>"-ONE"*)*)
(*(**)*)
(*tiltTheViewRotTra2D = RotationTransform[elevAngle Degree, {centerPriMir[[1]], centerPriMir[[2]]}];*)
(*tiltTheViewRotTra3DZ0[x_List] := Module[{tmp = 0},*)
(*   If[Length[x] == 3, Return[tiltTheViewRotTra2D[x[[1 ;; 2]]]]];*)
(*   If[Length[x] == 2, Return[         Flatten[       tiltTheViewRotTra2D[             x            ], 0 ]                        ]]*)
(*   ];*)
(*tiltTheViewRotTra3DZ0[{1, 1, 1}]*)
(*tiltTheViewRotTra3DZ0[{1, 1}]*)
(*(*DOES NOT WORK*)*)
(*elev2DPnt[x_, angle_ : elevAngle ] := N@Dot[RotationMatrix[angle Degree], x]*)
(*Map[elev2DPnt[#, 100] &, {{0, 1}, {0, 1}, {2, 3}}]*)
(*elev2DPnt[x, angle]*)
(*Dot[RotationMatrix[angle ], {x, y}]*)
(*RotationMatrix[\[Alpha]]*)
(*tiltTheViewRotTra2D = RotationTransform[elevAngle Degree, {centerPriMir[[1]], centerPriMir[[2]]}]*)
(*tiltTheViewRotTra2D[{1, 2}]*)
(*Unprotect[tiltTheViewRotTra3DZ0]*)
(*tiltTheViewRotTra3DZ0[x_List] = Module[{tmp = 0},*)
(*  If[Length[x] == 2,*)
(*   tmp = tiltTheViewRotTra2D[x[[1 ;; 2]]]*)
(*   ];*)
(*  If[Length[x] == 3,*)
(*   tmp =      Flatten[{  tiltTheViewRotTra2D[             x[[1 ;; 2]]          ], x[[3]]}]                 *)
(*   ];*)
(*  Return[tmp]*)
(*  ]*)
(*tiltTheViewRotTra3DZ0[{1, 1, 1}]*)
(*tiltTheViewRotTra3DZ0[{1, 1}]*)
(*turn[tmp]*)
(*centerPriMir*)
(*Clear[x]*)
(*x := {x1, x2, x3}*)
(*Flatten[{  tiltTheViewRotTra2D[             x[[1 ;; 2]]          ], x3}]*)
(*x := {x1, x2};*)
(*Return[tiltTheViewRotTra2D[x[[1 ;; 2]]]]*)
(*tiltTheViewRotTra2D[{1, 2}]*)
(*(**)*)
(*(*xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx*)*)
(*bigBanner["check dirTheScreen2/dirTheScreen2H  for elevation"]*)
(*(**)
(*dirTheScreen2Para=Normalize[tiltTheViewRotTra3DZ0@{zScreenTop2,xScreenTop2}-tiltTheViewRotTra3DZ0@{zScreenBot2,xScreenBot2}];*)
(*dirTheScreen2Perp=({Cos[#],Sin[#]}&)[ArcTan[dirTheScreen2Para[[1]],dirTheScreen2Para[[2]]]-Pi/2];*)
(**)*)
(*(**)*)


(* ::Section:: *)
(*OLD --- SIDE VIEW WITH GRID -- for reference and double-check*)


(* ::Input:: *)
(*plotRange2DFull={{-500,2500},{-500,2000}};*)


(* ::Subsection:: *)
(*SIDE VIEW WITH GRID - SPLIT OPTICS // was working...*)


(* ::Input:: *)
(*(*TO FIX*)*)
(**)
(*If[(whichOptics=="LHCb35Upg2Split"),*)
(*bigBanner["TO DO "];*)
(*(*all this is undefined for non-split optics*)*)
(*Unprotect[zScreenHTop2,xScreenHTop2,zScreenHCen2,xScreenHCen2,zScreenHBot2,xScreenHBot2];*)
(*Unprotect[zScreenLTop2,xScreenLTop2,zScreenLCen2,xScreenLCen2,zScreenLBot2,xScreenLBot2];*)
(*(****************************************************************************************************************)*)
(*(*L*)*)
(*{zScreenLCen2,xScreenLCen2}=*)
(*reflect[zScreenLCen,xScreenLCen,dirVect[zSecMirLMin,xSecMirLMin,zSecMirLMax,xSecMirLMax],zSecMirL,xSecMirL];*)
(*{zScreenLTop2,xScreenLTop2}=*)
(*reflect[zScreenLTop,xScreenLTop,dirVect[zSecMirLMin,xSecMirLMin,zSecMirLMax,xSecMirLMax],zSecMirL,xSecMirL];*)
(*{zScreenLBot2,xScreenLBot2}=*)
(*reflect[zScreenLBot,xScreenLBot,dirVect[zSecMirLMin,xSecMirLMin,zSecMirLMax,xSecMirLMax],zSecMirL,xSecMirL];*)
(*dirTheScreen2LPara=Normalize[{zScreenLTop2,xScreenLTop2}-{zScreenLBot2,xScreenLBot2}];*)
(*dirTheScreen2LPerp=({Cos[#],Sin[#]}&)[ArcTan[dirTheScreen2LPara[[1]],dirTheScreen2LPara[[2]]]-Pi/2];*)
(*Print[" dirTheScreen2LPara degrees wrt z-axis = ",nf1@dirTheScreen2LPara,*)
(*" angle with HOR ",nf1[Apply[ArcTan,dirTheScreen2LPara]/Degree]];*)
(*Print[" dirTheScreen2LPerp degrees wrt z-axis = ",nf1@dirTheScreen2LPerp,*)
(*" angle with HOR ",nf1[Apply[ArcTan,dirTheScreen2LPerp]/Degree]];*)
(*Print[" z (virtual screen) = ",nf1@zScreenLBot2," --- y (virtual screen) = ",nf1@xScreenLBot2];*)
(*Print[" z (virtual screen) = ",nf1@zScreenLCen2," --- y (virtual screen) = ",nf1@xScreenLCen2];*)
(*Print[" z (virtual screen) = ",nf1@zScreenLTop2," --- y (virtual screen) = ",nf1@xScreenLTop2];*)
(*(**)*)
(*(****************************************************************************************************************)*)
(*(*H*)*)
(*{zScreenHCen2,xScreenHCen2}=*)
(*reflect[zScreenHCen,xScreenHCen,dirVect[zSecMirHMin,xSecMirHMin,zSecMirHMax,xSecMirHMax],zSecMirH,xSecMirH];*)
(*{zScreenHTop2,xScreenHTop2}=*)
(*reflect[zScreenHTop,xScreenHTop,dirVect[zSecMirHMin,xSecMirHMin,zSecMirHMax,xSecMirHMax],zSecMirH,xSecMirH];*)
(*{zScreenHBot2,xScreenHBot2}=*)
(*reflect[zScreenHBot,xScreenHBot,dirVect[zSecMirHMin,xSecMirHMin,zSecMirHMax,xSecMirHMax],zSecMirH,xSecMirH];*)
(*dirTheScreen2HPara=Normalize[{zScreenHTop2,xScreenHTop2}-{zScreenHBot2,xScreenHBot2}];*)
(*dirTheScreen2HPerp=({Cos[#],Sin[#]}&)[ArcTan[dirTheScreen2HPara[[1]],dirTheScreen2HPara[[2]]]-Pi/2];*)
(*Print[" dirTheScreen2HPara degrees wrt z-axis = ",nf1@dirTheScreen2HPara,*)
(*" angle with HOR ",nf1[Apply[ArcTan,dirTheScreen2HPara]/Degree]];*)
(*Print[" dirTheScreen2HPerp degrees wrt z-axis = ",nf1@dirTheScreen2HPerp,*)
(*" angle with HOR ",nf1[Apply[ArcTan,dirTheScreen2HPerp]/Degree]];*)
(*Print[" z (virtual screen) = ",nf1@zScreenHBot2," --- y (virtual screen) = ",nf1@xScreenHBot2];*)
(*Print[" z (virtual screen) = ",nf1@zScreenHCen2," --- y (virtual screen) = ",nf1@xScreenHCen2];*)
(*Print[" z (virtual screen) = ",nf1@zScreenHTop2," --- y (virtual screen) = ",nf1@xScreenHTop2];*)
(*(**)*)
(*Protect[zScreenHTop2,xScreenHTop2,zScreenHCen2,xScreenHCen2,zScreenHBot2,xScreenHBot2];*)
(*Protect[zScreenLTop2,xScreenLTop2,zScreenLCen2,xScreenLCen2,zScreenLBot2,xScreenLBot2]*)
(*];*)
(**)
(**)


(* ::Subsection:: *)
(*ORIGINAL OLD partial // SPLIT*)


(* ::Input:: *)
(**)
(*Unprotect[zScreenHTop2,xScreenHTop2,zScreenHCen2,xScreenHCen2,zScreenHBot2,xScreenHBot2];*)
(*Unprotect[zScreenLTop2,xScreenLTop2,zScreenLCen2,xScreenLCen2,zScreenLBot2,xScreenLBot2];*)
(**)
(*{zScreenLTop,xScreenLTop}={zScreenL-(sizeTrnsvrsScreenL/2)*Sin[tiltScreenL],xScreenL+(sizeTrnsvrsScreenL/2)*Cos[tiltScreenL]};*)
(*{zScreenLCen,xScreenLCen}={zScreenL,xScreenL};*)
(*{zScreenLBot,xScreenLBot}={zScreenL+(sizeTrnsvrsScreenL/2)*Sin[tiltScreenL],xScreenL-(sizeTrnsvrsScreenL/2)*Cos[tiltScreenL]};*)
(**)
(*{zScreenLCen2,xScreenLCen2}=reflect[zScreenLCen,xScreenLCen,dirVect[zSecMirLMin,xSecMirLMin,zSecMirLMax,xSecMirLMax],zSecMirL,xSecMirL];*)
(*{zScreenLTop2,xScreenLTop2}=reflect[zScreenLTop,xScreenLTop,dirVect[zSecMirLMin,xSecMirLMin,zSecMirLMax,xSecMirLMax],zSecMirL,xSecMirL];*)
(*{zScreenLBot2,xScreenLBot2}=reflect[zScreenLBot,xScreenLBot,dirVect[zSecMirLMin,xSecMirLMin,zSecMirLMax,xSecMirLMax],zSecMirL,xSecMirL];*)
(**)
(**)
(*plot=ShowSystem[analyzedSystem,AspectRatio->Automatic,Axes->True,AxesLabel->{"z (mm)","transverse(radial) (mm)"},AxesStyle->Thick,Background->White,ColorView->SourceID,Frame->True,(*Frame->{{True,True},{False,False}},*)(*FrameBox\[Rule]True,*)FrameStyle->Directive[Black,15],FrameTicks->True,GraphicDesign->Wire,GridLines->myGrid,ImageSize->Full,LabelStyle->Directive[Background->White,FontFamily->"Helvetica",Bold,16],OutputType->StandardGraphics,PlotRange->plotRange2DFull,PlotType->TopView,SequentialTrace->False,ShowLabels->False,(*all graphics goes in epilog*)Epilog->{(*If[whichOptics=="LHCb35Upg2Split",{Style[Point[{edgeParaFSNear[[1]],edgeParaFSNear[[2]]}],Blue,PointSize[0.01]],Style[Point[{edgeParaFSAway[[1]],edgeParaFSAway[[2]]}],Red,PointSize[0.01]],Style[Point[{edgeParaFSNearRefl[[1]],edgeParaFSNearRefl[[2]]}],Blue,PointSize[0.01]],Style[Point[{edgeParaFSAwayRefl[[1]],edgeParaFSAwayRefl[[2]]}],Red,PointSize[0.01]]},Style[Circle[{0,0},1],Red,Thickness[.02]]],*)(*ScreenL:real and conceptual*)Style[Point[{zScreenLCen,xScreenLCen}],Green,PointSize[0.01]],Style[Point[{zScreenLTop,xScreenLTop}],Green,PointSize[0.01]],Style[Point[{zScreenLBot,xScreenLBot}],Green,PointSize[0.01]],Style[Point[{zScreenLCen2,xScreenLCen2}],Green,PointSize[0.01]],Style[Point[{zScreenLTop2,xScreenLTop2}],Green,PointSize[0.01]],Style[Point[{zScreenLBot2,xScreenLBot2}],Green,PointSize[0.01]],(*Line containing the conceptual screen*)Style[Line[Map[{zScreenLCen2,xScreenLCen2}+#*dirTheScreenL2Para&,{+1500/2,-1500/2}]],DotDashed,Blue,Thickness[.0025]],(*COC-based SdC axes*)(*!@#$% TO FIX for no elevation*)dirTheScreenL2Para=Normalize[{zScreenLTop2,xScreenLTop2}-{zScreenLBot2,xScreenLBot2}];*)
(*dirTheScreenL2Perp=({Cos[#],Sin[#]}&)[ArcTan[dirTheScreenL2Para[[1]],dirTheScreenL2Para[[2]]]-Pi/2];*)
(*Style[Arrow[Map[{centerPriMirL[[1]],centerPriMirL[[2]]}+#*dirTheScreenL2Perp&,{0,1000}]],Blue,Thickness[.005]],Style[Arrow[Map[{centerPriMirL[[1]],centerPriMirL[[2]]}+#*dirTheScreenL2Para&,{0,1000}]],Blue,Thickness[.005]],Style[InfiniteLine[Map[{centerPriMirL[[1]],centerPriMirL[[2]]}+#*dirTheScreenL2Perp&,{0,4000}]],DotDashed,Blue,Thickness[.003]],Style[InfiniteLine[Map[{centerPriMirL[[1]],centerPriMirL[[2]]}+#*dirTheScreenL2Para&,{0,1000}]],DotDashed,Blue,Thickness[.003]],(*???*)(*Style[Line[{{centerPriMirL[[1]],centerPriMirL[[2]]},2{2100,250}}],Dashed,Black,Thickness[0.1]],*)(*floor*)Style[HalfPlane[{{0,0},{2*zBoxMax,0}},{0,-1}],Black,Opacity[0.4]],(*Construction lines for the virtual FS*)Style[Line[{{zScreenLCen,xScreenLCen},{zScreenLCen2,xScreenLCen2}}],Dashed,Black,Thickness[.0005]],Style[Line[{{zScreenLTop,xScreenLTop},{zScreenLTop2,xScreenLTop2}}],Dashed,Black,Thickness[.0005]],Style[Line[{{zScreenLBot,xScreenLBot},{zScreenLBot2,xScreenLBot2}}],Dashed,Black,Thickness[.0005]],(*parallel to the maximum track angle*)(*what is used for?*)Style[Line[{{centerPriMirL[[1]],centerPriMirL[[2]]},{centerPriMirL[[1]],centerPriMirL[[2]]}+10000{Cos[maxAccTransv],Sin[maxAccTransv]}}],Dashed,Black,Thickness[.0005]],(*real FS*)Style[Line[{{zScreenLBot,xScreenLBot},{zScreenLTop,xScreenLTop}}],Darker@Green,Thickness[0.005]],(*virtual FS*)Style[Line[{{zScreenLBot2,xScreenLBot2},{zScreenLTop2,xScreenLTop2}}],DotDashed,Darker@Green,Thickness[.005]],Style[InfiniteLine[{{zScreenLBot2,xScreenLBot2},{zScreenLTop2,xScreenLTop2}}],Dashed,Green,Thickness[.001]],(*RICH envelope/box*)Style[Line[{{zBoxMin,zBoxMinYMin},{zBoxMin,zBoxYMax}}],Black,Thickness[.01]],Style[Line[{{zBoxMin,zBoxYMax},{zBoxMax,zBoxYMax}}],Black,Thickness[.01]],Style[Line[{{zBoxMax,zBoxYMax},{zBoxMax,zBoxMaxYMin}}],Black,Thickness[.01]],{Opacity[0.15],Polygon[{{zBoxMin,0},{zBoxMin,zBoxYMax},{zBoxMax,zBoxYMax},{zBoxMax,0}}]},(*real earth floor for rich1*)Style[Line[{{zBoxMin,0},{zBoxMax,0}}],Black,Thickness[.005]],(*circles*)Style[Circle[{centerPriMirL[[1]],centerPriMirL[[2]]},radiusPriMirL,{-1/2,0.9}],Blue],Style[Circle[{centerPriMirL[[1]],centerPriMirL[[2]]},Sqrt[centerPriMirL[[1]]^2+centerPriMirL[[2]]^2],{-1/2,1}],Blue],(*span of track angles shade*)Style[InfiniteLine[{{0,0},10000{Cos[maxAccTransv],Sin[maxAccTransv]}}],DotDashed,Black,Thickness[.003]],Style[InfiniteLine[{{0,0},10000{Cos[0.000],Sin[0.000]}}],DotDashed,Black,Thickness[.003]],Style[InfiniteLine[{{0,0},10000{Cos[maxAccTransv],Sin[maxAccTransv]}}],DotDashed,Black,Thickness[.003]],Style[InfiniteLine[{{0,0},10000{Cos[0.000],Sin[0.000]}}],DotDashed,Black,Thickness[.003]],Style[Annulus[{0,0},{0.9*zBoxMin,1.1*zBoxMax},{0.0+elevAngle Degree,maxAccTransv+elevAngle Degree}],Opacity[0.25],Green,Thickness[.003]],(*BCO*)Style[Circle[{0,0},50],Red,Thickness[.02]],(*Pri Mir*)Style[Circle[{centerPriMirL[[1]],centerPriMirL[[2]]},radiusPriMirL,{-0.5,1.0}],Dashed,Darker@Green,Thickness[.005]],(*Pri Mir focal sphere*)Style[Circle[{centerPriMirL[[1]],centerPriMirL[[2]]},radiusPriMirL/2,{-0.5,+1.0}],Dashed,Orange,Thickness[.0025]],(*center of secondary mirrors*)Style[Point[{zSecMirL,xSecMirL}],Black,PointSize[0.01]],(*edges of secondary mirrors*)Style[Point[Map[{zSecMirL,xSecMirL}+#*{Sin[tiltSecMirL],-Cos[tiltSecMirL]}&,{-sizeTrnsvrsSecMirL/2,+sizeTrnsvrsSecMirL/2}]],Black,PointSize[.01]],(*Virtual Pri Mir*)Style[Point[{centerPriMirLRefl[[1]],centerPriMirLRefl[[2]]}],Yellow,PointSize[0.03]],Style[Circle[{centerPriMirLRefl[[1]],centerPriMirLRefl[[2]]},radiusPriMirL/2,{1.05Pi,1.2Pi}],Dashed,Orange,Thickness[.0025]],(*COC*)Style[Point[{centerPriMirL[[1]],centerPriMirL[[2]]}],Yellow,PointSize[0.03]],Style[Circle[{centerPriMirL[[1]],centerPriMirL[[2]]},50],Blue,Thickness[.005]]}];*)
(*Print@plot;*)
(**)
(*(*Export["C:\\TEMP\\optics-soa-01r1"<>tagString<>"-schema"<>"-"<>thisTimeStamp<>".pdf",plot,"PDF"]*)*)
(**)
(*(*Rotate[plot,-(ArcTan[dirTheScreenL2Para[[1]],dirTheScreenL2Para[[2]]]-Pi/2),{centerPriMirL[[1]],centerPriMirL[[2]]}]*)*)


(* ::Subsection:: *)
(*ORIGINAL OLD partial // NON-SPLIT*)


(* ::Input:: *)
(*(**)*)
(*If[(whichOptics!="LHCb35Upg2Split"),*)
(*(**)*)
(*Unprotect[xScreenBot2,xScreenCen2,xScreenTop2,zScreenBot2,zScreenCen2,zScreenTop2];*)
(*(**)*)
(*(* Determine the elevation angle *)*)
(**)
(**)
(**)
(*{zScreenTop,xScreenTop}={zScreen-(sizeTrnsvrsScreen/2)*Sin[tiltScreen],xScreen+(sizeTrnsvrsScreen/2)*Cos[tiltScreen]};*)
(*{zScreenCen,xScreenCen}={zScreen,xScreen};*)
(*{zScreenBot,xScreenBot}={zScreen+(sizeTrnsvrsScreen/2)*Sin[tiltScreen],xScreen-(sizeTrnsvrsScreen/2)*Cos[tiltScreen]};*)
(**)
(**)
(*{zScreenCen2,xScreenCen2}=*)
(*reflect[zScreenCen,xScreenCen,dirVect[zSecMirMin,xSecMirMin,zSecMirMax,xSecMirMax],zSecMir,xSecMir];{zScreenTop2,xScreenTop2}=*)
(*reflect[zScreenTop,xScreenTop,dirVect[zSecMirMin,xSecMirMin,zSecMirMax,xSecMirMax],zSecMir,xSecMir];{zScreenBot2,xScreenBot2}=*)
(*reflect[zScreenBot,xScreenBot,dirVect[zSecMirMin,xSecMirMin,zSecMirMax,xSecMirMax],zSecMir,xSecMir];*)
(**)
(*dirVectScreen=dirVect[zScreenBot,xScreenBot,zScreenTop,xScreenTop];*)
(*dirVectScreenAngleDegree=Last@ToPolarCoordinates[dirVectScreen];*)
(*dirVectSecMir=dirVect[zSecMirMax,xSecMirMax,zSecMirMin,xSecMirMin];*)
(*dirVectSecMirAngleDegree=Last@ToPolarCoordinates[dirVectSecMir];*)
(*delta=VectorAngle[dirVectScreen,dirVectSecMir];*)
(**)
(**)
(*(**)*)
(**)
(*(**)*)
(**)
(*elevateCoordSystDegree=(Pi/2-Last@ToPolarCoordinates[RotationMatrix[-delta] . dirVectSecMir])/Degree;*)
(*(**)*)
(*printD@elevateCoordSystDegree;*)
(*(**)*)
(*Protect[xScreenBot2,xScreenCen2,xScreenTop2,zScreenBot2,zScreenCen2,zScreenTop2];*)
(*(**)*)
(*If[Length@analyzedSystem>0*)
(*,*)
(*Print[" found an analyzed system ... "];*)
(*miniBanner[" !@#$% SO FAR ONLY NO-ELEVATION IS CORRECT -> TO FIX "];*)
(*(* SHORTCUT BELOW -> ttvrt:=tiltTheViewRotTra3DZ0*)*)
(*(**)*)
(*plot=ShowSystem[analyzedSystem,*)
(*AspectRatio->Automatic,*)
(*Axes->True,*)
(*AxesLabel->{"(mm)","(mm)"},*)
(*AxesStyle->Thick,*)
(*Background->White,*)
(*ColorView->SourceID,*)
(*(*Frame->{{True,True},{False,False}},*)*)
(*FrameBox->True,*)
(*FrameStyle->Directive[Orange,12],*)
(*FrameTicks->True,*)
(*GraphicDesign->Wire,*)
(*GridLines->myGrid,*)
(*ImageSize->Large,*)
(*LabelStyle->Directive[Background->White,FontFamily->"Helvetica",Bold,12],*)
(*OutputType->StandardGraphics,*)
(*PlotRange->plotRange2D,*)
(*PlotLabel->Style[tagString,Large,Bold,Blue],*)
(*PlotType->TopView,*)
(*SequentialTrace->False,*)
(*ShowLabels->False,*)
(*(* all graphics goes in epilog *)*)
(*Epilog->{*)
(*Style[Circle[{0,0},1],Red,Thickness[.02]]*)
(*(* TO FIX*)
(*,{Style[Point[{edgeParaFSNear[[1]],edgeParaFSNear[[2]]}],Blue,PointSize[0.01]],*)
(*Style[Point[{edgeParaFSAway[[1]],edgeParaFSAway[[2]]}],Red,PointSize[0.01]],*)
(*Style[Point[{edgeParaFSNearRefl[[1]],edgeParaFSNearRefl[[2]]}],Blue,PointSize[.005]],*)
(*Style[Point[{edgeParaFSAwayRefl[[1]],edgeParaFSAwayRefl[[2]]}],Red,PointSize[.005]]}*)*)
(*,*)
(*(* Screen: real and conceptual *)*)
(*(**)*)
(*Style[Point[(*ttvrt@*){zScreenCen,xScreenCen}],Green,PointSize[.01]],*)
(*Style[Point[(*ttvrt@*){zScreenTop,xScreenTop}],Green,PointSize[.01]],*)
(*Style[Point[(*ttvrt@*){zScreenBot,xScreenBot}],Green,PointSize[.01]],*)
(*Style[Point[(*ttvrt@*){zScreenCen2,xScreenCen2}],Green,PointSize[.01]],*)
(*Style[Point[(*ttvrt@*){zScreenTop2,xScreenTop2}],Green,PointSize[.01]],*)
(*Style[Point[(*ttvrt@*){zScreenBot2,xScreenBot2}],Green,PointSize[.01]],*)
(*,*)
(*(* Line containing the conceptual screen *)*)
(*Style[Line[Map[(*ttvrt@*){zScreenCen2,xScreenCen2}+#*dirTheScreen2Para&,{+1500/2,-1500/2}]],DotDashed,Blue,Thickness[.0025]]*)
(*,*)
(*(* COC-based SdC axes *)(* !@#$% TO FIX for no elevation *)*)
(*dirTheScreen2Para=Normalize[(*ttvrt@*){zScreenTop2,xScreenTop2}-(*ttvrt@*){zScreenBot2,xScreenBot2}];*)
(*dirTheScreen2Perp=({Cos[#],Sin[#]}&)[ArcTan[dirTheScreen2Para[[1]],dirTheScreen2Para[[2]]]-Pi/2];*)
(*Style[Arrow[Map[{centerPriMir[[1]],centerPriMir[[2]]}+#*dirTheScreen2Perp&,{0,1000}]],Blue,Thickness[.005]],*)
(*Style[Arrow[Map[{centerPriMir[[1]],centerPriMir[[2]]}+#*dirTheScreen2Para&,{0,1000}]],Blue,Thickness[.005]],*)
(*Style[InfiniteLine[Map[{centerPriMir[[1]],centerPriMir[[2]]}+#*dirTheScreen2Perp&,{0,4000}]],DotDashed,Blue,Thickness[.003]],*)
(*Style[InfiniteLine[Map[{centerPriMir[[1]],centerPriMir[[2]]}+#*dirTheScreen2Para&,{0,1000}]],DotDashed,Blue,Thickness[.003]],*)
(*(*???*)*)
(*(*Style[Line[{{centerPriMir[[1]],centerPriMir[[2]]},2{2100,250}}],Dashed,Black,Thickness[0.5]],*)*)
(*(* floor *)*)
(*Style[HalfPlane[{(*ttvrt@*){0,0},(*ttvrt@*){2*zBoxMax,0}},{0,-1}],Black,Opacity[0.4]],*)
(*(* Construction lines for the virtual FS *)*)
(*Style[Line[{(*ttvrt@*){zScreenCen,xScreenCen},(*ttvrt@*){zScreenCen2,xScreenCen2}}],Dashed,Black,Thickness[.0005]],*)
(*Style[Line[{(*ttvrt@*){zScreenTop,xScreenTop},(*ttvrt@*){zScreenTop2,xScreenTop2}}],Dashed,Black,Thickness[.0005]],*)
(*Style[Line[{(*ttvrt@*){zScreenBot,xScreenBot},(*ttvrt@*){zScreenBot2,xScreenBot2}}],Dashed,Black,Thickness[.0005]],*)
(*,*)
(*(* parallel to the maximum track angle *)(* what is used for? *)*)
(*(*Style[Line[{{centerPriMir[[1]],centerPriMir[[2]]},{centerPriMir[[1]],centerPriMir[[2]]}+10000{Cos[0.25],Sin[0.25]}}],Dashed,Black,Thickness[.0005]],*)*)
(*(* real FS *)*)
(*Style[Line[{(*ttvrt@*){zScreenBot,xScreenBot},(*ttvrt@*){zScreenTop,xScreenTop}}],Darker@Green,Thickness[.005]],*)
(*,*)
(*(* virtual FS *)*)
(*Style[Line[{(*ttvrt@*){zScreenBot2,xScreenBot2},(*ttvrt@*){zScreenTop2,xScreenTop2}}],DotDashed,Darker@Green,Thickness[.005]],*)
(*Style[InfiniteLine[{{zScreenBot2,xScreenBot2},{zScreenTop2,xScreenTop2}}],Dashed,Green,Thickness[.001]],*)
(**)
(*Style[Line[(*ttvrt/@*){{zBoxMin,zBoxMinYMin},{zBoxMin,zBoxYMax}}],Black,Thickness[.01]],*)
(*(*Style[Line[(*ttvrt/@*){{zBoxMin,zBoxYMax},{zBoxMax,zBoxYMax}}],Black,Thickness[.01]],*)*)
(*Style[Line[(*ttvrt/@*){{zBoxMax,zBoxYMax},{zBoxMax,zBoxMaxYMin}}],Black,Thickness[.01]],*)
(*{Opacity[0.15],Polygon[(*ttvrt/@*){{zBoxMin,0},{zBoxMin,zBoxYMax},{zBoxMax,zBoxYMax},{zBoxMax,0}}]},*)
(*(* real earth floor for rich1 *)*)
(*Style[Line[(*ttvrt/@*){{0,0},{1.3*zBoxMax,0}}],Black,Thickness[.005]],*)
(*(* circles *)*)
(*Style[Circle[{centerPriMir[[1]],centerPriMir[[2]]},radiusPriMir,{-1/2,0.9}],Blue],*)
(*Style[Circle[{centerPriMir[[1]],centerPriMir[[2]]},Sqrt[centerPriMir[[1]]^2+centerPriMir[[2]]^2],{-1/2,1}],Blue],*)
(*(* span of track angles shade *)*)
(*Style[InfiniteLine[(*ttvrt/@*){{0,0},10000{Cos[trnsvrsAcc],Sin[trnsvrsAcc]}}],DotDashed,Black,Thickness[.003]],*)
(*Style[InfiniteLine[(*ttvrt/@*){{0,0},10000{Cos[minAcc],Sin[minAcc]}}],DotDashed,Black,Thickness[.003]],*)
(*Style[InfiniteLine[(*ttvrt/@*){{0,0},10000{Cos[trnsvrsAcc],Sin[trnsvrsAcc]}}],DotDashed,Black,Thickness[.003]],*)
(*Style[InfiniteLine[(*ttvrt/@*){{0,0},10000{Cos[minAcc],Sin[minAcc]}}],DotDashed,Black,Thickness[.003]],*)
(**)
(**)
(*(*acceptance shade*)*)
(*Style[Disk[(*ttvrt@*){0,0},3*radiusPriMir,*)
(*{minAcc/1000(*+elevateCoordSystDegree Degree*),(* TO FIX: why minAcc in rad and trnsvrsAcc in marad??? *)*)
(*trnsvrsAcc(*+elevateCoordSystDegree Degree*)}],*)
(*Opacity[0.25],Green,Thickness[.03]],*)
(**)
(*(* BCO *)*)
(*Style[Circle[(*ttvrt@*){0,0},50],Red,Thickness[.02]],*)
(*(* Pri Mir *)*)
(*Style[Circle[{centerPriMir[[1]],centerPriMir[[2]]},radiusPriMir,{-elevateCoordSystDegree Degree,1.0}],Dashed,Darker@Green,Thickness[.005]],*)
(**)
(*(* Pri Mir focal sphere *)*)
(*Style[Circle[{centerPriMir[[1]],centerPriMir[[2]]},radiusPriMir/2,{elevateCoordSystDegree Degree,+1.0}],Dashed,Orange,Thickness[.0025]],*)
(**)
(*(* center of secondary mirrors *)*)
(*Style[Point[(*ttvrt@*){zSecMir,xSecMir}],Black,PointSize[.005]],*)
(**)
(*(* edges of secondary mirrors *)*)
(*Style[Point[(*ttvrt@*)Map[{zSecMir,xSecMir}+#*{Sin[tiltSecMir],-Cos[tiltSecMir]}&,{-sizeTrnsvrsSecMir/2,+sizeTrnsvrsSecMir/2}]],Black,PointSize[.01]],*)
(**)
(*(* Virtual Pri Mir // to fix: centerPriMirRefl *)*)
(*(* (*NEEDS FIXING*)*)
(*Style[Point[{centerPriMirRefl[[1]],centerPriMirRefl[[2]]}],Yellow,PointSize[0.03]],*)
(*Style[Circle[{centerPriMirRefl[[1]],centerPriMirRefl[[2]]},radiusPriMir/2,{1.05Pi,1.2Pi}],Dashed,Orange,Thickness[.0025]],*)
(**)*)
(**)
(*(* COC *)*)
(*Style[Point[{centerPriMir[[1]],centerPriMir[[2]]}],Yellow,PointSize[0.03]],*)
(*Style[Circle[{centerPriMir[[1]],centerPriMir[[2]]},50],Blue,Thickness[.005]]*)
(*}*)
(*];*)
(**)
(*Print@Show[plot,PlotRange->plotRange2D];*)
(*exportGraphicsToPDF[plot,"schema","-optics-",tagString,True,$dirOut];*)
(*plotFull=Show[plot,PlotRange->plotRange2DFull];*)
(*Print@Show[plotFull];*)
(*(*exportGraphicsToPDF[Show[plotFull,PlotRange->plotRange2DFull],"schemaFull","-optics-",tagString,True,$dirOut];*)If[(*elevateCoordSystFlag==False*)True,plotRot1=Rotate[plotFull,elevateCoordSystDegree Degree,{0,0}]];*)
(*Print@plotRot1;*)
(**)
(*]*)
(*];*)


(* ::Subsubtitle:: *)
(*ANALYZE HITS*)


(* ::Section:: *)
(*GENERAL // all hits*)


(* ::Input:: *)
(*(**)*)
(*(*=========================================================================*)*)
(*(* All pairs component-surface with intersections *)*)
(*(*=========================================================================*)*)
(*bigBanner["Double check component/surface mirror assignments"];*)
(*(**)*)
(*bigBanner[" FOR EVERY SYSTEM MUST CHECK AND DEFINE onThe_!!! "];*)
(*(**)*)
(*miniBanner["what is defined, checking..."];*)
(*(**)*)
(*If[(whichOptics!="LHCb35Upg2Split"),*)
(*printD@onThePriMirror;*)
(*printD@onTheSecMirror;*)
(*printD@onTheQuartzPlateFron;*)
(*printD@onTheQuartzPlateBack;*)
(*printD@onTheFS;*)
(*printD@onTheBox*)
(*];*)


(* ::Input:: *)
(*(**)*)
(*If[Length@turboTracedSystem>0,*)
(*miniBanner[" found a turbo-traced system ... "];*)
(*bigBanner[" make sure that turbo-trace did not miss rays..... // DONT USE HERE "];*)
(*Print@Tally@ReadTurboRays[turboTracedSystem,{ComponentNumber,SurfaceNumber}];*)
(*theCompSurfTurbo=DeleteDuplicates@ReadTurboRays[turboTracedSystem,{ComponentNumber,SurfaceNumber}];TableForm[theCompSurfTurbo=Sort[Sort[theCompSurfTurbo,#1[[2]]>#2[[2]]&],#1[[1]]<#2[[1]]&]];*)
(*Map[Print[" component # = ",#[[1]]," surface # = ",#[[2]]]&,theCompSurfTurbo]*)
(*];*)
(*If[Length@analyzedSystem>0,*)
(*miniBanner[" found an analyzed system ... "];*)
(*Print@Tally@ReadRays[analyzedSystem,{ComponentNumber,SurfaceNumber}];*)
(*theCompSurf=DeleteDuplicates@ReadRays[analyzedSystem,{ComponentNumber,SurfaceNumber}];*)
(*,*)
(*If[Length@turboTracedSystem>0,*)
(*Print[" found a turbo-traced system and not an analyzed system : use turbo... "];*)
(*bigBanner[" make sure that turbo-trace did not miss rays....."];*)
(*Print@Tally@ReadTurboRays[turboTracedSystem,{ComponentNumber,SurfaceNumber}];*)
(*theCompSurfTurbo=DeleteDuplicates@ReadTurboRays[turboTracedSystem,{ComponentNumber,SurfaceNumber}];*)
(*theCompSurf=theCompSurfTurbo;*)
(*];*)
(*Print[" NO DATA FOUND "];*)
(*];*)


(* ::Input:: *)
(**)
(**)
(*If[(propagateSystemYes==True)||(turboTraceYes==True),*)
(*miniBanner["what is from data..."];*)
(*TableForm[theCompSurf=Sort[Sort[theCompSurf,#1[[2]]>#2[[2]]&],#1[[1]]<#2[[1]]&]];*)
(*Map[Print[" component # = ",#[[1]]," surface # = ",#[[2]]]&,theCompSurf];*)
(*];*)


(* ::Subsection:: *)
(*non-split (==split1)*)


(* ::Input:: *)
(*If[(whichOptics!="LHCb35Upg2Split"),*)
(*If[Length@analyzedSystem>0,*)
(*Print[plotS=Graphics3D[{*)
(*{Blue,Point[ReadRays[analyzedSystem,RayStart,onThePriMirror]        ]},*)
(*{Green,Point[ReadRays[analyzedSystem,RayStart,onTheSecMirror]]},*)
(*{Yellow,Point[ReadRays[analyzedSystem,RayStart,onTheQuartzPlateFron]]},*)
(*{Cyan,Point[ReadRays[analyzedSystem,RayStart,onTheQuartzPlateBack]]},*)
(*{Magenta,Point[ReadRays[analyzedSystem,RayStart,onTheFS]]},*)
(*{Red,Point[ReadRays[analyzedSystem,RayStart,onTheBox]]}*)
(*},*)
(*AxesLabel->{"z (mm)","y (mm)","x (mm)"},*)
(*Axes->True,*)
(*ImageSize->Large,*)
(*ViewPoint->Above,*)
(*PlotRange->plotRange3D,*)
(*(*AspectRatio\[Rule]{1,1,1},*)*)
(*AspectRatio->Automatic,*)
(*PlotLabel->Style[tagString<>"--RayStart",Large,Bold,Blue]*)
(*]];*)
(*exportGraphicsToPDF[plotS,"RayTraceRayStartView","-optics-",tagString,True,$dirOut];*)
(*(**)*)
(*Print[plotE=Graphics3D[{*)
(*{Blue,Point[ReadRays[analyzedSystem,RayEnd,onThePriMirror]]},*)
(*{Green,Point[ReadRays[analyzedSystem,RayEnd,onTheSecMirror]]},*)
(*{Yellow,Point[ReadRays[analyzedSystem,RayEnd,onTheQuartzPlateFron]]},*)
(*{Cyan,Point[ReadRays[analyzedSystem,RayEnd,onTheQuartzPlateBack]]},*)
(*{Magenta,Point[ReadRays[analyzedSystem,RayEnd,onTheFS]]},*)
(*{Red,Point[ReadRays[analyzedSystem,RayEnd,onTheBox]]}*)
(*},*)
(*AxesLabel->{"z (mm)","y (mm)","x (mm)"},*)
(*Axes->True,*)
(*ImageSize->Large,*)
(*ViewPoint->Above,*)
(*PlotRange->plotRange3D,*)
(*(*AspectRatio\[Rule]{1,1,1},*)*)
(*AspectRatio->Automatic,*)
(*PlotLabel->Style[tagString<>"--RayEnd",Large,Bold,Blue]*)
(*]];*)
(*exportGraphicsToPDF[plotE,"RayTraceRayEndView","-optics-",tagString,True,$dirOut];*)
(*(*=========================================================================*)*)
(*(* select and tag all rays reaching the FS *)*)
(*(*=========================================================================*)*)
(*raysOnTheFSId=ReadRays[analyzedSystem,{SourceID,RaySourceNumber},onTheFS];*)
(*Print[" # of selected rays on the FS                 ",Length[raysOnTheFSId]];*)
(*Print[" # of selected rays on the FS - no duplicates ",Length[DeleteDuplicates@raysOnTheFSId]];*)
(*Print[" # of different SourceId - no duplicates      ",Length[Tally[Map[Part[#,1]&,raysOnTheFSId]]]];*)
(*]*)
(*];*)


(* ::Subsection:: *)
(*split2*)


(* ::Subsubsection:: *)
(*rayStart*)


(* ::Input:: *)
(*If[(whichOptics=="LHCb35Upg2Split"),*)
(*Print@Graphics3D[{*)
(*{Blue,PointSize[Large],Point[ReadRays[analyzedSystem,RayStart,onThePriMirrorL]]},*)
(*{Blue,PointSize[Large],Point[ReadRays[analyzedSystem,RayStart,onThePriMirrorH]]},*)
(*{Magenta,Point[ReadRays[analyzedSystem,RayStart,onTheSecMirrorL]]},*)
(*{Magenta,Point[ReadRays[analyzedSystem,RayStart,onTheSecMirrorH]]},*)
(*{Green,Point[ReadRays[analyzedSystem,RayStart,onTheFSL]]},*)
(*{Green,Point[ReadRays[analyzedSystem,RayStart,onTheFSH]]},*)
(*{Orange,Point[ReadRays[analyzedSystem,RayStart,onTheBox]]}*)
(*},*)
(*AxesLabel->{"z (mm)","y (mm)","x (mm)"},*)
(*Axes->True,*)
(*ImageSize->Large,*)
(*ViewPoint->Above,*)
(*PlotRange->plotRange3D,*)
(*(*AspectRatio\[Rule]{1,1,1},*)*)
(*AspectRatio->Automatic,*)
(*PlotLabel->Style[tagString<>"--RayStart",Large,Bold,Blue]*)
(*]*)
(*];*)


(* ::Subsubsection:: *)
(*rayEnd*)


(* ::Input:: *)
(*If[(whichOptics=="LHCb35Upg2Split"),*)
(*Print@Graphics3D[{*)
(*{Blue,Point[ReadRays[analyzedSystem,RayEnd,onThePriMirrorL]]},*)
(*{Blue,Point[ReadRays[analyzedSystem,RayEnd,onThePriMirrorH]]},*)
(*{Magenta,Point[ReadRays[analyzedSystem,RayEnd,onTheSecMirrorL]]},*)
(*{Magenta,Point[ReadRays[analyzedSystem,RayEnd,onTheSecMirrorH]]},*)
(*{Green,Point[ReadRays[analyzedSystem,RayEnd,onTheFSL]]},*)
(*{Green,Point[ReadRays[analyzedSystem,RayEnd,onTheFSH]]},*)
(*{Orange,Point[ReadRays[analyzedSystem,RayEnd,onTheBox]]}*)
(*},*)
(*AxesLabel->{"z (mm)","y (mm)","x (mm)"},*)
(*Axes->True,*)
(*ImageSize->Large,*)
(*ViewPoint->Above,*)
(*PlotRange->plotRange3D,*)
(*(*AspectRatio\[Rule]{1,1,1},*)*)
(*AspectRatio->Automatic,*)
(*PlotLabel->Style[tagString<>"--RayEnd",Large,Bold,Blue]*)
(*]*)
(*];*)


(* ::Section:: *)
(*hits onTheFS*)


(* ::Subsection:: *)
(*init*)


(* ::Input:: *)
(*theGridFS={Table[k,{k,-700,+700,100}],Table[k,{k,-700,+700,100}]};*)
(*theTicksFS={Table[k,{k,-700,+700,200}],Table[k,{k,-700,+700,200}]};*)
(*If[iRICH==1,theRotAngle=0;thisPlotLabel="RICH1 - looking along the beam; up/down is up/down "];*)
(*If[iRICH==2,theRotAngle=Pi/2;thisPlotLabel="RICH2 - looking along the beam; up/down is up/down "];*)
(*maxSizeThrdDimScreen=Max[{sizeThrdDimScreen,sizeThrdDimScreen}];*)
(*maxSizeTrnsvrsScreen=Max[{sizeTrnsvrsScreen,sizeTrnsvrsScreen}];*)
(**)
(*columnWidth=56;*)
(*columnPlaneWidth=12*columnWidth;*)
(*columnLength=24*columnWidth;*)
(**)
(*Clear[singleColumn,k]*)
(*singleColumn[k_]:={*)
(*Graphics[{Red,Line[{{-columnLength/2,k-columnWidth/2},{+columnLength/2,k-columnWidth/2}}]}],   *)
(*Graphics[{Red,Line[{{-columnLength/2,k+columnWidth/2},{+columnLength/2,k+columnWidth/2}}]}],*)
(*Graphics[{Red,Line[{{-columnLength/2,k-columnWidth/2},{-columnLength/2,k+columnWidth/2}}]}], *)
(*Graphics[{Red,Line[{{+columnLength/2,k-columnWidth/2},{+columnLength/2,k+columnWidth/2}}]}]*)
(*};*)
(*pdaArray:=Table[singleColumn[(k-6.5)*columnWidth],{k,1,12}];*)


(* ::Subsection:: *)
(*non-split (==split1)*)


(* ::Input:: *)
(*(*=======================================================================================*)(* SurfaceNumber is PER-COMPONENT!!! // if you resonate all then SufaceNumber uniquely identifies the different surfaces!!! *)*)
(*(*=======================================================================================*)*)
(*If[(whichOptics!="LHCb35Upg2Split")*)
(*,*)
(*bigBanner[" FOR EVERY SYSTEM MUST CHECK AND DEFINE onTheFS!!! "];*)
(*(*onTheFS={ComponentNumber\[Rule]{5,6},SurfaceNumber\[Rule]1};*)(*!@#$% list does not work....*)*)
(*(*Unprotect[onTheFS];Remove[onTheFS];Clear[onTheFS];*)(*!@#$%*)*)
(*onTheFS={ComponentNumber->4,SurfaceNumber->1};*)
(*iSurf=False;*)
(*(**)*)
(*If[Length@analyzedSystem>0*)
(*,*)
(*printD@onTheFS;*)
(*(*=======================================================================================*)*)
(*(* on the FS *)*)
(*(*=======================================================================================*)*)
(*raysOnTheFS2D=ReadRays[analyzedSystem,SurfaceCoordinates,onTheFS];*)
(*raysOnTheFS3D=ReadRays[analyzedSystem,RayEnd,onTheFS];*)
(*raysOnTheFSTilt=ReadRays[analyzedSystem,RayTilt,onTheFS];*)
(*If[(Length@raysOnTheFS2D>0)&&(Length@raysOnTheFS3D>0)&&(Length@raysOnTheFSTilt>0),iSurf=True];*)
(*(*=======================================================================================*)*)
(*(* on the FS all *)*)
(*(*=======================================================================================*)*)
(*Print[Rotate[Show[pdaArray,Graphics[Point[swapTheXYCoords/@raysOnTheFS2D],AspectRatio->Automatic,*)
(*AxesLabel->{" hor1 (mm)"," ver1 (mm)"},*)
(*PlotLabel->thisPlotLabel,*)
(*GridLines->theGridFS,*)
(*Ticks->theTicksFS*)
(*]],theRotAngle]*)
(*];*)
(*(*=======================================================================================*)*)
(*If[iSurf,*)
(*bigBanner[" SOME RAYS on FS !!! "];*)
(*minXRaysOnTheFS2D=Min[Transpose[raysOnTheFS2D][[1]]];*)
(*medXRaysOnTheFS2D=Median[Transpose[raysOnTheFS2D][[1]]];*)
(*maxXRaysOnTheFS2D=Max[Transpose[raysOnTheFS2D][[1]]];*)
(*minYRaysOnTheFS2D=Min[Transpose[raysOnTheFS2D][[2]]];*)
(*medYRaysOnTheFS2D=Median[Transpose[raysOnTheFS2D][[2]]];*)
(*maxYRaysOnTheFS2D=Max[Transpose[raysOnTheFS2D][[2]]];*)
(*printD[minXRaysOnTheFS2D];*)
(*printD[medXRaysOnTheFS2D];*)
(*printD[maxXRaysOnTheFS2D];*)
(*printD[minYRaysOnTheFS2D];*)
(*printD[medYRaysOnTheFS2D];*)
(*printD[maxYRaysOnTheFS2D]*)
(*,*)
(*bigBanner[" NOTHING on FS !!! "]*)
(*];*)
(*(*=======================================================================================*)*)
(**)
(*If[Length@raysOnTheFS2D>0,*)
(*plotHitsOnThePDA1=Show[Graphics[Point[raysOnTheFS2D],*)
(*Axes->True,*)
(*ImageSize->Full,*)
(*AxesLabel->{" hor1 (mm)"," ver1 (mm)"},*)
(*PlotLabel->thisPlotLabel,*)
(*PlotRange->{*)
(*{-sizeThrdDimScreen/2,+sizeThrdDimScreen/2},*)
(*{-sizeTrnsvrsScreen/2,+sizeTrnsvrsScreen/2}},*)
(*AspectRatio->Automatic,*)
(*GridLines->theGridFS,*)
(*Ticks->theTicksFS*)
(*]*)
(*];*)
(*plotHitsOnThePDA2=MapAt[GeometricTransformation[#,ReflectionTransform[{-1,1}]]&,plotHitsOnThePDA1,{1}];*)
(*Print[plotHitsOnThePDA3=Rotate[*)
(*Show[{*)
(*plotHitsOnThePDA2,*)
(*Graphics[{Blue,Line[{{minYRaysOnTheFS2D,minXRaysOnTheFS2D},{maxYRaysOnTheFS2D,minXRaysOnTheFS2D}}]}],    Graphics[{Blue,Line[{{minYRaysOnTheFS2D,maxXRaysOnTheFS2D},{maxYRaysOnTheFS2D,maxXRaysOnTheFS2D}}]}],*)
(*Graphics[{Blue,Line[{{minYRaysOnTheFS2D,minXRaysOnTheFS2D},{minYRaysOnTheFS2D,maxXRaysOnTheFS2D}}]}],    Graphics[{Blue,Line[{{maxYRaysOnTheFS2D,minXRaysOnTheFS2D},{maxYRaysOnTheFS2D,maxXRaysOnTheFS2D}}]}],*)
(*pdaArray*)
(*},AspectRatio->Automatic,PlotRange->{*)
(*{-maxSizeThrdDimScreen/2,+maxSizeThrdDimScreen/2},*)
(*{-maxSizeTrnsvrsScreen/2,+maxSizeTrnsvrsScreen/2}*)
(*},*)
(*GridLines->theGridFS,*)
(*Ticks->theTicksFS],*)
(*theRotAngle*)
(*]*)
(*]*)
(*]*)
(*];*)
(*];*)


(* ::Subsubsection:: *)
(* my Focal Surface Analyze*)


(* ::Input:: *)
(*(*=========================================================================*)*)
(*(* my Focal Surface Analyze *)*)
(*(*=========================================================================*)*)
(*If[(whichOptics!="LHCb35Upg2Split")*)
(*,*)
(*If[Length@raysOnTheFS3D>0,*)
(*bigBanner["FS"];*)
(*{zPDACenter,xPDACenter,sizeFSTrnsvrs,sizeFSThrdDim,medianResThetaProj,medianResTheta}=myFocalSurfaceAnalyze[raysOnTheFS3D,raysOnTheFS2D,raysOnTheFSTilt,tiltScreen];*)
(*]*)
(*];*)


(* ::Input:: *)
(**)
(**)


(* ::Subsection:: *)
(*split2*)


(* ::Input:: *)
(*(*=======================================================================================*)(* SurfaceNumber is PER-COMPONENT!!! // if you resonate all then SufaceNumber uniquely identifies the different surfaces!!! *)*)
(*(*=======================================================================================*)*)
(*If[(whichOptics=="LHCb35Upg2Split")*)
(*,*)
(*onTheFSAll={{ComponentNumber->5,SurfaceNumber->1},   {ComponentNumber->6,SurfaceNumber->1}      };*)
(*(*onTheFS={ComponentNumber\[Rule]{5,6},SurfaceNumber\[Rule]1};*)(*!@#$% list does not work....*)*)
(*(*Unprotect[onTheFS];Remove[onTheFS];Clear[onTheFS];*)(*!@#$%*)*)
(*iSurf1=False;*)
(*iSurf2=False;*)
(*(**)*)
(*If[Length@analyzedSystem>0,*)
(*printD@onTheFSL;*)
(*printD@onTheFSH;*)
(*(**)*)
(*(*=======================================================================================*)*)
(*(* on the FSL *)*)
(*(*=======================================================================================*)*)
(*raysOnTheFS2DL=ReadRays[analyzedSystem,SurfaceCoordinates,onTheFSL];*)
(*raysOnTheFS3DL=ReadRays[analyzedSystem,RayEnd,onTheFSL];*)
(*raysOnTheFSTiltL=ReadRays[analyzedSystem,RayTilt,onTheFSL];*)
(*If[(Length@raysOnTheFS2DL>0)&&(Length@raysOnTheFS3DL>0)&&(Length@raysOnTheFSTiltL>0),iSurf1=True];*)
(*(**)*)
(*(*=======================================================================================*)*)
(*(* on the FSH *)*)
(*(*=======================================================================================*)*)
(*raysOnTheFS2DH=ReadRays[analyzedSystem,SurfaceCoordinates,onTheFSH];*)
(*raysOnTheFS3DH=ReadRays[analyzedSystem,RayEnd,onTheFSH];*)
(*raysOnTheFSTiltH=ReadRays[analyzedSystem,RayTilt,onTheFSH];*)
(*If[(Length@raysOnTheFS2DH>0)&&(Length@raysOnTheFS3DH>0)&&(Length@raysOnTheFSTiltH>0),iSurf2=True];*)
(*(**)*)
(*(*=======================================================================================*)*)
(*(* on the FS *)*)
(*(*=======================================================================================*)*)
(*raysOnTheFS2D=Join[raysOnTheFS2DL,raysOnTheFS2DH];*)
(*(*Print[Rotate[Show[Graphics[Point[raysOnTheFS2D],AspectRatio->Automatic]],Pi/2]];*)*)
(*Print[Rotate[Show[Graphics[*)
(*{{Red,Point[swapTheXYCoords/@raysOnTheFS2DL]},{Blue,Point[swapTheXYCoords/@raysOnTheFS2DH]}}*)
(*,AspectRatio->Automatic,*)
(*AxesLabel->{" hor1 (mm)"," ver1 (mm)"},*)
(*PlotLabel->"RICH1 - looking along the beam; up is up "*)
(*]],0]*)
(*];*)
(*(*=======================================================================================*)*)
(*If[iSurf1,*)
(*bigBanner[" SOME RAYS on FSL !!! "];*)
(*minXRaysOnTheFS2DL=Min[Transpose[raysOnTheFS2DL][[1]]];*)
(*medXRaysOnTheFS2DL=Median[Transpose[raysOnTheFS2DL][[1]]];*)
(*maxXRaysOnTheFS2DL=Max[Transpose[raysOnTheFS2DL][[1]]];*)
(*minYRaysOnTheFS2DL=Min[Transpose[raysOnTheFS2DL][[2]]];*)
(*medYRaysOnTheFS2DL=Median[Transpose[raysOnTheFS2DL][[2]]];*)
(*maxYRaysOnTheFS2DL=Max[Transpose[raysOnTheFS2DL][[2]]];*)
(*printD[minXRaysOnTheFS2DL];*)
(*printD[medXRaysOnTheFS2DL];*)
(*printD[maxXRaysOnTheFS2DL];*)
(*printD[minYRaysOnTheFS2DL];*)
(*printD[medYRaysOnTheFS2DL];*)
(*printD[maxYRaysOnTheFS2DL],*)
(*bigBanner[" NOTHING on FSL !!! "]*)
(*];*)
(*(*=======================================================================================*)*)
(*If[iSurf2,*)
(*bigBanner[" SOME RAYS on FSH !!! "];*)
(*minXRaysOnTheFS2DH=Min[Transpose[raysOnTheFS2DH][[1]]];*)
(*medXRaysOnTheFS2DH=Median[Transpose[raysOnTheFS2DH][[1]]];*)
(*maxXRaysOnTheFS2DH=Max[Transpose[raysOnTheFS2DH][[1]]];*)
(*minYRaysOnTheFS2DH=Min[Transpose[raysOnTheFS2DH][[2]]];*)
(*medYRaysOnTheFS2DH=Median[Transpose[raysOnTheFS2DH][[2]]];*)
(*maxYRaysOnTheFS2DH=Max[Transpose[raysOnTheFS2DH][[2]]];*)
(*printD[minXRaysOnTheFS2DH];*)
(*printD[medXRaysOnTheFS2DH];*)
(*printD[maxXRaysOnTheFS2DH];*)
(*printD[minYRaysOnTheFS2DH];*)
(*printD[medYRaysOnTheFS2DH];*)
(*printD[maxYRaysOnTheFS2DH],*)
(*bigBanner[" NOTHING on FSH !!! "]*)
(*];*)
(*(*=======================================================================================*)*)
(*maxSizeThrdDimScreen=Max[{sizeThrdDimScreenL,sizeThrdDimScreenH}];*)
(*maxSizeTrnsvrsScreen=Max[{sizeTrnsvrsScreenL,sizeTrnsvrsScreenH}];*)
(*(* H before, to have easy visualization of L/H plots below together ... *)*)
(*If[Length@raysOnTheFS2DH>0,*)
(*plotHitsOnThePDAH1=*)
(*Show[Graphics[Point[raysOnTheFS2DH],GridLines->theGridFS,Axes->True,ImageSize->Full,*)
(*AxesLabel->{" hor1 (mm)"," ver1 (mm)"},*)
(*PlotLabel->" H *** If RICH1 - looking along the beam; up is zenith ",*)
(*PlotRange->{*)
(*{-sizeThrdDimScreenH/2,+sizeThrdDimScreenH/2},*)
(*{-sizeTrnsvrsScreenH/2,+sizeTrnsvrsScreenH/2}},*)
(*AspectRatio->Automatic]];*)
(*plotHitsOnThePDAH2=MapAt[GeometricTransformation[#,ReflectionTransform[{-1,1}]]&,plotHitsOnThePDAH1,{1}];*)
(*Print[plotHitsOnThePDAH=Show[{*)
(*plotHitsOnThePDAH2,*)
(*Graphics[{Blue,Line[{{minYRaysOnTheFS2DH,minXRaysOnTheFS2DH},{maxYRaysOnTheFS2DH,minXRaysOnTheFS2DH}}]}],    Graphics[{Blue,Line[{{minYRaysOnTheFS2DH,maxXRaysOnTheFS2DH},{maxYRaysOnTheFS2DH,maxXRaysOnTheFS2DH}}]}],*)
(*Graphics[{Blue,Line[{{minYRaysOnTheFS2DH,minXRaysOnTheFS2DH},{minYRaysOnTheFS2DH,maxXRaysOnTheFS2DH}}]}],    Graphics[{Blue,Line[{{maxYRaysOnTheFS2DH,minXRaysOnTheFS2DH},{maxYRaysOnTheFS2DH,maxXRaysOnTheFS2DH}}]}]*)
(*},AspectRatio->Automatic,PlotRange->{*)
(*{-maxSizeThrdDimScreen/2,+maxSizeThrdDimScreen/2},*)
(*{-maxSizeTrnsvrsScreen/2,+maxSizeTrnsvrsScreen/2}}]]*)
(*];*)
(*(* L after, to have easy visualization of L/H plots below together ... *)*)
(*If[Length@raysOnTheFS2DL>0,*)
(*plotHitsOnThePDAL1=Show[Graphics[Point[raysOnTheFS2DL],GridLines->theGridFS,Axes->True,ImageSize->Full,*)
(*AxesLabel->{" hor1 (mm)"," ver1 (mm)"},*)
(*PlotLabel->" L *** If RICH1 - looking along the beam; up is zenith ",*)
(*PlotRange->{*)
(*{-sizeThrdDimScreenL/2,+sizeThrdDimScreenL/2},*)
(*{-sizeTrnsvrsScreenL/2,+sizeTrnsvrsScreenL/2}},*)
(*AspectRatio->Automatic]];*)
(*plotHitsOnThePDAL2=MapAt[GeometricTransformation[#,ReflectionTransform[{-1,1}]]&,plotHitsOnThePDAL1,{1}];*)
(*Print[plotHitsOnThePDAL=Show[{*)
(*plotHitsOnThePDAL2,*)
(*Graphics[{Blue,Line[{{minYRaysOnTheFS2DL,minXRaysOnTheFS2DL},{maxYRaysOnTheFS2DL,minXRaysOnTheFS2DL}}]}],    Graphics[{Blue,Line[{{minYRaysOnTheFS2DL,maxXRaysOnTheFS2DL},{maxYRaysOnTheFS2DL,maxXRaysOnTheFS2DL}}]}],*)
(*Graphics[{Blue,Line[{{minYRaysOnTheFS2DL,minXRaysOnTheFS2DL},{minYRaysOnTheFS2DL,maxXRaysOnTheFS2DL}}]}],    Graphics[{Blue,Line[{{maxYRaysOnTheFS2DL,minXRaysOnTheFS2DL},{maxYRaysOnTheFS2DL,maxXRaysOnTheFS2DL}}]}]*)
(*},AspectRatio->Automatic(*,PlotRange\[Rule]{*)
(*{-maxSizeThrdDimScreen/2,+maxSizeThrdDimScreen/2},*)
(*{-maxSizeTrnsvrsScreen/2,+maxSizeTrnsvrsScreen/2}}*)]]*)
(*]*)
(*]*)
(*];*)


(* ::Subsubsection:: *)
(* my Focal Surface Analyze*)


(* ::Input:: *)
(**)
(*(*=========================================================================*)*)
(*(* my Focal Surface Analyze *)*)
(*(*=========================================================================*)*)
(*If[(whichOptics=="LHCb35Upg2Split")*)
(*,*)
(*If[Length@raysOnTheFS3DL>0,*)
(*bigBanner["L"];*)
(*Print@myFocalSurfaceAnalyze[raysOnTheFS3DL,raysOnTheFS2DL,raysOnTheFSTiltL,tiltScreenL]*)
(*];*)
(*If[Length@raysOnTheFS3DH>0,*)
(*bigBanner["H"];*)
(*Print@myFocalSurfaceAnalyze[raysOnTheFS3DH,raysOnTheFS2DH,raysOnTheFSTiltH,tiltScreenH]*)
(*]*)
(*];*)


(* ::Section:: *)
(*all traced points*)


(* ::Subsection:: *)
(*non-split (==split1)*)


(* ::Input:: *)
(*(*=========================================================================*)*)
(*(*TO FIX*)*)
(*(*=========================================================================*)*)
(*(**)
(*If[(whichOptics!="LHCb35Upg2Split"),*)
(*(*=========================================================================*)*)
(*(* all traced points *)*)
(*(*=========================================================================*)*)
(*(**)*)
(*If[Length@analyzedSystem>0,*)
(*(* check tracedPointsEP with rEP later !@#$% *)*)
(**)
(*(*Column[Map[Graphics[Point[#],GridLines\[Rule]{lGrid,lGrid},AspectRatio->Automatic]&,clusters]]*)*)
(*(**)*)
(*(*numFirstsToTake=All;*)*)
(*(*numFirstsToTake=12*72;*)*)
(*ll=Table[k,{k,0,12*72,3*72}];*)
(*index=2;*)
(*numFirstsToTake=(1+ll[[index]]);;ll[[index+1]];*)
(*(**)*)
(*ClearAll[tracedPointsEP,tracedPointsFS,tracedPointsFS2D,tracedPointsPriMir,tracedPointsPriMir1,tracedPointsPriMir2,tracedPointsQuaPlaB,tracedPointsQuaPlaB1,tracedPointsQuaPlaB2,tracedPointsQuaPlaF,tracedPointsQuaPlaF1,tracedPointsQuaPlaF2,tracedPointsSecMir,tracedPointsSecMir1,tracedPointsSecMir2,tracedPoints00];*)
(*(**)*)
(*tracedPointsAll3D:={*)
(*tracedPointsEP,*)
(*tracedPointsPriMir1,*)
(*tracedPointsPriMir2,*)
(*tracedPointsPriMir,*)
(*tracedPointsSecMir1,*)
(*tracedPointsSecMir2,*)
(*tracedPointsSecMir,*)
(*tracedPointsQuaPlaF1,*)
(*tracedPointsQuaPlaF2,*)
(*tracedPointsQuaPlaF,*)
(*tracedPointsQuaPlaB1,*)
(*tracedPointsQuaPlaB2,*)
(*tracedPointsQuaPlaB,*)
(*tracedPointsFS*)
(*};*)
(*(**)*)
(*tracedPoints:={*)
(*tracedPointsEP,tracedPointsPriMir,tracedPointsSecMir,*)
(*tracedPointsQuaPlaF,tracedPointsQuaPlaB,*)
(*tracedPointsFS,tracedPointsFS2D*)
(*};*)
(*(**)*)
(*tracedPointsEP=(Take[#,numFirstsToTake]&)@ReadRays[analyzedSystem,RayStart,onThePriMirror];*)
(*(**)*)
(*tracedPointsPriMir1=(Take[#,numFirstsToTake]&)@ReadRays[analyzedSystem,RayEnd,onThePriMirror];*)
(*tracedPointsPriMir2=(Take[#,numFirstsToTake]&)@ReadRays[analyzedSystem,RayStart,onTheSecMirror];*)
(*tracedPointsPriMir=tracedPointsPriMir1;*)
(*(**)*)
(*tracedPointsSecMir1=(Take[#,numFirstsToTake]&)@ReadRays[analyzedSystem,RayEnd,onTheSecMirror];*)
(*tracedPointsSecMir2=(Take[#,numFirstsToTake]&)@ReadRays[analyzedSystem,RayStart,onTheQuartzPlateFron];*)
(*tracedPointsSecMir=tracedPointsSecMir1;*)
(*(**)*)
(*tracedPointsQuaPlaF1=(Take[#,numFirstsToTake]&)@ReadRays[analyzedSystem,RayEnd,onTheQuartzPlateFron];*)
(*tracedPointsQuaPlaF2=(Take[#,numFirstsToTake]&)@ReadRays[analyzedSystem,RayStart,onTheQuartzPlateBack];*)
(*tracedPointsQuaPlaF=tracedPointsQuaPlaF1;*)
(*(**)*)
(*tracedPointsQuaPlaB1=(Take[#,numFirstsToTake]&)@ReadRays[analyzedSystem,RayEnd,onTheQuartzPlateBack];*)
(*tracedPointsQuaPlaB2=(Take[#,numFirstsToTake]&)@ReadRays[analyzedSystem,RayStart,onTheFS];*)
(*tracedPointsQuaPlaB=tracedPointsQuaPlaB1;*)
(*(**)*)
(*tracedPointsFS=(Take[#,numFirstsToTake]&)@ReadRays[analyzedSystem,RayEnd,onTheFS];*)
(*tracedPointsFS2D=(Take[#,numFirstsToTake]&)@ReadRays[analyzedSystem,SurfaceCoordinates,onTheFS];*)
(*(**)*)
(*tracedPoints00=ConstantArray[zero,Length@tracedPointsEP];*)
(*(**)*)
(*printD[Dimensions/@tracedPointsAll3D];*)
(*printD[ArrayDepth/@tracedPointsAll3D];*)
(*printD[Depth/@tracedPointsAll3D];*)
(*(**)*)
(*printD[Dimensions/@tracedPoints];*)
(*printD[ArrayDepth/@tracedPoints];*)
(*printD[Depth/@tracedPoints];*)
(*(**)*)
(*Print@Graphics3D[Point[tracedPointsPriMir1]];*)
(*Print@Histogram[Transpose[tracedPointsPriMir1][[1]]];*)
(*Print@Min[Transpose[tracedPointsPriMir1][[1]]];*)
(*(**)*)
(*emissionDistance=MapThread[EuclideanDistance,{tracedPointsEP,tracedPoints00}];*)
(*eDR=(Max[emissionDistance]-Min[emissionDistance])/10;*)
(*eDMin=Min[emissionDistance];*)
(*eDMax=Max[emissionDistance];*)
(*If[eDR>0,Histogram[emissionDistance,{eDMin-eDR,eDMax+eDR,20}]];*)
(*(**)*)
(*Print@Map[Graphics3D[Point[#]]&,tracedPointsAll3D];*)
(*If[Length@DeleteDuplicates@Map[Length,tracedPoints]\[NotEqual]1*)
(*,*)
(*Print[" HOUSTON WE HAVE A PROBLEM... "]*)
(*(*=========================================================================*)*)
(*(* naive timing if no ray lost *)*)
(*(* DEPENDS ON THE OPTICS *)*)
(*(* CODE TO CHANGE *)*)
(*(*=========================================================================*)*)
(*(* Be careful with changing refractive index and photon velocity dispersion // so this is ok only with no chromaticity *)*)
(*(* Neglect dispersion here *)*)
(*,*)
(*totTime=(*MUST use group velocity*)*)
(*MapThread[EuclideanDistance,{tracedPointsEP,tracedPoints00}]/partSpeed+(* speed of the particle *)*)
(*MapThread[EuclideanDistance,{tracedPointsPriMir,tracedPointsEP}]/photSpeed+(* speed in gas *)*)
(*MapThread[EuclideanDistance,{tracedPointsSecMir,tracedPointsPriMir}]/photSpeed+(* speed in gas *)*)
(*MapThread[EuclideanDistance,{tracedPointsQuaPlaF,tracedPointsSecMir}]/photSpeed+(* speed in gas *)*)
(*MapThread[EuclideanDistance,{tracedPointsQuaPlaB,tracedPointsQuaPlaF}]/(photSpeed/nRefrFQrtz[1000*defaultWavLen])+(* speed inside the window *)*)
(*MapThread[EuclideanDistance,{tracedPointsFS,tracedPointsQuaPlaB}]/photSpeed;(* speed in gas *)*)
(*displayHistoStats[totTime]*)
(*];*)
(*Print[Show[First[displayHistoStats[totTime]]]];*)
(*]*)
(*];*)
(**)*)


(* ::Subsection:: *)
(*split2 // TO DO*)


(* ::Input:: *)
(*If[(whichOptics=="LHCb35Upg2Split"),*)
(*bigBanner["TO DO "]*)
(*];*)


(* ::Subsubtitle:: *)
(*SIZE OF PDA*)


(* ::Input:: *)
(*6.1Degree/2*)
(*rad1=%*1825*)
(*3.5Degree/2*)
(*rad2=%*4600*)


(* ::Section:: *)
(*rich1*)


(* ::Text:: *)
(*zPDACenter 1529.2*)
(*xPDACenter 1478.4*)
(*finalRaysDir in plane z - x (degrees) 57.1*)
(*Mean resThetaProj (mrad) - 12.7*)
(*Median resThetaProj (mrad) - 16.6*)
(*Mean resTheta (mrad) 54.3*)
(*Median resTheta (mrad) 53.5*)
(*Estimated size PD - plane local z - Trnsvrs coordinate (mm) 572.9*)
(*Estimated size PD - plane ThrdDim (mm) 1340.3*)
(*Estimated area of the PD - plane (m ** 2) 0.8*)
(*Estimated number of sensors (one half detector) 767824.6*)
(*Assumed Nominal Sensor Pitch 1*)
(*Transverse Magnification (mm/mrad) - meaningful for one single particle ray - tracing 5.622*)
(*ThrdDim Magnification (mm/mrad) - meaningful for one single particle ray - tracing 13.155*)
(*Average Magnification (mm/mrad) - meaningful for one single particle ray - tracing 9.388*)
(*=== === === === === === === === === === === === === === === === === === === === === === === === === === === === === === === === ==*)
(*  ** *For full PDA magnfication use (maxPos - asyRngRadius)/trackAngle ****)
(* === === === === === === === === === === === === === === === === === === === === === === === === === === === === === === === === == {zPDACenter, xPDACenter, sizeFSTrnsvrs, sizeFSThrdDim, Median[resThetaProj], Median[resTheta]}*)
(*{1529.16, 1478.41, 572.863, 1340.33, -16.586, 53.5496}*)


(* ::Input:: *)
(*lenTrnsvrs=572.9;*)
(*lenThrdDim=1340.3/2;*)
(*printD@maxAccR1Hor;*)
(*printD@maxAccR1Ver;*)
(*Block[{p,q,xx,x,yy,fff1,sol1,sol2,focLenScaleFactor},*)
(*eq=p*xx+q-yy;*)
(*sol1=First@Solve[{p*0+q-rad1==0,p*(1000*maxAccR1Hor)+q-lenThrdDim==0},{p,q}];*)
(*printD@sol1;*)
(*sol2=First@Solve[{p*0+q-rad1==0,p*(1000*maxAccR1Ver)+q-lenTrnsvrs==0},{p,q}];*)
(*printD@sol2;*)
(*printD@Mean[{(p/.sol1),(p/.sol2)}];*)
(*printD@Mean[{(q/.sol1),(q/.sol2)}];*)
(*fff1[x_]:=Mean[{(p/.sol1),(p/.sol2)}]*x+Mean[{(q/.sol1),(q/.sol2)}];*)
(*printD[fff1[x]];*)
(*printD[fff1[100]];*)
(*Print[*)
(*4*(fff1[100])^2*(focLenScaleFactor)^2/1000000/.focLenScaleFactor->Sqrt[2]*)
(*];*)
(*Plot[fff1[x],{x,0,(1000*maxAccR1Hor)},*)
(*Frame->False,AxesLabel->{"(mrad)","(mm)"},PlotLabel->"Run3 RICH1 : one quarter of approx 500x600 \!\(\*SuperscriptBox[\(mrad\), \(2\)]\)",*)
(*Epilog->{Inset[Framed[Style["area scales with \!\(\*SuperscriptBox[\(f\), \(2\)]\)",14,Bold],Background->White],Scaled[{0.5,0.9}],(*position in data coordinates*)Center(*alignment*)]}]*)
(*]*)


(* ::Input:: *)
(**)
(**)
(**)
(**)


(* ::Section:: *)
(*rich2*)


(* ::Text:: *)
(*   zPDACenter                                                       10667.3*)
(*   xPDACenter                                                       3943.9*)
(*   finalRaysDir in plane z-x (degrees)                              58.0*)
(*   Mean resThetaProj         (mrad)                                 -53.3*)
(*   Median resThetaProj       (mrad)                                 -117.2*)
(*   Mean resTheta             (mrad)                                 167.0*)
(*   Median resTheta           (mrad)                                 178.5*)
(*   Estimated size PD-plane local z-Trnsvrs coordinate (mm)          678.7*)
(*   Estimated size PD-plane ThrdDim (mm)                             1328.4*)
(*   Estimated area of the PD-plane (m**2)                            0.9*)
(*   Estimated number of sensors (one half detector)                  901587.3*)
(*   Assumed Nominal Sensor Pitch                                     1*)
(*   Transverse Magnification (mm/mrad) - meaningful for one single particle ray-tracing 11.388*)
(*   ThrdDim Magnification    (mm/mrad) - meaningful for one single particle ray-tracing 22.291*)
(*   Average Magnification    (mm/mrad) - meaningful for one single particle ray-tracing 16.840*)
(*==================================================================================================*)
(*   *** For full PDA magnfication use (maxPos-asyRngRadius)/trackAngle *** *)
(*==================================================================================================*)
(*{zPDACenter,xPDACenter,sizeFSTrnsvrs,sizeFSThrdDim,Median[resThetaProj],Median[resTheta]}*)
(*{10667.3,3943.9,678.686,1328.43,-117.192,178.546}*)


(* ::Input:: *)
(**)
(**)


(* ::Input:: *)
(*lenTrnsvrs=678.7;*)
(*lenThrdDim=1328.4/2;*)
(*printD@maxAccR2Hor;*)
(*printD@maxAccR2Ver;*)
(*Block[{p,q,xx,x,yy,fff1,sol1,sol2,focLenScaleFactor},*)
(*eq=p*xx+q-yy;*)
(*sol1=First@Solve[{p*0+q-rad1==0,p*(1000*maxAccR2Ver)+q-lenThrdDim==0},{p,q}];*)
(*printD@sol1;*)
(*sol2=First@Solve[{p*0+q-rad1==0,p*(1000*maxAccR2Hor)+q-lenTrnsvrs==0},{p,q}];*)
(*printD@sol2;*)
(*printD@Mean[{(p/.sol1),(p/.sol2)}];*)
(*printD@Mean[{(q/.sol1),(q/.sol2)}];*)
(*fff1[x_]:=Mean[{(p/.sol1),(p/.sol2)}]*x+Mean[{(q/.sol1),(q/.sol2)}];*)
(*printD[fff1[x]];*)
(*printD[fff1[100]];*)
(*Print[*)
(*4*(fff1[100])^2*(focLenScaleFactor)^2/1000000/.focLenScaleFactor->Sqrt[2]*)
(*];*)
(*Plot[fff1[x],{x,0,(1000*maxAccR2Hor)},*)
(*Frame->False,AxesLabel->{"(mrad)","(mm)"},PlotLabel->"Run3 RICH2: one quarter of approx 200x240 \!\(\*SuperscriptBox[\(mrad\), \(2\)]\)",*)
(*Epilog->{Inset[Framed[Style["area scales with \!\(\*SuperscriptBox[\(f\), \(2\)]\)",14,Bold],Background->White],Scaled[{0.5,0.9}],(*position in data coordinates*)Center(*alignment*)]}]*)
(*]*)


(* ::Subsubtitle:: *)
(*NON evaluatable .. gas radiator path length - new ESP - to fix*)


(* ::Input:: *)
(*allTracedAnalyzedTracksOnSec=AnalyzeSystem[{allTracks,Resonate[myOptics],myBoundary}];*)
(*pointOnSec=ReadRays[allTracedAnalyzedTracksOnSec,{RayEnd}];*)
(*(*If[pointOnSec[[i]] > pointOnPri[[i]], *)
(*];*)*)
(*(*Print[TableForm@pointOnPri];*)*)


(* ::Input:: *)
(*Print[Dimensions[pointOnSec]];*)
(*allTracedAnalyzedTracksOnPri=AnalyzeSystem[{allTracks,myOptics,myBoundary}];*)
(*pointOnPri=ReadRays[allTracedAnalyzedTracksOnPri,{RayEnd}];*)
(*Print[Dimensions[pointOnPri]];*)
(**)
(*(*Print[TableForm@pointOnSec];*)*)
(**)


(* ::Input:: *)
(*ReadRays[allTracedAnalyzedTracksOnPri,{ComponentNumber,SurfaceNumber}]//Tally//Sort*)
(*ReadRays[allTracedAnalyzedTracksOnSec,{ComponentNumber,SurfaceNumber}]//Tally//Sort*)


(* ::Input:: *)
(*allTracedAnalyzedTracksOnPriPoint=ReadRays[allTracedAnalyzedTracksOnPri,{RayStart,RayEnd(*,ComponentNumber,SurfaceNumber,IntersectionNumber,GenerationNumber*)},GenerationNumber->1];*)
(*(*Print[Tally[allTracedAnalyzedTracksOnPriPoint]];*)*)
(*Dimensions[allTracedAnalyzedTracksOnPriPoint]*)
(*allTracedAnalyzedTracksOnSecPoint=ReadRays[allTracedAnalyzedTracksOnSec,{RayStart,RayEnd(*,ComponentNumber,SurfaceNumber,IntersectionNumber,GenerationNumber*)},GenerationNumber->1];*)
(*(*Print[Tally[allTracedAnalyzedTracksOnSecPoint]];*)*)
(*Dimensions[allTracedAnalyzedTracksOnSecPoint]*)


(* ::Input:: *)
(*(*cross-check: must be the origin*)*)
(*allTracedAnalyzedTracksOnPriPoint[[All,1]];*)
(*allTracedAnalyzedTracksOnSecPoint[[All,1]];*)
(*(*Print[allTracedAnalyzedTracksOnPriPoint[[All,2]]];*)
(*Print[allTracedAnalyzedTracksOnSecPoint[[All,2]]];*)*)
(**)
(*trackPathLengthCorrected=Table[If[allTracedAnalyzedTracksOnPriPoint[[i,2]]==allTracedAnalyzedTracksOnSecPoint[[i,2]],(*if points are equal,use the previously computed value*)trackPathLength[[i]],(*else compute the Euclidean distance*)Norm[allTracedAnalyzedTracksOnPriPoint[[i,2]]-allTracedAnalyzedTracksOnSecPoint[[i,2]]]],{i,Length[allTracedAnalyzedTracksOnPriPoint]}];*)
(*Print[trackPathLengthCorrected];*)
(*Print[trackPathLength];*)


(* ::Input:: *)
(*trackPathLengthMin=900;*)
(*trackPathLengthMax=2500;*)


(* ::Input:: *)
(*(*if one of the mirrors is missed you get the same point and zero distance*)*)
(*(*trackPathLength=Norm/@(allTracedAnalyzedTracksOnPriPoint[[All,2]]-allTracedAnalyzedTracksOnSecPoint[[All,2]]);*)*)
(*Histogram[trackPathLengthCorrected,{trackPathLengthMin,trackPathLengthMax,20}]*)


(* ::Input:: *)
(*(*myOptics2 = Resonate[myOptics];*)
(*opticalSystemLHCbRICHAllTracks={allTracks,myOptics2,myBoundary};*)
(**)
(**)
(*allTracedAnalyzedTracks=AnalyzeSystem[(*allTracks*)opticalSystemLHCbRICHAllTracks,SequentialTrace->False, ShowText\[Rule]IntersectionNumber]*)
(*b=ReadRays[allTracedAnalyzedTracks,{RayStart,RayEnd}]*)
(*inters2 =(*[[All, 2]]*)b[[Length[allTracks]+1;;2*Length[allTracks]]][[All, 1, All]]*)
(*Dimensions[inters2]*)*)


(* ::Input:: *)
(*(*Compute trackPathLenth as difference between 2 intersections: between vectors inters1 and inters2*)*)
(*(*trackPathLength = Table[Norm[inters2[[i]]-inters1[[i]]],{i, Length[inters1]}]*)*)


(* ::Input:: *)
(*(**)
(*tworaysout=CustomDeflections[myOptics,Function[{Ray[WaveLength->.6,Intensity->(.5*Intensity/.#)(*,RayTilt->(#/Sqrt[#.#])&[{100,0,0}-(RayEnd/.#)]]*)],Ray[Intensity->(.5*Intensity/.#),RayTilt->(#/Sqrt[#.#])&[{100,100,0}-(RayEnd/.#)]]}]];*)
(**)
(*opticalSystemLHCbRICHAllTracks={tworaysout,myOptics,myBoundary};*)
(*res=AnalyzeSystem[(*opticalSystemLHCbRICHAllTracks*){WedgeOfRays[10],tworaysout(*Move[tworaysout,100,-45]*),Boundary[200]},PlotType->TopView];*)*)


(* ::Input:: *)
(*trackPathLengthMin=800;*)
(*trackPathLengthMax=2400;*)
(*Histogram[trackPathLengthCorrected,{30}]*)
(*Histogram[trackPathLengthCorrected,{trackPathLengthMin,trackPathLengthMax,10}]*)
(*plot=displayHistoStats[Select[trackPathLengthCorrected,#>trackPathLengthMin&],{trackPathLengthMin,trackPathLengthMax,20}];*)
(*exportGraphicsToPDF[First@plot,"TrackPathLength","-optics-",tagString,True,$dirOut];*)
(*(**)*)


(* ::Input:: *)
(*xyz={};*)
(*Do[*)
(**)
(*AppendTo[xyz,Flatten[Transpose[{trackAngles,integratedFullYieldPerMeter*trackPathLength/1000.}][[i]]]],*)
(*{i,1,Length[trackAngles]}*)
(*]*)
(*xyz*)
(*ListPlot3D[xyz,Mesh->None,InterpolationOrder->0,ColorFunction->"SouthwestColors"]*)
(*Print[integratedFullYieldPerMeter];*)


(* ::Input:: *)
(*Print[integratedFullYieldPerMeter];*)


(* ::Input:: *)
(*ListPlot3D[trackDataToHisto,Mesh->None,InterpolationOrder->0,ColorFunction->"SouthwestColors",PlotRange->{{0,0.12},{0,0.12}},AxesLabel->{Style["\[Theta]_y",Italic,14],Style["\[Theta]_x",Italic,14],Style["Yield",14]},LabelStyle->Directive[Black,14]]*)


(* ::Input:: *)
(*ListPointPlot3D[trackDataToHisto,ColorFunction->"SouthwestColors",PlotRange->{{0,0.12},{0,0.12},{1600,2200}},Filling->Axis]*)


(* ::Input:: *)
(*trackPathLengthMin=20;*)
(*trackPathLengthMax=45;*)
(*yield = integratedFullYieldPerMeter*trackPathLength/1000.;*)
(*Histogram[yield,{1}]*)
(*Histogram[yield,{trackPathLengthMin,trackPathLengthMax,1}]*)
(*plot=displayHistoStats[Select[yield,#>trackPathLengthMin&],{trackPathLengthMin,trackPathLengthMax,1}];*)
(*exportGraphicsToPDF[First@plot,"Yield","-optics-",tagString,True,$dirOut];*)


(* ::Input:: *)
(*limitThetaAngle=0.03; (*Middle scenario: 1/4 of 120mrad*)*)
(*yieldMin = 30;*)
(*yieldMax=45;*)
(**)
(*YieldAngle = xyz;*)
(*Print[xyz];*)
(*filteredValuesHigh=Select[YieldAngle,#[[1]]>limitThetaAngle&][[All,3]];*)
(**)
(*Print[" Selected Positions for small angles... ",filteredValuesHigh];*)
(**)
(*(*YieldHigh=Delete[integratedFullYieldPerMeter*trackPathLength/1000.,tmpVarExcludeLargeAngles];*)
(*Histogram[YieldHigh, {1}];*)
(*plot=If[Length@displayHistoStats>0,First@displayHistoStats[Transpose[YieldHigh][[3]],{0,yieldMin, yieldMax}];*)
(*exportGraphicsToPDF[plot,"YieldHigh","-optics-",tagString,True,$dirOut]];*)*)
(**)
(*Histogram[filteredValuesHigh,{1}]*)
(*plot=displayHistoStats[Select[filteredValuesHigh,#>yieldMin&],{yieldMin,yieldMax,1}];*)


(* ::Input:: *)
(*filteredValuesLow=Select[YieldAngle,#[[1]]<=limitThetaAngle&][[All,3]];*)
(**)
(*Print[" Selected Positions for small angles... ",filteredValuesLow];*)
(**)
(*(*YieldHigh=Delete[integratedFullYieldPerMeter*trackPathLength/1000.,tmpVarExcludeLargeAngles];*)
(*Histogram[YieldHigh, {1}];*)
(*plot=If[Length@displayHistoStats>0,First@displayHistoStats[Transpose[YieldHigh][[3]],{0,yieldMin, yieldMax}];*)
(*exportGraphicsToPDF[plot,"YieldHigh","-optics-",tagString,True,$dirOut]];*)*)
(**)
(*Histogram[filteredValuesLow,{1}]*)
(*plot=displayHistoStats[Select[filteredValuesLow,#>yieldMin&],{yieldMin,yieldMax,1}];*)


(* ::Subsubtitle:: *)
(*NON evaluatable .. gas radiator path length - old AP - to fix*)


(* ::Input:: *)
(**)
(**)
(**)
(**)
(*allTracedAnalyzedTracksOnSec=AnalyzeSystem[{allTracks[[1;;2]],Resonate[myOptics],myBoundary}];*)
(*pointOnSec=ReadRays[allTracedAnalyzedTracksOnSec,{RayEnd}];*)
(*Print[Dimensions[pointOnSec]];*)
(*(*Print[TableForm@pointOnSec];*)*)
(*allTracedAnalyzedTracksOnPri=AnalyzeSystem[{allTracks,myOptics,myBoundary}];*)
(*pointOnPri=ReadRays[allTracedAnalyzedTracksOnPri,{RayEnd}];*)
(*Print[Dimensions[pointOnPri]];*)
(*(*Print[TableForm@pointOnPri];*)*)
(*ReadRays[allTracedAnalyzedTracksOnPri,{ComponentNumber,SurfaceNumber}]//Tally//Sort*)
(*ReadRays[allTracedAnalyzedTracksOnSec,{ComponentNumber,SurfaceNumber}]//Tally//Sort*)
(*allTracedAnalyzedTracksOnPriPoint=ReadRays[allTracedAnalyzedTracksOnPri,{RayStart,RayEnd(*,ComponentNumber,SurfaceNumber,IntersectionNumber,GenerationNumber*)},GenerationNumber->1];*)
(*(*Print[Tally[allTracedAnalyzedTracksOnPriPoint]];*)*)
(*Dimensions[allTracedAnalyzedTracksOnPriPoint]*)
(*allTracedAnalyzedTracksOnSecPoint=ReadRays[allTracedAnalyzedTracksOnSec,{RayStart,RayEnd(*,ComponentNumber,SurfaceNumber,IntersectionNumber,GenerationNumber*)},GenerationNumber->1];*)
(*(*Print[Tally[allTracedAnalyzedTracksOnSecPoint]];*)*)
(*Dimensions[allTracedAnalyzedTracksOnSecPoint]*)
(*(*cross-check: must be the origin*)*)
(*allTracedAnalyzedTracksOnPriPoint[[All,1]];*)
(*allTracedAnalyzedTracksOnSecPoint[[All,1]];*)
(*trackPathLengthMin=900;*)
(*trackPathLengthMax=2500;*)
(*(*if one of the mirrors is missed you get the same point and zero distance*)*)
(*trackPathLength=Norm/@(allTracedAnalyzedTracksOnPriPoint[[All,2]]-allTracedAnalyzedTracksOnSecPoint[[All,2]]);*)
(*Histogram[trackPathLength,{trackPathLengthMin,trackPathLengthMax,20}]*)
(**)
(**)
(*Histogram[trackPathLength,{trackPathLengthMin,trackPathLengthMax,20}]*)
(*plot=displayHistoStats[Select[trackPathLength,#>trackPathLengthMin&],{trackPathLengthMin,trackPathLengthMax,20}];*)
(*exportGraphicsToPDF[First@plot,"TrackPathLength","-optics-",tagString,True,$dirOut];*)
(*(**)*)
(*trackDataToHisto={};*)
(*Do[*)
(*AppendTo[trackDataToHisto,Flatten[Transpose[{trackAngles,trackPathLength}][[i]]]],*)
(*{i,1,Length[trackAngles]}*)
(*]*)
(*trackDataToHisto;*)
(*ListPlot3D[trackDataToHisto,Mesh->None,InterpolationOrder->0,ColorFunction->"SouthwestColors",PlotRange->{{0,0.12},{0,0.12}}]*)
(*ListPointPlot3D[trackDataToHisto,ColorFunction->"SouthwestColors",PlotRange->{{0,0.12},{0,0.12},{trackPathLengthMin,trackPathLengthMax}},Filling->Axis]*)
(**)
(**)
(**)
(**)


(* ::Subsubtitle:: *)
(*EXPORT SUMMARY RESULTS*)


(* ::Input:: *)
(*Print@showOpticalSystemData[opticalSystemDefVars];*)
(*Export["opticalSystemDefVars-a-"<>tagString<>".txt",*)
(*StringRiffle[ToString/@Transpose[{opticalSystemDefVars,nf2@N@ToExpression[opticalSystemDefVars]}],"\n"]*)
(*,"Text"*)
(*]*)


(* ::Subsubtitle:: *)
(*optics geometry printout/export*)


(* ::Input:: *)
(*ClearAll[deg,mm,normal2,tangent2,rot2,closedPolygon,transverseRangeFromAperture,thirdDimRangeFromAperture,transverseExtentFromAperture,thirdDimExtentFromAperture,flatSegmentFromFullSize,sphericalSegmentFromAperture,shiftPointList,sphericalBandFromAperture,componentData,opticsComponentTable,opticsSideView,opticsApertureView,opticsGeometryReport,exportOpticsGeometry];*)
(**)
(*(*Small utilities*)*)
(**)
(*deg[a_]:=Quiet@N[a/Degree];*)
(*mm[x_]:=NumberForm[Quiet@N[x],{10,2}];*)
(*normal2[t_]:={Cos[t],Sin[t]};*)
(*tangent2[t_]:={-Sin[t],Cos[t]};*)
(*swapAxes[pts_]:=Reverse/@pts;*)
(*swapPoint[p_]:=Reverse[p];*)
(**)
(**)
(*(*Local surface coordinates:dn=displacement along surface normal dt=displacement along transverse(radial) coordinate Global side-view coordinates:{z,x}*)*)
(*rot2[{z0_,x0_},t_,{dn_,dt_}]:={z0,x0}+dn normal2[t]+dt tangent2[t];*)
(*closedPolygon[p_]:=If[First[p]===Last[p],p,Append[p,First[p]]];*)
(*transverseRangeFromAperture[apert_]:=Module[{qvals},qvals=apert[[All,1]];*)
(*{Min[qvals],Max[qvals]}];*)
(*thirdDimRangeFromAperture[apert_]:=Module[{uvals},uvals=apert[[All,2]];*)
(*{Min[uvals],Max[uvals]}];*)
(*transverseExtentFromAperture[apert_]:=Subtract@@Reverse[transverseRangeFromAperture[apert]];*)
(*thirdDimExtentFromAperture[apert_]:=Subtract@@Reverse[thirdDimRangeFromAperture[apert]];*)
(**)
(*(*Geometry construction*)*)
(**)
(*(*Flat mirrors and screens.In your definitions:SphericalMirror[...,{sizeTrnsvrs,sizeThrdDim},...] Screen[{sizeTrnsvrs,sizeThrdDim},...] sizeTrnsvrs and sizeThrdDim are full aperture sizes.Therefore the side-view segment runs from-sizeTrnsvrs/2 to+sizeTrnsvrs/2.*)*)
(*flatSegmentFromFullSize[z_,x_,t_,fullTransverseSize_]:=Module[{half=fullTransverseSize/2},{rot2[{z,x},t,{0,-half}],rot2[{z,x},t,{0,+half}]}];*)
(**)
(*(*Primary mirror side-view curve.The primary mirrors use real aperture polygons.Therefore the transverse(radial) range is taken from apertPriMirL/H,not from+/-sizeTrnsvrsPriMirL/H.*)*)
(*sphericalSegmentFromAperture[z_,x_,t_,radius_,apert_,n_:160]:=Module[{r=N[radius],qmin,qmax,qs,sag},{qmin,qmax}=transverseRangeFromAperture[apert];*)
(*qs=Subdivide[qmin,qmax,n];*)
(*Table[sag=Sqrt[Max[0,r^2-q^2]]-r;*)
(*rot2[{z,x},t,{sag,q}],{q,qs}]];*)
(**)
(*(*Shift a list of {z,x} points by a vector.This avoids Thread::tdlen from expressions like curve+offset.*)*)
(*shiftPointList[pts_,v_]:=(#+v)&/@pts;*)
(**)
(*(*Optional filled band for primary mirrors.This is only a visual thickness,not an optical thickness.*)*)
(*sphericalBandFromAperture[z_,x_,t_,radius_,apert_,visualThickness_:25,n_:160]:=Module[{curve,offset},curve=sphericalSegmentFromAperture[z,x,t,radius,apert,n];*)
(*offset=visualThickness normal2[t];*)
(*Join[shiftPointList[curve,+offset/2],Reverse[shiftPointList[curve,-offset/2]]]];*)
(**)
(*(*Extreme points/side-view endpoints*)formatPoint[p_]:="{"<>ToString[mm[p[[1]]]]<>", "<>ToString[mm[p[[2]]]]<>"}";*)
(**)
(*formatPointList[pts_]:=StringRiffle[formatPoint/@pts," ; "];*)
(**)
(*sideViewExtremePointsPrimary[z_,x_,t_,radius_,apert_]:=Module[{curve},curve=sphericalSegmentFromAperture[z,x,t,radius,apert];*)
(*{First[curve],Last[curve]}];*)
(**)
(*sideViewExtremePointsFlat[z_,x_,t_,fullTransverseSize_]:=flatSegmentFromFullSize[z,x,t,fullTransverseSize];*)
(**)
(*sideViewBoundingBox[pts_]:=Module[{zvals,xvals},zvals=pts[[All,1]];*)
(*xvals=pts[[All,2]];*)
(*<|"zMin"->Min[zvals],"zMax"->Max[zvals],"xMin"->Min[xvals],"xMax"->Max[xvals]|>];*)
(**)
(*(*Component table data*)*)
(**)
(*componentData[]:=Module[{priLExt,priHExt,secLExt,secHExt,pdaLExt,pdaHExt},priLExt=sideViewExtremePointsPrimary[zPriMirL,xPriMirL,tiltPriMirL,radiusPriMirL,apertPriMirL];*)
(*priHExt=sideViewExtremePointsPrimary[zPriMirH,xPriMirH,tiltPriMirH,radiusPriMirH,apertPriMirH];*)
(*secLExt=sideViewExtremePointsFlat[zSecMirL,xSecMirL,tiltSecMirL,sizeTrnsvrsSecMirL];*)
(*secHExt=sideViewExtremePointsFlat[zSecMirH,xSecMirH,tiltSecMirH,sizeTrnsvrsSecMirH];*)
(*pdaLExt=sideViewExtremePointsFlat[zScreenL,xScreenL,tiltScreenL,sizeTrnsvrsScreenL];*)
(*pdaHExt=sideViewExtremePointsFlat[zScreenH,xScreenH,tiltScreenH,sizeTrnsvrsScreenH];*)
(*{<|"Set"->"L","Name"->"PRI-MIR-L","Type"->"spherical primary mirror","z"->zPriMirL,"x"->xPriMirL,"Tilt"->tiltPriMirL,"Radius"->radiusPriMirL,"ApertureType"->"polygon","TransverseSize"->transverseExtentFromAperture[apertPriMirL],"ThirdDimSize"->thirdDimExtentFromAperture[apertPriMirL],"Aperture"->apertPriMirL,"ExtremePoints"->priLExt,"BoundingBox"->sideViewBoundingBox[priLExt]|>,<|"Set"->"H","Name"->"PRI-MIR-H","Type"->"spherical primary mirror","z"->zPriMirH,"x"->xPriMirH,"Tilt"->tiltPriMirH,"Radius"->radiusPriMirH,"ApertureType"->"polygon","TransverseSize"->transverseExtentFromAperture[apertPriMirH],"ThirdDimSize"->thirdDimExtentFromAperture[apertPriMirH],"Aperture"->apertPriMirH,"ExtremePoints"->priHExt,"BoundingBox"->sideViewBoundingBox[priHExt]|>,<|"Set"->"L","Name"->"SEC-MIR-L","Type"->"flat secondary mirror","z"->zSecMirL,"x"->xSecMirL,"Tilt"->tiltSecMirL,"Radius"->radiusSecMirL,"ApertureType"->"full rectangular size","TransverseSize"->sizeTrnsvrsSecMirL,"ThirdDimSize"->sizeThrdDimSecMirL,"Aperture"->apertSecMirL,"ExtremePoints"->secLExt,"BoundingBox"->sideViewBoundingBox[secLExt]|>,<|"Set"->"H","Name"->"SEC-MIR-H","Type"->"flat secondary mirror","z"->zSecMirH,"x"->xSecMirH,"Tilt"->tiltSecMirH,"Radius"->radiusSecMirH,"ApertureType"->"full rectangular size","TransverseSize"->sizeTrnsvrsSecMirH,"ThirdDimSize"->sizeThrdDimSecMirH,"Aperture"->apertSecMirH,"ExtremePoints"->secHExt,"BoundingBox"->sideViewBoundingBox[secHExt]|>,<|"Set"->"L","Name"->"PDA-L","Type"->"detection plane","z"->zScreenL,"x"->xScreenL,"Tilt"->tiltScreenL,"Radius"->"-","ApertureType"->"full rectangular size","TransverseSize"->sizeTrnsvrsScreenL,"ThirdDimSize"->sizeThrdDimScreenL,"Aperture"->apertScreenL,"ExtremePoints"->pdaLExt,"BoundingBox"->sideViewBoundingBox[pdaLExt]|>,<|"Set"->"H","Name"->"PDA-H","Type"->"detection plane","z"->zScreenH,"x"->xScreenH,"Tilt"->tiltScreenH,"Radius"->"-","ApertureType"->"full rectangular size","TransverseSize"->sizeTrnsvrsScreenH,"ThirdDimSize"->sizeThrdDimScreenH,"Aperture"->apertScreenH,"ExtremePoints"->pdaHExt,"BoundingBox"->sideViewBoundingBox[pdaHExt]|>}];*)
(**)
(*opticsComponentTable[]:=Module[{data,rows},data=componentData[];*)
(*rows=Prepend[({#["Set"],#["Name"],#["Type"],mm[#["z"]],mm[#["x"]],NumberForm[deg[#["Tilt"]],{8,3}],If[#["Radius"]==="-","-",mm[#["Radius"]]],mm[#["TransverseSize"]],mm[#["ThirdDimSize"]],#["ApertureType"],formatPoint[#["ExtremePoints"][[1]]],formatPoint[#["ExtremePoints"][[2]]],mm[#["BoundingBox"]["zMin"]],mm[#["BoundingBox"]["zMax"]],mm[#["BoundingBox"]["xMin"]],mm[#["BoundingBox"]["xMax"]]}&/@data),{"Set","Component","Type","centre z [mm]","centre x [mm]","tilt [deg]","radius [mm]","transverse(radial) size [mm]","third-dim size [mm]","aperture definition","extreme point 1 {z,x} [mm]","extreme point 2 {z,x} [mm]","z min [mm]","z max [mm]","x min [mm]","x max [mm]"}];*)
(*Grid[rows,Frame->All,Background->{None,{LightGray,{White}}},Alignment->Center,Spacings->{0.8,0.65},BaseStyle->{FontFamily->"Helvetica",FontSize->8}]];*)
(**)
(*(*Side-view optical layout*)*)
(**)
(*opticsSideView[showPrimaryFill_:True,primaryVisualThickness_:25]:=Module[{priLCurve,priHCurve,priLBand,priHBand,secL,secH,pdaL,pdaH,centres,labels,primaryFillObjects,graphicsObjects},priLCurve=sphericalSegmentFromAperture[zPriMirL,xPriMirL,tiltPriMirL,radiusPriMirL,apertPriMirL];*)
(*priHCurve=sphericalSegmentFromAperture[zPriMirH,xPriMirH,tiltPriMirH,radiusPriMirH,apertPriMirH];*)
(*priLBand=sphericalBandFromAperture[zPriMirL,xPriMirL,tiltPriMirL,radiusPriMirL,apertPriMirL,primaryVisualThickness];*)
(*priHBand=sphericalBandFromAperture[zPriMirH,xPriMirH,tiltPriMirH,radiusPriMirH,apertPriMirH,primaryVisualThickness];*)
(*secL=flatSegmentFromFullSize[zSecMirL,xSecMirL,tiltSecMirL,sizeTrnsvrsSecMirL];*)
(*secH=flatSegmentFromFullSize[zSecMirH,xSecMirH,tiltSecMirH,sizeTrnsvrsSecMirH];*)
(*pdaL=flatSegmentFromFullSize[zScreenL,xScreenL,tiltScreenL,sizeTrnsvrsScreenL];*)
(*pdaH=flatSegmentFromFullSize[zScreenH,xScreenH,tiltScreenH,sizeTrnsvrsScreenH];*)
(*centres={{zPriMirL,xPriMirL},{zPriMirH,xPriMirH},{zSecMirL,xSecMirL},{zSecMirH,xSecMirH},{zScreenL,xScreenL},{zScreenH,xScreenH}};*)
(*labels={Text[Style["PRI-MIR-L",10,Bold],Last[priLCurve],{-1.2,1.1}],Text[Style["PRI-MIR-H",10,Bold],Last[priHCurve],{-1.2,-1.2}],Text[Style["SEC-MIR-L",10,Bold],Mean[secL],{-1.0,-1.1}],Text[Style["SEC-MIR-H",10,Bold],Mean[secH],{-1.0,1.1}],Text[Style["PDA-L",10,Bold],Mean[pdaL],{-1.1,-1.1}],Text[Style["PDA-H",10,Bold],Mean[pdaH],{-1.1,-1.1}]};*)
(*primaryFillObjects=If[TrueQ[showPrimaryFill],{{Directive[RGBColor[0.45,0.65,0.85],Opacity[0.75]],Polygon[priLBand]},{Directive[RGBColor[0.25,0.50,0.75],Opacity[0.75]],Polygon[priHBand]}},{}];*)
(*graphicsObjects=Join[primaryFillObjects,{*)
(*{Directive[Blue,Thick],Line[priLCurve]},{Directive[Darker[Blue],Thick],Line[priHCurve]},*)
(*{Directive[Red,Thick],Line[secL]},*)
(*{Directive[Darker[Red],Thick],Line[secH]},*)
(*{Directive[GrayLevel[0.3],Dashed,Thick],Line[pdaL]},*)
(*{Directive[Darker[GrayLevel[0.3]],Dashed,Thick],Line[pdaH]},*)
(*{Black,PointSize[0.012],Point[centres]*)
(*},labels}];*)
(*Graphics[Evaluate@Flatten[graphicsObjects],Frame->True,FrameLabel->{Style["z [mm]",13],Style["transverse(radial) [mm]",13]},GridLines->Automatic,PlotRange->All,ImageSize->Full,AspectRatio->0.75,BaseStyle->{FontFamily->"Helvetica",FontSize->11},PlotLabel->Style["OPTICAL LAYOUT",16,Bold]]];*)
(**)
(*(*Aperture view*)*)
(**)
(*opticsApertureView[]:=Module[{priL,priH,secLRect,secHRect,pdaLRect,pdaHRect,swapAxes,swapPoint},swapAxes[pts_]:=Reverse/@pts;*)
(*swapPoint[p_]:=Reverse[p];*)
(*priL=swapAxes[closedPolygon[apertPriMirL]];*)
(*priH=swapAxes[closedPolygon[apertPriMirH]];*)
(*secLRect=swapAxes[closedPolygon[{{-sizeTrnsvrsSecMirL/2,-sizeThrdDimSecMirL/2},{+sizeTrnsvrsSecMirL/2,-sizeThrdDimSecMirL/2},{+sizeTrnsvrsSecMirL/2,+sizeThrdDimSecMirL/2},{-sizeTrnsvrsSecMirL/2,+sizeThrdDimSecMirL/2}}]];*)
(*secHRect=swapAxes[closedPolygon[{{-sizeTrnsvrsSecMirH/2,-sizeThrdDimSecMirH/2},{+sizeTrnsvrsSecMirH/2,-sizeThrdDimSecMirH/2},{+sizeTrnsvrsSecMirH/2,+sizeThrdDimSecMirH/2},{-sizeTrnsvrsSecMirH/2,+sizeThrdDimSecMirH/2}}]];*)
(*pdaLRect=swapAxes[closedPolygon[{{-sizeTrnsvrsScreenL/2,-sizeThrdDimScreenL/2},{+sizeTrnsvrsScreenL/2,-sizeThrdDimScreenL/2},{+sizeTrnsvrsScreenL/2,+sizeThrdDimScreenL/2},{-sizeTrnsvrsScreenL/2,+sizeThrdDimScreenL/2}}]];*)
(*pdaHRect=swapAxes[closedPolygon[{{-sizeTrnsvrsScreenH/2,-sizeThrdDimScreenH/2},{+sizeTrnsvrsScreenH/2,-sizeThrdDimScreenH/2},{+sizeTrnsvrsScreenH/2,+sizeThrdDimScreenH/2},{-sizeTrnsvrsScreenH/2,+sizeThrdDimScreenH/2}}]];*)
(*Graphics[{{Directive[Blue,Thick],Line[priL]},Text[Style["PRI-MIR-L",10,Bold],Mean[Most[priL]],{-1,-1}],{Directive[Darker[Blue],Thick],Line[priH]},Text[Style["PRI-MIR-H",10,Bold],Mean[Most[priH]],{-1,1}],{Directive[Red,Dashed,Thick],Line[secLRect]},Text[Style["SEC-MIR-L",10,Bold],Mean[Most[secLRect]],{0,-1.2}],{Directive[Darker[Red],Dashed,Thick],Line[secHRect]},Text[Style["SEC-MIR-H",10,Bold],Mean[Most[secHRect]],{0,1.2}],{Directive[Black,Dotted,Thick],Line[pdaLRect]},Text[Style["PDA-L",10,Bold],Mean[Most[pdaLRect]]+{100,0}],{Directive[GrayLevel[0.3],Dotted,Thick],Line[pdaHRect]},Text[Style["PDA-H",10,Bold],Mean[Most[pdaHRect]]-{100,0}]},Frame->True,FrameLabel->{Style["local third-dimension coordinate [mm]",13],Style["local transverse(radial) coordinate [mm]",13]},GridLines->Automatic,PlotRange->All,ImageSize->Full,AspectRatio->1/0.75,BaseStyle->{FontFamily->"Helvetica",FontSize->11},PlotLabel->Style["Aperture definitions",15,Bold]]];*)
(**)
(**)
(*(*Report and export*)*)
(**)
(*opticsGeometryReport[]:=Column[{Style["optics-geometry_"<>tagString,20,Bold],Style["Included: PRI-MIR-L/H, SEC-MIR-L/H, PDA-L/H.",11],Style["Primary mirrors are drawn from their aperture polygons.  Flat mirrors and PDAs are drawn using full transverse(radial) aperture size/2 on each side of the centre.",11],opticsSideView[True],Style["Component parameters",15,Bold],opticsComponentTable[],Style["Aperture definitions",15,Bold],opticsApertureView[]},Spacings->2];*)
(**)
(*exportOpticsGeometry[baseName_String:"optics-geometry_"<>tagString]:=Module[{report,side,apertures},*)
(*report=opticsGeometryReport[];*)
(*side=opticsSideView[True];*)
(*apertures=opticsApertureView[];*)
(*Export[baseName<>".pdf",report];*)
(*Export[baseName<>"_sideview.pdf",side];*)
(*Export[baseName<>"_sideview.svg",side];*)
(*Export[baseName<>"_sideview.png",side,ImageResolution->300];*)
(*Export[baseName<>"_apertures.pdf",apertures];*)
(*Export[baseName<>"_apertures.svg",apertures];*)
(*Print["Exported: ",baseName<>".pdf"];*)
(*Print["Exported: ",baseName<>"_sideview.pdf"];*)
(*Print["Exported: ",baseName<>"_sideview.svg"];*)
(*Print["Exported: ",baseName<>"_sideview.png"];*)
(*Print["Exported: ",baseName<>"_apertures.pdf"];*)
(*Print["Exported: ",baseName<>"_apertures.svg"];*)
(*report];*)
(**)
(*(*Then export the full report.*)*)
(*exportOpticsGeometry["optics-geometry-all_"<>tagString]*)


(* ::Input:: *)
(*nb=SelectedNotebook[];*)
(*cell=NotebookRead[nb];*)
(*tmp=CreateDocument[{cell},Visible->False,WindowSelected->False];*)
(*Export["cell.pdf",tmp,"PDF"];*)
(*NotebookClose[tmp];*)
(*opticsComponentTable[]*)


(* ::Input:: *)
(*CreatePalette[Button["Save selected cell as PDF",exportSelectedGeneratedCellPDF[SystemDialogInput["FileSave","selected-cell.pdf"]],Method->"Queued"]]*)


(* ::Input:: *)
(*Clear[exportSelectedGeneratedCellPDF];*)
(**)
(*exportSelectedGeneratedCellPDF[file_String]:=Module[{nb,cells,cell,expr,tmp,result},nb=InputNotebook[];*)
(*cells=SelectedCells[nb];*)
(*If[Length[cells]=!=1,MessageDialog["Select exactly one cell first."];*)
(*Return[$Failed]];*)
(*cell=First[cells];*)
(*expr=NotebookRead[cell];*)
(*tmp=CreateDocument[{expr},Visible->False,WindowSelected->False];*)
(*result=Export[file,tmp,"PDF"];*)
(*NotebookClose[tmp];*)
(*result]*)


(* ::Subsubtitle:: *)
(*END*)


(* ::Input:: *)
(*(*Column@Sort@Flatten[{Options[Ray],Options[Source]}]*)*)


(* ::Input:: *)
(*endEvalPrintOut[];*)


(* ::Subtitle:: *)
(*SINGLE HIGH-MOMENTUM TRACK PERFORMANCE*)


(* ::Subsubtitle:: *)
(*INIT*)


(* ::Input:: *)
(*(*SetAttributes[varianceChecked,Listable];(*to fix variance*)*)
(*varianceChecked[x_]:=Module[{},*)
(*If[Length@x>1,*)
(*Return[Variance@x],*)
(*Print[" too few data, skipping variance"];*)
(*Return[]*)
(*]];*)*)


(* ::Subsubtitle:: *)
(*doEvalOpticsPerformance*)


(* ::Section:: *)
(*definitions*)


(* ::Subsection:: *)
(*init*)


(* ::Input:: *)
(**)
(**)
(*colorHName="Brown"*)
(*colorH=ToExpression@colorHName*)
(**)
(*colorLName="Orange"*)
(*colorL=ToExpression@colorLName*)


(* ::Input:: *)
(*Clear[moreThanOneElementGroupQ];*)
(*moreThanOneElementGroupQ[group_]:=Length[group]>1;*)


(* ::Input:: *)
(*(*Clear["*thisGraphicsInset*"]*)*)
(*searchForGivenNamesAndPrint["*thisGraphicsInset*"]*)
(**)


(* ::Input:: *)
(*cornersToLine[a_,b_]:={{a[[1]],a[[2]]},{a[[1]],b[[2]]},{b[[1]],b[[2]]},{b[[1]],a[[2]]},{a[[1]],a[[2]]}};*)


(* ::Input:: *)
(*radialize[center_,p1_,p2_,point_:0]:=Module[{},*)
(*(*Projection[{a,b},{u,v},Dot]*)*)
(*If[point==0,point=((p1+p2)/2)];*)
(*Return[Projection[p1-p2,point-center,Dot]]*)
(*];*)


(* ::Input::"Tags"-><|"NoVariables" -> <|"Module" -> <||>|>|>:: *)
(*Clear[labeledPoints];*)
(*labeledPoints:=Module[{},Map[*)
(*{{PointSize[Large],Red,Point[#[[1]]]},{Black,Text[ToString[Round[1000*#[[2]]]],#[[1]],Scaled[{0.5,-1.0}],Background->White]}}&,*)
(*labelToShowAtPoints]*)
(*];*)


(* ::Input:: *)
(*Clear[to2D];*)
(*to2D[w_List]:=If[Last@Dimensions[w]==3,*)
(*Map[Drop[#,-1]&,w],*)
(*Print[" Error - to2D "]*)
(*];*)


(* ::Input:: *)
(*Clear[findRingCenter];*)
(*findRingCenter[points_List]:=Module[{plot,sphermat,planeDirection,spherrhs,spherparams,center,radius},*)
(*(*adapted from https://mathematica.stackexchange.com/questions/16209/how-to-determine-the-center-and-radius-of-a-circle-given-some-points-in-3d*)*)
(*plot=Graphics3D[{PointSize[Large],Red,Point/@points},BoxRatios->{1,1,1},Axes->True,AxesLabel->{x, y, z}];*)
(*planeDirection=Normalize@Chop@LeastSquares[points,ConstantArray[1,Length[points]]];*)
(*sphermat=ArrayPad[2*points,{{0,0},{0,1}},1];*)
(*spherrhs=Map[# . #&,points];*)
(*spherparams=LeastSquares[sphermat,spherrhs];*)
(*center=Chop@Most[spherparams];*)
(*radius=Sqrt[Last[spherparams+center . center]];*)
(*Return[{center,radius,planeDirection,plot}]*)
(*];*)


(* ::Input:: *)
(*piIze[val_,base_:24]:=Rationalize[Round[base*(val/Pi)]/base]*)
(*piIze[-2.577]\[Pi]*)
(*setDenominator[x_,d_]:=DisplayForm[FractionBox[x*d,d]]*)
(*setDenominator[piIze[-2.577]\[Pi],24]*)


(* ::Input:: *)
(*Clear[focErrCoeff,focErrCoeffAll];*)
(*focErrCoeff[thisNumPhoAlongTrack_,thisNumHits_]:=(1/(thisNumHits-1))*(thisNumPhoAlongTrack-1);*)
(*focErrCoeffAll[thisNumPhoAlongTrack_]:=Table[focErrCoeff[thisNumPhoAlongTrack,thisNumHits],{thisNumHits,2,thisNumPhoAlongTrack}];*)
(*focErrCoeffAll[5]*)


(* ::Subsection:: *)
(*fits*)


(* ::Input:: *)
(*(*Ellipseparametersfromgeneralconicequation*)*)
(**)
(*ClearAll[ellipseParameters]*)
(**)
(*ellipseParameters[{aa_,bb_,cc_,dd_,ee_,ff_}]:=Module[*)
(*{(*Matrixformofconic*)M,v,center,evals,evecs,axes,aaa,bbb,angle},*)
(*(*Conicmatrixinhomogeneouscoordinates*)*)
(*M={{aa,bb/2,dd/2},{bb/2,cc,ee/2},{dd/2,ee/2,ff}};*)
(*(*Center=solutionofgradient=0*)*)
(*center=LinearSolve[{{2*aa,bb},{bb,2*cc}},{-dd,-ee}];*)
(*(*Quadraticformfortheellipsepart*)*)
(*v={{aa,bb/2},{bb/2,cc}};*)
(*(*Eigen-decompositiontogetaxesorientationandlengths*)*)
(*{evals,evecs}=Eigensystem[v];*)
(*(*Semi-axeslengths:needvalueofquadraticformatcenter*)*)
(*Module[{x0,y0,val},*)
(*{x0,y0}=center;*)
(*val={x0,y0,1} . M . {x0,y0,1};*)
(*(*plugcenterintoconiceq*)*)
(*axes=Sqrt[-val/evals];*)
(*{aaa,bbb}=Sort[axes,Greater];*)
(*];*)
(*(*Rotationangleofmajoraxis*)*)
(*angle=ArcTan@@evecs[[First@FirstPosition[axes,aaa]]];*)
(*<|"Center"->center,"SemiMajorAxis"->aaa,"SemiMinorAxis"->bbb,"RotationAngle"->angle|>*)
(*]*)
(**)
(*(*Exampleusage*)*)
(**)
(*ellipseParameters[{3,1.,2,-4,-5,-20.}]*)


(* ::Input:: *)
(*showEllipseResults[x_]:=Module[{a$,b$,c$,e$},*)
(*If[Length@x>0,*)
(*a$=x[["SemimajorAxisLength"]];*)
(*b$=x[["SemiminorAxisLength"]];*)
(*c$=Sqrt[a$^2-b$^2];*)
(*e$=x[["Eccentricity"]];*)
(*Print[" a= ",a$," b= ",b$," c= ",c$," e= ",e$]*)
(*]*)
(*];*)


(* ::Input:: *)
(*(*FIX 2026-12-17: numAzimuthDirections[hits] = the number of distinct azimuth directions in a list of hits (rows of allPhotonHitsOnTheFS2D...): element [[3,1,1]] of a row (from RaySourceNumber) is the azimuth index, the one the GroupedByAzimuth lists of doEvalOpticsPerformance use*)*)
(*numAzimuthDirections[hits_List]:=Length@Union[hits[[All,3,1,1]]];*)
(*(*FIX 2026-12-17: ellipseResultOkQ[r] = True for a result of EllipseProperties that is a real ellipse: real semi-axes, semi-minor axis > 0, eccentricity from 0 to 1*)*)
(*ellipseResultOkQ[r_]:=AssociationQ[r]&&TrueQ[Quiet[Element[{r["SemimajorAxisLength"],r["SemiminorAxisLength"],r["Eccentricity"]},Reals]&&r["SemiminorAxisLength"]>0&&0<=r["Eccentricity"]<1]];*)
(*(*FIX 2026-12-17: for a circle EllipseProperties gives Radius but no semi-axes and no eccentricity (they were Missing): circleAsEllipse adds SemimajorAxisLength = SemiminorAxisLength = Radius and Eccentricity = 0*)*)
(*circleAsEllipse[r_]:=If[AssociationQ[r]&&KeyExistsQ[r,"Radius"]&&!KeyExistsQ[r,"SemimajorAxisLength"],Join[r,<|"SemimajorAxisLength"->r["Radius"],"SemiminorAxisLength"->r["Radius"],"Eccentricity"->0|>],r];*)
(*(**)*)
(*(*FIX 2026-12-17: doRingFits[points2D, numAzimuth]: numAzimuth = the number of distinct azimuth directions of the hits (numAzimuthDirections); without it (default Infinity) only the number of points is checked.*)*)
(*(*The ellipse is fitted only with at least 6 points AND at least 5 azimuth directions: a conic has 5 free parameters. With fewer (numPhoInAzimuth=4, or a ring cut between the L and H halves) EllipseFit failed (EllipseFit::sing), or gave a degenerate conic (Power::infy, Less::nord, Infinity::indet, EllipseProperties::badprops), or a meaningless ellipse (eccentricity 0.999999).*)*)
(*(*EllipseFit and EllipseProperties are called quietly and their result is checked (ellipseResultOkQ): only a real ellipse is plotted, printed and stored in ellipseAllResults; otherwise one line says that no ellipse was fitted.*)*)
(*(*a$, b$, c$, e$ are set from the ellipse found ("n/a" without one). Before, showEllipseResults was called with two arguments (it takes one): only its second argument, Print[" a= ",a$,...], was evaluated, and it printed the unset symbols a$, b$, c$, e$.*)*)
(*doRingFits[points2D_,numAzimuth_:Infinity]:=Module[{plotEllipse,plotCircle,ringCenterFitUV,ringRadiusFit,points,x,y,curve,a$,b$,c$,e$,thisEllipseResult},*)
(*(*********************************************************************************************************************)*)
(*(*fits*)*)
(*(*********************************************************************************************************************)*)
(*points=Round[Map[Join[#,{0}]&,points2D],0.001];*)
(*(**)*)
(*(* circle fit *)*)
(*(**)*)
(*ringCenterFitUV=Drop[findRingCenter[points][[1]],-1];(*findRingCenterworks with 3D points*)*)
(*ringRadiusFit=findRingCenter[points][[2]];(*findRingCenterworks with 3D points*)*)
(*printD@nfpm1@ringCenterFitUV;*)
(*printD@nf1@ringRadiusFit;*)
(*(**)*)
(*(*graph circle fit*)*)
(*(**)*)
(*plotCircle=Graphics[{*)
(*{PointSize[Large],Green,Point[points2D]},*)
(*Circle[(*swapTheXYCoords@*)ringCenterFitUV,ringRadiusFit]*)
(*},*)
(*AspectRatio->Automatic,*)
(*PlotRange->All,*)
(*PlotLabel->"circle fit with points",*)
(*AxesLabel->{Rotate["mm \n(u-coord)",90Degree],"mm \n (v-coord)"}];*)
(*debugPrint@plotCircle;*)
(*(**)*)
(*(*ellipse fit*)*)
(*(**)*)
(*a$=b$=c$=e$="n/a";*)
(*If[Length[points]>=6&&numAzimuth>=5*)
(*,*)
(*curve=Quiet[EllipseFit[precisionify@to2D[points],{x,y}]]/.x->\[FormalX]/.y->\[FormalY];(*an equation ...==0, or $Failed when the fit fails*)*)
(*debugPrint@curve;*)
(*(*thisEllipseResult={};*)*)
(*thisEllipseResult=If[Head[curve]===Equal,circleAsEllipse@Quiet[ResourceFunction["EllipseProperties"][curve,{\[FormalX],\[FormalY]}]],$Failed];(*need high numerical precision*)*)
(*(*debugPrintD@thisEllipseResult;*)*)
(*If[ellipseResultOkQ[thisEllipseResult]*)
(*,*)
(*plotEllipse=ContourPlot[*)
(*Evaluate@curve,Prepend[plRangeAllHits[[1]],\[FormalX]],Prepend[plRangeAllHits[[2]],\[FormalY]],*)
(*AspectRatio->Automatic,*)
(*Axes->True,*)
(*Frame->True,*)
(*PlotPoints->100,*)
(*PlotRange->All,*)
(*PlotLabel->"ellipse contour plot of fit"*)
(*];*)
(*(**)*)
(*(*graph ellipse fit*)*)
(*(**)*)
(*debugPrint@plotEllipse;*)
(*(**)*)
(*AppendTo[ellipseAllResults,thisEllipseResult];(*!@#$%to fix: global to manage passage from/to doRingFit*)*)
(*showEllipseResults[thisEllipseResult];*)
(*a$=thisEllipseResult["SemimajorAxisLength"];*)
(*b$=thisEllipseResult["SemiminorAxisLength"];*)
(*c$=Sqrt[a$^2-b$^2];*)
(*e$=thisEllipseResult["Eccentricity"]*)
(*,*)
(*miniBanner["The ellipse fit failed (no ellipse through these points) - SKIPPING "]*)
(*]*)
(*,*)
(*miniBanner["Less than six points ("<>ToString[Length[points]]<>") or less than five azimuth directions ("<>ToString[numAzimuth]<>"): too few to fit an ellipse - SKIPPING "]*)
(*];*)
(*(**)*)
(*(*show combine naive circle and ellipse fits*)*)
(*(**)*)
(*If[Length@plotEllipse>0,(*TO CHECK*)*)
(*(*debugPrintD["Both plotCircle and plotEllipse (may be indistinguishible in the graph...)"];*)*)
(*Show[plotCircle,plotEllipse],*)
(*(*debugPrintD["Only plotCircle"];*)*)
(*Show[plotCircle]*)
(*];*)
(*Return[{ringCenterFitUV,ringRadiusFit,a$,b$,c$, e$,plotCircle,plotEllipse}]*)
(*];*)


(* ::Section:: *)
(*doEvalOpticsPerformance (traditional working fine)*)


(* ::Input:: *)
(**)


(* ::Input:: *)
(*(*get rid of all previusly defined Epilog*)*)
(*graphicsList={Plot,Graphics,ListPlot,Histogram,Graphics3D,Histogram3D}*)
(*SetOptions[Histogram,Epilog->{}];*)
(*Print@Options[Histogram,Epilog];*)
(*Print@Select[graphicsList,((*Absolute*)Options[#,Epilog][[1,2]]=!={})&];*)
(*Print@(Options[#,Epilog][[1,2]]=!={})&/@graphicsList;*)
(*SetOptions[#,Epilog->{}]&@graphicsList;*)
(*Print@Select[graphicsList,((*Absolute*)Options[#,Epilog][[1,2]]=!={})&];*)
(*Print@(Options[#,Epilog][[1,2]]=!={})&/@graphicsList;*)


(* ::Input:: *)
(*(*FIX 2026-12-19: Position[list,_?crit,{1},Heads->False] instead of ResourceFunction[SelectPositions][list,crit], the same positions; the resource function is loaded from the Wolfram Function Repository over the network, and once stalled for 14 min (owner's request)*)*)
(*Clear[doEvalOpticsPerformance];*)
(*doEvalOpticsPerformance[*)
(*maxNumTracks_:9999999,*)
(*startNumTrack_:1,*)
(*doEvalOpticsPerformance$debug:(True|False):False*)
(*]:=Module[{tmp,tmp1,allPhotonHitsOnTheFS2DGroupedByTrack2,*)
(*srcNum,thetaY,thetaX,trackId,numberOfTracks,*)
(*plot1,plot2,plot,(*plotHitsAtFixedAzimuth,*)plotEllipse,plotCircle,plott,*)
(*allPlotsOneTrack,*)
(*theListOfWavLenSim,theListOfThetaCSim,theListOfWavLenOut,*)
(*thisEllipseResult,*)
(*trackFootPrintUV,ringRadius,*)
(*ringCenterFitUV,ringRadiusFit,*)
(*associateOrderNumberToAzimuthSectorFull,associateOrderNumberToAzimuthSector,*)
(*a$,b$,c$,e$,*)
(*ccL,ccH,*)
(*pppH,pppL,*)
(*trackResultsNames,trackResultsH,trackResultsL,*)
(*allAzimuthAnglesH,allAzimuthAnglesHSorted,allAzimuthAnglesL,allAzimuthAnglesLSorted,allHitsAngles,allHitsAnglesAll,allHitsAnglesFromH,allHitsAnglesFromHMean,allHitsAnglesFromL,allHitsAnglesFromLMean,allHitsAnglesFromMean,allPhotonHitsOnTheFS2DSingleTrack,allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuth,allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthGroupedByWavLenH,allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthGroupedByWavLenL,allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthGroupedByWavLenUVH,allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthGroupedByWavLenUVL,allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthH,allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthL,allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUV,allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH,allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL,allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVWavLenH,allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVWavLenL,allPhotonHitsOnTheFS2DSingleTrackGroupedByComponent,allPhotonHitsOnTheFS2DSingleTrackGroupedByComponentSave,*)
(*allPhotonHitsOnTheFS2DSingleTrackH,allPhotonHitsOnTheFS2DSingleTrackL,*)
(*allPhotonHitsOnTheFS2DSingleTrackH0,allPhotonHitsOnTheFS2DSingleTrackL0,*)
(*allPhotonHitsOnTheFSH2D,allPhotonHitsOnTheFSL2D,allPlotsOneTrackH,allPlotsOneTrackL,allResults,allResults0,allShiftedPhotonHitsOnTheFS2DSingleTrackH,allShiftedPhotonHitsOnTheFS2DSingleTrackL,anisotropicAngleToDistanceMagnificationH,anisotropicAngleToDistanceMagnificationL,anisotropicRawDistanceOnTheFSH,anisotropicRawDistanceOnTheFSL,*)
(*(*apertPriMirHSave,apertPriMirLSave,apertScreenHSave,apertScreenLSave,apertSecMirHSave,apertSecMirLSave,*)*)
(*associateOrderNumberToAzimuthSectorMissing,cornersPhotonHits2DSingleTrackSingleAzimuthUVH,cornersPhotonHits2DSingleTrackSingleAzimuthUVL,deltaH,deltaL,deltaPlotsJoined,deltaThetaC,effectivePSFAngleH,effectivePSFAngleL,*)
(*(*ellipseAllResults,*)(*!@#$%to fix: global to manage passage from/to doRingFit*)*)
(*firstLastDistanceOnTheFSH,firstLastDistanceOnTheFSL,fitResFromAll,fitResFromH,fitResFromL,focalLengthEffectiveH,focalLengthEffectiveL,focalLengthNominalH,focalLengthNominalL,focalLengthNominalMeterH,focalLengthNominalMeterL,focusingErrorAngleRingH,focusingErrorAngleRingL,fullDistanceMatrixH,fullDistanceMatrixL,i,iCntRealSourceAzimuth,iCntTrk,iHit,k,*)
(*(*labelToShowAtPoints,*)(*!@#$% broken if local:to fix*)*)
(*line,maxDist2DH,maxDist2DL,maxEffectivePSFAngleH,maxEffectivePSFAngleL,maxSigma2DH,maxSigma2DL,meanAllPhotonHitsOnTheFS2DSingleTrackGroupedByAziGroupedByWavLenUVH,meanAllPhotonHitsOnTheFS2DSingleTrackGroupedByAziGroupedByWavLenUVL,meanAllPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUV,meanAnisotropicAngleToDistanceMagnificationH,meanAnisotropicAngleToDistanceMagnificationL,meanEffectivePSFAngleH,meanEffectivePSFAngleL,meanFocusingErrorAngleRingH,meanFocusingErrorAngleRingL,meanMinMaxPhotonHits2DSingleTrackSingleAzimuthUVH,meanMinMaxPhotonHits2DSingleTrackSingleAzimuthUVL,meanSigma2DH,meanSigma2DL,meanXYH,meanXYL,medianEffectivePSFAngleH,medianEffectivePSFAngleL,medianSigma2DH,medianSigma2DL,minMaxPhotonHits2DSingleTrackSingleAzimuthUVH,minMaxPhotonHits2DSingleTrackSingleAzimuthUVL,myTrack,numPhoInAzimuthDetected,numPhoInAzimuthDetectedH,numPhoInAzimuthDetectedL,numPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH,numPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL,optSysH,optSysL,photonHits2DSingleTrackSingleAzimuthUVH,photonHits2DSingleTrackSingleAzimuthUVL,plotFocusingResultsH,plotFocusingResultsL,plotHitsAtFixedAzimuthH,plotHitsAtFixedAzimuthL,plotsJoined,plottH,plottL,points,psfStDvH,psfStDvL,psfStDvXYH,psfStDvXYL,psfVariH,psfVariL,psfVariXYH,psfVariXYL,rStartTrack,ringCenterBeamUV,ringCenterUVH,ringCenterUVL,ringRadiusBeam,ringRadiusH,ringRadiusL,sigma2DH,sigma2DL,tc,thisAzimuthAngleH,thisAzimuthAngleL,trackDir,turboPlottedOptSysH,turboPlottedOptSysL,unsortedAziCnt,x,*)
(*ringCenterFitUVH,*)
(*ringCenterFitUVL,*)
(*ringRadiusFitH,*)
(*ringRadiusFitL,*)
(*trackFootPrintUVH,oneMmToMradH,oneMradToMmH,*)
(*trackFootPrintUVL,oneMmToMradL,oneMradToMmL,*)
(*thisGraphicsInset,thisGraphicsInsetText,*)
(*w*)
(*},*)
(**)
(**)
(**)
(*miniBanner["START RUNNING doEvalOpticsPerformance"];*)
(*(*"listOfWavLenSim","theListOfWavLenSim","theListOfWavLenOut","listOfThetaCSim","theListOfThetaCSim","theListOfThetaCOut","deltaThetaC",*)*)
(*trackResultsNames={*)
(*"trackId",*)
(*"srcNum",*)
(*"thetaY",*)
(*"thetaX",*)
(*"trackFootPrintUV",*)
(*"ringRadius",*)
(*"focalLengthEffective",*)
(*"oneMmToMrad",*)
(*"oneMradToMm",*)
(*"maxDist2D",*)
(*"sigma2D",*)
(*"maxSigma2D",*)
(*"meanSigma2D",*)
(*"medianSigma2D",*)
(*"effectivePSFAngle",*)
(*"maxEffectivePSFAngle",*)
(*"meanEffectivePSFAngle",*)
(*"medianEffectivePSFAngle",*)
(*"focusingErrorAngleRing",*)
(*"meanFocusingErrorAngleRing",*)
(*"meanXY",*)
(*"psfVariXY",*)
(*"psfVari",*)
(*"psfStDv",*)
(*"psfStDvXY",*)
(*"anisotropicAngleToDistanceMagnification",*)
(*"meanAnisotropicAngleToDistanceMagnification",*)
(*"allAzimuthAngles",*)
(*"focalLengthNominal"*)
(*};*)
(*(*listOfWavLenSim,theListOfWavLenSim,theListOfWavLenOut,listOfThetaCSim,theListOfThetaCSim,theListOfThetaCOut,deltaThetaC,*)*)
(*trackResultsH:={*)
(*trackId,*)
(*srcNum,*)
(*thetaY,(*if generating tracks at different angles must be recalculated here from reading-back tracks!!*)*)
(*thetaX,(*if generating tracks at different angles must be recalculated here from reading-back tracks!!*)*)
(*trackFootPrintUVH,*)
(*ringRadiusH,*)
(*focalLengthEffectiveH,*)
(*oneMmToMradH,*)
(*oneMradToMmH,*)
(*maxDist2DH,*)
(*sigma2DH,*)
(*maxSigma2DH,*)
(*meanSigma2DH,*)
(*medianSigma2DH,*)
(*effectivePSFAngleH,*)
(*maxEffectivePSFAngleH,*)
(*meanEffectivePSFAngleH,*)
(*medianEffectivePSFAngleH,*)
(*focusingErrorAngleRingH,*)
(*meanFocusingErrorAngleRingH,*)
(*meanXYH,*)
(*psfVariXYH,*)
(*psfVariH,*)
(*psfStDvH,*)
(*psfStDvXYH,*)
(*anisotropicAngleToDistanceMagnificationH,*)
(*meanAnisotropicAngleToDistanceMagnificationH,*)
(*allAzimuthAnglesH,*)
(*focalLengthNominalH*)
(*};*)
(*trackResultsL:={*)
(*trackId,*)
(*srcNum,*)
(*thetaY,(*if generating tracks at different angles must be recalculated here from reading-back tracks!!*)*)
(*thetaX,(*if generating tracks at different angles must be recalculated here from reading-back tracks!!*)*)
(*trackFootPrintUVL,*)
(*ringRadiusL,*)
(*focalLengthEffectiveL,*)
(*oneMmToMradL,*)
(*oneMradToMmL,*)
(*maxDist2DL,*)
(*sigma2DL,*)
(*maxSigma2DL,*)
(*meanSigma2DL,*)
(*medianSigma2DL,*)
(*effectivePSFAngleL,*)
(*maxEffectivePSFAngleL,*)
(*meanEffectivePSFAngleL,*)
(*medianEffectivePSFAngleL,*)
(*focusingErrorAngleRingL,*)
(*meanFocusingErrorAngleRingL,*)
(*meanXYL,*)
(*psfVariXYL,*)
(*psfVariL,*)
(*psfStDvL,*)
(*psfStDvXYL,*)
(*anisotropicAngleToDistanceMagnificationL,*)
(*meanAnisotropicAngleToDistanceMagnificationL,*)
(*allAzimuthAnglesL,*)
(*focalLengthNominalL*)
(*};*)
(**)
(*Clear@@ToExpression[trackResultsNames];(*OR Scan[Clear,ToExpression/@trackResultsNames];*)*)
(*ClearAll[allPhotonHitsOnTheFS2D,allPhotonHitsOnTheFS2DGroupedByTrack,fullOpticaResultsDataSet];*)
(*ClearAll[thisGraphicsInsetText,thisGraphicsInset];*)
(**)
(**)
(**)
(*theListOfWavLenSim=Round[listOfWavLenSim,0.1];*)
(*theListOfThetaCSim=Round[listOfThetaCSim,0.001];*)
(*(*all points with {SurfaceCoordinates,SourceID,RaySourceNumber,WaveLength} components lists*)(**)(*All hits*)*)
(*(**)*)
(*(*================================================================================*)*)
(*(*READ DATA*)*)
(*(*================================================================================*)*)
(*If[(Length@analyzedSystem>0)||(Length@turboTracedSystem>0)*)
(*,*)
(*If[Length@turboTracedSystem>0,(*NOT YET IMPLEMENTED*)*)
(*Print[" found a turbo-traced system ... ignored so far : not yet implementedl use an analyzed system "];*)
(*(**)
(*allPhotonHitsOnTheFS2D=(* floatize via swap *)ReadTurboRays[turboTracedSystem,{SurfaceCoordinates,SourceID,RaySourceNumber,WaveLength},onTheFS];*)
(*fullOpticaResultsDataSet=turboTracedSystem*)
(**)*)
(*];*)
(*If[Length@analyzedSystem>0,*)
(*Print[" found an analyzed system ... "];*)
(*(**)*)
(*If[(whichOptics!="LHCb35Upg2Split"),*)
(*allPhotonHitsOnTheFS2D=ReadRays[analyzedSystem,*)
(*{SurfaceCoordinates,SourceID,RaySourceNumber,WaveLength,ComponentNumber,SurfaceNumber}*)
(*,onTheFS];*)
(*bigBanner[" non split optics: this is to be checked "]*)
(*];*)
(*(**)*)
(*If[(whichOptics=="LHCb35Upg2Split"),*)
(*allPhotonHitsOnTheFSL2D=ReadRays[analyzedSystem,*)
(*{SurfaceCoordinates,SourceID,RaySourceNumber,WaveLength,ComponentNumber,SurfaceNumber}*)
(*,onTheFSL];*)
(*allPhotonHitsOnTheFSH2D=ReadRays[analyzedSystem,*)
(*{SurfaceCoordinates,SourceID,RaySourceNumber,WaveLength,ComponentNumber,SurfaceNumber}*)
(*,onTheFSH];*)
(*Print[" total # hits on the FSL ",Length@allPhotonHitsOnTheFSL2D];*)
(*Print[" total # hits on the FSH ",Length@allPhotonHitsOnTheFSH2D];*)
(*allPhotonHitsOnTheFS2D=Join[allPhotonHitsOnTheFSL2D,allPhotonHitsOnTheFSH2D]*)
(*];*)
(*];*)
(*fullOpticaResultsDataSet=analyzedSystem;*)
(*debugPrint[TableForm@Tally@allPhotonHitsOnTheFS2D[[All,2]]];*)
(*bigBanner[" List of tracks with number of photons sorted by angle "];*)
(*debugPrint[TableForm[Sort[Sort[Tally@allPhotonHitsOnTheFS2D[[All,2]],#1[[2]]>#2[[2]]&],#1[[1]]<#2[[1]]&],TableAlignments->Right]];*)
(*bigBanner[" List of tracks with number of photons sorted by number of photons "];*)
(*debugPrint[TableForm[Sort[Sort[Tally@allPhotonHitsOnTheFS2D[[All,2]],#1[[1]]>#2[[1]]&],#1[[2]]<#2[[2]]&],TableAlignments->Right]];*)
(*,*)
(*Print["ERROR doEvalOpticsPerformance: no data found "]*)
(*];*)
(**)
(*(* swap coordinates for the sake of visualization referrred to rich1 up *)*)
(**)
(*plot1=Graphics[Point[allPhotonHitsOnTheFS2D[[All,1]]],Frame->True,PlotLabel->"original",AspectRatio->Automatic,ImageSize->Medium,AxesLabel->{"(mm)","(mm)"},Epilog->{}];*)
(*allPhotonHitsOnTheFS2D=MapAt[swapTheXYCoords,allPhotonHitsOnTheFS2D,{All,1}];*)
(**)
(*plot2=Graphics[Point[allPhotonHitsOnTheFS2D[[All,1]]],Frame->True,PlotLabel->"swapped",AspectRatio->Automatic,ImageSize->Medium,AxesLabel->{"(mm)","(mm)"},Epilog->{}];*)
(*(*debugPrint@Row[{plot1,plot2}];*)*)
(**)
(*Print[plot=Graphics[Point/@(*swapTheXYCoords/@*)allPhotonHitsOnTheFS2D[[;;,1]][[;;]],AspectRatio->Automatic,*)
(*PlotRange->All,Epilog->{},*)
(*Frame->True,*)
(*AxesLabel->{"(mm)","(mm)"},PlotLabel->"All hits on the FS \n"<>plotTitleString]];*)
(**)
(*exportGraphicsToPDF[plot,"AllHitsOnTheFS","-optics-",tagString,True,$dirOut];*)
(*(*carefull with exact syntax*)*)
(*(**)*)
(*(*# of Different SourceID-RaySourceNumber*)*)
(*(*Tally[allPhotonHitsOnTheFS2D[[All,2;;3]]];*)*)
(*(**)*)
(*(*================================================================================*)*)
(*(*Group by track (numberOfTracks tracks) according to dedicated sourceId;mix different wl together.*)*)
(*(*================================================================================*)*)
(*allPhotonHitsOnTheFS2DGroupedByTrack=GatherBy[allPhotonHitsOnTheFS2D,#[[2]]&];*)
(*numberOfTracks=Length@allPhotonHitsOnTheFS2DGroupedByTrack;*)
(*Print[" simulated number of tracks - original : ",numberOfTracks];*)
(*tmp=Map[Length,allPhotonHitsOnTheFS2DGroupedByTrack,{1}];*)
(*Print[" # of photons in simulated tracks - original : \n",tmp];*)
(*(*Print[" # of photons in simulated tracks - original : \n",Drop[tmp,-1]];*)*)
(*(*Print[" # of photons in fake track simulating the beamline - original : \n",Last[tmp]];*)(*only if it is there!*)*)
(*miniBanner[" Remember: all tracks must have the same number of photons for this code to be more robust; beware of missed photons"];*)
(*Print["check that all tracks have the same number of photons: ",Map[Length,allPhotonHitsOnTheFS2DGroupedByTrack,{1}]];*)
(*If[deleteTracksWithLostPhotons==True,*)
(*Print[" deleteTracksWithLostPhotons==True - delete tracks with lost photons "];*)
(*If[Length[Select[tmp,#<Max[tmp]&]]>0,*)
(*Print["not all tracks have the same number of photons -->> kill the bad ones with lost photons except the last (=beamline) \n"];*)
(*miniBanner[" !@#$% TO BE CHECKED..... "];*)
(*tmp1=Position[Drop[tmp,-1],_?(#<Max[tmp]&),{1},Heads->False]; (*except the last (=beamline)*)*)
(*Print[" Selected Positions with lost photons (do not cut the beamline...) ",tmp1];*)
(*allPhotonHitsOnTheFS2DGroupedByTrack2=Delete[allPhotonHitsOnTheFS2DGroupedByTrack,tmp1];*)
(*allPhotonHitsOnTheFS2DGroupedByTrack=allPhotonHitsOnTheFS2DGroupedByTrack2;*)
(*Print[" photons in simulated tracks after dropping (last must be the beamline) ",Map[Length,allPhotonHitsOnTheFS2DGroupedByTrack2,{1}]];*)
(*numberOfTracks=Length@allPhotonHitsOnTheFS2DGroupedByTrack2;*)
(*printD@numberOfTracks,*)
(*Print["all tracks have the same number of photons"]*)
(*],*)
(*Print[" deleteTracksWithLostPhotons==False - keep all tracks "]*)
(*];*)
(*numberOfTracks=Length@allPhotonHitsOnTheFS2DGroupedByTrack;*)
(*printD@numberOfTracks;*)
(*(**)*)
(*debugPrintD[Dimensions@allPhotonHitsOnTheFS2D];*)
(*debugPrintD[Dimensions@allPhotonHitsOnTheFS2DGroupedByTrack];*)
(*debugPrintD[numberOfTracks];*)
(**)
(**)
(**)
(*(*per run quantities*)*)
(*allResults0={};*)
(*ellipseAllResults={};(*!@#$%to fix: global to manage passage from/to doRingFit*)*)
(*allHitsAnglesAll={};*)
(*(**)*)
(*(**************************************************************************************************)*)
(*(*START LOOP ON TRACKS :track # iCntTrk*)*)
(*(**************************************************************************************************)*)
(*Do[*)
(**)
(*allPhotonHitsOnTheFS2DSingleTrackL={};*)
(*allPhotonHitsOnTheFS2DSingleTrackH={};*)
(*pppL={};*)
(*pppH={};*)
(*ccL={0,0};*)
(*ccH={0,0};*)
(*trackId=Missing["Unset"];*)
(*	ringCenterFitUVH=Missing["Unset"];*)
(*	ringCenterFitUVL=Missing["Unset"];*)
(*	ringRadiusFitH=Missing["Unset"];*)
(*	ringRadiusFitL=Missing["Unset"];*)
(*	ringRadiusH="n/a";*)
(*ringRadiusL="n/a";*)
(*trackId=Missing["Unset"];*)
(*allPhotonHitsOnTheFS2DSingleTrackL={};*)
(*allPhotonHitsOnTheFS2DSingleTrackH={};*)
(*pppL={};*)
(*pppH={};*)
(*ccH=Missing["Unset"];*)
(*ccL=Missing["Unset"];*)
(*trackFootPrintUVH=Missing["Unset"];*)
(*trackFootPrintUVL=Missing["Unset"];*)
(*ringCenterFitUVH=Missing["Unset"];*)
(*ringCenterFitUVL=Missing["Unset"];*)
(*ringRadiusFitH=Missing["Unset"];*)
(*ringRadiusFitL=Missing["Unset"];*)
(**)
(*plotCircleH={};*)
(*plotEllipseH={};*)
(*plotCircleL={};*)
(*plotEllipseL={};*)
(**)
(*allAzimuthAnglesH={};*)
(*allAzimuthAnglesL={};*)
(*allPlotsOneTrackH={};*)
(*allPlotsOneTrackL={};*)
(*anisotropicRawDistanceOnTheFSH={};*)
(*anisotropicRawDistanceOnTheFSL={};*)
(*firstLastDistanceOnTheFSH={};*)
(*firstLastDistanceOnTheFSL={};*)
(**)
(*fitResFromH=Missing["Unset"];*)
(*fitResFromL=Missing["Unset"];*)
(*fitResFromAll=Missing["Unset"];*)
(**)
(*allPhotonHitsOnTheFS2DSingleTrack=allPhotonHitsOnTheFS2DGroupedByTrack[[iCntTrk,All,All]];*)
(**)
(*(*determine trackId now!*)*)
(*WithCleanup[*)
(*w=Tally[allPhotonHitsOnTheFS2DSingleTrack[[;;,2]]];*)
(*(*If[Length@w==1,trackId=Round[First@First@w]]*)*)
(*If[Length@w!=1,*)
(*Print["ERROR: unexpected mixed track ids"];*)
(*Continue[];*)
(*];*)
(*trackId=Round[First@First@w];*)
(*,*)
(*Clear[w]*)
(*];*)
(**)
(*Print["\n\n\n\n\n\n\n\n\n\n"];*)
(*bigBanner[*)
(*"Loop on tracks - track #: "<>ToString[PaddedForm[iCntTrk,3,NumberPadding->{"0","0"}]]<>" NEW TRACK - trackId: "<>ToString[trackId]*)
(*];*)
(*{srcNum,thetaX,thetaY}=Round[decodeTrackId[trackId]];*)
(*thisGraphicsInset=Inset[Framed[Style[thisGraphicsInsetText,15],Background->LightYellow],Scaled[{1,1}],{0.99,0.99}];*)
(*thisGraphicsInsetText=" \!\(\*SubscriptBox[\(\[Theta]\), \(Y\)]\) = "<>ToString[thetaY]<>"   "<>" \!\(\*SubscriptBox[\(\[Theta]\), \(X\)]\) = "<>ToString[thetaX];*)
(*printD@thisGraphicsInsetText;*)
(*debugPrintD[{srcNum,thetaX,thetaY}];*)
(*If[srcNum==999,*)
(*bigBanner["This is by definition a particle along the beam line, for drawing purposes only...."];*)
(*Print[" must be {thetaX,thetaY}=={0,0}"];*)
(*printD[{srcNum,thetaX,thetaY}]*)
(*];*)
(*If[srcNum>999,*)
(*bigBanner["Too large SrcNum... not implemented"];*)
(*printD[{srcNum,thetaX,thetaY}];*)
(*Return[]*)
(*];*)
(*allPhotonHitsOnTheFS2DSingleTrackGroupedByComponent=GatherBy[allPhotonHitsOnTheFS2DSingleTrack,#[[5]]&];*)
(*Print[" number of PDAs the track has hits on ",Length@allPhotonHitsOnTheFS2DSingleTrackGroupedByComponent];*)
(*(**)*)
(*(*********************************************************************************************************************)*)
(*(*determine the (virtual) centers*)*)
(*(*********************************************************************************************************************)*)
(*Print[" number of hit PDAs ",Length/@allPhotonHitsOnTheFS2DSingleTrackGroupedByComponent];*)
(*Do[*)
(*If[allPhotonHitsOnTheFS2DGroupedByTrack[[iCntTrk,iHit,5]]==Last@First@onTheFSL,*)
(*AppendTo[pppL,allPhotonHitsOnTheFS2DGroupedByTrack[[iCntTrk,iHit,1]]]*)
(*];*)
(*If[allPhotonHitsOnTheFS2DGroupedByTrack[[iCntTrk,iHit,5]]==Last@First@onTheFSH,*)
(*AppendTo[pppH,allPhotonHitsOnTheFS2DGroupedByTrack[[iCntTrk,iHit,1]]]*)
(*];*)
(*,*)
(*{iHit,1,Length[allPhotonHitsOnTheFS2DGroupedByTrack[[iCntTrk,All,1]]]}*)
(*];*)
(**)
(*If[(Length@pppH>0)&&(!(Length@pppL>0)),(*!@#$%to check*)*)
(*allPhotonHitsOnTheFS2DSingleTrackH=allPhotonHitsOnTheFS2DSingleTrackGroupedByComponent[[1]];*)
(*];*)
(*If[(Length@pppL>0)&&(!(Length@pppH>0)),(*!@#$%to check*)*)
(*allPhotonHitsOnTheFS2DSingleTrackL=allPhotonHitsOnTheFS2DSingleTrackGroupedByComponent[[1]];*)
(*];*)
(**)
(*If[(Length@pppH>0)&&(Length@pppL>0),(*!@#$%to check*)*)
(*allPhotonHitsOnTheFS2DSingleTrackL0=allPhotonHitsOnTheFS2DSingleTrackGroupedByComponent[[1]];*)
(*allPhotonHitsOnTheFS2DSingleTrackH0=allPhotonHitsOnTheFS2DSingleTrackGroupedByComponent[[2]];*)
(*allPhotonHitsOnTheFS2DSingleTrackL=Select[allPhotonHitsOnTheFS2DSingleTrack,#[[5]]==Last@First@onTheFSL&];*)
(*allPhotonHitsOnTheFS2DSingleTrackH=Select[allPhotonHitsOnTheFS2DSingleTrack,#[[5]]==Last@First@onTheFSH&];*)
(**)
(*bigBanner["!@#$%DEBUG L/H mixing"];*)
(*If[doEvalOpticsPerformance$debug,*)
(*printD@allPhotonHitsOnTheFS2DSingleTrackL;*)
(*printD@allPhotonHitsOnTheFS2DSingleTrackL0;*)
(*printD@allPhotonHitsOnTheFS2DSingleTrackH;*)
(*printD@allPhotonHitsOnTheFS2DSingleTrackH0;*)
(*];*)
(*];*)
(**)
(*allPhotonHitsOnTheFS2DSingleTrackGroupedByComponentSave=allPhotonHitsOnTheFS2DSingleTrackGroupedByComponent;*)
(*(**)*)
(*trackDir=Normalize[{1,Tan[thetaY/1000.],Tan[thetaX/1000.]}];*)
(*rStartTrack={0.,0.,0.};*)
(*myTrack:=Move[SingleRay[],rStartTrack,trackDir];*)
(*(**)*)
(*(*If[Length@allPhotonHitsOnTheFS2DSingleTrackH>0,*)*)
(*(**)*)
(*miniBanner[" attempt - from re-tracking - H "];*)
(*Print["number of hits on H : ",Length@allPhotonHitsOnTheFS2DSingleTrackH];*)
(*(*debugPrintD@(ComponentDescription/.priMirrorH[[4]][[2]][[1]]);*)*)
(*apertPriMirHSave=apertPriMirH;apertPriMirH=1.5*apertPriMirH;(*do not localize*)*)
(*(*debugPrintD@(ComponentDescription/.priMirrorH[[4]][[2]][[1]]);*)*)
(*(*debugPrintD@(ComponentDescription/.secMirrorH[[4]][[2]][[1]]);*)*)
(*apertSecMirHSave=apertSecMirH;apertSecMirH=1.5*apertSecMirH;(*do not localize*)*)
(*(*debugPrintD@(ComponentDescription/.secMirrorH[[4]][[2]][[1]]);*)*)
(*(*debugPrintD@(ComponentDescription/.thePDAH[[4]][[2]][[1]]);*)*)
(*apertScreenHSave=apertScreenH;apertScreenH=1.5*apertScreenH;(*do not localize*)*)
(*(*debugPrintD@(ComponentDescription/.thePDAH[[4]][[2]][[1]]);*)*)
(*optSysH={myTrack,myOpticsH,myBoundary};*)
(**)
(*If[doEvalOpticsPerformance$debug*)
(*,*)
(*turboPlottedOptSysH=TurboPlot[optSysH,SequentialTrace->True,(*PlotType\[Rule]TopView,*)ImageSize->Medium];*)
(*,*)
(*turboPlottedOptSysH=TurboTrace[optSysH,SequentialTrace->True,(*PlotType\[Rule]TopView,*)ImageSize->Medium];*)
(*];*)
(**)
(*apertScreenH=apertScreenHSave;(*do not localize*)*)
(*apertPriMirH=apertPriMirHSave;(*do not localize*)*)
(*apertSecMirH=apertSecMirHSave;(*do not localize*)*)
(*ccH=swapTheXYCoords@First@Last@ReadRays[turboPlottedOptSysH,{SurfaceCoordinates,SourceID,RaySourceNumber,WaveLength,ComponentNumber,SurfaceNumber}];*)
(*trackFootPrintUVH=ccH;*)
(*Print[" trackFootPrintUVH  ==  exactRingCenterH  ==  ccH : ",ccH];*)
(*(*];*)*)
(*(**)*)
(*(*If[Length@allPhotonHitsOnTheFS2DSingleTrackL>0,*)*)
(*(**)*)
(*miniBanner[" attempt - from re-tracking - L "];*)
(*Print["number of hits on L : ",Length@allPhotonHitsOnTheFS2DSingleTrackL];*)
(*(*debugPrintD@(ComponentDescription/.priMirrorL[[4]][[2]][[1]]);*)*)
(*apertPriMirLSave=apertPriMirL;apertPriMirL=1.5*apertPriMirL;(*do not localize*)*)
(*(*debugPrintD@(ComponentDescription/.priMirrorL[[4]][[2]][[1]]);*)*)
(*(*debugPrintD@(ComponentDescription/.secMirrorL[[4]][[2]][[1]]);*)*)
(*apertSecMirLSave=apertSecMirL;apertSecMirL=1.5*apertSecMirL;(*do not localize*)*)
(*(*debugPrintD@(ComponentDescription/.secMirrorL[[4]][[2]][[1]]);*)*)
(*(*debugPrintD@(ComponentDescription/.thePDAL[[4]][[2]][[1]]);*)*)
(*apertScreenLSave=apertScreenL;apertScreenL=1.5*apertScreenL;(*do not localize*)*)
(*(*debugPrintD@(ComponentDescription/.thePDAL[[4]][[2]][[1]]);*)*)
(*optSysL={myTrack,myOpticsL,myBoundary};*)
(**)
(*If[doEvalOpticsPerformance$debug*)
(*,*)
(*turboPlottedOptSysL=TurboPlot[optSysL,SequentialTrace->True,(*PlotType\[Rule]TopView,*)ImageSize->Medium];*)
(*,*)
(*turboPlottedOptSysL=TurboTrace[optSysL,SequentialTrace->True,(*PlotType\[Rule]TopView,*)ImageSize->Medium];*)
(*];*)
(**)
(*apertScreenL=apertScreenLSave;(*do not localize*)*)
(*apertPriMirL=apertPriMirLSave;(*do not localize*)*)
(*apertSecMirL=apertSecMirLSave;(*do not localize*)*)
(*ccL=swapTheXYCoords@First@Last@ReadRays[turboPlottedOptSysL,{SurfaceCoordinates,SourceID,RaySourceNumber,WaveLength,ComponentNumber,SurfaceNumber}];*)
(*(**)*)
(*trackFootPrintUVL=ccL;*)
(*Print[" trackFootPrintUVL  ==  exactRingCenterL  ==  ccL : ",ccL];*)
(*(**)*)
(*(*];*)*)
(*(*********************************************************************************************************************)*)
(*(**)*)
(**)
(*If[doEvalOpticsPerformance$debug*)
(*,*)
(*If[Length@allPhotonHitsOnTheFS2DSingleTrackH>0,*)
(*(**)*)
(*debugPrint@Graphics[{*)
(*Point/@allPhotonHitsOnTheFS2DSingleTrackH[[All,1]],*)
(*{Green,PointSize[Large],Point@ccH},*)
(*{Red,PointSize[Large],Point@ccL}*)
(*},*)
(*Epilog->thisGraphicsInset,*)
(*AspectRatio->Automatic,PlotRange->plRangeAllHits,PlotLabel->"real hits on the PDA-H plus real and virtual centers"];*)
(*];*)
(*(**)*)
(*If[Length@allPhotonHitsOnTheFS2DSingleTrackL>0,*)
(*(**)*)
(*debugPrint@Graphics[{*)
(*Point/@allPhotonHitsOnTheFS2DSingleTrackL[[All,1]],*)
(*{Green,PointSize[Large],Point@ccL},*)
(*{Red,PointSize[Large],Point@ccH}*)
(*},*)
(*Epilog->thisGraphicsInset,*)
(*AspectRatio->Automatic,PlotRange->plRangeAllHits,PlotLabel->"real hits on the PDA-L plus real and virtual centers"];*)
(*];*)
(*];*)
(**)
(**)
(**)
(*(*********************************************************************************************************************)*)
(*(*try to process azimuth, cut rings, ...... boh ... to review*)*)
(*(*********************************************************************************************************************)*)
(*(*allPhotonHitsOnTheFS2DGroupedByTrack after splitting for every azimuth angle*)*)
(*allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuth=GatherBy[allPhotonHitsOnTheFS2DSingleTrack,#[[3]][[1]][[1]]&];*)
(*(*allPhotonHitsOnTheFS2DGroupedByTrack after splitting for every azimuth angle//only (u,v) surface coordinates*)*)
(*allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUV=allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuth[[All,All,1]];*)
(*numPhoInAzimuthDetected=Length@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUV;*)
(*debugPrintD@TableForm[allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuth[[All,All,3]],TableAlignments->Right];*)
(*(*allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUV=Map[swapTheXYCoords,allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUV,{2}];*)*)
(*(*hyper-stupid association between order from Rays to Azimuth*)*)
(*associateOrderNumberToAzimuthSector=ConstantArray["n/a",numPhoInAzimuth];*)
(*associateOrderNumberToAzimuthSectorFull=ConstantArray["n/a",numPhoInAzimuth];*)
(*Block[{},*)
(*printD@Dimensions@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuth;*)
(*printD@Length@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuth;*)
(*printD@Dimensions@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUV;*)
(*printD@Length@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUV;*)
(*Print[" numBunchesOfPhoInAzimuth detected ",numPhoInAzimuthDetected," numBunchesOfPhoInAzimuth generated ",numPhoInAzimuth];*)
(*Do[*)
(*x=Flatten[Tally@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuth[[All,All,3]][[i]],3];*)
(*associateOrderNumberToAzimuthSectorFull[[First[x]]]=x;*)
(*associateOrderNumberToAzimuthSector[[i]]=First@x*)
(*,{i,1,Min[numPhoInAzimuth,numPhoInAzimuthDetected]}*)
(*]*)
(*];*)
(*debugPrint@TableForm[associateOrderNumberToAzimuthSectorFull,TableAlignments->Right];*)
(*debugPrintD@associateOrderNumberToAzimuthSector;*)
(*associateOrderNumberToAzimuthSectorMissing=Flatten@Position[associateOrderNumberToAzimuthSector,"n/a"];*)
(*debugPrintD@associateOrderNumberToAzimuthSectorMissing;*)
(*debugPrintD@Dimensions[allPhotonHitsOnTheFS2D];*)
(*debugPrintD@Dimensions[allPhotonHitsOnTheFS2DSingleTrack];*)
(*If[doEvalOpticsPerformance$debug==True,*)
(*miniBanner["allPhotonHitsOnTheFS2DSingleTrack"];*)
(*Iconize@TableForm[*)
(*MapAt[nfPad[#,4,3,99]&,*)
(*MapAt[nfPad[#,4,0,99]&,*)
(*MapAt[nfPad[#,18,0,99]&,*)
(*MapAt[nfPad[#,8,2,99]&,*)
(*allPhotonHitsOnTheFS2DSingleTrack,*)
(*{All,1}],*)
(*{All,2}],*)
(*{All,3}],*)
(*{All,4}],TableAlignments->Center*)
(*]*)
(*];*)
(*(**)*)
(*debugPrintD@Dimensions[allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuth];(*miniBanner["allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuth -->> ((numAzi)x(numHitsPerAzi)x(num-data-read-via-ReadRays)) "];*)*)
(*(*debugPrintD@TableForm[allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuth];*)*)
(*(**)*)
(*debugPrintD@Dimensions[allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUV];*)
(*(*miniBanner["allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUV -->> ( (numAzi)x(numHitsPerAzi)x(2:uv-coordinates) ) "];*)*)
(*debugPrintD@TableForm[nfpm2@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUV,TableAlignments->Right];*)
(*(**)*)
(*If[Length@Dimensions@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUV==3,(*full array 3 indexes photon lost ifoif full azimuth lost*)*)
(*Print[" Length@Dimensions@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUV==3; many photons per azimuth "];*)
(*meanAllPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUV=(*swapTheXYCoords/@*)Mean/@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUV,*)
(*If[Length@Dimensions@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUV==2,*)
(*Print[" Length@Dimensions@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUV==2 "];*)
(*miniBanner[" what is this???? it is NOT a full array with 3 indexes but a sparse one "];*)
(*meanAllPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUV=(*swapTheXYCoords/@*)Mean@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUV,*)
(*meanAllPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUV={0,0};*)
(*Print[" allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUV is not a full array : ",({ArrayQ[#],SparseArrayQ[#],MatrixQ[#]})&@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUV]]*)
(*];*)
(*(*********************************************************************************************************************)*)
(*(*WavLen*)*)
(*(*********************************************************************************************************************)*)
(*(*simulated*)*)
(**)
(*debugPrint["the list Of WavLen SIM ",Round@theListOfWavLenSim];*)
(*debugPrint["the list Of ThetaC SIM ",nfpm1@theListOfThetaCSim];*)
(*(* 2026-12-16: deltaThetaC is set here and only printed by debugPrint: debugPrint holds its arguments since 2026-12-01, so with the debug flag off the assignment inside it never ran and meanAnisotropicAngleToDistanceMagnification (divided by deltaThetaC) stayed symbolic *)*)
(*deltaThetaC=Round[Abs[Last@theListOfThetaCSim-First@theListOfThetaCSim],0.001];*)
(*debugPrint["deltaThetaC            ",nfpm1[deltaThetaC]];*)
(*(*read-back*)*)
(*theListOfWavLenOut=Sort@First@Transpose@Tally[allPhotonHitsOnTheFS2D[[All,4]]];*)
(*debugPrint["the list Of WavLen OUT ",Round[1000*theListOfWavLenOut]];*)
(**)
(*(**************************************************************************************************)*)
(*(*fits NEW*)*)
(*(**************************************************************************************************)*)
(*miniBanner["all hits in relative coordinates"];*)
(*Print@Graphics[{*)
(*{colorL,PointSize->0.03,Point/@pppL },*)
(*{colorH,PointSize->0.03,Point/@pppH }},*)
(*Epilog->thisGraphicsInset,*)
(*AspectRatio->Automatic,PlotLabel->"hits in relative coordinates : "<>colorLName<>"->L"<>" --- "<>colorHName<>"->H"];*)
(**)
(*miniBanner[" now processing fits, circle/ellipse: H "];*)
(*If[Length@pppH>0,*)
(**)
(*ClearAll[ringCenterFitUVH,ringRadiusFitH,a$H,b$H,c$H, e$H,plotCircleH,plotEllipseH];*)
(*{ringCenterFitUVH,ringRadiusFitH,a$H,b$H,c$H, e$H,plotCircleH,plotEllipseH}=doRingFits[pppH,numAzimuthDirections[allPhotonHitsOnTheFS2DSingleTrackH]];(*FIX 2026-12-17: the number of azimuth directions of the hits goes to doRingFits, which fits an ellipse only with at least 5 of them*)*)
(**)
(*If[Length@plotEllipseH>0,(*TO CHECK*)*)
(*(*debugPrintD["Both plotCircle and plotEllipse (may be indistinguishible in the graph...) -  H"];*)*)
(*Print[" There are hits on H "];*)
(*debugPrintD@Show[plotCircleH,plotEllipseH]*)
(*,*)
(*debugPrintD["Only plotCircle H"];*)
(*debugPrintD@Show[plotCircleH]*)
(*]*)
(*,*)
(*Print[" no hits on H "]*)
(*];*)
(**)
(*miniBanner[" now processing fits, circle/ellipse: L "];*)
(*If[Length@pppL>0,*)
(**)
(*ClearAll[ringCenterFitUVL,ringRadiusFitL,a$L,b$L,c$L, e$L,plotCircleL,plotEllipseL];*)
(*{ringCenterFitUVL,ringRadiusFitL,a$L,b$L,c$L, e$L,plotCircleL,plotEllipseL}=doRingFits[pppL,numAzimuthDirections[allPhotonHitsOnTheFS2DSingleTrackL]];*)
(**)
(*If[Length@plotEllipseL>0,(*TO CHECK*)*)
(*(*debugPrintD["Both plotCircle and plotEllipse (may be indistinguishible in the graph...) -  L"];*)*)
(*Print[" There are hits on L "];*)
(*debugPrintD@Show[plotCircleL,plotEllipseL]*)
(*,*)
(*debugPrintD["Only plotCircle L"];*)
(*debugPrintD@Show[plotCircleL]*)
(*]*)
(*,*)
(*Print[" no hits on L "]*)
(*];*)
(*(**)*)
(*(*********************************************************************************************************************)*)
(*(*handle the special fake source to show the beamline*)*)
(*(*********************************************************************************************************************)*)
(*(**)*)
(*If[srcNum==999(*it goes on low by definition*)*)
(*,*)
(*points=Round[Map[Join[#,{0}]&,allPhotonHitsOnTheFS2DGroupedByTrack[[iCntTrk,All,1]]],0.001];*)
(*Print[" points around the beamline            ",TableForm[nfpm@points,TableAlignments->Right]];*)
(*ringCenterBeamUV=Drop[findRingCenter[points][[1]],-1];(*Drop third coordinate*)*)
(*ringRadiusBeam=findRingCenter[points][[2]];*)
(*Print[" must be {thetaX,thetaY}=={0,0} ==>> redefine trackFootPrintUV"];*)
(*printD[ringCenterBeamUV];*)
(*printD[ringRadiusBeam];*)
(*Continue[]*)
(*(*,*)
(*If[(Norm[ringRadiusFit-ringRadius]>1)||(Norm[ringCenterFitUV-trackFootPrintUV]>1),*)
(*printD[Norm[ringRadiusFit-ringRadius]];*)
(*printD[Norm[ringCenterFitUV-trackFootPrintUV]]*)
(*];*)
(*ringRadius=ringRadiusFit;*)
(*trackFootPrintUV=ringCenterFitUV;*)
(*Print[" using fitted ring "]*)*)
(*];*)
(*(**)*)
(*(*********************************************************************************************************************)*)
(*(*>>>>>>>>>*)*)
(*(*********************************************************************************************************************)*)
(*bigBanner[" Azimuth MUST BE CALIBRATED : THE SORTING OF AZIMUTH ANGLES MIGHT BE WRONG AND NEEDS CHECKING "];*)
(*anisotropicRawDistanceOnTheFSH={};*)
(*anisotropicRawDistanceOnTheFSL={};*)
(*firstLastDistanceOnTheFSH={};*)
(*firstLastDistanceOnTheFSL={};*)
(*allPlotsOneTrackH={};*)
(*allPlotsOneTrackL={};*)
(*allAzimuthAnglesH={};*)
(*allAzimuthAnglesL={};*)
(*plotHitsAtFixedAzimuthH={};*)
(*plotHitsAtFixedAzimuthL={};*)
(*allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthH=GatherBy[allPhotonHitsOnTheFS2DSingleTrackH,#[[3]][[1]][[1]]&];*)
(*allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthH=(*not sure it is enough to sort azimuth here*)Sort[allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthH,#1[[1]][[3]][[1]][[1]]<#2[[1]][[3]][[1]][[1]]&];*)
(*allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH=allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthH[[All,All,1]];*)
(*numPhoInAzimuthDetectedH=Length@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH;*)
(*debugPrint["--->>>allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthH\n",TableForm[allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthH[[All,All,3]],TableAlignments->Right]];*)
(*allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthL=GatherBy[allPhotonHitsOnTheFS2DSingleTrackL,#[[3]][[1]][[1]]&];*)
(*allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthL=(*not sure it is enough to sort azimuth here*)Sort[allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthL,#1[[1]][[3]][[1]][[1]]<#2[[1]][[3]][[1]][[1]]&];*)
(*allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL=allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthL[[All,All,1]];*)
(*numPhoInAzimuthDetectedL=Length@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL;*)
(*debugPrint["--->>>allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthL\n",TableForm[allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthL[[All,All,3]],TableAlignments->Right]];*)
(*printD@Length@allPhotonHitsOnTheFS2DSingleTrack;*)
(*printD@Length@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthH[[All,All,1]];printD@Length@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthL[[All,All,1]];*)
(*If [(Length@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthH[[All,All,1]]>0)&&(Length@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthL[[All,All,1]]>0)*)
(*,*)
(*debugPrint@Graphics[{*)
(*{colorH,Point/@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthH[[All,All,1]]},{colorL,Point/@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthL[[All,All,1]]}*)
(*},*)
(*Epilog->thisGraphicsInset,*)
(*PlotLabel->"one more all hits plot",*)
(*AspectRatio->Automatic*)
(*];*)
(*];*)
(**)
(*(**************************************************************************************************)*)
(*bigBanner[" START processing H "];*)
(*(**************************************************************************************************)*)
(*miniBanner[ "start loop on azimuth H "];*)
(*Do[*)
(*(*NB: super-stupid code duplication for L/H instead of routine....*)*)
(*(*to improve if numPhoInAzimuth is different for different sources in the same track*)*)
(*iCntRealSourceAzimuth=unsortedAziCnt;(*no reshuffle*)*)
(*(*iCntRealSourceAzimuth=associateOrderNumberToAzimuthSector[[unsortedAziCnt]];*)*)
(**)
(*(*ranges*)*)
(*photonHits2DSingleTrackSingleAzimuthUVH=Transpose[allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthH[[iCntRealSourceAzimuth,All,1]]];*)
(*minMaxPhotonHits2DSingleTrackSingleAzimuthUVH=MinMax/@photonHits2DSingleTrackSingleAzimuthUVH;*)
(*meanMinMaxPhotonHits2DSingleTrackSingleAzimuthUVH=Mean/@minMaxPhotonHits2DSingleTrackSingleAzimuthUVH;*)
(*cornersPhotonHits2DSingleTrackSingleAzimuthUVH=*)
(*(*Flatten[Outer[{#1,#2}&,*)
(*MinMax[photonHits2DSingleTrackSingleAzimuthUVH[[1]]]*)
(*,*)
(*MinMax[photonHits2DSingleTrackSingleAzimuthUVH[[2]]]*)
(*],1];*)*)
(*Transpose[{MinMax[photonHits2DSingleTrackSingleAzimuthUVH[[1]]],MinMax[photonHits2DSingleTrackSingleAzimuthUVH[[2]]]}];*)
(*(*Transpose[photonHits2DSingleTrackSingleAzimuthUVH];*)*)
(**)
(*(*group by WavLen*)*)
(*allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthGroupedByWavLenH=GatherBy[allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthH[[iCntRealSourceAzimuth]],#[[4]]&];*)
(*allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthGroupedByWavLenUVH=allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthGroupedByWavLenH[[;;,;;,1]];*)
(*meanAllPhotonHitsOnTheFS2DSingleTrackGroupedByAziGroupedByWavLenUVH=Mean/@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthGroupedByWavLenUVH;*)
(*allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVWavLenH=allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthH[[All,All,{1,4}]];*)
(*(**)*)
(*labelToShowAtPoints=(*to fix*)allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVWavLenH[[iCntRealSourceAzimuth]];(*!@#$% broken if local:to fix*)*)
(*thisAzimuthAngleH=ArcTan[*)
(*First@(Mean@meanAllPhotonHitsOnTheFS2DSingleTrackGroupedByAziGroupedByWavLenUVH-ccH)*)
(*,Last@(Mean@meanAllPhotonHitsOnTheFS2DSingleTrackGroupedByAziGroupedByWavLenUVH-ccH)];*)
(**)
(*(*super debug*)
(*debugPrint[" START azimuth number : ",unsortedAziCnt,"    thisAzimuthAngle: ",*)
(* nfpm3@thisAzimuthAngleH," == ",setDenominator[piIze[thisAzimuthAngleH](*\[Pi]*),numPhoInAzimuth],"\[Pi]    "," == ",piIze[thisAzimuthAngleH],"\[Pi]"];*)
(**)*)
(**)
(*AppendTo[allAzimuthAnglesH,thisAzimuthAngleH];*)
(*(**)*)
(*plotHitsAtFixedAzimuthH=Graphics[{*)
(*labeledPoints,PointSize[Large],*)
(*Green,Point[meanAllPhotonHitsOnTheFS2DSingleTrackGroupedByAziGroupedByWavLenUVH],*)
(*Blue,Point[cornersPhotonHits2DSingleTrackSingleAzimuthUVH],*)
(*Red,Line[cornersToLine[cornersPhotonHits2DSingleTrackSingleAzimuthUVH[[1]],cornersPhotonHits2DSingleTrackSingleAzimuthUVH[[2]]]],*)
(*colorH,Thick,Dotted,Line[{First@Transpose@photonHits2DSingleTrackSingleAzimuthUVH,Last@Transpose@photonHits2DSingleTrackSingleAzimuthUVH}],*)
(*Opacity[0.3,Yellow], Rectangle[cornersPhotonHits2DSingleTrackSingleAzimuthUVH[[1]],cornersPhotonHits2DSingleTrackSingleAzimuthUVH[[2]]]*)
(*},*)
(*PlotRange->{*)
(*{meanMinMaxPhotonHits2DSingleTrackSingleAzimuthUVH[[1]]-deltaRangeInMmForGraphAtFixedAzimuth/2,meanMinMaxPhotonHits2DSingleTrackSingleAzimuthUVH[[1]]+deltaRangeInMmForGraphAtFixedAzimuth/2},{meanMinMaxPhotonHits2DSingleTrackSingleAzimuthUVH[[2]]-deltaRangeInMmForGraphAtFixedAzimuth/2,meanMinMaxPhotonHits2DSingleTrackSingleAzimuthUVH[[2]]+deltaRangeInMmForGraphAtFixedAzimuth/2}*)
(*},*)
(*AspectRatio->Automatic,ImageSize->Medium,AxesOrigin->{*)
(*meanMinMaxPhotonHits2DSingleTrackSingleAzimuthUVH[[1]]-deltaRangeInMmForGraphAtFixedAzimuth/2,meanMinMaxPhotonHits2DSingleTrackSingleAzimuthUVH[[2]]-deltaRangeInMmForGraphAtFixedAzimuth/2},*)
(*AxesLabel->{"mm",Rotate["mm",90Degree]},*)
(*LabelStyle->Directive[Background->White,FontFamily->"Helvetica",Bold,12],*)
(*(*Ticks->ticks2,*)*)
(*Ticks->Automatic,GridLines->grids,PlotLabel->"H - "<>*)
(*"\!\(\*SubscriptBox[\(\[Theta]\), \(Y\)]\) = "<>ToString[thetaY]<>" mrad"<>" - "<>"\!\(\*SubscriptBox[\(\[Theta]\), \(X\(\\\ \)\)]\) = \[PlusMinus] "<>ToString[thetaX]<>" mrad"<>"\n"<>*)
(*"\[Phi] = "<>ToString[iCntRealSourceAzimuth]<>" of "<>ToString[numPhoInAzimuthDetectedH]<>" - "<>*)
(*ToString[nfpm2[thisAzimuthAngleH/Pi]]<>" \[Pi]"(*<>ToString[Rationalize@Round[thisAzimuthAngle/Pi,0.1]]<>"\[Pi]"*)*)
(*,*)
(*Epilog->Circle[ringCenterFitUVH,ringRadiusFitH]*)
(*];*)
(*If[Length@plotEllipseH>0,(*TO CHECK*)*)
(*(*Print["Both plotCircle and plotEllipse (may be indistinguishible in the graph...) -  H"];*)*)
(*plottH=Show[plotHitsAtFixedAzimuthH,plotCircleH,plotEllipseH]*)
(*,*)
(*(*Print["Only plotCircle H"];*)*)
(*plottH=Show[plotHitsAtFixedAzimuthH,plotCircleH]*)
(*];*)
(*(*debugPrint[Show[plottH]];*)(*single azimuth plot*)*)
(*AppendTo[anisotropicRawDistanceOnTheFSH,Norm[*)
(*(*assume first-last are the extreme points*)*)
(*First@meanAllPhotonHitsOnTheFS2DSingleTrackGroupedByAziGroupedByWavLenUVH-Last@meanAllPhotonHitsOnTheFS2DSingleTrackGroupedByAziGroupedByWavLenUVH*)
(*]];*)
(*AppendTo[firstLastDistanceOnTheFSH,Norm[*)
(*First@Transpose@photonHits2DSingleTrackSingleAzimuthUVH-Last@Transpose@photonHits2DSingleTrackSingleAzimuthUVH]];AppendTo[allPlotsOneTrackH,plottH];*)
(*(**************************************************************************************************)*)
(*,{unsortedAziCnt,1,Min[numPhoInAzimuth,numPhoInAzimuthDetectedH]}(*end loop on azimuth*)*)
(*(**************************************************************************************************)*)
(*];*)
(**)
(**)
(*debugPrintD@numPhoInAzimuthDetectedH;*)
(*debugPrintD@Length@pppH;*)
(**)
(*focalLengthNominalH=radiusPriMirH/2;*)
(*focalLengthEffectiveH="n/a";*)
(*focusingErrorAngleRingH=ConstantArray["n/a",(*numPhoInAzimuth*)Length@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH];*)
(*meanFocusingErrorAngleRingH="n/a";*)
(*allAzimuthAnglesHSorted={};*)
(*deltaH={};*)
(*numPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH="n/a";*)
(*anisotropicAngleToDistanceMagnificationH={};*)
(*sigma2DH={};*)
(*fullDistanceMatrixH={};*)
(*maxDist2DH="n/a";*)
(*maxSigma2DH="n/a";*)
(*meanSigma2DH="n/a";*)
(*medianSigma2DH="n/a";*)
(*effectivePSFAngleH={};*)
(*maxEffectivePSFAngleH="n/a";*)
(*meanEffectivePSFAngleH="n/a";*)
(*medianEffectivePSFAngleH="n/a";*)
(**)
(*oneMmToMradH="n/a";*)
(*oneMradToMmH="n/a";*)
(*meanXYH={};*)
(*psfVariXYH={};*)
(*psfVariH={};*)
(*psfStDvH={};*)
(*psfStDvXYH={};*)
(**)
(*(* post-azi-loop same track >>>>>>>>>>>>>*)*)
(*If[Length@pppH>0,*)
(**)
(*If[doEvalOpticsPerformance$debug,*)
(*If[Length@allAzimuthAnglesH>0,*)
(*debugPrint@Row[{*)
(*Graphics[{PointSize[0.03],Point@Transpose@{Cos[allAzimuthAnglesH],Sin[allAzimuthAnglesH]}},ImageSize->Large,PlotRange->{{-1.1,+1.1},{-1.1,+1.1}},AspectRatio->Automatic,Epilog->thisGraphicsInset]*)
(*,*)
(*ListPlot[allAzimuthAnglesH,Epilog->thisGraphicsInset,ImageSize->Large]*)
(*},ImageSize->Full];*)
(*];*)
(*];*)
(*allAzimuthAnglesHSorted=Sort@allAzimuthAnglesH;*)
(*debugPrint["{allAzimuthAnglesH,allAzimuthAnglesHSorted}   ",TableForm@Transpose@nfpm2@{allAzimuthAnglesH,allAzimuthAnglesHSorted}];printD@Median@Differences@allAzimuthAnglesHSorted;deltaH:=(allAzimuthAnglesHSorted)/(2Pi/numPhoInAzimuth);*)
(*Block[{},line=Fit[deltaH,{1,s},s]];*)
(**)
(*If[doEvalOpticsPerformance$debug,*)
(*Print@Show[ListPlot[deltaH,Epilog->thisGraphicsInset,PlotStyle->Red],Plot[{line},{s,0,numPhoInAzimuth}]];*)
(*];*)
(*(**)*)
(*miniBanner[" Full Summary for Single Track All Azimuth "];*)
(*miniBanner[" optics-PDA relationships "];*)
(*numPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH=Length/@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH;*)
(*(**)*)
(*anisotropicAngleToDistanceMagnificationH=anisotropicRawDistanceOnTheFSH/deltaThetaC;*)
(*(*sigma2D*)*)
(*If[Min[numPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH]>1(*conservative.... some might be saved*)*)
(*,*)
(*sigma2DH=Sqrt[Total/@(Variance/@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH)]*)
(*,*)
(*Print["Not enough data for variance (if any azimuth has too few... conservative to fix): sigma2D-->> 0 "];*)
(*sigma2DH=ConstantArray[0,numPhoInAzimuthDetectedH]*)
(*];*)
(*(**)*)
(*(*fullDistanceMatrix*)*)
(*fullDistanceMatrixH=DistanceMatrix/@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH;*)
(*maxDist2DH=Max/@fullDistanceMatrixH;*)
(*(**)*)
(*focalLengthEffectiveH=ringRadiusFitH/Tan[Median[theListOfThetaCSim/1000]];        (* APPROX: 1000*ringRadiusFitH/Median@theListOfThetaCSim;*)*)
(*focalLengthNominalMeterH=focalLengthNominalH/1000;*)
(*oneMmToMradH=1000/focalLengthEffectiveH;*)
(*oneMradToMmH=focalLengthEffectiveH/1000;*)
(*(**)*)
(*printD@nf2@sigma2DH;*)
(*maxSigma2DH=Max[sigma2DH];*)
(*meanSigma2DH=Mean[sigma2DH];*)
(*medianSigma2DH=Median[sigma2DH];*)
(*(**)*)
(*effectivePSFAngleH=1000*sigma2DH/focalLengthEffectiveH;*)
(*maxEffectivePSFAngleH=1000*maxSigma2DH/focalLengthEffectiveH;*)
(*meanEffectivePSFAngleH=1000*meanSigma2DH/focalLengthEffectiveH;*)
(*medianEffectivePSFAngleH=1000*medianSigma2DH/focalLengthEffectiveH;*)
(*(**)*)
(*miniBanner[" !@#$% USING SMALL ANGLE/FSDISTANCE APPROX for FOCUSING ERROR - to be checked/improved "];*)
(**)
(*Do[*)
(*If[(*in this case you have collected all photons, including first and last*)*)
(*(*numPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH[[i]]==numPhoAlongTrack*)*)
(*(*2026-12-18, docs/OPTICA_USAGE_REVIEW.md A2 (TODO 31, point 2): in a chr run this is never true, so the focusing error is not computed (it becomes -1, and no values in the run summary). The chr source gives all the wavelengths of a track the same SourceID (CherenkovPhotonsXYTrack with id0 = 0), so each azimuth group holds numPhoAlongTrack x (number of wavelengths) hits. Gun runs (one wavelength per track) are not affected. Left as is until the chr source is reviewed.*)*)
(*1<numPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH[[i]]<=numPhoAlongTrack*)
(*,*)
(*(*SMALL ANGLE/FSDISTANCE APPROX, SHOULD BE OK*) (*RESCALE*)*)
(*focusingErrorAngleRingH[[i]]=*)
(*focErrCoeff[numPhoAlongTrack,numPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH[[i]]]*(1000/focalLengthEffectiveH)**)
(*(Norm[First@#-Last@#]&/@(Map[Norm[#-ringCenterFitUVH]&,allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH,{2}])/Sqrt[12])[[i]]*)
(*]*)
(*,{i,1,(*numPhoInAzimuth*)Length@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH}*)
(*];*)
(*meanFocusingErrorAngleRingH=Mean[Select[focusingErrorAngleRingH,NumericQ]];*)
(*meanAnisotropicAngleToDistanceMagnificationH=Mean@anisotropicAngleToDistanceMagnificationH;*)
(*debugPrintD@numPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH;*)
(*debugPrintD@focusingErrorAngleRingH;*)
(*(**)*)
(*If[doEvalOpticsPerformance$debug,*)
(*Print[plot=Multicolumn[Map[Show[#,ImageSize->250]&,allPlotsOneTrackH],4,Appearance->"Horizontal",Spacings->{2,5}]];*)
(*exportGraphicsToPDF[plot,"plotAll-fixedAzimuth-H"<>"pltAziAllTrk-"<>*)
(*"TX"<>ToString[PaddedForm[thetaY,4,NumberPadding->{"0","0"}]]<>*)
(*"TY"<>ToString[PaddedForm[thetaX,4,NumberPadding->{"0","0"}]]*)
(*,"-optics-",*)
(*tagString,True,$dirOut];*)
(*];*)
(**)
(**)
(*plotFocusingResultsH=ListLogPlot[{Transpose@{allAzimuthAnglesH,focusingErrorAngleRingH},Transpose@{allAzimuthAnglesH,sigma2DH}},*)
(*PlotRange->{{-Pi,+Pi},{0.01,maxOrdinateRangeForErrorPlots}},*)
(*FrameTicks->{{Automatic,All},  {  Table[k,{k,-Pi,+Pi,Pi/6}]  ,None  } },*)
(*AxesLabel->{" azimuth ","(mm|mrad)"},*)
(*PlotMarkers->{{"*",40},{"x",20}},*)
(*PlotStyle->{Green,Cyan},(*different colors*)*)
(*Epilog->thisGraphicsInset,*)
(*PlotLabel->" sigma2D (mm/Cyan) and focusing error (mrad/Green) "*)
(*];*)
(*If[doEvalOpticsPerformance$debug,*)
(*debugPrint@Show[plotFocusingResultsH];*)
(*exportGraphicsToPDF[plotFocusingResultsH,"plot-fixedAzimuth-H"<>"focErrAziTrk-"<>*)
(*"TX"<>ToString[PaddedForm[thetaY,4,NumberPadding->{"0","0"}]]<>*)
(*"TY"<>ToString[PaddedForm[thetaX,4,NumberPadding->{"0","0"}]]*)
(*,"-optics-",*)
(*tagString,True,$dirOut];*)
(*];*)
(*(**)*)
(*Print[" trackId                                                                = ",trackId];Print[" theta_Y (REAL vertical)>0 (mrad)                                       = ",thetaY];Print[" theta_X +/-(REAL horizontal) (mrad)                                    = ",thetaX];Print[" average ring center (mm)                                               = ",nf[ringCenterFitUVH,8,2]];Print[" average ring radius (mm)                                               = ",nf[ringRadiusFitH,8,2]];*)
(*Print[" the list Of WavLen SIM (nm)                                            = ",nf[theListOfWavLenSim,8,0]];Print[" the list Of ThetaC SIM (rad)                                           = ",nf[theListOfThetaCSim,8,1]];Print[" focal Length Nominal (mm)                                              = ",nf[focalLengthNominalH,8,1,13]];Print[" focal Length Effective (mm)                                            = ",nf[focalLengthEffectiveH,8,1,13]];*)
(*(*properties at azimuth*)*)
(*Print[" all azimuth angles                                                     = ",nf[allAzimuthAnglesH,8,2]];*)
(*Print[" number of hits at azimuth                                              = ",numPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH];*)
(*(*distances*)*)
(*Print[" max point-to-point distance on the FS (mm)                             = ",nf[maxDist2DH,8,2]];Print[" spread on the FS (sigma2D) (mm)                                        = ",nf[sigma2DH,8,2]];Print[" max spread on the FS (sigma2D) (mm)                                    = ",nf[maxSigma2DH,8,2]];Print[" mean spread on the FS (sigma2D) (mm)                                   = ",nf[meanSigma2DH,8,2]];Print[" median spread on the FS (sigma2D) (mm)                                 = ",nf[medianSigma2DH,8,2]];(*Print[" approx median spread on the FS (sigma2D) radialized (mm)               = ",nf[medianSigma2DH/Sqrt[2],8,2]];*)Print[" first-last distance on the FS - use with care (mm)                     = ",nf[firstLastDistanceOnTheFSH,8,2]];Print[" anisotropic raw distance on the FS (mm)                                = ",nf[anisotropicRawDistanceOnTheFSH,8,2]];*)
(*(*angles*)*)
(*Print[" effect. PSF angle sigma2D/fEff (mrad) for sensible distribution        = ",nf[effectivePSFAngleH,8,2]];Print[" max effect. PSF angle sigma2D/fEff (mrad)for sensible distribution     = ",nf[maxEffectivePSFAngleH,8,2]];Print[" mean effect. PSF angle sigma2D/fEff (mrad) for sensible distribution   = ",nf[meanEffectivePSFAngleH,8,2]];Print[" median effect. PSF angle sigma2D/fEff (mrad) for sensible distribution = ",nf[medianEffectivePSFAngleH,8,2]];(*Print[" approx median effect. PSF angle sigma2D/fEff radialized (mrad)         = ",nf[medianEffectivePSFAngleH/Sqrt[2],8,2]];*)Print[" focusing error angle rectangular-sqrt(12)-ized RADIAL (mrad)           = ",nf[focusingErrorAngleRingH,8,2]];*)
(*Print[" mean focusing error angle rectangular-sqrt(12)-ized RADIAL (mrad)      = ",nf[meanFocusingErrorAngleRingH,8,2]];*)
(*(*distance to angle*)*)
(*Print[" anisotropic Angle To Distance Magnification (mm/mrad)                   = ",nf[anisotropicAngleToDistanceMagnificationH,8,2]];Print[" mean anisotropicAngleToDistanceMagnification                            = ",nf[meanAnisotropicAngleToDistanceMagnificationH,8,2]];Print[" mm -->> mrad <<==>> 1 mm in mrad // oneMmToMrad <-> f_eff (m)          = ",nf[oneMmToMradH,8,2]];Print[" mrad -->> mm <<==>> 1 mrad in mm // oneMradToMm <-> f_eff (m)          = ",nf[oneMradToMmH,8,2]];*)
(*(**)*)
(**)
(*(**)*)
(*miniBanner[" SUMMARY REPORT "];*)
(*printD[numPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH];*)
(*(*debugPrintD[allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH];*)*)
(*printD[Dimensions@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH];*)
(*(*here we redo some calculations for cross-check*)*)
(*meanXYH=Round[#,0.1]&[Mean/@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH];*)
(*(*If[Min[numPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH]>1,*)
(*psfVariXYH=Round[#,0.1]&[Variance/@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH];*)
(*psfVariH=Round[#,0.1]&[Total/@Variance/@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH];*)
(*psfStDvH=Round[#,0.1]&[Sqrt[Total/@Variance/@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH]];*)
(*psfStDvXYH=Round[#,0.1]&[StandardDeviation/@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH],*)
(*Print["Not enough data for variance : {psfVariXY,psfVari,psfStDv,psfStDvXY}-->> "n/a" "];*)
(*psfVariXYH=ConstantArray["n/a",numPhoInAzimuthDetectedH];*)
(*psfVariH=ConstantArray["n/a",numPhoInAzimuthDetectedH];*)
(*psfStDvH=ConstantArray["n/a",numPhoInAzimuthDetectedH];*)
(*psfStDvXYH=ConstantArray["n/a",numPhoInAzimuthDetectedH]*)
(*];*)*)
(**)
(*psfVariXYH=If[moreThanOneElementGroupQ[#],Round[Variance[#],0.1],"n/a"]&/@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH;psfVariH=If[moreThanOneElementGroupQ[#],Round[Total[Variance[#]],0.1],"n/a"]&/@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH;psfStDvH=If[moreThanOneElementGroupQ[#],Round[Sqrt[Total[Variance[#]]],0.1],"n/a"]&/@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH;psfStDvXYH=If[moreThanOneElementGroupQ[#],Round[StandardDeviation[#],0.1],"n/a"]&/@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH;*)
(**)
(*Print[{"meanXY","psfVariXY","psfVari","psfStDv","psfStDvXY"}];*)
(*debugPrint@TableForm[Transpose[nf2@{meanXYH,psfVariXYH,psfVariH,psfStDvH,psfStDvXYH}],TableAlignments->Center];*)
(*,*)
(*Print["No detected photons in H"];*)
(*];*)
(**)
(*(*!@#$% to fix*)*)
(*AppendTo[allResults0,trackResultsH];*)
(*(*debugPrintD@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH;*)*)
(*miniBanner[" END processing H "];*)
(**)
(*(**************************************************************************************************)*)
(*bigBanner[" START processing L "];*)
(*(**************************************************************************************************)*)
(*miniBanner[ "start loop on azimuth L "];*)
(*Do[*)
(*(*NB: super-stupid code duplication for L/H instead of routine....*)*)
(**)
(*(*to improve if numPhoInAzimuth is different for different sources in the same track*)*)
(*iCntRealSourceAzimuth=unsortedAziCnt;(*no reshuffle*)*)
(*(*iCntRealSourceAzimuth=associateOrderNumberToAzimuthSector[[unsortedAziCnt]];*)*)
(**)
(*(*ranges*)*)
(*photonHits2DSingleTrackSingleAzimuthUVL=Transpose[allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthL[[iCntRealSourceAzimuth,All,1]]];*)
(*minMaxPhotonHits2DSingleTrackSingleAzimuthUVL=MinMax/@photonHits2DSingleTrackSingleAzimuthUVL;*)
(*meanMinMaxPhotonHits2DSingleTrackSingleAzimuthUVL=Mean/@minMaxPhotonHits2DSingleTrackSingleAzimuthUVL;*)
(*cornersPhotonHits2DSingleTrackSingleAzimuthUVL=*)
(*(*Flatten[Outer[{#1,#2}&,*)
(*MinMax[photonHits2DSingleTrackSingleAzimuthUVL[[1]]]*)
(*,*)
(*MinMax[photonHits2DSingleTrackSingleAzimuthUVL[[2]]]*)
(*],1];*)*)
(*Transpose[{MinMax[photonHits2DSingleTrackSingleAzimuthUVL[[1]]],MinMax[photonHits2DSingleTrackSingleAzimuthUVL[[2]]]}];*)
(**)
(**)
(*(*group by WavLen*)*)
(*allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthGroupedByWavLenL=GatherBy[allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthL[[iCntRealSourceAzimuth]],#[[4]]&];*)
(*allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthGroupedByWavLenUVL=allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthGroupedByWavLenL[[;;,;;,1]];*)
(*meanAllPhotonHitsOnTheFS2DSingleTrackGroupedByAziGroupedByWavLenUVL=Mean/@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthGroupedByWavLenUVL;*)
(*allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVWavLenL=allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthL[[All,All,{1,4}]];*)
(*(**)*)
(*labelToShowAtPoints=(*to fix*)allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVWavLenL[[iCntRealSourceAzimuth]];(*!@#$% broken if local:to fix*)*)
(*thisAzimuthAngleL=ArcTan[*)
(*First@(Mean@meanAllPhotonHitsOnTheFS2DSingleTrackGroupedByAziGroupedByWavLenUVL-ccL)*)
(*,Last@(Mean@meanAllPhotonHitsOnTheFS2DSingleTrackGroupedByAziGroupedByWavLenUVL-ccL)];*)
(**)
(*(*super debug*)
(*debugPrint[" START azimuth number : ",unsortedAziCnt,"    thisAzimuthAngle: ",*)
(* nfpm3@thisAzimuthAngleL," == ",setDenominator[piIze[thisAzimuthAngleL](*\[Pi]*),numPhoInAzimuth],"\[Pi]    "," == ",piIze[thisAzimuthAngleL],"\[Pi]"];*)
(**)*)
(**)
(**)
(**)
(*AppendTo[allAzimuthAnglesL,thisAzimuthAngleL];*)
(*(**)*)
(*plotHitsAtFixedAzimuthL=Graphics[{*)
(*labeledPoints,PointSize[Large],*)
(*Green,Point[meanAllPhotonHitsOnTheFS2DSingleTrackGroupedByAziGroupedByWavLenUVL],*)
(*Blue,Point[cornersPhotonHits2DSingleTrackSingleAzimuthUVL],*)
(*Red,Line[cornersToLine[cornersPhotonHits2DSingleTrackSingleAzimuthUVL[[1]],cornersPhotonHits2DSingleTrackSingleAzimuthUVL[[2]]]],*)
(*colorL,Thick,Dotted,Line[{First@Transpose@photonHits2DSingleTrackSingleAzimuthUVL,Last@Transpose@photonHits2DSingleTrackSingleAzimuthUVL}],*)
(*Opacity[0.3,Yellow], Rectangle[cornersPhotonHits2DSingleTrackSingleAzimuthUVL[[1]],cornersPhotonHits2DSingleTrackSingleAzimuthUVL[[2]]]*)
(*},*)
(*PlotRange->{*)
(*{meanMinMaxPhotonHits2DSingleTrackSingleAzimuthUVL[[1]]-deltaRangeInMmForGraphAtFixedAzimuth/2,meanMinMaxPhotonHits2DSingleTrackSingleAzimuthUVL[[1]]+deltaRangeInMmForGraphAtFixedAzimuth/2},{meanMinMaxPhotonHits2DSingleTrackSingleAzimuthUVL[[2]]-deltaRangeInMmForGraphAtFixedAzimuth/2,meanMinMaxPhotonHits2DSingleTrackSingleAzimuthUVL[[2]]+deltaRangeInMmForGraphAtFixedAzimuth/2}*)
(*},*)
(*AspectRatio->Automatic,ImageSize->Medium,AxesOrigin->{*)
(*meanMinMaxPhotonHits2DSingleTrackSingleAzimuthUVL[[1]]-deltaRangeInMmForGraphAtFixedAzimuth/2,meanMinMaxPhotonHits2DSingleTrackSingleAzimuthUVL[[2]]-deltaRangeInMmForGraphAtFixedAzimuth/2},*)
(*AxesLabel->{"mm",Rotate["mm",90Degree]},*)
(*LabelStyle->Directive[Background->White,FontFamily->"Helvetica",Bold,12],*)
(*(*Ticks->ticks2,*)*)
(*Ticks->Automatic,GridLines->grids,PlotLabel->"L - "<>*)
(*   "\!\(\*SubscriptBox[\(\[Theta]\), \(Y\)]\) = "<>ToString[thetaY]<>" mrad"<>" - "<>"\!\(\*SubscriptBox[\(\[Theta]\), \(X\(\\\ \)\)]\) = \[PlusMinus] "<>ToString[thetaX]<>" mrad"<>"\n"<>*)
(*"\[Phi] = "<>ToString[iCntRealSourceAzimuth]<>" of "<>ToString[numPhoInAzimuthDetectedL]<>" - "<>*)
(*ToString[nfpm2[thisAzimuthAngleL/Pi]]<>" \[Pi]"(*<>ToString[Rationalize@Round[thisAzimuthAngle/Pi,0.1]]<>"\[Pi]"*)*)
(*,*)
(*Epilog->Circle[ringCenterFitUVL,ringRadiusFitL]*)
(*];*)
(*If[Length@plotEllipseL>0,(*TO CHECK*)*)
(*(*Print["Both plotCircle and plotEllipse (may be indistinguishible in the graph...) -  L"];*)*)
(*plottL=Show[plotHitsAtFixedAzimuthL,plotCircleL,plotEllipseL]*)
(*,*)
(*(*Print["Only plotCircle L"];*)*)
(*plottL=Show[plotHitsAtFixedAzimuthL,plotCircleL]*)
(*];*)
(*(*debugPrint[Show[plottL]];*)(*single azimuth plot*)*)
(*AppendTo[anisotropicRawDistanceOnTheFSL,Norm[*)
(*(*assume first-last are the extreme points*)*)
(*First@meanAllPhotonHitsOnTheFS2DSingleTrackGroupedByAziGroupedByWavLenUVL-Last@meanAllPhotonHitsOnTheFS2DSingleTrackGroupedByAziGroupedByWavLenUVL*)
(*]];*)
(*AppendTo[firstLastDistanceOnTheFSL,Norm[*)
(*First@Transpose@photonHits2DSingleTrackSingleAzimuthUVL-Last@Transpose@photonHits2DSingleTrackSingleAzimuthUVL]];AppendTo[allPlotsOneTrackL,plottL];*)
(*(**************************************************************************************************)*)
(*,{unsortedAziCnt,1,Min[numPhoInAzimuth,numPhoInAzimuthDetectedL]}(*end loop on azimuth*)*)
(*(**************************************************************************************************)*)
(*];*)
(**)
(**)
(*debugPrintD@numPhoInAzimuthDetectedL;*)
(*debugPrintD@Length@pppL;*)
(*focalLengthNominalL=radiusPriMirL/2;*)
(*focalLengthEffectiveL="n/a";*)
(*focusingErrorAngleRingL=ConstantArray["n/a",(*numPhoInAzimuth*)Length@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL];*)
(*meanFocusingErrorAngleRingL="n/a";*)
(*allAzimuthAnglesLSorted={};*)
(*deltaL={};*)
(*numPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL="n/a";*)
(*anisotropicAngleToDistanceMagnificationL={};*)
(*sigma2DL={};*)
(*fullDistanceMatrixL={};*)
(*maxDist2DL="n/a";*)
(*maxSigma2DL="n/a";*)
(*meanSigma2DL="n/a";*)
(*medianSigma2DL="n/a";*)
(*effectivePSFAngleL={};*)
(*maxEffectivePSFAngleL="n/a";*)
(*meanEffectivePSFAngleL="n/a";*)
(*medianEffectivePSFAngleL="n/a";*)
(**)
(*oneMmToMradL="n/a";*)
(*oneMradToMmL="n/a";*)
(*meanXYL={};*)
(*psfVariXYL={};*)
(*psfVariL={};*)
(*psfStDvL={};*)
(*psfStDvXYL={};*)
(**)
(**)
(*(* post-azi-loop same track >>>>>>>>>>>>>*)*)
(*If[Length@pppL>0,*)
(**)
(*If[doEvalOpticsPerformance$debug,*)
(*If[Length@allAzimuthAnglesL>0,*)
(*debugPrint@Row[{*)
(*Graphics[{PointSize[0.03],Point@Transpose@{Cos[allAzimuthAnglesL],Sin[allAzimuthAnglesL]}},ImageSize->Large,PlotRange->{{-1.1,+1.1},{-1.1,+1.1}},AspectRatio->Automatic,Epilog->thisGraphicsInset]*)
(*,*)
(*ListPlot[allAzimuthAnglesL,Epilog->thisGraphicsInset,ImageSize->Large]*)
(*},ImageSize->Full];*)
(*];*)
(**)
(*];*)
(**)
(*allAzimuthAnglesLSorted=Sort@allAzimuthAnglesL;*)
(*debugPrint["{allAzimuthAnglesL,allAzimuthAnglesLSorted}   ",TableForm@Transpose@nfpm2@{allAzimuthAnglesL,allAzimuthAnglesLSorted}];printD@Median@Differences@allAzimuthAnglesLSorted;deltaL:=(allAzimuthAnglesLSorted)/(2Pi/numPhoInAzimuth);*)
(*Block[{},line=Fit[deltaL,{1,s},s]];*)
(*debugPrint@Show[ListPlot[deltaL,Epilog->thisGraphicsInset,PlotStyle->Red],Plot[{line},{s,0,numPhoInAzimuth}]];*)
(*(**)*)
(*miniBanner[" Full Summary for Single Track All Azimuth "];*)
(*miniBanner[" optics-PDA relationships "];*)
(*(**)*)
(*numPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL=Length/@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL;*)
(*anisotropicAngleToDistanceMagnificationL=anisotropicRawDistanceOnTheFSL/deltaThetaC;*)
(*(*sigma2D*)*)
(*If[Min[numPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL]>1(*conservative.... some might be saved*)*)
(*,*)
(*sigma2DL=Sqrt[Total/@(Variance/@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL)]*)
(*,*)
(*Print["Not enough data for variance (if any azimuth has too few... conservative to fix): sigma2D-->> 0 "];*)
(*sigma2DL=ConstantArray[0,numPhoInAzimuthDetectedL]*)
(*];*)
(*(**)*)
(*(*fullDistanceMatrix*)*)
(*fullDistanceMatrixL=DistanceMatrix/@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL;*)
(*maxDist2DL=Max/@fullDistanceMatrixL;*)
(*(**)*)
(*focalLengthEffectiveL=ringRadiusFitL/Tan[Median[theListOfThetaCSim/1000]];        (* APPROX: 1000*ringRadiusFitL/Median@theListOfThetaCSim;*)*)
(*focalLengthNominalMeterL=focalLengthNominalL/1000;*)
(*oneMmToMradL=1000/focalLengthEffectiveL;*)
(*oneMradToMmL=focalLengthEffectiveL/1000;*)
(*(**)*)
(*printD@nf2@sigma2DL;*)
(*maxSigma2DL=Max[sigma2DL];*)
(*meanSigma2DL=Mean[sigma2DL];*)
(*medianSigma2DL=Median[sigma2DL];*)
(*(**)*)
(*effectivePSFAngleL=1000*sigma2DL/focalLengthEffectiveL;*)
(*maxEffectivePSFAngleL=1000*maxSigma2DL/focalLengthEffectiveL;*)
(*meanEffectivePSFAngleL=1000*meanSigma2DL/focalLengthEffectiveL;*)
(*medianEffectivePSFAngleL=1000*medianSigma2DL/focalLengthEffectiveL;*)
(*(**)*)
(*miniBanner[" !@#$% USING SMALL ANGLE/FSDISTANCE APPROX for FOCUSING ERROR - to be checked/improved "];*)
(**)
(*Do[*)
(*If[(*in this case you have collected all photons, including first and last*)*)
(*(*numPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL[[i]]==numPhoAlongTrack*)*)
(*(*2026-12-18, docs/OPTICA_USAGE_REVIEW.md A2 (TODO 31, point 2): in a chr run this is never true, so the focusing error is not computed (it becomes -1, and no values in the run summary). The chr source gives all the wavelengths of a track the same SourceID (CherenkovPhotonsXYTrack with id0 = 0), so each azimuth group holds numPhoAlongTrack x (number of wavelengths) hits. Gun runs (one wavelength per track) are not affected. Left as is until the chr source is reviewed.*)*)
(*1<numPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL[[i]]<=numPhoAlongTrack*)
(*,*)
(*(*SMALL ANGLE/FSDISTANCE APPROX, SHOULD BE OK*) (*RESCALE*)*)
(*focusingErrorAngleRingL[[i]]=*)
(*focErrCoeff[numPhoAlongTrack,numPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL[[i]]]*(1000/focalLengthEffectiveL)**)
(*(Norm[First@#-Last@#]&/@(Map[Norm[#-ringCenterFitUVL]&,allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL,{2}])/Sqrt[12])[[i]]*)
(*]*)
(*,{i,1,(*numPhoInAzimuth*)Length@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL}*)
(*];*)
(*meanFocusingErrorAngleRingL=Mean[Select[focusingErrorAngleRingL,NumericQ]];*)
(*meanAnisotropicAngleToDistanceMagnificationL=Mean@anisotropicAngleToDistanceMagnificationL;*)
(*debugPrintD@numPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL;*)
(*debugPrintD@focusingErrorAngleRingL;*)
(*(**)*)
(*If[doEvalOpticsPerformance$debug,*)
(*Print[plot=Multicolumn[Map[Show[#,ImageSize->250]&,allPlotsOneTrackL],4,Appearance->"Horizontal",Spacings->{2,5}]];*)
(*exportGraphicsToPDF[plot,"plotAll-fixedAzimuth-L"<>"pltAziAllTrk-"<>*)
(*"TX"<>ToString[PaddedForm[thetaY,4,NumberPadding->{"0","0"}]]<>*)
(*"TY"<>ToString[PaddedForm[thetaX,4,NumberPadding->{"0","0"}]]*)
(*,"-optics-",*)
(*tagString,True,$dirOut];*)
(*];*)
(**)
(*plotFocusingResultsL=ListLogPlot[{Transpose@{allAzimuthAnglesL,focusingErrorAngleRingL},Transpose@{allAzimuthAnglesL,sigma2DL}},*)
(*PlotRange->{{-Pi,+Pi},{0.01,maxOrdinateRangeForErrorPlots}},*)
(*FrameTicks->{{Automatic,All},  {  Table[k,{k,-Pi,+Pi,Pi/6}]  ,None  } },*)
(*AxesLabel->{" azimuth ","(mm|mrad)"},*)
(*PlotMarkers->{{"*",40},{"x",20}},*)
(*PlotStyle->{Green,Cyan},(*different colors*)*)
(*Epilog->thisGraphicsInset,*)
(*PlotLabel->" sigma2D (mm/Cyan) and focusing error (mrad/Green) "*)
(*];*)
(*If[doEvalOpticsPerformance$debug,*)
(*Print@Show[plotFocusingResultsL];*)
(*exportGraphicsToPDF[plotFocusingResultsL,"plot-fixedAzimuth-L"<>"focErrAziTrk-"<>*)
(*"TX"<>ToString[PaddedForm[thetaY,4,NumberPadding->{"0","0"}]]<>*)
(*"TY"<>ToString[PaddedForm[thetaX,4,NumberPadding->{"0","0"}]]*)
(*,"-optics-",*)
(*tagString,True,$dirOut];*)
(*];*)
(*(**)*)
(*Print[" trackId                                                                = ",trackId];Print[" theta_Y (REAL vertical)>0 (mrad)                                       = ",thetaY];Print[" theta_X +/-(REAL horizontal) (mrad)                                    = ",thetaX];Print[" average ring center (mm)                                               = ",nf[ringCenterFitUVL,8,2]];Print[" average ring radius (mm)                                               = ",nf[ringRadiusFitL,8,2]];*)
(*Print[" the list Of WavLen SIM (nm)                                            = ",nf[theListOfWavLenSim,8,0]];Print[" the list Of ThetaC SIM (rad)                                           = ",nf[theListOfThetaCSim,8,1]];Print[" focal Length Nominal (mm)                                              = ",nf[focalLengthNominalL,8,1,13]];Print[" focal Length Effective (mm)                                            = ",nf[focalLengthEffectiveL,8,1,13]];*)
(*(*properties at azimuth*)*)
(*Print[" all azimuth angles                                                     = ",nf[allAzimuthAnglesL,8,2]];*)
(*Print[" number of hits at azimuth                                              = ",numPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL];*)
(*(*distances*)*)
(*Print[" max point-to-point distance on the FS (mm)                             = ",nf[maxDist2DL,8,2]];Print[" spread on the FS (sigma2D) (mm)                                        = ",nf[sigma2DL,8,2]];Print[" max spread on the FS (sigma2D) (mm)                                    = ",nf[maxSigma2DL,8,2]];Print[" mean spread on the FS (sigma2D) (mm)                                   = ",nf[meanSigma2DL,8,2]];Print[" median spread on the FS (sigma2D) (mm)                                 = ",nf[medianSigma2DL,8,2]];(*Print[" approx median spread on the FS (sigma2D) radialized (mm)               = ",nf[medianSigma2DL/Sqrt[2],8,2]];*)Print[" first-last distance on the FS - use with care (mm)                     = ",nf[firstLastDistanceOnTheFSL,8,2]];Print[" anisotropic raw distance on the FS (mm)                                = ",nf[anisotropicRawDistanceOnTheFSL,8,2]];*)
(*(*angles*)*)
(*Print[" effect. PSF angle sigma2D/fEff (mrad) for sensible distribution        = ",nf[effectivePSFAngleL,8,2]];Print[" max effect. PSF angle sigma2D/fEff (mrad)for sensible distribution     = ",nf[maxEffectivePSFAngleL,8,2]];Print[" mean effect. PSF angle sigma2D/fEff (mrad) for sensible distribution   = ",nf[meanEffectivePSFAngleL,8,2]];Print[" median effect. PSF angle sigma2D/fEff (mrad) for sensible distribution = ",nf[medianEffectivePSFAngleL,8,2]];(*Print[" approx median effect. PSF angle sigma2D/fEff radialized (mrad)         = ",nf[medianEffectivePSFAngleL/Sqrt[2],8,2]];*)Print[" focusing error angle rectangular-sqrt(12)-ized RADIAL (mrad)           = ",nf[focusingErrorAngleRingL,8,2]];*)
(*Print[" mean focusing error angle rectangular-sqrt(12)-ized RADIAL (mrad)      = ",nf[meanFocusingErrorAngleRingL,8,2]];*)
(*(*distance to angle*)*)
(*Print[" anisotropic Angle To Distance Magnification (mm/mrad)                   = ",nf[anisotropicAngleToDistanceMagnificationL,8,2]];Print[" mean anisotropicAngleToDistanceMagnification                            = ",nf[meanAnisotropicAngleToDistanceMagnificationL,8,2]];Print[" mm -->> mrad <<==>> 1 mm in mrad // oneMmToMrad <-> f_eff (m)          = ",nf[oneMmToMradL,8,2]];Print[" mrad -->> mm <<==>> 1 mrad in mm // oneMradToMm <-> f_eff (m)          = ",nf[oneMradToMmL,8,2]];*)
(*(**)*)
(**)
(*miniBanner[" SUMMARY REPORT "];*)
(*printD[numPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL];*)
(*(*debugPrintD[allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL];*)*)
(*printD[Dimensions@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL];*)
(*(*here we redo some calculations for cross-check*)*)
(*meanXYL=Round[#,0.1]&[Mean/@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL];*)
(*(*If[Min[numPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL]>1,*)
(*psfVariXYL=Round[#,0.1]&[Variance/@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL];*)
(*psfVariL=Round[#,0.1]&[Total/@Variance/@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL];*)
(*psfStDvL=Round[#,0.1]&[Sqrt[Total/@Variance/@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL]];*)
(*psfStDvXYL=Round[#,0.1]&[StandardDeviation/@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL],*)
(*Print["Not enough data for variance : {psfVariXY,psfVari,psfStDv,psfStDvXY}-->> "n/a" "];*)
(*psfVariXYL=ConstantArray["n/a",numPhoInAzimuthDetectedL];*)
(*psfVariL=ConstantArray["n/a",numPhoInAzimuthDetectedL];*)
(*psfStDvL=ConstantArray["n/a",numPhoInAzimuthDetectedL];*)
(*psfStDvXYL=ConstantArray["n/a",numPhoInAzimuthDetectedL]*)
(*];*)*)
(**)
(*psfVariXYL=If[moreThanOneElementGroupQ[#],Round[Variance[#],0.1],"n/a"]&/@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL;psfVariL=If[moreThanOneElementGroupQ[#],Round[Total[Variance[#]],0.1],"n/a"]&/@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL;psfStDvL=If[moreThanOneElementGroupQ[#],Round[Sqrt[Total[Variance[#]]],0.1],"n/a"]&/@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL;psfStDvXYL=If[moreThanOneElementGroupQ[#],Round[StandardDeviation[#],0.1],"n/a"]&/@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL;*)
(*If[doEvalOpticsPerformance$debug,*)
(*Print[{"meanXY","psfVariXY","psfVari","psfStDv","psfStDvXY"}];*)
(*Print@TableForm[Transpose[nf2@{meanXYL,psfVariXYL,psfVariL,psfStDvL,psfStDvXYL}],TableAlignments->Center];*)
(*];*)
(*,*)
(*Print["No detected photons in L"];*)
(*];*)
(*(*!@#$% to fix*)*)
(*AppendTo[allResults0,trackResultsL];*)
(*(*debugPrintD@allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL;*)*)
(*miniBanner[" END processing L "];*)
(**)
(*bigBanner[" (H+L) : try to match broken rings "];*)
(*(*********************************************************************************************************************)*)
(*(*try to match naively broken rings ...... boh ... to review*)*)
(*(*********************************************************************************************************************)*)
(*If[(Length@pppH>0)&&(Length@pppL>0)*)
(*&&NumericQ[ringRadiusFitH]&&NumericQ[ringRadiusFitL]*)
(*&&VectorQ[trackFootPrintUVH,NumericQ]&&VectorQ[trackFootPrintUVL,NumericQ]*)
(*&&NumericQ[focalLengthEffectiveH]&&NumericQ[focalLengthEffectiveL]*)
(*,*)
(*allShiftedPhotonHitsOnTheFS2DSingleTrackH=Map[#-trackFootPrintUVH&,allPhotonHitsOnTheFS2DSingleTrackH[[All,1]]];*)
(*allShiftedPhotonHitsOnTheFS2DSingleTrackL=Map[#-trackFootPrintUVL&,allPhotonHitsOnTheFS2DSingleTrackL[[All,1]]];*)
(**)
(*If[doEvalOpticsPerformance$debug,*)
(*Print@Graphics[{*)
(*{colorH ,PointSize[Large],Point/@allShiftedPhotonHitsOnTheFS2DSingleTrackH},*)
(*{colorL,PointSize[Large],Point/@allShiftedPhotonHitsOnTheFS2DSingleTrackL}*)
(*},AspectRatio->Automatic,PlotRange->{{-200,+200},{-200,+200}},PlotLabel->"all virtual hits on the PDA"];*)
(*];*)
(**)
(*printD@ringRadiusFitH;*)
(*printD@ringRadiusFitL;*)
(*Print@Graphics[{*)
(*{colorH ,PointSize[Large],Point/@(allShiftedPhotonHitsOnTheFS2DSingleTrackH/ringRadiusFitH)},*)
(*{colorL,PointSize[Large],Point/@(allShiftedPhotonHitsOnTheFS2DSingleTrackL/ringRadiusFitL)},*)
(*Circle[{0,0},1]*)
(*},AspectRatio->Automatic,PlotRange->{{-1.2,+1.2},{-1.2,+1.2}},PlotLabel->"normalized virtual hits on the PDA"];*)
(**)
(*If[doEvalOpticsPerformance$debug,*)
(*Print@Graphics[{*)
(*{colorH ,PointSize[Large],Point/@(1000*allShiftedPhotonHitsOnTheFS2DSingleTrackH/focalLengthEffectiveH)},*)
(*{colorL,PointSize[Large],Point/@(1000*allShiftedPhotonHitsOnTheFS2DSingleTrackL/focalLengthEffectiveL)}*)
(*},AspectRatio->Automatic,PlotRange->All,PlotLabel->"scaled virtual hits on the PDA"];*)
(*];*)
(**)
(*If[Length@theListOfThetaCSim>0,tc=Median[theListOfThetaCSim],tc=0];*)
(*allHitsAnglesFromH=tc*(allShiftedPhotonHitsOnTheFS2DSingleTrackH/ringRadiusFitH);*)
(*allHitsAnglesFromL=tc*(allShiftedPhotonHitsOnTheFS2DSingleTrackL/ringRadiusFitL);*)
(*allHitsAngles=Join[allHitsAnglesFromH,allHitsAnglesFromL];*)
(*AppendTo[allHitsAnglesAll,allHitsAngles];*)
(*allHitsAnglesFromHMean=Mean[Norm/@allHitsAnglesFromH];*)
(*allHitsAnglesFromLMean=Mean[Norm/@allHitsAnglesFromL];*)
(*allHitsAnglesFromMean=Mean[Norm/@allHitsAngles];*)
(*If[Length@allHitsAnglesFromH>0,*)
(*miniBanner["allHitsAnglesFromH"];*)
(*statsDisplay[tc*Norm/@(allHitsAnglesFromH/allHitsAnglesFromHMean)];*)
(*fitResFromH=doRingFits[allHitsAnglesFromH,numAzimuthDirections[allPhotonHitsOnTheFS2DSingleTrackH]];*)
(*];*)
(*If[Length@allHitsAnglesFromL>0,*)
(*miniBanner["allHitsAnglesFromL"];*)
(*statsDisplay[tc*Norm/@(allHitsAnglesFromL/allHitsAnglesFromLMean)];*)
(*fitResFromL=doRingFits[allHitsAnglesFromL,numAzimuthDirections[allPhotonHitsOnTheFS2DSingleTrackL]];*)
(*];*)
(*If[Length@allHitsAngles>0,*)
(*miniBanner["allHitsAngles"];*)
(*statsDisplay[tc*Norm/@(allHitsAngles/allHitsAnglesFromMean)];*)
(*fitResFromAll=doRingFits[allHitsAngles,numAzimuthDirections[Join[allPhotonHitsOnTheFS2DSingleTrackH,allPhotonHitsOnTheFS2DSingleTrackL]]];*)
(*];*)
(*If[doEvalOpticsPerformance$debug,*)
(*Print@Histogram3D[{allHitsAnglesFromH,allHitsAnglesFromL},40];*)
(*];*)
(*miniBanner[" summary all hits fits results "];*)
(*Transpose[{fitResFromH,fitResFromL,fitResFromAll}];*)
(*deltaPlotsJoined=3;*)
(**)
(**)
(*plotsJoined=*)
(*Table[Module[{cx,cy,center,hitsInRangeH,hitsInRangeL,p},*)
(*cx=tc*Cos[2 Pi k/numPhoInAzimuth];*)
(*cy=tc*Sin[2 Pi k/numPhoInAzimuth];*)
(*center={cx,cy};*)
(*hitsInRangeH=Select[allHitsAnglesFromH,Function[p,*)
(*p[[1]]>=cx-deltaPlotsJoined&&p[[1]]<=cx+deltaPlotsJoined&&p[[2]]>=cy-deltaPlotsJoined&&p[[2]]<=cy+deltaPlotsJoined]*)
(*];*)
(*hitsInRangeL=Select[allHitsAnglesFromL,Function[p,*)
(*p[[1]]>=cx-deltaPlotsJoined&&p[[1]]<=cx+deltaPlotsJoined&&p[[2]]>=cy-deltaPlotsJoined&&p[[2]]<=cy+deltaPlotsJoined]*)
(*];*)
(*Graphics[{*)
(*{Green,PointSize[0.02],Point[center]},*)
(*{colorH,PointSize[0.04],Point/@hitsInRangeH},*)
(*{colorL,PointSize[0.04],Point/@hitsInRangeL},*)
(*Text[Style["# hits (H/L)= "<>ToString[Length[hitsInRangeH]]<>" / " <>ToString[Length[hitsInRangeL]]     ,14,Red],Scaled[{0.5,1.05}]]*)
(*},*)
(*PlotRange->{{cx-deltaPlotsJoined,cx+deltaPlotsJoined},{cy-deltaPlotsJoined,cy+deltaPlotsJoined}},*)
(*PlotRangePadding->None,*)
(*TicksStyle->Small,*)
(*AxesOrigin->center*)
(*]*)
(*],{k,1,numPhoInAzimuth}*)
(*];*)
(**)
(**)
(*If[doEvalOpticsPerformance$debug,*)
(*Print@GraphicsGrid[Partition[plotsJoined,UpTo[4]],Spacings->{0.5,0.5},ImageSize->1000,FrameTicks->None,Frame->False,Axes->False];*)
(*]*)
(*,*)
(*miniBanner[" Not both PDA have usable hits - skipping broken ring reco "];*)
(*];*)
(**)
(**)
(*bigBanner[*)
(*"END - track #: "<>ToString[PaddedForm[iCntTrk,3,NumberPadding->{"0","0"}]]<>" - trackId: "<>ToString[trackId]*)
(*];*)
(*(**************************************************************************************************)*)
(*(*END LOOP ON TRACKS*)*)
(*(**************************************************************************************************)*)
(*,{iCntTrk,startNumTrack,startNumTrack-1+Min[numberOfTracks,maxNumTracks]}*)
(*];*)
(*(**)*)
(**)
(*bigBanner[" global run summary "];*)
(**)
(*allResults=Prepend[(*nf@*)(*Chop@*)allResults0,trackResultsNames];*)
(*debugPrint[TableForm[nf2@allResults[[;;,;;]],TableAlignments->Center,TableHeadings->{None,ToString/@allResults[[1,;;]]}]];*)
(*(**)*)
(*(*(*nothing to do here?*)*)
(*(*number of channels per half-detector*)*)
(*sidea=1000*trnsvrsAcc;*)
(*sideb=2*1000*thrdDimAcc;*)
(*nf[sidea*sideb/oneMmToMrad^2];*)*)
(*Return[allResults];*)
(*];*)
(*(**)*)


(* ::Section:: *)
(*do calc results*)


(* ::Input:: *)
(*(*patch to fix !@#$%*)*)
(*(*debugPrintD[input__]:=Module[{},If[debugPrintEnabledFlag,printD[input]]]*)*)


(* ::Input:: *)
(*SetOptions[Graphics,Ticks->Automatic];*)
(*debugPrintEnabledFlag=False;*)
(*deleteTracksWithLostPhotons=False;*)
(*deltaRangeInMmForGraphAtFixedAzimuth=3;*)
(*maxOrdinateRangeForErrorPlots=2;*)
(*(**)*)
(*Print@GraphicsGrid[*)
(*{{Show@plotHitsOnThePDAH},{Show@plotHitsOnThePDAL}}*)
(*,Axes->None,ImageSize->Full,Frame->None,FrameTicks->None,Alignment->{Center,Center}*)
(*(*,PlotRange->{{-500,+500},{-300,+300}}*)];*)
(*(**)*)
(*allResults=doEvalOpticsPerformance[9999,1,debugPrintEnabledFlag];*)
(*(*doEvalOpticsPerformanceNew[]*)*)


(* ::Section:: *)
(*ELAB RESULTS*)


(* ::Subsubsection:: *)
(*init*)


(* ::Input:: *)
(*If[iRICH==1,*)
(*plotRangeAnglesScan={{-1,301},{-1,251},{0.01,All}};*)
(*plotRangeFocusingError={0.0,0.8,0.01};*)
(*plotLabelAnglesScan={"RICH1 hor", "RICH1 ver", " focusing \n error \n angle \n (mrad) "};*)
(*thisPlotLabel="RICH1-U half-PDA";*)
(*ticks={*)
(*Table[i,{i,0,1000*maxAccR1Hor,25}],Table[j,{j,0,1000*maxAccR1Ver,25}]}*)
(*];*)
(*If[iRICH==2,*)
(*plotRangeAnglesScan={{-1,121},{-1,121},{0.01,All}};*)
(*plotRangeFocusingError={0.0,0.4,0.01};*)
(*plotLabelAnglesScan={"RICH2 ver", "RICH2 hor", " focusing \n error \n angle \n (mrad) "};*)
(*thisPlotLabel="RICH2-L half-PDA";*)
(*ticks={*)
(*Table[i,{i,0,1000*maxAccR2Ver,25}],Table[j,{j,0,1000*maxAccR2Hor,25}]}*)
(*];*)
(*printD@maxAccR1Hor;*)
(*printD@maxAccR1Ver;*)
(*printD@maxAccR2Hor;*)
(*printD@maxAccR2Ver;*)
(*printD@ticks;*)
(*Print["MAX Trnsvrs: ",Max[ticks[[1]]]];*)
(*Print["MAX ThrdDim: ",Max[ticks[[2]]]];*)


(* ::Input:: *)
(*azzera[x_]:=If[NumericQ[x]==True,x,-1];*)


(* ::Input:: *)
(**)
(**)


(* ::Input:: *)
(*If[iRICH==1,(*swap coordinates for visualization purposes only // if not needed you can merge rich1/rich2 *)*)
(*focusingErrorAngleRingAll=Drop[Transpose[{allResults[[All,4]],allResults[[All,3]],Map[azzera,allResults[[All,20]]],Map[azzera,allResults[[All,7]]]}],1];(*drop header*)*)
(*];*)
(*If[iRICH==2,(*swap coordinates for visualization purposes only // if not needed you can merge rich1/rich2 *)*)
(*focusingErrorAngleRingAll=Drop[Transpose[{allResults[[All,4]],allResults[[All,3]],Map[azzera,allResults[[All,20]]],Map[azzera,allResults[[All,7]]]}],1];(*drop header*)*)
(*];*)
(*printD@Dimensions@focusingErrorAngleRingAll;*)
(*printD@TableForm@nf3@focusingErrorAngleRingAll;*)
(**)
(*Histogram[Select[focusingErrorAngleRingAll[[All,4]],#!=-1&],40,PlotLabel->"effective local focal length"]*)
(**)


(* ::Subsubsection:: *)
(*beam line*)


(* ::Input:: *)
(*(*FIX 2026-12-19: Position[list,_?crit,{1},Heads->False] instead of ResourceFunction[SelectPositions][list,crit], the same positions; the resource function is loaded from the Wolfram Function Repository over the network, and once stalled for 14 min (owner's request)*)*)
(*(*2026-12-18, docs/OPTICA_USAGE_REVIEW.md A4: on purpose, a double check: (0, 0) is where the beam really is, so a track at (0, 0) is never kept, whatever source it comes from (the beam-line photons of the source also carry srcNum = 999 in their id).*)*)
(*tmpVarExcludeBeamLine=Position[focusingErrorAngleRingAll,_?(((#[[1]]==0)&&(#[[2]]==0))&),{1},Heads->False];*)
(*Print["Selected Positions for the  beamline... ",tmpVarExcludeBeamLine];focusingErrorAngleRingAll=Delete[focusingErrorAngleRingAll,tmpVarExcludeBeamLine];*)
(*printD@TableForm[nf2@focusingErrorAngleRingAll,TableAlignments->Right];*)


(* ::Text:: *)
(*nf2[focusingErrorAngleRingAll] = 0 30 - 1 - 1*)
(*0 30 0.23 2489.78*)
(*0 120 0.31 1813.94*)
(*0 120 0.28 2467.81*)
(*125 30 - 1 - 1*)
(*125 30 0.24 2485.41*)
(*125 120 0.35 1809.10*)
(*125 120 0.29 2463.60*)
(*250 30 - 1 - 1*)
(*250 30 0.27 2471.66*)
(*250 120 0.50 1787.30*)
(*250 120 0.32 2451.07*)
(*0 210 0.69 1722.21*)
(*0 210 - 1 - 1*)
(*125 210 0.74 1716.15*)
(*125 210 - 1 - 1*)
(*250 210 0.87 1697.77*)
(*250 210 - 1 - 1*)
(**)
(**)


(* ::Subsubsection:: *)
(*plots and stats*)


(* ::Input:: *)
(*(*cleanup*)*)
(*focusingErrorAngleRingAllUnfiltered=focusingErrorAngleRingAll;*)
(*focusingErrorAngleRingAll=Select[focusingErrorAngleRingAllUnfiltered,#[[3]]>=0&];*)


(* ::Input:: *)
(*Print[*)
(*  plot =*)
(*    ListPointPlot3D[*)
(*      focusingErrorAngleRingAll[[All, 1 ;; 3]] /. {a_, b_, c_} /; ListQ[{a, b, c}] && Length[{a, b, c}] == 3 :> {a, b, If[c < 0, 0, c]},*)
(*      Filling -> Axis,*)
(*      PlotRange -> plotRangeAnglesScan,*)
(*      Ticks -> ticks,*)
(*      ImageSize -> Large,*)
(*      ColorFunction -> "Rainbow",*)
(*(*ViewPoint->Right,*)*)
(*      PlotStyle -> Thick,*)
(*      AxesStyle -> Directive[GrayLevel[0], AbsoluteThickness[2]],*)
(*      PlotLabel -> thisPlotLabel ,*)
(*      (*LabelingFunction->(Callout[#1[[3]],Automatic,"pippo"]&),*)*)
(*      (*LabelingFunction->(Placed      [Panel      [#1,FrameMargins        ->0],Above      ]&                    ),              *)*)
(*      Epilog -> {}*)
(*      ,*)
(*      AxesLabel -> plotLabelAnglesScan*)
(*    ];*)
(*];*)
(*exportGraphicsToPDF[plot, "focErr3DDefaultView", "-optics-", tagString,True, $dirOut];*)


(* ::Input:: *)
(*Print[plot=ListPointPlot3D[*)
(*focusingErrorAngleRingAll[[All,1;;3]]/. {a_,b_,c_}/;ListQ[{a,b,c}]&&Length[{a,b,c}]==3:>{a,b,If[c<0,0,c]},*)
(*Filling->Axis,*)
(*PlotRange->plotRangeAnglesScan,*)
(*Ticks->ticks,*)
(*ColorFunction->"Rainbow",*)
(*ImageSize->Large,*)
(*PlotStyle->Thick,*)
(*PlotLabel->thisPlotLabel,*)
(*ViewPoint->Front,*)
(*(*LabelingFunction->(Callout[#1[[3]],Automatic]&),*)*)
(*LabelStyle->Directive[Blue,Bold],*)
(*AxesStyle->Directive[GrayLevel[0],AbsoluteThickness[2]],*)
(*Epilog->{},*)
(*AxesLabel->plotLabelAnglesScan*)
(*];*)
(*];*)
(*exportGraphicsToPDF[plot,"focErr3DFrontView","-optics-",tagString,True,$dirOut];*)


(* ::Input:: *)
(**)


(* ::Input:: *)
(*(*FIX 2026-12-17: X[[All,3]] instead of Transpose[X][[3]], the same column: an empty table (sourceType chr, all tracks with one id) gives {} instead of the error Part::partw*)*)
(*If[Length@displayHistoStats[focusingErrorAngleRingAll[[All,3]],plotRangeFocusingError]>0*)
(*,*)
(*plot=First@displayHistoStats[focusingErrorAngleRingAll[[All,3]],plotRangeFocusingError];*)
(*exportGraphicsToPDF[plot,"histoStats","-optics-",tagString,True,$dirOut];*)
(*];*)


(* ::Subsubsection:: *)
(*restrict acceptance angle - start from all angles*)


(* ::Input:: *)
(*(*FIX 2026-12-19: Position[list,_?crit,{1},Heads->False] instead of ResourceFunction[SelectPositions][list,crit], the same positions; the resource function is loaded from the Wolfram Function Repository over the network, and once stalled for 14 min (owner's request)*)*)
(*limitThetaAngleMin=90;(*mrad*)(*same for both riches to compare the central region*)*)
(*limitThetaAngleMax=150;(*mrad*)(*same for both riches to compare the central region*)*)
(*tmpVarExcludeAngles=*)
(*Position[focusingErrorAngleRingAll,_?(((#[[1]]>limitThetaAngleMin)||(#[[2]]>limitThetaAngleMin))*)
(*&&*)
(*((#[[1]]<limitThetaAngleMax)||(#[[2]]<limitThetaAngleMax))*)
(*&),{1},Heads->False];*)
(*Print[" Selected Positions for angles: to cut ... ",tmpVarExcludeAngles];*)
(*focusingErrorAngleRingMeanCentral=Delete[focusingErrorAngleRingAll,tmpVarExcludeAngles];*)
(*Print[" number of selected:   ",Length@focusingErrorAngleRingMeanCentral, "   out of:   ",Length@focusingErrorAngleRingAll];*)


(* ::Input:: *)
(*(*FIX 2026-12-17: X[[All,3]] instead of Transpose[X][[3]], the same column: an empty table (sourceType chr, all tracks with one id) gives {} instead of the error Part::partw*)*)
(*If[Length@displayHistoStats[focusingErrorAngleRingMeanCentral[[All,3]],plotRangeFocusingError]>0*)
(*,*)
(*plot=First@displayHistoStats[focusingErrorAngleRingMeanCentral[[All,3]],plotRangeFocusingError];*)
(*exportGraphicsToPDF[plot,"histoStatsCentral","-optics-",tagString,True,$dirOut]*)
(*];*)
(**)


(* ::Input:: *)
(**)


(* ::Input:: *)
(*Print@Dimensions@focusingErrorAngleRingAll;*)
(*Print@TableForm[nfl2@focusingErrorAngleRingAll,TableAlignments->Right];*)
(*Export["C:\\TEMP\\optics"<>"-focErrTable"<>tagString<>""<>thisTimeStamp<>".txt",focusingErrorAngleRingAll,"Table"]*)


(* ::Subsubsection:: *)
(*restrict acceptance angle - start from L angles only*)


(* ::Input:: *)
(*(*FIX 2026-12-19: Position[list,_?crit,{1},Heads->False] instead of ResourceFunction[SelectPositions][list,crit], the same positions; the resource function is loaded from the Wolfram Function Repository over the network, and once stalled for 14 min (owner's request)*)*)
(*(*FIX 2026-12-17: X[[All,3]] instead of Transpose[X][[3]], the same column: an empty table (sourceType chr, all tracks with one id) gives {} instead of the error Part::partw*)*)
(*(*DIVIDE Low/High region: plot with L Only *)*)
(*limitThetaAngleL=100;(*same for both riches to compare the central region*)*)
(*tmpVarExcludeLargeAnglesL=Position[focusingErrorAngleRingAll,_?(((#[[2]]>limitThetaAngleL))&),{1},Heads->False];*)
(*Print[" Selected Positions for non small angles... ",tmpVarExcludeLargeAnglesL];*)
(*focusingErrorAngleRingMeanCentralL=Delete[focusingErrorAngleRingAll,tmpVarExcludeLargeAnglesL];*)
(*(*FIX 2026-11-08: displayHistoStats returns $Failed with fewer than 5 values: plot/export only if it did not fail*)*)
(*With[{histoRes=displayHistoStats[focusingErrorAngleRingMeanCentralL[[All,3]],plotRangeFocusingError]},If[histoRes=!=$Failed,plot=First@histoRes;exportGraphicsToPDF[plot,"histoStatsCentralL","-optics-",tagString,True,$dirOut],Print[" too few tracks in this angular range: no histogram statistics "]]];*)
(*Print@Dimensions@focusingErrorAngleRingMeanCentralL;*)
(*TableForm[nf2@focusingErrorAngleRingMeanCentralL,TableAlignments->Right]*)


(* ::Subsubsection:: *)
(*restrict acceptance angle - start from H angles only*)


(* ::Input:: *)
(*(*FIX 2026-12-19: Position[list,_?crit,{1},Heads->False] instead of ResourceFunction[SelectPositions][list,crit], the same positions; the resource function is loaded from the Wolfram Function Repository over the network, and once stalled for 14 min (owner's request)*)*)
(*(*FIX 2026-12-17: X[[All,3]] instead of Transpose[X][[3]], the same column: an empty table (sourceType chr, all tracks with one id) gives {} instead of the error Part::partw*)*)
(*(*DIVIDE Low/High region: plot with H Only *)*)
(*limitThetaAngleH=100;(*same for both riches to compare the central region*)*)
(*tmpVarExcludeLargeAnglesH=Position[focusingErrorAngleRingAll,_?(((#[[2]]<limitThetaAngleH))&),{1},Heads->False];*)
(*Print[" Selected Positions for non high angles... ",tmpVarExcludeLargeAnglesH];*)
(*focusingErrorAngleRingMeanCentralH=Delete[focusingErrorAngleRingAll,tmpVarExcludeLargeAnglesH];*)
(*(*FIX 2026-11-08: displayHistoStats returns $Failed with fewer than 5 values: plot/export only if it did not fail*)*)
(*With[{histoRes=displayHistoStats[focusingErrorAngleRingMeanCentralH[[All,3]],plotRangeFocusingError]},If[histoRes=!=$Failed,plot=First@histoRes;exportGraphicsToPDF[plot,"histoStatsCentralH","-optics-",tagString,True,$dirOut],Print[" too few tracks in this angular range: no histogram statistics "]]];*)
(*Print@Dimensions@focusingErrorAngleRingMeanCentralH;*)
(*TableForm[nf2@focusingErrorAngleRingMeanCentralH,TableAlignments->Right]*)


(* ::Section:: *)
(*EllipseFit*)


(* ::Input:: *)
(*(*Print@Dimensions@ellipseAllResults;*)
(*TableForm[First@Chop@Keys@ellipseAllResults,TableAlignments->Center]*)
(*TableForm[nfpml2@Chop@Values@ellipseAllResults,TableAlignments->Center]*)*)


(* ::Input:: *)
(*(*FIX 2026-12-17: only numeric values go to the statistics: a failed ellipse fit (EllipseProperties[$Failed,...], e.g. chr tracks whose ring is cut between the L and H halves) made displayHistoStats grow without limit (run stopped at 8.6 GB); and pl = {} (no export) when displayHistoStats gives $Failed (fewer than 5 values), instead of Most::normal*)*)
(*allSemimajorAxisLength=Select[(#)["SemimajorAxisLength"]&/@ellipseAllResults,NumericQ];*)
(*allEccentricity=Select[(#)["Eccentricity"]&/@ellipseAllResults,NumericQ];*)
(*allRotationAngleMrad=Select[1000*((#)["RotationAngle"]&/@ellipseAllResults),NumericQ];*)
(*Print[" ellipse fits without a result, left out: ",Length[ellipseAllResults]-Length[allSemimajorAxisLength]];*)
(**)
(*pl1=displayHistoStats[allSemimajorAxisLength,{0,135,3}];If[pl1===$Failed,pl1={},pl1=Most@pl1];*)
(*pl2=displayHistoStats[allEccentricity,{0,1,0.05}];If[pl2===$Failed,pl2={},pl2=Most@pl2];*)
(*pl3=displayHistoStats[allRotationAngleMrad,{-1000,+1000,50}];If[pl3===$Failed,pl3={},pl3=Most@pl3];*)
(**)
(*If[(Length@pl1>0)&&(Length@pl2>0)&&(Length@pl3>0),*)
(*exportGraphicsToPDF[First@pl1,"semiMajorAxis","-optics-",tagString,True,$dirOut];*)
(*exportGraphicsToPDF[First@pl2,"eccentricity","-optics-",tagString,True,$dirOut];*)
(*exportGraphicsToPDF[First@pl3,"rotationAngleMrad","-optics-",tagString,True,$dirOut];*)
(*];*)


(* ::Section:: *)
(*compare rich1 and rich2*)


(* ::Input:: *)
(*If[iRICH==1,*)
(*focusingErrorAngleRingAllRICH1=focusingErrorAngleRingAll*)
(*];*)
(*If[iRICH==2,*)
(* focusingErrorAngleRingAllRICH2=focusingErrorAngleRingAll*)
(*];*)


(* ::Section:: *)
(*PixelError*)


(* ::Input:: *)
(**)


(* ::Input:: *)
(**)


(* ::Input:: *)
(*(*to fix 1mm/focLenEff*)*)
(**)
(**)
(*If[iRICH==1,(*swap coordinates for visualization purposes only*)pixelErrorAngleRingAll=Drop[Transpose[{allResults[[All,4]],allResults[[All,3]],allResults[[All,7]],allResults[[All,20]]}],1];(*drop header*)*)
(*];*)
(*If[iRICH==2,(*swap coordinates for visualization purposes only*)pixelErrorAngleRingAll=Drop[Transpose[{allResults[[All,3]],allResults[[All,4]],allResults[[All,7]],allResults[[All,20]]}],1];(*drop header*)*)
(*];*)
(*printD@Dimensions@pixelErrorAngleRingAll;*)
(*(*printD@pixelErrorAngleRingAll;*)*)


(* ::Input:: *)
(*(*FIX 2026-12-19: Position[list,_?crit,{1},Heads->False] instead of ResourceFunction[SelectPositions][list,crit], the same positions; the resource function is loaded from the Wolfram Function Repository over the network, and once stalled for 14 min (owner's request)*)*)
(*tmpVarExcludeAnglesL=*)
(*Position[pixelErrorAngleRingAll,_?(((#[[2]]>limitThetaAngle)||( NumericQ[#[[4]]]==False))&),{1},Heads->False];(*||(#[[2]]>limitThetaAngle*)*)
(*tmpVarExcludeAnglesH=*)
(*Position[pixelErrorAngleRingAll,_?(((#[[2]]<=limitThetaAngle)||( NumericQ[#[[4]]]==False))&),{1},Heads->False];(*||(#[[2]]>limitThetaAngle*)*)
(*Print[" Selected Positions for small angles... ",tmpVarExcludeAnglesL];*)
(*Print[" Selected Positions for large angles... ",tmpVarExcludeAnglesH];*)
(*Print[limitThetaAngle];*)


(* ::Input:: *)
(**)


(* ::Input:: *)
(**)


(* ::Input:: *)
(*(*FIX 2026-12-17: X[[All,3]] instead of Transpose[X][[3]], the same column; plot and export only if displayHistoStats did not fail, as in the histoStatsCentralL cell: an empty table gave Part::partw, Histogram::ldata, First::normal and a PDF without histogram*)*)
(*pixelErrorAngleRingMeanL=Delete[pixelErrorAngleRingAll,tmpVarExcludeAnglesL];*)
(*Histogram[1000/Sqrt[12]/pixelErrorAngleRingMeanL[[All,3]]];*)
(*With[{histoRes=displayHistoStats[1000/Sqrt[12]/pixelErrorAngleRingMeanL[[All,3]]]},If[histoRes=!=$Failed,plot=First@histoRes;exportGraphicsToPDF[plot,"pixel-error-histoStatsL","-optics-",tagString,True,$dirOut],Print[" too few tracks in this angular range: no histogram statistics "]]];*)
(*Print@Dimensions@pixelErrorAngleRingMeanL;*)
(*TableForm[nf2@pixelErrorAngleRingMeanL,TableAlignments->Right]*)


(* ::Input:: *)
(*(*FIX 2026-12-17: X[[All,3]] instead of Transpose[X][[3]], the same column; plot and export only if displayHistoStats did not fail, as in the histoStatsCentralL cell: an empty table gave Part::partw, Histogram::ldata, First::normal and a PDF without histogram*)*)
(*pixelErrorAngleRingMeanH=Delete[pixelErrorAngleRingAll,tmpVarExcludeAnglesH];*)
(*Histogram[1000/Sqrt[12]/pixelErrorAngleRingMeanH[[All,3]]];*)
(*With[{histoRes=displayHistoStats[1000/Sqrt[12]/pixelErrorAngleRingMeanH[[All,3]]]},If[histoRes=!=$Failed,plot=First@histoRes;exportGraphicsToPDF[plot,"pixel-error-histoStatsH","-optics-",tagString,True,$dirOut],Print[" too few tracks in this angular range: no histogram statistics "]]];*)
(*Print@Dimensions@pixelErrorAngleRingMeanH;*)
(*TableForm[nf2@pixelErrorAngleRingMeanH,TableAlignments->Right]*)


(* ::Section:: *)
(*SAVE AND RELOAD DATA*)


(* ::Input:: *)
(*(* (*HELP*)*)
(*aaa=results;*)
(*Save[FileNameJoin[{$UserBaseDirectory,"mycalculation.txt"}],aaa];*)
(*aaa[[1;;2]];*)
(*Clear[aaa];*)
(*aaa[[1;;2]];*)
(*Get[FileNameJoin[{$UserBaseDirectory,"mycalculation.txt"}]];*)
(*aaa[[1;;2]];*)
(*FileNameJoin[{$UserBaseDirectory,"mycalculation.txt"}];*)
(**)*)


(* ::Input:: *)
(*(*Save["firstSaveTest"<>tagString<>"-data"<>"-"<>thisTimeStamp<>".txt",{allPhotonHitsOnTheFS2D,allResults}]*)*)
(*fileName="firstSaveTest"<>tagString<>"-data"<>"-"<>thisTimeStamp<>".txt";*)
(*printD@fileName;*)
(*printD@Dimensions@allPhotonHitsOnTheFS2D;*)
(*Save[fileName,{mySource,myOptics,myBoundary,allPhotonHitsOnTheFS2D,fullOpticaResultsDataSet}]*)
(*dataReloaded=Get[fileName];*)
(*printD@Dimensions@dataReloaded;*)
(*Print[dataReloaded===allPhotonHitsOnTheFS2D];*)


(* ::Subsubtitle:: *)
(*END*)


(* ::Input:: *)
(*endEvalPrintOut[];*)


(* ::Input:: *)
(*(*killStop*)*)


(* ::Subtitle:: *)
(*OPTIMIZATION*)


(* ::Subsubtitle:: *)
(*optimization scan*)


(* ::Input:: *)
(*checkNewCreatedSymbols[]*)


(* ::Section:: *)
(*INIT*)


(* ::Input:: *)
(*ClearAll[listInfo]*)
(**)
(*listInfo[lst_]:=Dataset[<|"Head"-><|"Value"->Head[lst],"Meaning"->"The outermost Wolfram expression head of the object. For ordinary lists this is usually List."|>,"Length"-><|"Value"->Length[lst],"Meaning"->"Number of elements at the first level only."|>,"Dimensions"-><|"Value"->Dimensions[lst],"Meaning"->"Shape of a rectangular/ragged array where Wolfram can infer it. For a matrix this is {rows, columns}."|>,"Depth"-><|"Value"->Depth[lst],"Meaning"->"Maximum expression depth, including heads and atoms. Useful for seeing how deeply nested the object is."|>,"ArrayDepth"-><|"Value"->ArrayDepth[lst],"Meaning"->"Depth as an array-like object. A vector has ArrayDepth 1, a matrix 2, a rank-3 tensor 3."|>,"LeafCount"-><|"Value"->LeafCount[lst],"Meaning"->"Approximate number of atomic leaves in the expression. Useful as a rough complexity/size measure."|>,"ByteCount"-><|"Value"->ByteCount[lst],"Meaning"->"Approximate memory used by the expression in bytes."|>,"PackedArrayQ"-><|"Value"->Developer`PackedArrayQ[lst],"Meaning"->"Whether the expression is stored internally as a packed array, which is usually faster and more memory efficient for numerical arrays."|>,"NumericArrayQ"-><|"Value"->ArrayQ[lst,_,NumericQ],"Meaning"->"Whether the object is an array whose elements are numeric."|>,"VectorQ"-><|"Value"->VectorQ[lst],"Meaning"->"Whether the object is a one-dimensional list."|>,"MatrixQ"-><|"Value"->MatrixQ[lst],"Meaning"->"Whether the object is a two-dimensional rectangular list."|>,"ComponentHeads"-><|"Value"->Head/@lst,"Meaning"->"The heads of the first-level elements, equivalent to Head /@ lst."|>,"ComponentHeadCounts"-><|"Value"->Counts[Head/@lst],"Meaning"->"Counts of the different heads appearing among first-level elements."|>,"NestedComponentHeads"-><|"Value"->Map[Head,lst,{0,Infinity}],"Meaning"->"Heads of components at all levels. This can be large for deeply nested arrays."|>,"MinMax"-><|"Value"->Quiet@Check[MinMax[Flatten[lst]],Missing["NotAvailable"]],"Meaning"->"Minimum and maximum after flattening. Only meaningful for mutually comparable elements, usually numbers."|>,"Preview"-><|"Value"->Take[lst,UpTo[10]],"Meaning"->"First elements of the list, to avoid printing a huge object immediately."|>,"FullArray"-><|"Value"->lst,"Meaning"->"The complete original object."|>|>];*)
(**)


(* ::Section:: *)
(*Define scan grid*)


(* ::Input:: *)
(*debugPrintEnabledFlag=False;*)
(*(*to fix with saturate value*)*)
(*If[iRICH==1,thetaMax=0.050];*)
(*If[iRICH==2,thetaMax=0.030];*)
(*oneMradToDegree=0.001/Degree;*)


(* ::Input:: *)
(*limMaxTrnsvrs=.;*)
(*limMinTrnsvrs=.;*)
(*limMinThrdDim=.;*)
(*limMaxTrnsvrs=.;*)
(*limMaxThrdDim=.;*)
(*offsetTrnsvrs=.;*)
(*offsetThrdDim=.;*)
(*minAccThrdDim=.;*)
(*minAccTrnsvrs=.;*)
(*maxScanTrnsvrs=.;*)
(*maxScanThrdDim=.;*)
(*(**)*)
(*solThrdDim=First@Solve[*)
(*offsetThrdDim+minAccThrdDim+(thrdDimAcc-minAccThrdDim)*(limMaxThrdDim0)/maxScanThrdDim*)
(*==*)
(*thrdDimAcc*)
(*,limMaxThrdDim0];*)
(*solTrnsvrs=First@Solve[*)
(*offsetTrnsvrs+minAccTrnsvrs+(trnsvrsAcc-minAccTrnsvrs)*(limMaxTrnsvrs0)/maxScanTrnsvrs*)
(*==*)
(*trnsvrsAcc*)
(*,limMaxTrnsvrs0];*)
(*(**)*)
(*limMaxThrdDim:=limMaxThrdDim0/.solThrdDim;*)
(*limMaxTrnsvrs:=limMaxTrnsvrs0/.solTrnsvrs;*)


(* ::Input:: *)
(*(*test track angle values with scan grid*)*)
(*(**)*)
(*limMinTrnsvrs:=0;*)
(*limMinThrdDim:=0;*)
(*maxScanTrnsvrs=4;*)
(*maxScanThrdDim=3;*)
(*minAccThrdDim=0.050;*)
(*minAccTrnsvrs=0.050;*)
(*offsetThrdDim=-0.050;*)
(*offsetTrnsvrs=-0.050;*)
(*scaleFactOffsetThrdDim=6/5;*)
(*scaleFactOffsetTrnsvrs=1.0;*)
(**)
(*usedTrackAngles={};*)
(*(**)*)
(*printD@limMaxTrnsvrs;*)
(*printD@limMaxThrdDim;*)
(*(**)*)
(*Do[*)
(*tTrnsvrs:=offsetTrnsvrs+minAccTrnsvrs+scaleFactOffsetTrnsvrs*(trnsvrsAcc-minAccTrnsvrs)*(kTrnsvrs)/maxScanTrnsvrs;*)
(*tThrdDim:=offsetThrdDim+minAccThrdDim+scaleFactOffsetThrdDim*(thrdDimAcc-minAccThrdDim)*(kThrdDim)/maxScanThrdDim;*)
(*Print[" ============================================ "];*)
(*printD[{limMinTrnsvrs,kTrnsvrs,limMaxTrnsvrs,"         ",nf3@tTrnsvrs}];*)
(*printD[{limMinThrdDim,kThrdDim,limMaxThrdDim,"         ",nf3@tThrdDim}];*)
(*AppendTo[usedTrackAngles,{tThrdDim,tTrnsvrs}];*)
(*,{kTrnsvrs,limMinTrnsvrs,limMaxTrnsvrs}*)
(*,{kThrdDim,limMinThrdDim,limMaxThrdDim}*)
(*];*)
(*Print@TableForm@nf3@usedTrackAngles;*)
(*Print@Graphics[{*)
(*Red,PointSize[0.06],Point@usedTrackAngles},Axes->True,GridLines->Automatic,AspectRatio->Automatic,PlotRange->{{0,.301},{0,.251}*)
(*}];*)
(*(**)*)


(* ::Section:: *)
(*TEST ONE SINGLE TRACK AND ITS CHERENKOV PHOTONS AT FIXED AZIMUTH*)


(* ::Input:: *)
(*(*=========================================================================*)*)
(*(* TEST: 1 fixed track, 1 fixed azimuth *)*)
(*(*=========================================================================*)bigBanner["ONE SINGLE TRACK AND ITS CHERENKOV PHOTONS AT FIXED AZIMUTH"];*)
(*numPhoAlongTrack=11;*)
(*numPhoInAzimuth=1;(* must be 1, here only one azimuth! *)*)
(*azimuthAngleTwist=0;(*(1.5\[Pi]/2)/Degree//N;*)*)
(*thetaX=0.075;(*test*)*)
(*thetaY=0.075;(*test*)*)
(*(**)*)
(*mySourceFindFocus={CherenkovPhotonsXYTrack[thetaMax/Degree,numPhoAlongTrack,numPhoInAzimuth,thetaX,thetaY,0,1,azimuthAngleTwist]};*)
(*(* Remove the Quartz as it block the rays !@#$% *)*)
(*opticalSystemLHCbRICHFindFocus=Quiet[{mySourceFindFocus,myOptics}];*)
(*traced=TurboPlot[opticalSystemLHCbRICHFindFocus,SequentialTrace->False];*)
(*(*traced=TurboTrace[opticalSystemLHCbRICHFindFocus,SequentialTrace\[Rule]False];*)*)
(*focus=FindFocus[traced,Frame->True,(*Show->True,*)Show->False];*)
(*Print[focus];*)
(*Print["   FocalPoint 3D coordinates       => ",FocalPoint/.focus];*)
(*Print["   WeightedSpotSize => ",WeightedSpotSize/.focus];*)
(*Print["   SpotSize         => ",SpotSize/.focus];*)
(*Print["   BackFocalLength  => ",BackFocalLength/.focus];*)
(*(* It works! long ouput *)*)
(*FindIntensity[traced,ImageSize->Full];*)
(**)


(* ::Section:: *)
(*Track and azimuth scan*)


(* ::Input:: *)
(*(*=========================================================================*)*)
(*(* scan tracks, numPhoInAzimuth in azimuth *)*)
(*(*=========================================================================*)*)
(*limMinTrnsvrs:=0;*)
(*limMinThrdDim:=0;*)
(*maxScanTrnsvrs=4;*)
(*maxScanThrdDim=3;*)
(*minAccThrdDim=0.050;*)
(*minAccTrnsvrs=0.050;*)
(*offsetThrdDim=-0.050;*)
(*offsetTrnsvrs=(*-0.050*)0.0;*)
(*scaleFactOffsetThrdDim=6/5;*)
(*scaleFactOffsetTrnsvrs=1.0;*)
(*(**)*)
(*numPhoAlongTrack=7;*)
(*numPhoInAzimuth=(*12(**4*)*3*)24;*)
(*(**)*)
(*resFocus={};*)
(*resSpotSize={};*)
(*allSources={};*)
(*allTracedTracks={};*)
(*usedTrackAngles={};*)
(*allResults={};*)
(**)
(*debugOptimizationScanFlag=False;*)
(**)
(*(**)*)
(*Do[*)
(*(**)*)
(*tTrnsvrs:=offsetTrnsvrs+minAccTrnsvrs+(trnsvrsAcc-minAccTrnsvrs)*(kTrnsvrs)/maxScanTrnsvrs;*)
(*tThrdDim:=offsetThrdDim+minAccThrdDim+(thrdDimAcc-minAccThrdDim)*(kThrdDim)/maxScanThrdDim;*)
(*bigBanner[" NEW TRACK : ", "tTrnsvrs",tTrnsvrs,"   ","tThrdDim",tThrdDim];*)
(*(**)*)
(*Print[" ============================================ "];*)
(*printD[{limMinTrnsvrs,kTrnsvrs,limMaxTrnsvrs,"         ",nf3@tTrnsvrs}];*)
(*printD[{limMinThrdDim,kThrdDim,limMaxThrdDim,"         ",nf3@tThrdDim}];*)
(*(**)*)
(*Do[*)
(*Print[" azimuthAngleTwist = ",azimuthAngleTwist];*)
(*mySourceFindFocus={*)
(*CherenkovPhotonsXYTrack[(thetaMax)/Degree,numPhoAlongTrack,1,tTrnsvrs,tThrdDim,0,1,azimuthAngleTwist]*)
(*};*)
(*(* the next ... seems to fail in the AnalyzeSystem *)*)
(*opticalSystemLHCbRICHFindFocus={mySourceFindFocus,myOptics};*)
(*If[debugOptimizationScanFlag==True,*)
(*traced=TurboPlot[opticalSystemLHCbRICHFindFocus,SequentialTrace->False]*)
(*,*)
(*traced=TurboTrace[opticalSystemLHCbRICHFindFocus,SequentialTrace->False]*)
(*];*)
(*focus=FindFocus[traced,Frame->True,(*Show->True,*)Show->False];*)
(*(**)*)
(*AppendTo[usedTrackAngles,{tTrnsvrs,tThrdDim,azimuthAngleTwist}];*)
(*AppendTo[allTracedTracks,tracedTrack];*)
(*AppendTo[allSources,mySourceFindFocus];*)
(*AppendTo[resFocus,FocalPoint/.focus];*)
(*AppendTo[resSpotSize,SpotSize/.focus];*)
(*(**)*)
(*If[debugOptimizationScanFlag==True,*)
(*Print["   FocalPoint       => ",FocalPoint/.focus];*)
(*Print["   WeightedSpotSize => ",WeightedSpotSize/.focus];*)
(*Print["   SpotSize         => ",SpotSize/.focus];*)
(*Print["   BackFocalLength  => ",BackFocalLength/.focus];*)
(*];*)
(*(**)*)
(*,{azimuthAngleTwist,0,(360-epsilonQuantum),(360/numPhoInAzimuth)}*)
(*];*)
(*(**)*)
(*,{kTrnsvrs,limMinTrnsvrs,limMaxTrnsvrs},{kThrdDim,limMinThrdDim,limMaxThrdDim}*)
(*];*)
(*(**)*)


(* ::Section:: *)
(*ELAB results*)


(* ::Input:: *)
(*Print@TableForm@nf3@usedTrackAngles;*)
(*Print@Graphics[{*)
(*Red,PointSize[0.06],Point@Transpose[Transpose[usedTrackAngles][[1;;2]]]},Axes->True,GridLines->Automatic,AspectRatio->Automatic,PlotRange->{{0,.301},{0,.251}*)
(*}];*)
(*allResults={usedTrackAngles,resFocus,resSpotSize};*)
(*Dataset[listInfo[allResults]]*)
(*allResultsSplit=Partition[Transpose[allResults],numPhoInAzimuth]//Map[Transpose];*)
(*numTracksCalculated=Length@allResultsSplit;*)


(* ::Input:: *)
(*Dataset[listInfo[allResultsSplit]]*)
(*Do[*)
(*Print[" ==================================== allResults block # ",i];*)
(*Print@TableForm@Transpose@nf6@allResultsSplit[[i]];*)
(*Print@Graphics3D[Point@allResultsSplit[[i]][[2]],PlotRange->plotRange3D,Axes->True,AspectRatio->Automatic];*)
(*,{i,1,numTracksCalculated}]*)


(* ::Input:: *)
(**)
(*ListPlot[resSpotSize,GridLines->{Table[1+k*numPhoInAzimuth/2,{k,1,2*numTracksCalculated}]}]*)
(**)


(* ::Input:: *)
(*(*resFocusSaveThree=resFocus;*)
(*resSpotSizeSaveThree=resSpotSize;*)
(*allSourcesSaveThree=allSources;*)
(*allTracedTracksSaveThree=allTracedTracks;*)*)
(*printD@numPhoAlongTrack;*)
(*printD@numPhoInAzimuth;*)
(*printD@numTracksCalculated;*)
(*printD[Dimensions/@{resFocus,resSpotSize,allSources,allTracedTracks}];*)
(*printD[Head/@First/@{resFocus,resSpotSize,allSources,allTracedTracks}];*)
(*(*printD[FullForm/@First/@{resFocus,resSpotSize,allSources,allTracedTracks}];*)*)


(* ::Input:: *)
(*Histogram[Transpose[resFocus][[1]],40]*)
(*Max[Transpose[resFocus][[1]]]-Min[Transpose[resFocus][[1]]]*)
(*(**)*)
(*Histogram[Transpose[resFocus][[2]],40]*)
(*Max[Transpose[resFocus][[2]]]-Min[Transpose[resFocus][[2]]]*)
(*(**)*)
(*Histogram[Transpose[resFocus][[3]],40]*)
(*Max[Transpose[resFocus][[3]]]-Min[Transpose[resFocus][[3]]]*)
(*(**)*)
(*MinMax/@Transpose[resFocus]*)
(*Map[(#[[2]]-#[[1]])&,MinMax/@Transpose[resFocus]]*)


(* ::Input:: *)
(*clusteredData=FindClusters[resFocus,numTracksCalculated];*)
(*Dimensions@clusteredData*)
(*Length@clusteredData*)
(*Map[Length,clusteredData]*)
(*Total@Map[Length,clusteredData]*)
(*ListPlot3D[clusteredData]*)


(* ::Section:: *)
(*Fit*)


(* ::Input:: *)
(*numPhoInAzimuth*)
(*numTracksCalculated*)
(*numPhoInAzimuth*numTracksCalculated*)


(* ::Input:: *)
(*listInfo[resFocus]*)


(* ::Input:: *)
(*Clear[x2,x3,dataPartitionedByTrack,dataOneSingleTrack];*)
(**)
(*dataPartitionedByTrack=Partition[resFocus,numPhoInAzimuth](*break in blocks according on the number of photons generated for every track*);*)
(**)
(*threshold=0;(*by hand so far*)*)
(*allParamValues={};*)
(**)
(*WithCleanup[*)
(*Do[*)
(*dataOneSingleTrack=dataPartitionedByTrack[[i]];*)
(*Print@Length@dataOneSingleTrack;*)
(*selectedData=Select[dataOneSingleTrack,#[[1]]>threshold&];*)
(*fit=LinearModelFit[selectedData[[All,{2,3,1}]],{x2,x3},{x2,x3}];*)
(*printD[fit["BestFit"]];*)
(*printD[fit["ParameterEstimates"]];*)
(*Print[Grid[Transpose[{#,fit[#]}&[{"AdjustedRSquared","AIC","BIC","RSquared"}]],Alignment->Left]];*)
(*Print[paramValues=fit["BestFitParameters"]];*)
(*AppendTo[allParamValues,paramValues];*)
(*Print@Show[*)
(*ListPointPlot3D[dataOneSingleTrack,PlotStyle->{Red,AbsolutePointSize[3]},AxesLabel->{"beam","trnsvrs","thirdDim"},PlotRange->plotRange3D,AspectRatio->Automatic,ViewProjection->"Orthographic"],*)
(*ParametricPlot3D[{fit[x2,x3],x2,x3},*)
(*{x2,Min[dataOneSingleTrack[[All,2]]]-500,Max[dataOneSingleTrack[[All,2]]]+500},{x3,Min[dataOneSingleTrack[[All,3]]]-500,Max[dataOneSingleTrack[[All,3]]]+500},*)
(*Mesh->None,PlotStyle->Opacity[0.4],PlotRange->plotRange3D]*)
(*];*)
(*printD@Min[dataOneSingleTrack[[All,2]]];*)
(*printD@Max[dataOneSingleTrack[[All,2]]];*)
(*printD@Min[dataOneSingleTrack[[All,3]]];*)
(*printD@Max[dataOneSingleTrack[[All,3]]];*)
(*,{i,1, numTracksCalculated}];*)
(*,*)
(*Clear[dataOneSingleTrack]*)
(*];*)


(* ::Input:: *)
(*ListPlot/@Transpose[allParamValues]*)


(* ::Input:: *)
(*Histogram[#,40]&/@Transpose[allParamValues]*)


(* ::Input:: *)
(**)


(* ::Input:: *)
(*dataShow=dataPartitionedByTrack;*)
(*colors=ColorData["Rainbow"]/@Rescale[Range[Length@dataShow]];*)
(*(*colors={Red,Blue,Green,Orange,Purple,Cyan,Black};*)*)
(*Graphics3D[MapThread[{AbsolutePointSize[5],#1,Point[#2]}&,{colors,dataShow}],Axes->True]*)


(* ::Input:: *)
(*paramAssoc=AssociationThread[{"Intercept","x2Coefficient","x3Coefficient"},fit["BestFitParameters"]]*)
(*paramRules=Thread[{1,x2,x3}->fit["BestFitParameters"]]*)
(*{c,a,b}={1,x2,x3}/. paramRules;*)
(*{c,a,b}=fit["BestFitParameters"];*)


(* ::Subsection:: *)
(*fitted plane L*)


(* ::Input:: *)
(*Graphics3D[Point/@dataPartitionedByTrack[[1;;4]]]*)


(* ::Input:: *)
(*centroidL=Median/@Transpose[Flatten[dataPartitionedByTrack[[1;;4]],1]]*)
(*{zScreenL,xScreenL}*)


(* ::Input:: *)
(*pars=Median/@Transpose[allParamValues[[1;;4]]];(*magic numbers to fix*)*)


(* ::Input:: *)
(*Print[plot=Show[*)
(*ListPointPlot3D[resFocus,PlotStyle->{Red,AbsolutePointSize[3]},AxesLabel->{"beam","trnsvrs","thirdDim"},PlotRange->plotRange3D,AspectRatio->Automatic,ViewProjection->"Orthographic"]*)
(*,*)
(*Graphics3D[{Cyan,AbsolutePointSize[30],Point[centroidL]}]*)
(*,*)
(*ParametricPlot3D[{pars[[1]]+pars[[2]] x2+pars[[3]] x3,x2,x3},*)
(*{x2,Min[resFocus[[All,2]]]-500,Max[resFocus[[All,2]]]+500},{x3,Min[resFocus[[All,3]]]-500,Max[resFocus[[All,3]]]+500},*)
(*Mesh->None,PlotStyle->Opacity[0.4],PlotRange->plotRange3D]*)
(*]];*)
(*exportGraphicsToPDF[plot,"optics-focusing-3DView-fittedPlaneL","",""]*)


(* ::Subsection:: *)
(*fitted plane H*)


(* ::Input:: *)
(**)
(*Graphics3D[Point/@dataPartitionedByTrack[[9;;]]]*)


(* ::Input:: *)
(*centroidH=Median/@Transpose[Flatten[dataPartitionedByTrack[[9;;]],1]]*)
(*{zScreenH,xScreenH}*)


(* ::Input:: *)
(*pars=Median/@Transpose[allParamValues[[9;;]]];(*magic numbers to fix*)*)


(* ::Input:: *)
(*Print[plot=Show[*)
(*ListPointPlot3D[resFocus,PlotStyle->{Red,AbsolutePointSize[3]},AxesLabel->{"beam","trnsvrs","thirdDim"},PlotRange->plotRange3D,AspectRatio->Automatic,ViewProjection->"Orthographic"]*)
(*,*)
(*Graphics3D[{Cyan,AbsolutePointSize[30],Point[centroidH]}]*)
(*,*)
(*ParametricPlot3D[{pars[[1]]+pars[[2]] x2+pars[[3]] x3,x2,x3},*)
(*{x2,Min[resFocus[[All,2]]]-500,Max[resFocus[[All,2]]]+500},{x3,Min[resFocus[[All,3]]]-500,Max[resFocus[[All,3]]]+500},*)
(*Mesh->None,PlotStyle->Opacity[0.4],PlotRange->plotRange3D]*)
(*]];*)
(*exportGraphicsToPDF[plot,"optics-focusing-3DView-fittedPlaneH","",""]*)


(* ::Subsubtitle:: *)
(*OTTO FIGURE*)


(* ::Input:: *)
(*(*Length@resFocus*)
(*sortdata=Partition[resFocus,numPhoInAzimuth];*)
(*Dimensions@sortdata*)
(*Table[p[i]=sortdata[[i,All,All]];Dimensions[p[i]],{i,1,4}]*)*)
(*(**)*)
(**)
(**)
(*(*optimizedFocalSurfacePointsbroken=Graphics3D[*)
(*(*{Red, PointSize[0.005],Point[resFocus]}*)*)
(*{*)
(*{Red,PointSize[0.01],Point@p[1]},*)
(* {Cyan,PointSize[0.01],Point@p[2]},*)
(*{Yellow,PointSize[0.01],Point@p[3]},*)
(*{Green,PointSize[0.01],Point@p[4]}*)
(*}*)
(*,Axes\[Rule]True,Boxed\[Rule]True,AxesStyle\[Rule]Directive[GrayLevel[0],AbsoluteThickness[2]]]*)*)


(* ::Input:: *)
(*Clear[optimizedFocalSurfacePoints]*)
(*optimizedFocalSurfacePoints[ps_:5,col_:Black]:=*)
(*Graphics3D[{col,AbsolutePointSize[ps],Point[resFocus]},AspectRatio->Automatic]*)
(*optimizedFocalSurfacePoints[]*)
(*optimizedFocalSurfacePoints[8]*)
(*optimizedFocalSurfacePoints[8,Red]*)
(*optimizedFocalSurfacePoints[3,Blue]*)
(*optimizedFocalSurfacePoints[6,RGBColor[0.2,0.5,0.9]]*)


(* ::Input:: *)
(*plot=TurboPlot[opticalSystemLHCbRICHFindFocus,PlotType->Full3D,*)
(*AppendGraphics->Graphics3D[MapThread[{AbsolutePointSize[5],#1,Point[#2]}&,{colors,dataShow}],Axes->True],*)
(*OutputType->StandardGraphics]*)
(*exportGraphicsToPDF[plot,"optics-focusing-3DView","",""]*)
(**)


(* ::Input:: *)
(**)


(* ::Input:: *)
(*plot=TurboPlot[opticalSystemLHCbRICHFindFocus,PlotType->Full3D,AppendGraphics->optimizedFocalSurfacePoints[4,Red],OutputType->StandardGraphics]*)


(* ::Input:: *)
(*plot=Show[plot,ViewPoint->Above,Axes->True]*)
(*exportGraphicsToPDF[plot,"optics-focusing-3DView-Rulers","",""]*)


(* ::Input:: *)
(*v0={2,-2,2};*)
(**)
(*Manipulate[Show[plot,*)
(*ViewPoint->RotationMatrix[phiz,{0,0,1}] . RotationMatrix[phiy,{0,1,0}] . RotationMatrix[phix,{1,0,0}] . v0,*)
(*ViewVertical->{0,0,1}],*)
(*{{phix,0,"x rotation"},0,2 Pi},{{phiy,0,"y rotation"},0,2 Pi},{{phiz,0,"z rotation"},0,2 Pi}]*)


(* ::Input:: *)
(*v0={2,-2,2};*)
(**)
(*Manipulate[Show[plot,ViewPoint->RotationMatrix[phiz,{0,0,1}] . RotationMatrix[phiy,{0,1,0}] . RotationMatrix[phix,{1,0,0}] . v0],{{phix,0,"x rotation"},0,2 Pi},{{phiy,0,"y rotation"},0,2 Pi},{{phiz,0,"z rotation"},0,2 Pi}]*)


(* ::Input:: *)
(*Manipulate[Show[plot,ImageSize->Large,ViewPoint->RollPitchYawMatrix[{\[Alpha],\[Beta],\[Gamma]}] . {1,1,0}],{\[Alpha],0,2 Pi},{\[Beta],0,2 Pi},{\[Gamma],0,2 Pi}]*)
(**)


(* ::Input:: *)
(*Show[plot,ViewPoint->{1.3,-2.4,2.}]*)


(* ::Input:: *)
(*Show[plot,ViewPoint->{0,0,\[Infinity]}]*)


(* ::Input:: *)
(*Show[plot,ViewPoint->{0,-\[Infinity],0}]*)


(* ::Input:: *)
(*Show[plot,ViewPoint->{-\[Infinity],0,0}]*)


(* ::Input:: *)
(**)
(**)
(**)


(* ::Input:: *)
(*If[iRICH==1,*)
(*axesLabels={"z (mm) beam-line","V (mm)","H (mm)"}*)
(*];*)
(*If[iRICH==2,*)
(*axesLabels={"z (mm) beam-line","H (mm)","V (mm)"}*)
(*];*)


(* ::Input:: *)
(*plot=AnalyzeSystem[opticalSystemLHCbRICHFindFocus,*)
(*AspectRatio->Automatic,*)
(*Axes->True,*)
(*AxesEdge->{{-1,-1},{-1,-1},{-1,-1}},*)
(*AxesLabel->axesLabels,*)
(*(*AxesLabel->{Style[(mm),Bold],Style[(mm),Bold],Style[(mm),Bold]},*)*)
(*AxesOrigin->{plotRange3D[[1]][[1]],0,0},*)
(*AxesStyle->Thick,*)
(*Background->White,*)
(*ColorView->SourceID,*)
(*Frame->True,*)
(*FrameBox->True,*)
(*(*FrameStyle->Directive[Orange,12],*)*)
(*FrameTicks->Automatic,*)
(*ImageSize->Large,*)
(*LabelStyle->Directive[Background->White,(*Red,*)FontFamily->"Helvetica",Bold,16],*)
(*OutputType->StandardGraphics,*)
(*ShowLabels->False,*)
(*ShowRange->All(*{1,2,3,4}*),*)
(*PlotLabel->Style[plotTitleString,Bold,Blue],*)
(*PlotRange->plotRange3D,*)
(*(*PlotType->TopView,*)*)
(*PlotType->Full3D,*)
(*ViewVertical->{0,0,1},*)
(*(*ViewCenter\[Rule]{0.5`,0.5`,0.5`},*)*)
(*ViewPoint->{0,0,Infinity},*)
(*(*ViewAngle->Automatic,*)*)
(*ViewProjection->"Perspective",(*ViewProjection\[Rule]"Orthographic",*)*)
(*AppendGraphics->optimizedFocalSurfacePoints[8,Red],*)
(*Epilog->{*)
(*Text[Style["Vertical Up",Green,16,Bold],{0.9,0.9},{-1,0}],*)
(*Text[Style["Beam Line",Green,16,Bold],{-0.15,0.55},{-0.15,0},{0,1}],*)
(*{Thick,Green,Arrow[{{-0.2,0.05},{-.2,.5}}]},*)
(*{Thick,Green,Arrow[{{0.4,0.95},{1.1,.95}}]}*)
(*}*)
(*];*)
(*(**)Show[plot]*)


(* ::Input:: *)
(**)


(* ::Input:: *)
(*view=Options[#,{ViewPoint,ViewVertical,ViewAngle,ViewCenter}]& @plot*)
(*Show@plot*)


(* ::Input:: *)
(*exportGraphicsToPDF[plot,"ottoPlot","optics",tagString]*)


(* ::Input:: *)
(*(*At end of session*)*)
(*(*stateVars={params,data,fitResult,cache,myFunction};*)
(*DumpSave["state.mx",stateVars];*)
(**)
(*Needs["MyPackage`"];   (*if applicable*)*)
(*Get["state.mx"];*)*)
(**)


(* ::Input:: *)
(*checkNewCreatedSymbols[]*)


(* ::Subsubtitle:: *)
(*OPTIMIZE - to be fixed*)


(* ::Input:: *)
(*vertSize=200;*)
(*sys={Move[DistortionGrid[PointOfRays[5,NumberOfRays->4],*)
(*{vertSize,1000},{5,3}],{0,vertSize,00}],Drop[myOptics,{}]};*)
(*(*sysAna=AnalyzeSystem[sys,RayPointSize->4];*)*)
(*(*imagefocus=FindFocalSurface[sys];*)*)
(*sysAna=TurboPlot[sys,RayPointSize->9];*)
(*imagefocus=FindFocus[sysAna]*)


(* ::Input:: *)
(**)
(*sys/.imagefocus*)


(* ::Input:: *)
(*AnalyzeSystem[opticalSystemLHCbRICHFindFocus/.focus,PlotType->TopView,SequentialTrace->False,GridLines->Automatic,Frame->True,FrameTicks->Automatic];*)
(*AnalyzeSystem[opticalSystemLHCbRICHFindFocus/.imagefocus,PlotType->TopView,SequentialTrace->False,GridLines->Automatic,Frame->True,FrameTicks->Automatic];*)


(* ::Input:: *)
(*AnalyzeSystem[opticalSystemLHCbRICHFindFocus/.imagefocus,PlotType->TopView,SequentialTrace->False,GridLines->Automatic,Frame->True,FrameTicks->Automatic];*)


(* ::Input:: *)
(*AnalyzeSystem[opticalSystemLHCbRICHFindFocus/.imagefocus,Frame->True,FrameTicks->Automatic,Axes->True];*)


(* ::Title:: *)
(*MORE OPTICS ANALYSYS*)


(* ::Subtitle:: *)
(*MANIPULATE SYSTEM*)


(* ::Input:: *)
(*ManipulateSystem[{myOptics,mySource}*)
(*,ImageSize->Medium*)
(*,PlotType->Full3D*)
(*(*,Epilog->Show@Graphics3D@Point@centroidL*)*)
(*(*,PlotType->TopView*)*)
(*(*,"PlotType takes TopView, FrontView, SideView, Full3D, RealTime3D, Off, Surface, and ShadowProject as values. "*)*)
(*(*PlotType->FrontView,PlotRange->{{500,4000},All},*)*)
(*(*PlotType->TopView,PlotRange->{{9500,12000},{-500,4500}},*)*)
(*,AspectRatio->Automatic*)
(*,ShowSliders->*)
(*{*)
(*xScreenHVar,*)
(*zScreenHVar,*)
(*tiltScreenHVar,*)
(*(**)
(*sizeThrdDimScreenHVar,*)
(*sizeTrnsvrsScreenHVar,*)
(**)*)
(*xScreenLVar,*)
(*zScreenLVar,*)
(*tiltScreenLVar*)
(*(*,*)
(*sizeThrdDimScreenLVar,*)
(*sizeTrnsvrsScreenLVar,*)
(**)*)
(*(*zSecMirHVar,*)
(*xSecMirHVar,*)
(*tiltSecMirHVar,*)
(*zSecMirLVar,*)
(*xSecMirLVar,*)
(*tiltSecMirLVar*)*)
(*}*)
(*(*,SymbolicValues\[Rule]{*)
(*tiltPriMirHVar\[Rule]{-15.5},*)
(*tiltPriMirLVar\[Rule]{-1.0},*)
(*zScreenHVar\[Rule]{11340},*)
(*zScreenLVar\[Rule]{3610}*)
(*}*)*)
(*(*,SymbolicRanges\[Rule]{*)
(*tiltPriMirHVar\[Rule]{-17.5,-13.5},*)
(*tiltPriMirLVar\[Rule]{-2.0,0.0},*)
(*zScreenHVar\[Rule]{11340-300,11340+300},*)
(*zScreenLVar\[Rule]{3610-300,3610+300}*)
(*}*)*)
(*(*,{SymbolicValues\[Rule]{tiltPriMirHVar\[Rule]-15.5`,tiltPriMirLVar\[Rule]-1.`,tiltScreenHVar\[Rule]56.`,tiltScreenLVar\[Rule]60.`,tiltSecMirHVar\[Rule]18.`,tiltSecMirLVar\[Rule]30.`,xPriMirHVar\[Rule]0.`,xPriMirLVar\[Rule]0.`,xScreenHVar\[Rule]3610.`,*)
(*xScreenLVar\[Rule]3100.`,*)
(*xSecMirHVar\[Rule]1770.`,xSecMirLVar\[Rule]300.`,zPriMirHVar\[Rule]11558.9`,zPriMirLVar\[Rule]11608.9`,zScreenHVar\[Rule]10820.`,*)
(*zScreenLVar\[Rule]11340.`,*)
(*zSecMirHVar\[Rule]9750.`,zSecMirLVar\[Rule]9730.`,radiusSecMirLVar\[Rule]0.`,radiusSecMirHVar\[Rule]0.`},SymbolicRanges\[Rule]{tiltPriMirHVar\[Rule]{-17.5,-13.5`,1},tiltPriMirLVar\[Rule]{-2.`,0`},tiltScreenHVar\[Rule]{0.56`,112},tiltScreenLVar\[Rule]{0.6`,120},tiltSecMirHVar\[Rule]{0.18`,36},tiltSecMirLVar\[Rule]{0.3`,60},xPriMirHVar\[Rule]{-10,10},xPriMirLVar\[Rule]{-10,10},xScreenHVar\[Rule]{36,7220},xScreenLVar\[Rule]{3100-300,3100+300},*)
(*xSecMirHVar\[Rule]{17,3540},xSecMirLVar\[Rule]{3,600},zPriMirHVar\[Rule]{115,23118},zPriMirLVar\[Rule]{116,23218},zScreenHVar\[Rule]{108,21640},*)
(*zScreenLVar\[Rule]{11340-300,11340+300},*)
(*zSecMirHVar\[Rule]{97,19500},zSecMirLVar\[Rule]{97,19460},radiusSecMirLVar\[Rule]{-10,10},radiusSecMirHVar\[Rule]{-10,10}}}*)
(**)*)
(*(*,NewWindow->True*)*)
(*]*)


(* ::Input:: *)
(*centroidL*)
(*{zScreenL,xScreenL}*)
(*{zScreenLNew,xScreenLNew}={centroidL[[1]],centroidL[[2]]}*)
(**)


(* ::Input:: *)
(*centroidH*)
(*{zScreenH,xScreenH}*)
(*{zScreenHNew,xScreenHNew}={centroidH[[1]],centroidH[[2]]}*)
(**)


(* ::Input:: *)
(*$OpticalSystemSettings*)


(* ::Text:: *)
(*{DynamicFrame[PlotType -> TopView]}, ShowSliders -> All, ShowEditor -> True, NewWindow -> True, "OpticalModelName" -> "OpticalMojuq", "FunctionTitle" -> "25", "OpticalFunctionID" -> "juq", SymbolicValues -> {radiusPriMirVar -> -11000., tiltPriMirVar -> 350., tiltQuartzPlateVar -> 61.02, tiltScreenVar -> 61.02, tiltSecMirVar -> 200., xPriMirVar -> 735.08, xQuartzPlateDistVar -> 3717.04, xScreenVar -> 3892., xSecMirVar -> 700., zPriMirVar -> 11508.9, zQuartzPlateDistVar -> 10664.1, zScreenVar -> 10761., zSecMirVar -> 9729., radiusSecMirVar -> 0.}]*)


(* ::Subtitle:: *)
(*CHROMATIC ERROR*)


(* ::Subsubtitle:: *)
(*INFO*)


(* ::Text:: *)
(*The  resolution  in  mass  is  thereby  directly  linked  to  the  angular  resolution  of the  detector.  *)
(*The  main  emphasis  for  all  the  Cherenkov  detectors  will  be  angular resolution.*)


(* ::Subsubtitle:: *)
(*SIM*)


(* ::Input:: *)
(*(*=================================================================================*)*)
(*(* Simplified chromatic: just use high-p tracks *)*)
(*(*=================================================================================*)*)
(*Clear@evalChromaticError;*)
(*evalChromaticError[num_,\[Lambda]CutL_,refNum_:1,sigmaOthersAll_:0,\[Lambda]CutH_:\[Lambda]Max]:=Module[{sigma,sigmaAll,numSel,benchmark,benchmarkAll,wavelnList,photonEnergies},*)
(*photonEnergies=generatePhotonEnergy[num];*)
(*Print[Histogram[photonEnergies,PlotLabel->" generated energy "]];*)
(*Print[Histogram[\[Lambda][photonEnergies],{0.9*\[Lambda]Min,1.1*\[Lambda]Max,10},PlotLabel->" generated waveln "]];*)
(*wavelnList=Select[\[Lambda][photonEnergies],#>=\[Lambda]CutL&];*)
(*sigma=StandardDeviation[1000*ArcCos[1/theRefrIndex[wavelnList]]];*)
(*sigmaAll=Sqrt[sigma^2+sigmaOthersAll^2];*)
(*numSel=Length@wavelnList;*)
(*benchmark=(sigma/Sqrt[numSel])*(Sqrt[num]/Sqrt[refNum]);*)
(*benchmarkAll=(sigmaAll/Sqrt[numSel])*(Sqrt[num]/Sqrt[refNum]);*)
(*Print[{num,numSel,1.0*numSel*refNum/num,\[Lambda]CutL,sigma,benchmark}];*)
(*AppendTo[results,{num,1.0*numSel*refNum/num,\[Lambda]CutL,sigma,benchmark,sigmaAll,benchmarkAll,sigmaAll,benchmarkAll}];*)
(*Print[Histogram[wavelnList,{0.9*\[Lambda]Min,1.1*\[Lambda]Max,10},PlotLabel->" selected waveln "]];*)
(*Print[Histogram[1000*ArcCos[1/theRefrIndex[wavelnList]],{ halfOpenAngleMRad-2 , halfOpenAngleMRad+2 ,0.04},*)
(*Background->White,LabelStyle->Directive[Background->White,FontFamily->"Helvetica",Bold,20],Axes->{True,False},AxesLabel->{"mrad",""},ImageSize->Large]*)
(*];*)
(*displayHistoStats[ca=ArcCos[1/theRefrIndex[wavelnList]]*1000];*)
(*Return[ca];*)
(*];*)
(*(**)*)


(* ::Input:: *)
(*iRICH=0;*)
(*\[Lambda]Min=300;*)
(*\[Lambda]Max=700;*)
(*(*calcRICHYield["C4F10",\[Lambda]Min,\[Lambda]Max,1,"ZERO",nominalLengthRich1];*)*)
(*(*calcRICHYield["C4F10",\[Lambda]Min,\[Lambda]Max,1,"SIPMFBK",nominalLengthRich1];*)*)
(*(*calcRICHYield["C1F04",\[Lambda]Min,\[Lambda]Max,2,"ZERO",nominalLengthRich2];*)*)
(*(*calcRICHYield["C1F04",\[Lambda]Min,\[Lambda]Max,2,"SIPMFBK",nominalLengthRich2];*)*)
(*(**)*)
(*theRefrIndex[\[Lambda]_];*)
(*numberWavLenSpectrum[\[Lambda]_,\[Beta]_]:=(1-(1/(\[Beta]*theRefrIndex[\[Lambda]]))^2)/\[Lambda]^2;*)
(*integratedNumberWavLenSpectrum[\[Lambda]_,\[Beta]_]:=Evaluate@Re[theChrYieldConstant*theConstantWavLenFromToEnergy*Integrate[numberWavLenSpectrum[\[Lambda],\[Beta]],\[Lambda],Assumptions->\[Lambda]\[Element]Reals&&\[Beta]>0]];*)
(*numPho[beta_,\[Lambda]1_,\[Lambda]2_]:=Module[{x},*)
(*x=Max[0,Re[integratedNumberWavLenSpectrum[\[Lambda]2,beta]-integratedNumberWavLenSpectrum[\[Lambda]1,beta]]];*)
(*Return[x]*)
(*];*)
(*numPho[betaInfinity,\[Lambda]Min,\[Lambda]Max]*)
(*(**)*)


(* ::Input:: *)
(*results={};*)
(*photonEnergies={};*)
(*Do[evalChromaticError[100000,k,100,0(*Sqrt[(0.10)^2+(0.05)^2]*)],{k,\[Lambda]Min,\[Lambda]Max-epsilonQuantum,5000}];*)
(*bigBanner[" RESULTS "];*)
(*nicePrint[results,10,5]*)
(*trRes=Transpose[results];*)
(*totalNum=Graphics[{PointSize[0.02],Point[Transpose[{trRes[[3]],trRes[[2]]}]]},PlotRange->{0,101},ImageSize->Medium,AxesOrigin->{200,0}];*)
(*sigmaOne=Graphics[{PointSize[0.02],Point[Transpose[{trRes[[3]],trRes[[4]]}]]},PlotRange->{0,0.4},ImageSize->Medium,AxesOrigin->{200,0}];*)
(*sigmaRing=Graphics[{PointSize[0.02],Point[Transpose[{trRes[[3]],trRes[[5]]}]]},PlotRange->{0,0.1},ImageSize->Medium,AxesOrigin->{200,0}];*)
(*sigmaOneAll=Graphics[{PointSize[0.02],Point[Transpose[{trRes[[3]],trRes[[6]]}]]},PlotRange->{0,0.4},ImageSize->Medium,AxesOrigin->{200,0}];*)
(*sigmaRingAll=Graphics[{PointSize[0.02],Point[Transpose[{trRes[[3]],trRes[[7]]}]]},PlotRange->{0,0.1},ImageSize->Medium,AxesOrigin->{200,0}];*)
(*Row[{totalNum,sigmaOne,sigmaRing}]*)
(*Row[{totalNum,sigmaOneAll,sigmaRingAll}]*)
(*(**)*)
(*Export["C:\\TEMP\\chroma-cut-"<>fileNameTag<>".pdf",%,"PDF"]*)
(*Export["C:\\TEMP\\chroma-cut-"<>fileNameTag<>"-totalNum.pdf",totalNum,"PDF"]*)
(*Export["C:\\TEMP\\chroma-cut-"<>fileNameTag<>"-sigmaOne.pdf",sigmaOne,"PDF"]*)
(*Export["C:\\TEMP\\chroma-cut-"<>fileNameTag<>"-sigmaRing.pdf",sigmaRing,"PDF"]*)
(*Export["C:\\TEMP\\chroma-cut-"<>fileNameTag<>"-sigmaOneAll.pdf",sigmaOneAll,"PDF"]*)
(*Export["C:\\TEMP\\chroma-cut-"<>fileNameTag<>"-sigmaRingAll.pdf",sigmaRingAll,"PDF"]*)


(* ::Input:: *)
(*Do[evalChromaticError[10000,k,100,0(*Sqrt[(0.10)^2+(0.05)^2]*)],{k,\[Lambda]Min,\[Lambda]Max-epsilonQuantum,5000}];*)
(*Histogram@ca*)
(*caRef=ArcCos[1/theRefrIndex[wavLenMean]]*1000*)


(* ::Subsubtitle:: *)
(*Estimate*)


(* ::Input:: *)
(*(* Estimated Distributions *)*)
(*lims=MinMax[ca];*)
(*deltaLims=1;*)
(*numMaxEstimatedDistributions=2;*)
(*estimated\[ScriptCapitalD]=FindDistribution[ca,numMaxEstimatedDistributions]*)
(*report = FindDistribution[ca,numMaxEstimatedDistributions,All]*)
(*Show[Plot[PDF[First@estimated\[ScriptCapitalD],x],{x,ca[[1]]-deltaLims,ca[[2]]+deltaLims},PlotStyle->Directive[Thickness[0.01],Red]],Histogram[ca,{ca[[1]]-deltaLims,ca[[2]]+deltaLims,0.1},"PDF"]]*)


(* ::Input:: *)
(*(* Gaussian *)*)
(*lims=MinMax[ca];*)
(*deltaLims=1;*)
(*numMaxEstimatedDistributions=1;*)
(*params=FindDistributionParameters[ca,NormalDistribution[m,s]]*)
(*Show[Plot[PDF[NormalDistribution[m,s]/.params,x],{x,ca[[1]]-deltaLims,ca[[2]]+deltaLims},PlotStyle->Directive[Thickness[0.01],Red],ImageSize->Large],Histogram[ca,{40,60,0.2},"PDF"]]*)
(*estimated\[ScriptCapitalD]=FindDistribution[ca,numMaxEstimatedDistributions,TargetFunctions->{NormalDistribution}]*)
(*report = FindDistribution[ca,numMaxEstimatedDistributions,All]*)


(* ::Subsubtitle:: *)
(*Altre prove estimate*)


(* ::Input:: *)
(*params=FindDistributionParameters[ca,UniformDistribution[{a,b}]];*)
(*lmin=a/.params*)
(*lmax=b/.params*)
(*lmin+(1/3)*(lmax-lmin)*)


(* ::Input:: *)
(*nRuns=1000;*)
(*allRes={};*)
(*Do[*)
(*ca1=RandomChoice[ca,35];*)
(*Histogram[ca1,{0.1}];*)
(*params=FindDistributionParameters[ca1,UniformDistribution[{a,b}]];*)
(*lmin=a/.params;*)
(*lmax=b/.params;*)
(*res=lmin+(1/3)*(lmax-lmin);*)
(*AppendTo[allRes,res]*)
(*,{k,1,nRuns}*)
(*];*)
(*Histogram[allRes,{0.01}]*)
(*displayHistoStats[allRes]*)


(* ::Input:: *)
(**)
(*Mean[estimated\[ScriptCapitalD]]*)


(* ::Input:: *)
(*estimated\[ScriptCapitalD]=FindDistribution[ca(*, TargetFunctions\[Rule]{WeibullDistribution}*)]*)
(*pl1=Plot[PDF[estimated\[ScriptCapitalD]][x],{x,30,33}]*)
(*pl2=Histogram[ca,{30,33,0.1},"ProbabilityDensity"]*)


(* ::Input:: *)
(**)
(*Clear[estVal];*)
(*estVal[list_,n0_:30,s1_:0.0,s2_:0.0]:=Module[{\[Mu],\[Sigma],\[Sigma]m,n,res},*)
(*n=Length[list];*)
(*\[Mu]=Mean[list];*)
(*\[Sigma]=StandardDeviation[list];*)
(*res=Sqrt[\[Sigma]^2+s1^2+s2^2];*)
(*\[Sigma]m=res/Sqrt[n0];*)
(*Return[{n,\[Mu],\[Sigma],res,\[Sigma]m}]*)
(*];*)
(*num=10000;*)
(*photonEnergies=generatePhotonEnergy[num];*)
(*Print[Histogram[photonEnergies,PlotLabel->" generated energies "]];*)
(*calcChroma[\[Lambda]Min_,\[Lambda]Max_]:=Module[{res,partMom},*)
(*Print[Histogram[\[Lambda][photonEnergies],{\[Lambda]Min,\[Lambda]Max,10}]];*)
(*wavelnList=Select[\[Lambda][photonEnergies],(\[Lambda]Min<=#)&&(#<=\[Lambda]Max)&];*)
(*Print@Histogram[wavelnList,{\[Lambda]Min,\[Lambda]Max,10}];Print[Histogram[ArcCos[1/theRefrIndex[wavelnList]]*1000,{48,56,0.03},Background->White,LabelStyle->Directive[Background->White,FontFamily->"Helvetica",Bold,20],Axes->{True,False},AxesLabel->{"mrad",""},ImageSize->Large]];*)
(*histoDisplay[ArcCos[1/theRefrIndex[wavelnList]]*1000,halfOpenAngleMRad,True];*)
(*fact=4;*)
(*maxP=99;*)
(*Do[*)
(*Print[Histogram[Evaluate[Table[tpl[thePartMasses[[i]],partMom,wavelnList],{i,1,5}]],{0,56,0.3},Frame->Automatic,PlotLabel->N@partMom]];*)
(*Print[nfpm[res=           Map[          estVal[            #          ,31, 0.3,0.3                  ]     &,Table[tpl[thePartMasses[[i]],partMom,wavelnList],{i,1,5}]]                    ,3,2]];*)
(*AppendTo[results,res]*)
(*,{partMom,1,maxP,10}*)
(*];*)
(*];*)
(*results={};*)
(*calcChroma[300,700]*)


(* ::Input:: *)
(*(* BETA DISTRIBUTION??? *)*)
(*PDF[OrderDistribution[{UniformDistribution[{-(1/2),1/2}],n},1],x]*)
(*PDF[OrderDistribution[{UniformDistribution[{-(1/2),1/2}],n},2],x]*)
(*PDF[OrderDistribution[{UniformDistribution[{-(1/2),1/2}],n},3],x]*)


(* ::Subsubtitle:: *)
(*momentum evolution - da correggere*)


(* ::Input:: *)
(*Clear[fff,a,b];*)
(*fff[x_,a_,b_]=a*Exp[x/b];*)
(*sol=Solve[fff[0,a,b]==p1&&fff[10,a,b]==p2,{a,b}]/.C[1]->0*)
(*a=a/.sol[[1]];*)
(*b=b/.sol[[1]];*)
(*pp:=fff[p,a,b]/.p1->1/.p2->100*)
(*Print@pp*)
(*(**)*)
(*numPhoGoal=35;*)
(*maxHistoHig=1.001*theRefrIndex[\[Lambda]Min];*)
(*maxHistoHig=1.0015;*)
(*numFact=1000;*)
(*num=10000;*)
(*\[Lambda]CutL=300;*)
(*photonEnergies=generatePhotonEnergy[num];*)
(*Print[Histogram[photonEnergies,PlotLabel->" generated energy "]];*)
(*Print[Histogram[\[Lambda][photonEnergies],{0.9*\[Lambda]Min,1.1*\[Lambda]Max,10},PlotLabel->" generated waveln "]];*)
(*wavelnList=Select[\[Lambda][photonEnergies],#>=\[Lambda]CutL&];*)
(*(*******************************************************************************************)(*******************************************************************************************)*)
(*(* TO BE IMPROVED *)*)
(*(* IT IS CHROMATIC ONLY *)*)
(*(* THE SPECTRUM ALSO DEPENDS ON VELOCITY !!!!!! *)*)
(*(*******************************************************************************************)(*******************************************************************************************)*)
(*Do[*)
(*bigBanner["-"];*)
(*(**)*)
(*Print[Histogram[*)
(*Evaluate[*)
(*Table[tpl[thePartMasses[[i]],*)
(*        pp,*)
(*        wavelnList[[RandomInteger[{1,Length@wavelnList},Round[(numPhoGoal)*numPho[betaPart[thePartMasses[[i]],pp],\[Lambda]Min,\[Lambda]Max]]]]]]*)
(*,{i,1,5}]*)
(*]*)
(*,{0,1.1*halfOpenAngleMRad,1/4},*)
(*Frame->Automatic,PlotLabel->" p = "<>ToString[Round[N@pp,0.1]]<>" GeV --- \!\(\*SubscriptBox[\(\[Theta]\), \(c\)]\) (mrad) "]];*)
(*(**)*)
(*(**)
(*Print[Histogram[*)
(*Evaluate[*)
(*Table[1/Cos[0.001*tpl[thePartMasses[[i]],*)
(*pp,*)
(*wavelnList[[RandomInteger[{1,Length@wavelnList},Round[numFact*(numPhoGoal/First@res)*numPho[betaPart[thePartMasses[[i]],pp],\[Lambda]Min,\[Lambda]Max]]]]]]]*)
(*,{i,1,5}]*)
(*]*)
(*,{1,maxHistoHig,0.00001},*)
(*Frame\[Rule]Automatic,PlotLabel\[Rule]" p = "<>ToString[Round[N@pp,0.1]]<>" GeV --- 1/Cos[Subscript[\[Theta], c] ]",Background\[Rule]LightYellow]];*)
(**)*)
(*(**)*)
(*,{p,0,10,1}*)
(*];*)


(* ::Subtitle:: *)
(*RAYLEIGH SCATTERING*)


(* ::Input:: *)
(*analyzedSystem=AnalyzeSystem[{mySourceLine,Resonate[myOptics],myBoundary},SequentialTrace->False,Frame->True,FrameTicks->Automatic,Axes->True,*)
(*AxesEdge->{Automatic,Automatic,None},*)
(*AxesOrigin->{0,0,0},*)
(*AxesLabel->{Style[(mm),Bold],Style[(mm),Bold],Style[(mm),Bold]},*)
(*PlotLabel->Style[tagString,Large,Bold,Blue],*)
(*ColorView->SourceID*)
(*];*)


(* ::Title:: *)
(*work*)


(* ::Input:: *)
(*(**)*)


(* ::Input:: *)
(*centroidL*)
(**)
(*{zScreenL,xScreenL}*)
(**)
(*{zScreenLNew,xScreenLNew}={centroidL[[1]],centroidL[[2]]}*)


(* ::Input:: *)
(*centroidH*)
(**)
(*{zScreenH,xScreenH}*)
(**)
(*{zScreenHNew,xScreenHNew}={centroidH[[1]],centroidH[[2]]}*)
(**)


(* ::Input:: *)
(**)
(*?debugPrintD*)


(* ::Input:: *)
(*superClearSet[meanFocusingErrorAngleRingH,True,"",1,1,True];*)
(*superClearSet[meanFocusingErrorAngleRingL,True,"",1,1,True];*)
(*superClearSet[focusingErrorAngleRingH,True,"",1,1,True];*)
(*superClearSet[focusingErrorAngleRingL,True,"",1,1,True];*)
