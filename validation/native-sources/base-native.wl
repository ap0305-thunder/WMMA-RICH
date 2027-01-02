(* ::Package::"Tags"-><|"NoVariables" -> <|"Module" -> <|Enabled -> False|>|>, "PrefixPlus" -> <|Enabled -> False|>|>:: *)

(* ::Text::Initialization:: *)
(*This package/notebook defines several tools of Mathematica/Wolfram which I find useful and/or use later.*)


(* ::Title::Initialization::Closed:: *)
(*SETUP*)


(* ::Subtitle::Initialization::Closed:: *)
(*SETUP*)


(* ::Subsubtitle::Initialization:: *)
(*Additional general settings for any (complex) notebook*)


(* ::Title::Initialization:: *)
(*BASE*)


(* ::Subtitle:: *)
(*INIT PACKAGE*)


(* ::Input::Initialization:: *)
(* 2026-12-31: old commented code, unused variables and test lines that ran at each load deleted; the text before is in the tag v-1.20 *)



Print["*==================================================================================================*"];
Print["*||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||*"];
Print["***--- base ---***"];
Print["*VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV*"];
Print["*==================================================================================================*"];

BeginPackage["base`",{"myNotebookInit`"}] (**)
base::nodep = "Required dependency `1` is not available. Load or install it before loading base`.";
Print["*==================================================================================================*"  ];
Print["*||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||*"  ];
Print["***---                  LOADING base                                                                  ---***"  ];
Print["*VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV*"  ];
Print["*==================================================================================================*"  ];

(*---Explicit dependency check:myNotebookInit`---*)

If[!MemberQ[$Packages, "myNotebookInit`"],
 Quiet @ Check[
Needs["myNotebookInit`"  ], 
Message[base::nodep, "myNotebookInit`"]; 
Throw[$Failed, "PackageDependencyError"  ]
]
];

If[!NameQ["myNotebookInit`loadMyFile"], Message[base::nodep, "myNotebookInit`loadMyFile"
  ]; Throw[$Failed, "PackageDependencyError"]];


checkNewCreatedSymbols[]
showContextInfo[]

(*Once[*)myNotebookInit`loadMyFile["cellStyleDataRules.m"(*,$dirSWRoot*)](*,"Notebook"]*)

(*EXPORT*)
ceilingTrim::usage="ceilingTrim";
checkEqualRealNumbers::usage="checkEqualRealNumbers";
cleanNum::usage="cleanNum";
cleanText::usage="cleanText";
debugPrint::usage="debugPrint[expr, ...] prints its arguments when debugPrintEnabledFlag is True; when it is False the arguments are not evaluated.";
debugPrintD::usage="debugPrintD[expr] evaluates expr and returns its value; when debugPrintEnabledFlag is True it also prints expr = value (as printD).";
debugPrintEnabledFlag::usage="debugPrintEnabledFlag: True prints the diagnostics of debugPrint and debugPrintD (switch \"print diagnostics\" in the control panel of calculator.nb).";
dropFirst::usage="dropFirst";
edge::usage="edge";
eps::usage="eps";
epsilonQuantum::usage="epsilonQuantum";
errorFunction::usage="errorFunction"
exception::usage="exception";
exists::usage="exists";
findNotebooks::usage="findNotebooks[]";
insertCol::usage="insertCol";
insertRow::usage="insertRow";
matrixCore::usage="matrixCore";
matrixInfo::usage="matrixInfo";
myNicePrint::usage="myNicePrint";
nf0::usage="nf0";
nf1::usage="nf1";
nf2::usage="nf2";
nf3::usage="nf3";
nf4::usage="nf4";
nf5::usage="nf5";
nf6::usage="nf6";
nf::usage="nf";
nfPad::usage="nfPad";
nfl0::usage="nfl0";
nfl1::usage="nfl1";
nfl2::usage="nfl2";
nfl3::usage="nfl3";
nfl::usage="nfl";
nfpm0::usage="nfpm0";
nfpm1::usage="nfpm1";
nfpm2::usage="nfpm2";
nfpm3::usage="nfpm3";
nfpm4::usage="nfpm4";
nfpm5::usage="nfpm5";
nfpm6::usage="nfpm6";
nfpm::usage="nfpm";
nfpmPad::usage="nfpmPad";
nfpml0::usage="nfpml0";
nfpml1::usage="nfpml1";
nfpml2::usage="nfpml2";
nfpml3::usage="nfpml3";
nfpml::usage="nfpml";
nicePrint::usage="nicePrint";
niceSymbolsOrder::usage="niceSymbolsOrder";
normalizeString::usage="normalizeString";
numCol::usage="numCol";
numFormat::usage="numFormat";
numFormatPad::usage="numFormatPad";
numRow::usage="numRow";
partialSumToEnd::usage="partialSumToEnd";
printa1::usage="printa1";
printa::usage="printa";
prn::usage="prn";
reflect::usage="reflect[vec,normal] is the vector vec reflected by a plane with the unit normal vector normal. reflect[x0,y0,dirAxis,xAxis,yAxis] is the image {x,y} of the point {x0,y0} in the straight line through {xAxis,yAxis} with the direction dirAxis (of any length).";
reorderSymbols::usage="reorderSymbols";
rewrite::usage="rewrite";
rll::usage="rll";
roundDigits::usage="roundDigits";
roundFinal::usage="roundFinal[x] rounds a final result to 5 significant digits; roundFinal[x,step] rounds it to a multiple of step (0.1 for mm, 0.01 for the Cherenkov angles in mrad). Lists: element by element; a Quantity keeps its unit; integers, text and symbols are not changed. Only for what is printed or saved at the end, never inside a calculation.";
searchForGivenNames::usage="searchForGivenNames";
searchForGivenNamesAndPrint::usage="searchForGivenNamesAndPrint";
searchForGivenNamesRegExp::usage="searchForGivenNamesRegExp";
sll::usage="sll";
sortByColumn::usage="sortByColumn";
sortMatrixCols::usage="sortMatrixCols";
sortMatrixRows::usage="sortMatrixRows";
sumCol::usage="sumCol";
sumRow::usage="sumRow";
swap::usage="swap[{x,y}] gives {y,x}; swap[{{x1,y1},{x2,y2},...}] gives {{y1,x1},{y2,x2},...}: each pair of the list is swapped.";
tableOfContents::usage="tableOfContents";
takeFirstCol::usage="takeFirstCol";
takeFirstRow::usage="takeFirstRow";
taylor::usage="taylor";
testNumberFormat::usage="testNumberFormat";
tickFormat::usage="tickFormat";
vLookup::usage="vLookup";
vSum::usage="vSum";
valPlusMinus::usage="valPlusMinus";
variableize::usage="variableize";
interpolateInRange::usage="interpolateInRange[func,x] gives the value at x of a table func (an InterpolatingFunction); outside the range of the table, the value at its nearest end. No extrapolation.";
window::usage="window";


(* ::Input::Initialization:: *)

Begin["`Private`"] 
(* Begin Private Context *) 
versionTAG="v.07-05-2026"
(* End Private Context *)


(* ::Subtitle::Initialization::Closed:: *)
(*START*)


(* ::Section::Initialization::Closed:: *)
(*INIT*)


(* ::Input::Initialization:: *)
tableOfContents[notebook_]:=Module[{headerTypes,nb0,headerCells,tagHeaders},
(*Cell types to include in ToC*)
headerTypes="Title"|"Chapter"|"Subtitle"|"Subsubtitle"|"Section";
(*Find cells of the desired type and tag with their names*)
nb0=Import[notebook];
headerCells=Cases[nb0,Cell[_,headerTypes,___],Infinity];
tagHeaders=Map[Append[#,CellTags->#[[1]]]&,headerCells];
(*Export tagged cells*)
Export[notebook,ReplaceAll[nb0,Normal[AssociationThread[headerCells,tagHeaders]]]];
(*Generate styled hyperlinks for ToC*)
TableForm@Map[
If[MatchQ[#[[2]],"Chapter"],
Hyperlink[Style[#[[1]],RGBColor@{211/256,15/64,0},FontFamily->"Arial",FontTracking->"Plain",FontSize->20],{notebook,#[[1]]}],
If[MatchQ[#[[2]],"Subtitle"],
Hyperlink[Style["\t"<>#[[1]],RGBColor@{211/256,15/64,0},FontFamily->"Arial",FontTracking->"Plain",FontSize->18],{notebook,#[[1]]}],
If[MatchQ[#[[2]],"Subsubtitle"],
Hyperlink[Style["\t\t"<>#[[1]],RGBColor@{211/256,15/64,0},FontFamily->"Arial",FontTracking->"Plain",FontSize->16],{notebook,#[[1]]}],
Hyperlink[Style["\t\t\t"<>#[[1]],RGBColor@{53/64,51/128,1/256},FontFamily->"Arial",FontTracking->"Plain",FontSize->14],{notebook,#[[1]]}]
]
]
]&
,headerCells]
];


(* ::Subsubtitle::Initialization::Closed:: *)
(*SYSTEM Setup*)


(* ::Input::Initialization:: *)
(*2026-12-01: the "Start running" lines printed while loading are removed*)


(* ::Subsection::Initialization::Closed:: *)
(*general tools for variables management*)


(* ::Input::Initialization::"Tags"-><|"NoVariables" -> <|"Module" -> <||>|>|>:: *)
Unprotect[variableize];
ClearAll[variableize];
variableize[text_,prefix_:"id",suffix_:""]:=Module[{},
Symbol[
StringJoin[
prefix,
StringReplace[If[Length[prefix]==0,Decapitalize[text],Capitalize[text,"AllWords"]],Whitespace->""],
suffix
]
]
];
SetAttributes[variableize,Listable];
Protect[variableize];


(* ::Subtitle::Initialization:: *)
(*GENERAL*)


(* ::Subsubtitle::Initialization:: *)
(*DEBUG*)


(* ::Input::Initialization:: *)
(*2026-12-01: one definition of the debug prints for the whole project (before: also in RICH.wl and calculator.wl).
  debugPrintEnabledFlag is set by the switch "print diagnostics" of the control panel of calculator.nb.
  debugPrint does not evaluate its arguments when the flag is off; debugPrintD always evaluates its argument and
  returns its value (as printD), and prints it only when the flag is on.*)
debugPrintEnabledFlag=False;
ClearAll[debugPrint,debugPrintD];
SetAttributes[{debugPrint,debugPrintD},HoldAll];
debugPrint[input___]:=If[TrueQ[debugPrintEnabledFlag],Print[input]];
debugPrintD[x_]:=If[TrueQ[debugPrintEnabledFlag],myNotebookInit`printD[x],x];


(* ::Subsubtitle::Initialization::Closed:: *)
(*WOLFRAM MATHEMATICA workings*)


(* ::Input::Initialization:: *)
exception[cnt_, cntMax_, messageText_] :=
  Module[
    {}
    ,
    If[cnt < cntMax,
      Print[messageText];
      ,
      If[cnt == cntMax,
        Print["    STOP" <> messageText]
      ]
    ]
  ];


(* ::Input::Initialization:: *)
(* FIX 2027-01-02: it gave the texts "True" and "False", and an If with a text does nothing. Now it gives True or False *)
checkEqualRealNumbers[x_, y_, epsFact_:10] :=
  If[Abs[x - y] <= epsFact * $MachineEpsilon,
    True
    ,
    Print[" NOT Equal to within ", epsFact * $MachineEpsilon];
    False
  ];


(* ::Input::Initialization:: *)
findNotebooks[]:=If[$Notebooks,Quiet@FileNames["*.nb",NotebookDirectory[],2],{}];


(* ::Input::Initialization:: *)
cleanNum[v_] :=
  Module[
    {y}
    ,
    y = v /. s_String -> 0.0;
    Return[y];
  ];

SetAttributes[cleanNum, Listable];


(* ::Input::Initialization:: *)
ceilingTrim[dat_, ceiling_] :=
  If[dat > ceiling,
    ceiling
    ,
    dat
  ];

SetAttributes[ceilingTrim, Listable];


(* ::Input::Initialization:: *)
exists[x_List]:=If[Length[x]>0,x," n/a "];
exists[x_]:=x;


(* ::Input::Initialization:: *)
tickFormat[xmin_, xmax_, digits_, divisions_:10] :=
  Function[
      tickNumber
      ,
      {tickNumber, PaddedForm[Round[tickNumber, 0.01], {Max @ (Length
         @ IntegerDigits @ IntegerPart[#]& /@ (10^digits {xmin, xmax})), digits
        }]}
    ] /@ FindDivisions[{xmin, xmax}, divisions];


(* ::Subsubtitle::Initialization::Closed:: *)
(*pretty print*)


(* ::Input::Initialization:: *)

ClearAll[printa,printa1];
SetAttributes[{printa,printa1},HoldFirst];
printa1[var_]:=Module[{},Print["  >>>  ",SymbolName[Unevaluated[var]]];Print["  >>>  ",Evaluate[var]]];
printa[var_]:=Module[{},Print["  >>>  ",SymbolName[Unevaluated[var]]];Print["          >>>  ",Evaluate[var]]];

ClearAll[myNicePrint];
SetAttributes[myNicePrint,HoldAll];
myNicePrint[args__]:=Scan[Function[x,Print[Unevaluated[x]," = ",x],{HoldAll}],Hold[args]];
ClearAll[myPrint];
SetAttributes[myPrint,HoldAll];
myPrint[args___]:=Do[Print[Extract[Hold[args],i,HoldForm],"=",List[args][[i]]],{i,Length[List[args]]}];
ClearAll[prn];
SetAttributes[prn,{HoldAll,Listable}];
prn[arg_]:=Print[HoldForm[arg]," = ",arg];
prn[args___]:=prn[{args}];
nicePrint[whattooutput__,space_:10,decimals_:3]:= OutputForm[TableForm[Map[PaddedForm[#,{space,decimals},NumberSigns->{"-","+"}]&,whattooutput,{2}],TableSpacing->{1}]];


(* ::Subsubtitle::Initialization::Closed:: *)
(*RE-WRITE EXPRESSIONS*)


(* ::Input::Initialization:: *)
reorderSymbols[expr_,symbols_List]:=With[{s=symbols},
HoldForm[Evaluate[expr/. Thread[s->Sort@s]]]/. Thread[Sort@s->s]
];


(* ::Input::Initialization:: *)
niceSymbolsOrder[exp_,varli_List]:=Module[{dummySomething},
   MakeBoxes[dummySomething[_,y_],fmt_]:=ToBoxes[y,fmt];
   exp/.Thread[varli->Reverse/@MapIndexed[dummySomething,varli]]
];


(* ::Input::Initialization:: *)
rewrite[expr_]:=Module[{out,new,old},
Simplify[Rationalize[expr],Variables[expr]\[Element]Reals];
out=Experimental`OptimizeExpression[expr];
new=Symbol/@CharacterRange[63396,63421];
old=DeleteDuplicates@Cases[out,s_Symbol/;Context[s]==="Compile`",{-1}];
Extract[out,{1,2},Defer]/.Cases[Flatten[{old,new},{2}],{o_,n_}:>(o:>n)]
];


(* ::Subtitle::Initialization::Closed:: *)
(*MATHEMATICAL FUNCTIONS*)


(* ::Input::Initialization:: *)
taylor[f_,var:{_Symbol..},n_Integer?Positive]:=Module[{expr=Series[f,Sequence@@({#,0,n}&/@var)]//Normal//Expand},Select[expr,Total[Exponent[#,var]]<=n&]]


(* ::Input::Initialization:: *)
(* 2026-12-29: the only swap of the project: a list of pairs, or one pair. The form for one pair was a second swap, in geometricalOptics.wl:
   it replaced this one when that file was loaded, and a list of pairs then gave ERROR (or, with two pairs, the two pairs exchanged) *)
swap[{x_,y_}]:={y,x}/;!ListQ[x]&&!ListQ[y];(*one pair*)
swap[x_]:=Map[{#[[2]],#[[1]]}&,x];(*a list of pairs: each one*)


(* ::Input::Initialization:: *)
(* 2026-12-29: the only reflect of the project (owner's request). Before there were two different functions with this name: the first form in
   geometricalOptics.wl, the second one in optics.wl; with the two notebooks in one kernel, one of them hid the other.
   first form    vec: a vector, normal: the normal of the plane, a UNIT vector (in 2 or 3 dimensions; its sign does not matter)
   second form   the image of the point {x0,y0} in the straight line through {xAxis,yAxis} with the direction dirAxis: the vector from the line
                 to the point is reflected with the first form; the normal of the line is dirAxis turned by 90 degrees, made a unit vector here *)
Unprotect[reflect];
Clear[reflect];(*not ClearAll: it would erase the usage text*)
reflect[vec_,normal_]:=vec-2*normal*Dot[vec,normal];
reflect[x0_,y0_,dirAxis_,xAxis_,yAxis_]:=Module[{unitNormal},
unitNormal={-dirAxis[[2]],dirAxis[[1]]}/Sqrt[dirAxis . dirAxis];
{xAxis,yAxis}+reflect[{x0-xAxis,y0-yAxis},unitNormal]
];
Protect[reflect];


(* ::Input::Initialization:: *)
edge[x_,low_,upp_]:=ResourceFunction["SmoothStep"][x,{low,upp}]


(* ::Input::Initialization:: *)
window[s_,x1_,x2_]:=UnitBox[s/(x2-x1)-(x1+x2)/2/(x2-x1)]


(* ::Input::Initialization:: *)
(* 2027-01-02: interpolateInRange, to read a table without extrapolation (and without the message InterpolatingFunction::dmval).
   Input:   func, the table: an InterpolatingFunction of one variable, as made by Interpolation;  x, a number.
   Output:  the value of the table at x; if x is outside the range of the table, the value at the nearest end.
   Example: table=Interpolation[{{1,10.},{2,20.},{3,30.},{4,40.}}];  interpolateInRange[table,2.5] -> 25.,  interpolateInRange[table,7] -> 40. *)
ClearAll[interpolateInRange];
interpolateInRange[func_,x_]:=Module[{range,xInside},
  range=First[func["Domain"]];
  xInside=Clip[x,range];
  func[xInside]
];


(* ::Input::Initialization:: *)
valPlusMinus[theX_,theDx_]:={theX,theX-theDx,theX+theDx};


(* ::Subsubtitle::Initialization::Closed:: *)
(*numbers formatting*)


(* ::Input::Initialization::"Tags"-><|"PrefixPlus" -> <||>|>::Closed:: *)
roundDigits[z_,d_:0.001]:=MapAt[Round[#,d]&,z,Position[NumericQ[#]&/@z,True]];
(* Attributes=Listable BREAKS the function; but it is listable even without *)
(*SetAttributes[roundDigits,Listable];*)


(* ::Input::Initialization:: *)
(* 2027-01-02: roundFinal, the only rounding of the final results (printed or saved). NEVER use it inside a calculation.
   roundFinal[x]        5 significant digits:  183.69936 -> 183.7,  0.0123456 -> 0.012346,  5.*^-7 -> 5.*^-7
   roundFinal[x,step]   multiple of step:      roundFinal[1825.04,0.1] -> 1825.,  roundFinal[51.2345,0.01] -> 51.23
   The step is an exact number (1/10, not 0.1) and N comes only at the end: Round[29.9,0.1] gives 29.900000000000002, this gives 29.9.
   Do not use it for the refractive indices (1.0013103 would become 1.0013) and for the constants. *)
ClearAll[roundFinal];
roundFinal[x_List,step_:Automatic]:=Map[roundFinal[#,step]&,x];
roundFinal[x_Quantity,step_:Automatic]:=Quantity[roundFinal[QuantityMagnitude[x],step],QuantityUnit[x]];
roundFinal[x_,step_:Automatic]:=Module[{exactStep},
(* integers, text, symbols, complex numbers and zero stay as they are *)
If[IntegerQ[x]||!NumericQ[x]||Head[N[x]]=!=Real||x==0,Return[x]];
(* Floor[Log10[Abs[x]]] is the power of ten of the first digit: 183.7 -> 2; the fifth digit is 4 places after it *)
exactStep=If[step===Automatic,10^(Floor[Log10[Abs[N[x]]]]-4),Rationalize[step]];
N[Round[x,exactStep]]
];


(* ::Input::Initialization::"Tags"-><|"PrefixPlus" -> <||>|>::Closed:: *)
numFormat[x_,n_:10,theExp_:10]:=NumberForm[x,{n,3},
ExponentFunction->(If[-theExp<#<+theExp,Null,#]&),NumberSigns->(If[x!=0,{"-","+"},{"",""}])];
SetAttributes[numFormat,Listable];


(* ::Input::Initialization:: *)
Clear[testNumberFormat];
testNumberFormat[x_,sp_:8,dg_:3,theExp_:3]:=If[NumericQ[x]==True,
Return[nfpm[x,sp,dg,theExp]],
Return[x]
];


(* ::Input::Initialization::"Tags"-><|"PrefixPlus" -> <||>|>:: *)
Unprotect[nf,nfpm];
ClearAll[nf,nfpm];
nf[x_,sp_:8,dg_:3,theExp_:3]:=NumberForm[x,{sp,dg},
ExponentFunction->(If[-theExp<#1<+theExp,Null,3 Quotient[#1,3]]&),NumberMultiplier->"*"];
nfpm[x_,sp_:8,dg_:3,theExp_:3]:=NumberForm[x,{sp,dg},
ExponentFunction->(If[-theExp<#1<+theExp,Null,3 Quotient[#1,3]]&),NumberMultiplier->"*",NumberSigns->(If[x!=0,{"-","+"},{" "," "}])];
SetAttributes[{nf,nfpm},Listable];
Protect[nf,nfpm];


(* ::Input::Initialization::Closed:: *)
Unprotect[nfl,nfpml];
ClearAll[nfl,nfpml];
nfpml[x_,sp_:8,dg_:3,theExp_:3]:=If[NumericQ[x]==True,
Return[nfpm[x,sp,dg,theExp]],
Return[x]
];
nfl[x_,sp_:8,dg_:3,theExp_:3]:=If[NumericQ[x]==True,
Return[nf[x,sp,dg,theExp]],
Return[x]
];
SetAttributes[{nfl,nfpml},Listable];
Protect[nfl,nfpml];



(* ::Input::Initialization::"Tags"-><|"PrefixPlus" -> <||>|>::Closed:: *)
numFormatPad[x_,n_:10,theExp_:10]:=PaddedForm[x,{n,3},
ExponentFunction->(If[-theExp<#<+theExp,Null,#]&),NumberSigns->(If[x!=0,{"-","+"},{" "," "}])];
nfPad[x_,sp_:8,dg_:3,theExp_:3]:=PaddedForm[x,{sp,dg},
ExponentFunction->(If[-theExp<#1<+theExp,Null,3 Quotient[#1,3]]&),NumberMultiplier->"*"];
nfpmPad[x_,sp_:8,dg_:3,theExp_:3]:=PaddedForm[x,{sp,dg},
ExponentFunction->(If[-theExp<#1<+theExp,Null,3 Quotient[#1,3]]&),NumberMultiplier->"*",NumberSigns->(If[x!=0,{"-","+"},{" "," "}])];
SetAttributes[numFormatPad,Listable];
SetAttributes[nfPad,Listable];
SetAttributes[nfpmPad,Listable];


(* ::Input::Initialization::"Tags"-><|"PrefixPlus" -> <||>|>:: *)
Unprotect[nf0,nf1,nf2,nf3,nf4,nf5,nf6,nfpm0,nfpm1,nfpm2,nfpm3,nfpm4,nfpm5,nfpm6,nfl0,nfl1,nfl2,nfl3,nfpml0,nfpml1,nfpml2,nfpml3];
ClearAll[nf0,nf1,nf2,nf3,nf4,nf5,nf6,nfpm0,nfpm1,nfpm2,nfpm3,nfpm4,nfpm5,nfpm6,nfl0,nfl1,nfl2,nfl3,nfpml0,nfpml1,nfpml2,nfpml3];
(**)
nf0[x_]:=nf[x,10,0,99];
nf1[x_]:=nf[x,10,1,99];
nf2[x_]:=nf[x,10,2,99];
nf3[x_]:=nf[x,10,3,99];
nf4[x_]:=nf[x,10,4,99];
nf5[x_]:=nf[x,10,5,99];
nf6[x_]:=nf[x,10,6,99];
(**)
nfpm0[x_]:=nfpm[x,10,0,99];
nfpm1[x_]:=nfpm[x,10,1,99];
nfpm2[x_]:=nfpm[x,10,2,99];
nfpm3[x_]:=nfpm[x,10,3,99];
nfpm4[x_]:=nfpm[x,10,4,99];
nfpm5[x_]:=nfpm[x,10,5,99];
nfpm6[x_]:=nfpm[x,10,6,99];
(**)
nfl0[x_]:=nfl[x,10,0,99];
nfl1[x_]:=nfl[x,10,1,99];
nfl2[x_]:=nfl[x,10,2,99];
nfl3[x_]:=nfl[x,10,3,99];
(**)
nfpml0[x_]:=nfpml[x,10,0,99];
nfpml1[x_]:=nfpml[x,10,1,99];
nfpml2[x_]:=nfpml[x,10,2,99];
nfpml3[x_]:=nfpml[x,10,3,99];
(**)
SetAttributes[{nf0,nf1,nf2,nf3,nf4,nf5,nf6,nfl0,nfl1,nfl2,nfl3},Listable];
SetAttributes[{nfpm0,nfpm1,nfpm2,nfpm3,nfpm4,nfpm5,nfpm6,nfpml0,nfpml1,nfpml2,nfpml3},Listable];
Protect[nf0,nf1,nf2,nf3,nf4,nf5,nf6,nfpm0,nfpm1,nfpm2,nfpm3,nfpm4,nfpm5,nfpm6,nfl0,nfl1,nfl2,nfl3,nfpml0,nfpml1,nfpml2,nfpml3];


(* ::Subsubtitle::Initialization::Closed:: *)
(*vector/matrix/tensor operations*)


(* ::Input::Initialization:: *)
Unprotect[dropFirst];
ClearAll[dropFirst];
dropFirst[x_]:=Drop[x,1];
Protect[dropFirst];


(* ::Input::Initialization:: *)
insertCol[a_,b_,n_]:=Join[a[[;;,;;(n-1)]],b,a[[;;,n;;]],2];
insertRow[a_,b_,n_]:=Join[a[[;;(n-1)]],b,a[[n;;]]];
sumRow[mat_,iRow_]:=Module[{},Return[Total[mat[[iRow,All]]]];];
sumCol[mat_,iCol_]:=Module[{},Return[Total[mat[[All,iCol]]]];];


(* ::Input::Initialization:: *)
vLookup[lookupVal_,targetTable_,targetCol_,pickCol_]:=Module[{rowMatch,matchVal,allMatchedValues,numMatches},
debugPrint[" vLookup returns: { matchVal , numMatches , allMatchedValues , rowMatch } "];
rowMatch=Flatten[Position[targetTable[[All,targetCol]],n_/;n==lookupVal]];
If[
Length[rowMatch]==0
,
Return[{{"n/a"},0,{},{}}](*FIX 2027-01-02: four elements, as when something is found*)
,
matchVal=targetTable[[rowMatch,targetCol+pickCol]];
numMatches=Length[matchVal];
allMatchedValues=matchVal;
matchVal=DeleteDuplicates[matchVal];
Return[{matchVal,numMatches,allMatchedValues,rowMatch}];
]
];


(* ::Input::Initialization:: *)
vSum[lookupVal_,targetTable_,targetCol_,pickCol_]:=Module[{rowMatch,sum},
rowMatch=Position[targetTable[[All,targetCol]],n_/;n==lookupVal];
If[Length[rowMatch]==0
,
Return[0.0];
,
sum=Total[targetTable[[Flatten@rowMatch,targetCol+pickCol]]];
];
Return[sum]
];


(* ::Input::Initialization:: *)
numRow[a_]:=If[Length[Dimensions[a]]==2,First[Dimensions[a]],"Not a 2x2 array"];
numCol[a_]:=If[Length[Dimensions[a]]==2,Last[Dimensions[a]],"Not a 2x2 array"];


(* ::Input::Initialization:: *)
(* partialSumToEnd for a list of identical lists *)
partialSumToEnd[v_List,startCol_:2]:=Total/@v[[All,startCol;;All]];


(* ::Input::Initialization:: *)
matrixInfo[x__]:=Module[{res},
res={Dimensions[x],ArrayQ[x],ArrayDepth[x]};
Print[" matrixInfo : ",res];
Return[res]
];


(* ::Input::Initialization:: *)
takeFirstRow[matrix_]:=First[matrix];
takeFirstCol[matrix_]:=First[Transpose[matrix]];


(* ::Input::Initialization:: *)
matrixCore[matrix_]:=matrix[[2;;All,2;;All]];
rll[ll_,elem_] := ll[[Ordering[ll[[elem,All]]]]];
sll[ll_,elem_] := ll[[Ordering[ll[[All,elem]]]]];


(* ::Input::Initialization:: *)
sortMatrixRows[matrix_,numCol_]:=Module[{},
Transpose[Prepend[Transpose[Prepend[sll[matrixCore[matrix],numCol],takeFirstRow[matrix][[2;;All]]]],Prepend[Rest[takeFirstCol[matrix]][[Ordering[matrixCore[matrix][[All,numCol]]]]],"\\"]]]
];
sortMatrixCols[matrix_,numRow_]:=Transpose[sortMatrixRows[Transpose[matrix],numRow]];


(* ::Input::Initialization:: *)
(* sortByColumn *)
ClearAll[sortByColumn]
(* https://mathematica.stackexchange.com/questions/2934/sort-data-after-specific-ordering-ascending-descending-in-multiple-columns *)
sortByColumn::usage="Arguments: [Table, Direction, Priority]. 
Returns the list sorted by the directions for each column specified in `Direction`. 
For ascending order, use `1`, and for descending order, use `-1`. 
For sorting more than one column, input `Direction` as a list. For example, Direction={-1,1} will sort the first column in descending order followed by the second column in ascending order, ignoring any other column. To sort on the second column, use {0,1} for the syntax.
When sorting two or more columns, you can provide the `Priority` for which column should be sorted first. For example, `sortByColumn[data,{-1,1},{1,2}]`
would sort first in ascending order on the second column (because it has a higher priority) and then in descending order on the first column.";
sortByColumn[list_?MatrixQ,dir:_Integer|{__Integer},priority_: {}]:=Module[{l=Length@list[[1,All]],w,p,d},w=Reverse@Range@l;
p=If[Length@priority>0,PadRight[Flatten@{priority},l],p=Range@l];
w=w[[Ordering@p]];
d=PadRight[Flatten@{dir},l];
Sort[list,NonNegative@Total[(w d MapThread[Order,{##}])]&]
];


(* ::Subtitle::Initialization::Closed:: *)
(*text*)


(* ::Input::Initialization:: *)
cleanText[text_,outChar_:""]:=Module[{name,test,toClean},
toClean=
{Whitespace->outChar,PunctuationCharacter->outChar," "->outChar,"\[NonBreakingSpace]"->outChar,"'"->outChar,"-"->outChar,"("->outChar,")"->outChar};
name=StringTrim[RemoveDiacritics[text]];
name=StringReplace[name,toClean];
test=Extract[name,Position[Map[LetterQ,name],False]];
If[test=={},debugPrint[" Cleanup OK "],debugPrint[" we have a problem cleaning-up text ",test]];
Return[name]
];
normalizeString[w_]:=cleanText[Capitalize[ToLowerCase[cleanText[w," "]],"AllWords"],""];


(* ::Subtitle::Initialization::Closed:: *)
(*BaseNew - latest additions TO DOUBLE CHECK*)


(* ::Input::Initialization:: *)
searchForGivenNames[x_]:=Names[ToString[x]];


(* ::Input::Initialization:: *)
searchForGivenNamesAndPrint=(TableForm@Transpose@{searchForGivenNames[#],ToExpression@searchForGivenNames[#]})&


(* ::Input::Initialization:: *)
searchForGivenNamesRegExp[x_String]:=Names[RegularExpression["(?i).*"<>x<>".*"]]
searchForGivenNamesAndPrintRegExp=(TableForm@Transpose@{searchForGivenNamesRegExp[#],Evaluate@ToExpression@searchForGivenNamesRegExp[#]})&


(* ::Subtitle::Initialization::Closed:: *)
(*END PACKAGE*)


(* ::Input::Initialization:: *)
Print["*==================================================================================================*"];
Print["*||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||*"];
Print["***---                  END base                                                                       ---***"];
Print["*VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV*"];
Print["*==================================================================================================*"];


(* ::Input::Initialization:: *)
End[] 
EndPackage[]


(* ::Input::Initialization:: *)



checkNewCreatedSymbols[]
showContextInfo[]
