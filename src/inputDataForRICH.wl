(* ::Package:: *)

(* ===== RICH managed source =====
   Name: inputDataForRICH
   Role: package-bootstrap
   Context: inputDataForRICH`
   Version symbol: inputDataForRICH`Private`versionTAG
*)
inputDataForRICH`Private`versionTAG = "v.08-08-2026";

(* ::Text:: *)
(*This package/notebook loads all RICH data. *)
(*It needs a substantial cleanup.*)


(* ::Input::Initialization:: *)
(*$NewSymbol=Print["New symbol: ",#2,#1]&*)


(* ::Title:: *)
(*SETUP*)


(* ::Subtitle:: *)
(*setup*)


(* ::Input::Initialization:: *)
packageBanner["LOADING inputDataForRICH"];



(* ::Input::Initialization:: *)
base::nodep = "Required dependency `1` is not available. Load or install it before loading base`.";

base::depdebug = "Dependency debug info:\n  target file = `1`\n  file exists = `2`\n  $Notebooks = `3`\n  NotebookDirectory[] = `4`\n  Directory[] = `5`\n  $Path = `6`";

Module[{depOK = False, nbDir, depFile, getOK, depSource = "unknown"},
  
  If[NameQ["myNotebookInit`loadMyFile"],
    depOK = True; depSource = "already loaded"
    ,
    If[TrueQ[$Notebooks],
      nbDir = Quiet @ Check[NotebookDirectory[], $Failed];
      depFile = If[StringQ[nbDir],
        FileNameJoin[{nbDir, "myNotebookInit.wl"}]
        ,
        $Failed
      ];
      getOK = If[StringQ[depFile] && FileExistsQ[depFile],
        Quiet @ Check[Get[depFile]; True, False]
        ,
        False
      ];
      depOK = TrueQ[getOK] && NameQ["myNotebookInit`loadMyFile"];
      depSource = If[TrueQ[depOK],
        depFile
        ,
        "load attempt failed"
      ];
      If[!TrueQ[depOK],
        Message[base::nodep, "myNotebookInit`loadMyFile"];
        Message[
          base::depdebug
          ,
          depFile
          ,
          If[StringQ[depFile],
            FileExistsQ[depFile]
            ,
            False
          ]
          ,
          $Notebooks
          ,
          nbDir
          ,
          Directory[]
          ,
          $Path
        ];
      ]
      ,
      Message[base::nodep, "myNotebookInit`loadMyFile"]; Message[base
        ::depdebug, "not available because $Notebooks is False", False, $Notebooks,
         "not available", Directory[], $Path];
    ];
  ];
  If[TrueQ[depOK],
    If[TrueQ[Global`$RICHVerboseLoad],Print["Dependency myNotebookInit`loadMyFile is available. Source: ",
       depSource]]
    ,
    Abort[]
  ];
];



(* ::Input::Initialization:: *)
BeginPackage[
  "inputDataForRICH`",
  {"myNotebookInit`", "base`", "physicsGeneral`"}
];

Begin["`Private`"]
End[];



(* ::Input::Initialization:: *)
inputDataForRICH$DoVerbose=False;
inputDataForRICH$MakePlots=False;
inputDataForRICH$DoExports=False;
If[!ValueQ[inputDataForRICH$DoVerbose],inputDataForRICH$DoVerbose=False];
If[!ValueQ[inputDataForRICH$MakePlots],inputDataForRICH$MakePlots=False];
If[!ValueQ[inputDataForRICH$DoExports],inputDataForRICH$DoExports=False];
debugDoVerbose[args___]:=If[TrueQ[inputDataForRICH$DoVerbose],Print[args],""];
debugMakePlots[expr1_]:=If[TrueQ[inputDataForRICH$MakePlots],expr1,""];
(*2026-12-01: debugMakePlotsPrint@... printed an empty line for each plot when inputDataForRICH$MakePlots is off;
  debugMakePlotsPrint evaluates its argument as before (some plots carry assignments) and prints it only when it is on*)
debugMakePlotsPrint[expr1_]:=If[TrueQ[inputDataForRICH$MakePlots],Print[expr1]];
debugDoExports[expr2_]:=If[TrueQ[inputDataForRICH$DoExports],expr2,""];


(* ::Input::Initialization:: *)
(*these will be redefined here*)
Unprotect[LAPPDTMEnergyData,MAPMT22EnergyData,MPPCHPKEnergyData,SIPMFBKEnergyData];


(* ::Input::Initialization:: *)
(**)
If[$Notebooks,
(*myNotebookInit`installDockedCells[];*)
(*Once[*)
If[
  ! TrueQ[Global`$RICHProjectManagedLoad],
  myNotebookInit`loadMyFile[
    "cellStyleDataRules.wl",
    DirectoryName[$InputFileName]
  ]
];
(*,"Notebook"]*)
(**)
(* HERE TO ALLOW CHANGE SPECIFIC OPTIONS BELOW *)
(**)
(*SetOptions[EvaluationNotebook[],StyleDefinitions->"myStyle.nb"];*)(*SetOptions[EvaluationNotebook[],StyleDefinitions\[Rule]"StandardReport.nb"]*)(*SetOptions[EvaluationNotebook[],StyleDefinitions\[Rule]"Default.nb"]*)
(* 2026-12-15: the SetOptions[EvaluationNotebook[], ...] calls that were here are removed. They ran while
   the package loaded, on whatever notebook loaded it (already only with a front end, If[$Notebooks, ...]). The notebook settings are applied by
   RICHNotebookBootstrap (src/LoadProject.wl) and by the If[$Notebooks, ...] block of physicsGeneral.wl. *)
(**)
,
Null
];

(**)


(* ::Title:: *)
(*Input Data For RICH*)


(* ::Subtitle::Initialization:: *)
(*(*(*(*(*init*)*)*)*)*)


(* ::Input::Initialization:: *)
debugDoVerbose["loading INPUT DATA FOR RICH"];
debugDoVerbose["--->>> might need some specific symbols defined elsewhere!"];


(* ::Subsubtitle:: *)
(*tags: do not change // to fix: ok with Plot, not with ListPlot...*)


(* ::Input::Initialization:: *)
(*Options[#,Epilog]&/@{Plot,ListPlot,LogPlot,Graphics,Histogram}*)
(*?thisGraphicsInsetText*)
(*?thisGraphicsInset*)


(* ::Input::Initialization:: *)
thisGraphicsInsetText:=tagDataPlot;


(* ::Input::Initialization:: *)
tagDataPlot="test";
debugDoVerbose[" tagDataPlot           = ",tagDataPlot];
debugDoVerbose[" thisDataPlotInset     = ",thisDataPlotInset];
debugDoVerbose[" thisGraphicsInsetText = ",thisGraphicsInsetText];
debugDoVerbose[" thisGraphicsInset     = ",thisGraphicsInset];
debugDoVerbose@Head@thisDataPlotInset;
debugDoVerbose@Head@thisGraphicsInset;
debugDoVerbose@OwnValues@thisDataPlotInset;
debugDoVerbose@OwnValues@thisGraphicsInset;


(* ::Input::Initialization:: *)
tagDataPlot="testtest";
debugDoVerbose[" tagDataPlot           = ",tagDataPlot];
debugDoVerbose[" thisDataPlotInset     = ",thisDataPlotInset];
debugDoVerbose[" thisGraphicsInsetText = ",thisGraphicsInsetText];
debugDoVerbose[" thisGraphicsInset     = ",thisGraphicsInset];
debugDoVerbose@Head@thisDataPlotInset;
debugDoVerbose@Head@thisGraphicsInset;
debugDoVerbose@OwnValues@thisDataPlotInset;
debugDoVerbose@OwnValues@thisGraphicsInset;


(* ::Input::Initialization:: *)
debugMakePlotsPrint@Plot[Sin[inputDataForRICH`Private`x],{inputDataForRICH`Private`x,0,99},AxesLabel->labelNmVsEv];


(* ::Input::Initialization:: *)
debugMakePlotsPrint@ListPlot[{2,33,2,3,27},AxesLabel->labelNmVsEv];


(* ::Subsubtitle::Initialization:: *)
(*(*(*(*(*General*)*)*)*)*)


(* ::Input::Initialization:: *)
(* TEST *)
(*superClearSet[LAPPDTMEnergyData];
superClearSet[MAPMT22EnergyData];
superClearSet[MPPCHPKEnergyData];
superClearSet[SIPMFBKEnergyData];*)


(* ::Input::Initialization:: *)
Clear[setNominalDefaultForUndefined]
SetAttributes[setNominalDefaultForUndefined,HoldFirst]
setNominalDefaultForUndefined[inputDataForRICH`Private`x_,y_]:=If[ValueQ[inputDataForRICH`Private`x]==False
,
Unevaluated@inputDataForRICH`Private`x=y;  
debugDoVerbose["setting a nominal default value ",y," for the undefined ",Unevaluated@inputDataForRICH`Private`x]
,
debugDoVerbose[Unevaluated@inputDataForRICH`Private`x," is alredy defined : ",inputDataForRICH`Private`x]
];
setNominalDefaultForUndefined[\[Lambda]MinRef,200];
setNominalDefaultForUndefined[\[Lambda]MaxRef,700];
setNominalDefaultForUndefined[lengthRich1,1000];
setNominalDefaultForUndefined[lengthRich2,2000];
setNominalDefaultForUndefined[theHighPrecision,24];
setNominalDefaultForUndefined[numPrecision,24];
setNominalDefaultForUndefined[precisionify,(SetPrecision[#,theHighPrecision]&)];
setNominalDefaultForUndefined[window[sss_,x1_,x2_],UnitBox[sss/(x2-x1)-(x1+x2)/2/(x2-x1)]];


(* ::Input::Initialization:: *)
(**)
inputDataForRICH`Private`title=" ";
labelEffVsEv={"\[Epsilon] (eV)"," efficiency "};
labelEffVsNm={"\[Lambda] (nm)"," efficiency "};
labelNmVsEv={"\[Epsilon] (eV)","\[Lambda] (nm)"};
labelEvVsNm={"\[Lambda] (nm)","\[Epsilon] (eV)"};
(**)


(* ::Input::Initialization:: *)
Unprotect[theChrYieldConstant];
theChrYieldConstant=37000;(*in Meter^-1 eV^-1*)
Protect[theChrYieldConstant];


(* ::Input::Initialization:: *)
(**)
speedOfLightSI=QuantityMagnitude@N[Entity["PhysicalConstant","SpeedOfLight"]["Value"]];
elementaryChargeSI=QuantityMagnitude@N[Entity["PhysicalConstant","ElementaryCharge"]["Value"]];
PlanckConstantSI=QuantityMagnitude@N[Entity["PhysicalConstant","PlanckConstant"]["Value"]];
PlanckConstantBarSI=QuantityMagnitude@N[Entity["PhysicalConstant","PlanckConstant"]["Value"]/(2\[Pi])];
(*speedOfLight=0.300 ;(* mm/ps *)*)
(* 2026-12-31: the unit is written as "Millimeters"/"Picoseconds", a ratio of two units that Wolfram knows. As one string,
   "Millimeters/Picoseconds", it was sent to the Wolfram server at each load: without an answer speedOfLight was not a number *)
speedOfLight=QuantityMagnitude[N[UnitConvert[Entity["PhysicalConstant","SpeedOfLight"]["Value"],"Millimeters"/"Picoseconds"]]];
hBar=                   QuantityMagnitude[N[UnitConvert[Quantity[1,"PlanckConstant"]]/(2\[Pi])]];
theConstantWavLenFromToEnergy=((2*\[Pi]*speedOfLightSI*PlanckConstantBarSI)/((elementaryChargeSI)))*10^9;
(**)


(* ::Input::Initialization:: *)
(**)
(* Units: electronVolt and nanoMeter *)
Unprotect[\[Lambda]];
\[Lambda][\[Epsilon]_]=theConstantWavLenFromToEnergy/\[Epsilon];(* VACUUM ! *)
Protect[\[Lambda]];
(* Units: electronVolt and nanoMeter *)
Unprotect[\[Epsilon]];
\[Epsilon][\[Lambda]_]=theConstantWavLenFromToEnergy/\[Lambda];(* VACUUM ! *)
Protect[\[Epsilon]];
(**)
Unprotect[waveln];
waveln[energy_]=theConstantWavLenFromToEnergy/energy; (* same as \[Lambda][\[Epsilon]_] *)
Protect[waveln];
(**)
Unprotect[energy];
energy[waveln_]=theConstantWavLenFromToEnergy/waveln;(* same as \[Epsilon][\[Lambda]_] *)
Protect[energy];
(**)


(* ::Input::Initialization:: *)
Unprotect[\[Lambda]ThisMinRef,\[Lambda]ThisMaxRef];
\[Lambda]ThisMinRef=200;(*local to this part for plotting*)
\[Lambda]ThisMaxRef=700;(*local to this part for plotting*)
Protect[\[Lambda]ThisMinRef,\[Lambda]ThisMaxRef];
Unprotect[\[Epsilon]Min,\[Epsilon]Max];
\[Epsilon]Min:=\[Epsilon][\[Lambda]ThisMaxRef];
\[Epsilon]Max:=\[Epsilon][\[Lambda]ThisMinRef];
Protect[\[Epsilon]Min,\[Epsilon]Max];
debugDoVerbose[\[Epsilon]Min];
debugDoVerbose[\[Epsilon]Max];
debugMakePlotsPrint@Plot[\[Epsilon][inputDataForRICH`Private`x],{inputDataForRICH`Private`x,\[Lambda]ThisMinRef,\[Lambda]ThisMaxRef},AxesLabel->labelEvVsNm];
debugMakePlotsPrint@Plot[\[Lambda][inputDataForRICH`Private`x],{inputDataForRICH`Private`x,\[Epsilon]Min,\[Epsilon]Max},AxesLabel->labelNmVsEv];


(* ::Subsubtitle::Initialization:: *)
(*(*(*(*(*doInterpolateFromGraphicsData - function to extract points from a graph*)*)*)*)*)


(* ::Input::Initialization:: *)
(* used below only on the most recent sets *)


(* ::Input::Initialization:: *)
(*Off[InterpolatingFunction::dmval];*)
Clear[doInterpolateFromGraphicsData];
doInterpolateFromGraphicsData[xPltMin_,xPltMax_,yPltMin_,yPltMax_,
xLowBrd_(*x pixels LL*),xHghBrd_(*x pixels UP*),yLowBrd_(*x pixels LL*),yHghBrd_(*x pixels UP*),
dat_,
additionalFakeDataFlag_:False,additionalFakeData_:{},
movAverage_:4
]:=Module[{inputDataForRICH`Private`x,y,solX,solY,aaa,bbb,mapX,mapY,dataX,dataY,allDataRaw,allData,xDataMin,xDataMax,func(*,xDataPlotRangeMin,xDataPlotRangeMax*)},
inputDataForRICH`Private`x=Map[Round,Transpose[dat][[1]]];
y=Map[Round,Transpose[dat][[2]]];
solX=N@Solve[xPltMin==xLowBrd*aaa+bbb&&xPltMax==xHghBrd*aaa+bbb,{aaa,bbb}];
solY=N@Solve[yPltMin==yLowBrd*aaa+bbb&&yPltMax==yHghBrd*aaa+bbb,{aaa,bbb}];
mapX:=aaa*#1+bbb&/.First@solX;
dataX=Round[mapX/@inputDataForRICH`Private`x,0.001];
mapY:=aaa*#1+bbb&/.First@solY;
dataY=Round[mapY/@y,0.001];
allDataRaw=Transpose[{dataX,dataY}];
(*debugDoVerbose[allDataRaw];*)
xDataMin:=Min[Map[#[[1]]&,allDataRaw]];
xDataMax:=Max[Map[#[[1]]&,allDataRaw]];
debugDoVerbose["xDataMin=   ",xDataMin];
debugDoVerbose["xDataMax=   ",xDataMax];
debugDoVerbose["xDataPlotRangeMin=   ",xDataPlotRangeMin];
debugDoVerbose["xDataPlotRangeMax=   ",xDataPlotRangeMax];
(* predefined here with := *)
(*func:=Interpolation[allData];*)
Clear[func];
If[additionalFakeDataFlag==False
,
debugDoVerbose["additionalFakeData : ",additionalFakeData];
allDataRaw=DeleteDuplicates[Join[additionalFakeData,allDataRaw]];
allDataRaw=Sort[allDataRaw,#1[[1]]<#2[[1]]&];
allDataExport=allData=Round[MovingAverage[allDataRaw,movAverage],0.001];
func=Interpolation[allData];
debugMakePlotsPrint@Plot[func[inputDataForRICH`Private`x],{inputDataForRICH`Private`x,xDataPlotRangeMin,xDataPlotRangeMax},AxesLabel->labelEffVsNm];
debugMakePlotsPrint@ListPlot[{Style[allDataRaw,Red],Style[allData,Green]},PlotRange->{{xDataPlotRangeMin,xDataPlotRangeMax},All}];
debugDoVerbose["False"]
,
(*additionalFakeData=Join[Table[{\[Lambda],func[\[Lambda]]},{\[Lambda],xDataMax+1,xDataMaxPlot,+5}],Table[{\[Lambda],0},{\[Lambda],xDataMin-1,xDataMinPlot,-5}]];*)
debugDoVerbose["additionalFakeData : ",additionalFakeData];
allDataRaw=DeleteDuplicates[Join[additionalFakeData,allDataRaw]];
allDataRaw=Sort[allDataRaw,#1[[1]]<#2[[1]]&];
allDataExport=allData=Round[MovingAverage[allDataRaw,movAverage],0.001];
func=Interpolation[allData];
debugMakePlotsPrint@Plot[func[inputDataForRICH`Private`x],{inputDataForRICH`Private`x,xDataPlotRangeMin,xDataPlotRangeMax},AxesLabel->labelEffVsNm,PlotRange->{0,1}];
debugMakePlotsPrint@ListPlot[{Style[allDataRaw,Red],Style[allData,Green],Style[additionalFakeData,Blue]},PlotRange->{{xDataPlotRangeMin,xDataPlotRangeMax},{0,1}},AxesLabel->labelEffVsNm];
debugDoVerbose["True"]
];
(*debugDoVerbose[" RAW   DATA \n",TableForm@allDataRaw];
debugDoVerbose[" CLEAN DATA \n",TableForm@allData];*)
Return[func]
];


(* ::Subtitle:: *)
(*MAPMT*)


(* ::Subsubtitle::Initialization:: *)
(*(*(*(*(*MAPMT ORIGINAL DATA*)*)*)*)*)


(* ::Input::Initialization:: *)
tagDataPlot="MAPMT ORIGINAL";
debugDoVerbose[" tagDataPlot           = ",tagDataPlot];
debugDoVerbose[" thisDataPlotInset     = ",thisDataPlotInset];
debugDoVerbose[" thisGraphicsInsetText = ",thisGraphicsInsetText];
debugDoVerbose[" thisGraphicsInset     = ",thisGraphicsInset];


(* ::Input::Initialization:: *)
(**)R11265SBAUVdata={{1.77438,0.00000},{1.77692,0.00020},{1.77946,0.00038},{1.78201,0.00052},{1.78457,0.00065},{1.78714,0.00075},{1.78972,0.00083},{1.79230,0.00090},{1.79489,0.00094},{1.79749,0.00098},{1.80009,0.00100},{1.80271,0.00101},{1.80533,0.00102},{1.80795,0.00101},{1.81059,0.00101},{1.81323,0.00100},{1.81588,0.00099},{1.81854,0.00099},{1.82121,0.00098},{1.82388,0.00099},{1.82656,0.00100},{1.82925,0.00107},{1.83195,0.00115},{1.83466,0.00124},{1.83737,0.00134},{1.84009,0.00144},{1.84282,0.00154},{1.84556,0.00165},{1.84831,0.00177},{1.85106,0.00188},{1.85383,0.00200},{1.85660,0.00208},{1.85938,0.00217},{1.86216,0.00225},{1.86496,0.00234},{1.86777,0.00244},{1.87058,0.00254},{1.87340,0.00264},{1.87623,0.00275},{1.87907,0.00287},{1.88192,0.00300},{1.88477,0.00314},{1.88764,0.00329},{1.89051,0.00345},{1.89339,0.00362},{1.89628,0.00381},{1.89918,0.00402},{1.90209,0.00424},{1.90501,0.00447},{1.90793,0.00473},{1.91087,0.00500},{1.91381,0.00534},{1.91677,0.00570},{1.91973,0.00608},{1.92270,0.00647},{1.92568,0.00688},{1.92867,0.00729},{1.93167,0.00771},{1.93468,0.00814},{1.93770,0.00857},{1.94072,0.00900},{1.94376,0.00938},{1.94681,0.00977},{1.94986,0.01015},{1.95293,0.01054},{1.95601,0.01094},{1.95909,0.01134},{1.96219,0.01174},{1.96529,0.01215},{1.96841,0.01257},{1.97153,0.01300},{1.97466,0.01344},{1.97781,0.01389},{1.98096,0.01435},{1.98413,0.01482},{1.98730,0.01531},{1.99049,0.01582},{1.99368,0.01634},{1.99689,0.01687},{2.00010,0.01743},{2.00333,0.01800},{2.00657,0.01863},{2.00981,0.01927},{2.01307,0.01994},{2.01634,0.02062},{2.01962,0.02131},{2.02291,0.02202},{2.02621,0.02275},{2.02952,0.02349},{2.03284,0.02424},{2.03617,0.02500},{2.03951,0.02577},{2.04287,0.02655},{2.04623,0.02734},{2.04961,0.02814},{2.05300,0.02894},{2.05640,0.02974},{2.05981,0.03055},{2.06323,0.03137},{2.06666,0.03218},{2.07011,0.03300},{2.07356,0.03378},{2.07703,0.03457},{2.08051,0.03535},{2.08400,0.03614},{2.08750,0.03694},{2.09102,0.03774},{2.09454,0.03854},{2.09808,0.03935},{2.10163,0.04017},{2.10519,0.04100},{2.10877,0.04187},{2.11235,0.04275},{2.11595,0.04364},{2.11956,0.04454},{2.12319,0.04544},{2.12682,0.04634},{2.13047,0.04725},{2.13413,0.04817},{2.13780,0.04908},{2.14149,0.05000},{2.14519,0.05087},{2.14890,0.05174},{2.15262,0.05261},{2.15636,0.05349},{2.16011,0.05438},{2.16387,0.05527},{2.16765,0.05618},{2.17144,0.05710},{2.17524,0.05804},{2.17906,0.05900},{2.18289,0.06001},{2.18673,0.06104},{2.19059,0.06209},{2.19446,0.06316},{2.19834,0.06425},{2.20224,0.06536},{2.20615,0.06649},{2.21008,0.06764},{2.21402,0.06881},{2.21797,0.07000},{2.22194,0.07111},{2.22592,0.07225},{2.22992,0.07342},{2.23393,0.07462},{2.23795,0.07588},{2.24199,0.07718},{2.24605,0.07853},{2.25012,0.07995},{2.25420,0.08144},{2.25830,0.08300},{2.26241,0.08472},{2.26654,0.08653},{2.27068,0.08841},{2.27484,0.09038},{2.27902,0.09244},{2.28321,0.09458},{2.28741,0.09680},{2.29163,0.09911},{2.29587,0.10151},{2.30012,0.10400},{2.30439,0.10673},{2.30867,0.10954},{2.31297,0.11242},{2.31728,0.11537},{2.32161,0.11838},{2.32596,0.12143},{2.33033,0.12453},{2.33471,0.12766},{2.33910,0.13082},{2.34352,0.13400},{2.34795,0.13729},{2.35239,0.14057},{2.35686,0.14383},{2.36134,0.14706},{2.36584,0.15025},{2.37035,0.15338},{2.37488,0.15643},{2.37943,0.15939},{2.38400,0.16225},{2.38858,0.16500},{2.39319,0.16725},{2.39781,0.16938},{2.40244,0.17140},{2.40710,0.17331},{2.41177,0.17513},{2.41647,0.17685},{2.42118,0.17849},{2.42591,0.18006},{2.43065,0.18156},{2.43542,0.18300},{2.44020,0.18444},{2.44501,0.18584},{2.44983,0.18720},{2.45467,0.18852},{2.45953,0.18981},{2.46441,0.19108},{2.46931,0.19233},{2.47423,0.19356},{2.47917,0.19478},{2.48413,0.19600},{2.48911,0.19723},{2.49410,0.19847},{2.49912,0.19972},{2.50416,0.20098},{2.50922,0.20225},{2.51430,0.20354},{2.51940,0.20486},{2.52452,0.20621},{2.52966,0.20759},{2.53482,0.20900},{2.54001,0.21057},{2.54521,0.21218},{2.55044,0.21382},{2.55569,0.21549},{2.56096,0.21719},{2.56625,0.21891},{2.57156,0.22066},{2.57690,0.22242},{2.58225,0.22421},{2.58763,0.22600},{2.59304,0.22771},{2.59846,0.22942},{2.60391,0.23116},{2.60938,0.23291},{2.61487,0.23469},{2.62039,0.23649},{2.62593,0.23832},{2.63149,0.24018},{2.63708,0.24207},{2.64269,0.24400},{2.64832,0.24618},{2.65398,0.24840},{2.65967,0.25063},{2.66537,0.25288},{2.67111,0.25513},{2.67686,0.25736},{2.68264,0.25958},{2.68845,0.26176},{2.69428,0.26391},{2.70014,0.26600},{2.70602,0.26782},{2.71193,0.26958},{2.71786,0.27129},{2.72382,0.27295},{2.72981,0.27456},{2.73582,0.27613},{2.74186,0.27765},{2.74793,0.27914},{2.75402,0.28058},{2.76014,0.28200},{2.76629,0.28335},{2.77246,0.28468},{2.77867,0.28599},{2.78490,0.28728},{2.79116,0.28856},{2.79744,0.28984},{2.80376,0.29112},{2.81010,0.29240},{2.81647,0.29369},{2.82287,0.29500},{2.82930,0.29656},{2.83576,0.29813},{2.84225,0.29970},{2.84877,0.30126},{2.85532,0.30281},{2.86190,0.30434},{2.86851,0.30583},{2.87515,0.30727},{2.88182,0.30867},{2.88852,0.31000},{2.89525,0.31097},{2.90202,0.31187},{2.90881,0.31273},{2.91564,0.31354},{2.92250,0.31431},{2.92940,0.31506},{2.93632,0.31580},{2.94328,0.31653},{2.95027,0.31726},{2.95730,0.31800},{2.96435,0.31898},{2.97144,0.31997},{2.97857,0.32097},{2.98573,0.32198},{2.99293,0.32300},{3.00015,0.32402},{3.00742,0.32503},{3.01472,0.32603},{3.02205,0.32702},{3.02942,0.32800},{3.03683,0.32886},{3.04427,0.32970},{3.05175,0.33052},{3.05927,0.33133},{3.06682,0.33213},{3.07442,0.33291},{3.08204,0.33369},{3.08971,0.33446},{3.09742,0.33523},{3.10516,0.33600},{3.11294,0.33693},{3.12076,0.33786},{3.12862,0.33876},{3.13653,0.33965},{3.14447,0.34050},{3.15245,0.34131},{3.16047,0.34208},{3.16853,0.34278},{3.17663,0.34343},{3.18478,0.34400},{3.19297,0.34420},{3.20120,0.34432},{3.20947,0.34438},{3.21778,0.34440},{3.22614,0.34438},{3.23454,0.34432},{3.24299,0.34425},{3.25148,0.34416},{3.26001,0.34408},{3.26859,0.34400},{3.27721,0.34411},{3.28588,0.34424},{3.29460,0.34439},{3.30336,0.34456},{3.31217,0.34475},{3.32103,0.34496},{3.32993,0.34519},{3.33888,0.34544},{3.34788,0.34571},{3.35693,0.34600},{3.36603,0.34638},{3.37517,0.34677},{3.38437,0.34717},{3.39362,0.34758},{3.40292,0.34800},{3.41226,0.34842},{3.42166,0.34883},{3.43112,0.34923},{3.44062,0.34962},{3.45018,0.35000},{3.45979,0.35031},{3.46945,0.35059},{3.47917,0.35086},{3.48894,0.35110},{3.49877,0.35131},{3.50866,0.35150},{3.51859,0.35167},{3.52859,0.35181},{3.53864,0.35192},{3.54875,0.35200},{3.55892,0.35199},{3.56915,0.35194},{3.57944,0.35188},{3.58978,0.35179},{3.60019,0.35169},{3.61065,0.35157},{3.62118,0.35144},{3.63177,0.35130},{3.64242,0.35115},{3.65313,0.35100},{3.66391,0.35100},{3.67475,0.35099},{3.68565,0.35097},{3.69662,0.35094},{3.70765,0.35088},{3.71875,0.35078},{3.72992,0.35066},{3.74116,0.35049},{3.75246,0.35027},{3.76383,0.35000},{3.77527,0.34954},{3.78678,0.34902},{3.79836,0.34844},{3.81001,0.34781},{3.82174,0.34713},{3.83353,0.34639},{3.84540,0.34561},{3.85734,0.34478},{3.86936,0.34391},{3.88145,0.34300},{3.89362,0.34216},{3.90586,0.34128},{3.91818,0.34035},{3.93058,0.33936},{3.94306,0.33831},{3.95562,0.33720},{3.96826,0.33602},{3.98097,0.33476},{3.99377,0.33342},{4.00666,0.33200},{4.01962,0.33022},{4.03268,0.32837},{4.04581,0.32644},{4.05903,0.32446},{4.07234,0.32244},{4.08574,0.32038},{4.09922,0.31829},{4.11279,0.31619},{4.12646,0.31409},{4.14021,0.31200},{4.15406,0.31021},{4.16800,0.30843},{4.18203,0.30666},{4.19616,0.30490},{4.21039,0.30313},{4.22471,0.30134},{4.23913,0.29955},{4.25364,0.29773},{4.26826,0.29588},{4.28298,0.29400},{4.29780,0.29196},{4.31272,0.28989},{4.32775,0.28777},{4.34288,0.28562},{4.35812,0.28344},{4.37346,0.28122},{4.38892,0.27896},{4.40448,0.27667},{4.42016,0.27435},{4.43594,0.27200},{4.45184,0.26944},{4.46786,0.26686},{4.48399,0.26427},{4.50023,0.26169},{4.51660,0.25913},{4.53308,0.25659},{4.54968,0.25410},{4.56641,0.25166},{4.58326,0.24929},{4.60024,0.24700},{4.61734,0.24518},{4.63457,0.24343},{4.65193,0.24176},{4.66941,0.24014},{4.68703,0.23856},{4.70479,0.23702},{4.72268,0.23551},{4.74070,0.23401},{4.75887,0.23251},{4.77717,0.23100},{4.79561,0.22929},{4.81420,0.22756},{4.83293,0.22581},{4.85181,0.22404},{4.87084,0.22225},{4.89002,0.22044},{4.90934,0.21861},{4.92883,0.21676},{4.94846,0.21489},{4.96826,0.21300},{4.98821,0.21111},{5.00832,0.20919},{5.02860,0.20726},{5.04904,0.20530},{5.06965,0.20331},{5.09043,0.20130},{5.11137,0.19927},{5.13250,0.19721},{5.15379,0.19512},{5.17527,0.19300},{5.19692,0.19070},{5.21876,0.18838},{5.24078,0.18605},{5.26298,0.18371},{5.28538,0.18138},{5.30797,0.17905},{5.33075,0.17674},{5.35372,0.17446},{5.37690,0.17221},{5.40028,0.17000},{5.42386,0.16809},{5.44765,0.16622},{5.47165,0.16439},{5.49586,0.16259},{5.52028,0.16081},{5.54493,0.15905},{5.56979,0.15729},{5.59488,0.15554},{5.62020,0.15377},{5.64575,0.15200},{5.67153,0.15001},{5.69754,0.14800},{5.72380,0.14598},{5.75030,0.14396},{5.77704,0.14194},{5.80404,0.13992},{5.83129,0.13791},{5.85879,0.13592},{5.88656,0.13395},{5.91459,0.13200},{5.94289,0.13008},{5.97146,0.12820},{6.00031,0.12636},{6.02944,0.12456},{6.05885,0.12281},{6.08855,0.12112},{6.11854,0.11949},{6.14883,0.11792},{6.17942,0.11642},{6.21032,0.11500}};
(**)


(* ::Input::Initialization:: *)
R11265SBABSdata={{1.77438,0.00000},{1.77692,0.00020},{1.77946,0.00038},{1.78201,0.00052},{1.78457,0.00065},{1.78714,0.00075},{1.78972,0.00083},{1.79230,0.00090},{1.79489,0.00094},{1.79749,0.00098},{1.80009,0.00100},{1.80271,0.00101},{1.80533,0.00102},{1.80795,0.00101},{1.81059,0.00101},{1.81323,0.00100},{1.81588,0.00099},{1.81854,0.00099},{1.82121,0.00098},{1.82388,0.00099},{1.82656,0.00100},{1.82925,0.00107},{1.83195,0.00115},{1.83466,0.00124},{1.83737,0.00134},{1.84009,0.00144},{1.84282,0.00154},{1.84556,0.00165},{1.84831,0.00177},{1.85106,0.00188},{1.85383,0.00200},{1.85660,0.00208},{1.85938,0.00217},{1.86216,0.00225},{1.86496,0.00234},{1.86777,0.00244},{1.87058,0.00254},{1.87340,0.00264},{1.87623,0.00275},{1.87907,0.00287},{1.88192,0.00300},{1.88477,0.00314},{1.88764,0.00329},{1.89051,0.00345},{1.89339,0.00362},{1.89628,0.00381},{1.89918,0.00402},{1.90209,0.00424},{1.90501,0.00447},{1.90793,0.00473},{1.91087,0.00500},{1.91381,0.00534},{1.91677,0.00570},{1.91973,0.00608},{1.92270,0.00647},{1.92568,0.00688},{1.92867,0.00729},{1.93167,0.00771},{1.93468,0.00814},{1.93770,0.00857},{1.94072,0.00900},{1.94376,0.00938},{1.94681,0.00977},{1.94986,0.01015},{1.95293,0.01054},{1.95601,0.01094},{1.95909,0.01134},{1.96219,0.01174},{1.96529,0.01215},{1.96841,0.01257},{1.97153,0.01300},{1.97466,0.01344},{1.97781,0.01389},{1.98096,0.01435},{1.98413,0.01482},{1.98730,0.01531},{1.99049,0.01582},{1.99368,0.01634},{1.99689,0.01687},{2.00010,0.01743},{2.00333,0.01800},{2.00657,0.01863},{2.00981,0.01927},{2.01307,0.01994},{2.01634,0.02062},{2.01962,0.02131},{2.02291,0.02202},{2.02621,0.02275},{2.02952,0.02349},{2.03284,0.02424},{2.03617,0.02500},{2.03951,0.02577},{2.04287,0.02655},{2.04623,0.02734},{2.04961,0.02814},{2.05300,0.02894},{2.05640,0.02974},{2.05981,0.03055},{2.06323,0.03137},{2.06666,0.03218},{2.07011,0.03300},{2.07356,0.03378},{2.07703,0.03457},{2.08051,0.03535},{2.08400,0.03614},{2.08750,0.03694},{2.09102,0.03774},{2.09454,0.03854},{2.09808,0.03935},{2.10163,0.04017},{2.10519,0.04100},{2.10877,0.04187},{2.11235,0.04275},{2.11595,0.04364},{2.11956,0.04454},{2.12319,0.04544},{2.12682,0.04634},{2.13047,0.04725},{2.13413,0.04817},{2.13780,0.04908},{2.14149,0.05000},{2.14519,0.05087},{2.14890,0.05174},{2.15262,0.05261},{2.15636,0.05349},{2.16011,0.05438},{2.16387,0.05527},{2.16765,0.05618},{2.17144,0.05710},{2.17524,0.05804},{2.17906,0.05900},{2.18289,0.06001},{2.18673,0.06104},{2.19059,0.06209},{2.19446,0.06316},{2.19834,0.06425},{2.20224,0.06536},{2.20615,0.06649},{2.21008,0.06764},{2.21402,0.06881},{2.21797,0.07000},{2.22194,0.07111},{2.22592,0.07225},{2.22992,0.07342},{2.23393,0.07462},{2.23795,0.07588},{2.24199,0.07718},{2.24605,0.07853},{2.25012,0.07995},{2.25420,0.08144},{2.25830,0.08300},{2.26241,0.08472},{2.26654,0.08653},{2.27068,0.08841},{2.27484,0.09038},{2.27902,0.09244},{2.28321,0.09458},{2.28741,0.09680},{2.29163,0.09911},{2.29587,0.10151},{2.30012,0.10400},{2.30439,0.10673},{2.30867,0.10954},{2.31297,0.11242},{2.31728,0.11537},{2.32161,0.11838},{2.32596,0.12143},{2.33033,0.12453},{2.33471,0.12766},{2.33910,0.13082},{2.34352,0.13400},{2.34795,0.13729},{2.35239,0.14057},{2.35686,0.14383},{2.36134,0.14706},{2.36584,0.15025},{2.37035,0.15338},{2.37488,0.15643},{2.37943,0.15939},{2.38400,0.16225},{2.38858,0.16500},{2.39319,0.16725},{2.39781,0.16938},{2.40244,0.17140},{2.40710,0.17331},{2.41177,0.17513},{2.41647,0.17685},{2.42118,0.17849},{2.42591,0.18006},{2.43065,0.18156},{2.43542,0.18300},{2.44020,0.18444},{2.44501,0.18584},{2.44983,0.18720},{2.45467,0.18852},{2.45953,0.18981},{2.46441,0.19108},{2.46931,0.19233},{2.47423,0.19356},{2.47917,0.19478},{2.48413,0.19600},{2.48911,0.19723},{2.49410,0.19847},{2.49912,0.19972},{2.50416,0.20098},{2.50922,0.20225},{2.51430,0.20354},{2.51940,0.20486},{2.52452,0.20621},{2.52966,0.20759},{2.53482,0.20900},{2.54001,0.21057},{2.54521,0.21218},{2.55044,0.21382},{2.55569,0.21549},{2.56096,0.21719},{2.56625,0.21891},{2.57156,0.22066},{2.57690,0.22242},{2.58225,0.22421},{2.58763,0.22600},{2.59304,0.22771},{2.59846,0.22942},{2.60391,0.23116},{2.60938,0.23291},{2.61487,0.23469},{2.62039,0.23649},{2.62593,0.23832},{2.63149,0.24018},{2.63708,0.24207},{2.64269,0.24400},{2.64832,0.24618},{2.65398,0.24840},{2.65967,0.25063},{2.66537,0.25288},{2.67111,0.25513},{2.67686,0.25736},{2.68264,0.25958},{2.68845,0.26176},{2.69428,0.26391},{2.70014,0.26600},{2.70602,0.26782},{2.71193,0.26958},{2.71786,0.27129},{2.72382,0.27295},{2.72981,0.27456},{2.73582,0.27613},{2.74186,0.27765},{2.74793,0.27914},{2.75402,0.28058},{2.76014,0.28200},{2.76629,0.28335},{2.77246,0.28468},{2.77867,0.28599},{2.78490,0.28728},{2.79116,0.28856},{2.79744,0.28984},{2.80376,0.29112},{2.81010,0.29240},{2.81647,0.29369},{2.82287,0.29500},{2.82930,0.29656},{2.83576,0.29813},{2.84225,0.29970},{2.84877,0.30126},{2.85532,0.30281},{2.86190,0.30434},{2.86851,0.30583},{2.87515,0.30727},{2.88182,0.30867},{2.88852,0.31000},{2.89525,0.31097},{2.90202,0.31187},{2.90881,0.31273},{2.91564,0.31354},{2.92250,0.31431},{2.92940,0.31506},{2.93632,0.31580},{2.94328,0.31653},{2.95027,0.31726},{2.95730,0.31800},{2.96435,0.31898},{2.97144,0.31997},{2.97857,0.32097},{2.98573,0.32198},{2.99293,0.32300},{3.00015,0.32402},{3.00742,0.32503},{3.01472,0.32603},{3.02205,0.32702},{3.02942,0.32800},{3.03683,0.32886},{3.04427,0.32970},{3.05175,0.33052},{3.05927,0.33133},{3.06682,0.33213},{3.07442,0.33291},{3.08204,0.33369},{3.08971,0.33446},{3.09742,0.33523},{3.10516,0.33600},{3.11294,0.33693},{3.12076,0.33786},{3.12862,0.33876},{3.13653,0.33965},{3.14447,0.34050},{3.15245,0.34131},{3.16047,0.34208},{3.16853,0.34278},{3.17663,0.34343},{3.18478,0.34400},{3.19297,0.34420},{3.20120,0.34432},{3.20947,0.34438},{3.21778,0.34440},{3.22614,0.34438},{3.23454,0.34432},{3.24299,0.34425},{3.25148,0.34416},{3.26001,0.34408},{3.26859,0.34400},{3.27721,0.34411},{3.28588,0.34424},{3.29460,0.34439},{3.30336,0.34456},{3.31217,0.34475},{3.32103,0.34496},{3.32993,0.34519},{3.33888,0.34544},{3.34788,0.34571},{3.35693,0.34600},{3.36603,0.34638},{3.37517,0.34677},{3.38437,0.34717},{3.39362,0.34758},{3.40292,0.34800},{3.41226,0.34842},{3.42166,0.34883},{3.43112,0.34923},{3.44062,0.34962},{3.45018,0.35000},{3.45979,0.35031},{3.46945,0.35059},{3.47917,0.35086},{3.48894,0.35110},{3.49877,0.35131},{3.50866,0.35150},{3.51859,0.35167},{3.52859,0.35181},{3.53864,0.35192},{3.54875,0.35200},{3.55892,0.35199},{3.56915,0.35194},{3.57944,0.35188},{3.58978,0.35179},{3.60019,0.35169},{3.61065,0.35157},{3.62118,0.35144},{3.63177,0.35130},{3.64242,0.35115},{3.65313,0.35100},{3.66391,0.35100},{3.67475,0.35099},{3.68565,0.35097},{3.69662,0.35094},{3.70765,0.35088},{3.71875,0.35078},{3.72992,0.35066},{3.74116,0.35049},{3.75246,0.35027},{3.76383,0.35000},{3.77527,0.34954},{3.78678,0.34902},{3.79836,0.34844},{3.81001,0.34781},{3.82174,0.34713},{3.83353,0.34639},{3.84540,0.34561},{3.85734,0.34478},{3.86936,0.34391},{3.88145,0.34300},{3.89362,0.34216},{3.90586,0.34128},{3.91818,0.34035},{3.93058,0.33936},{3.94306,0.33831},{3.95562,0.33720},{3.96826,0.33602},{3.98097,0.33476},{3.99377,0.33342},{4.00666,0.33200},{4.01962,0.33041},{4.03268,0.32872},{4.04581,0.32695},{4.05903,0.32508},{4.07234,0.32313},{4.08574,0.32108},{4.09922,0.31895},{4.11279,0.31672},{4.12646,0.31441},{4.14021,0.31200},{4.15406,0.30954},{4.16800,0.30698},{4.18203,0.30434},{4.19616,0.30159},{4.21039,0.29875},{4.22471,0.29581},{4.23913,0.29276},{4.25364,0.28962},{4.26826,0.28636},{4.28298,0.28300},{4.29780,0.27659},{4.31272,0.27099},{4.32775,0.26610},{4.34288,0.26183},{4.35812,0.25805},{4.37346,0.25467},{4.38892,0.25158},{4.40448,0.24868},{4.42016,0.24585},{4.43594,0.24300},{4.45184,0.24034},{4.46786,0.23690},{4.48399,0.23283},{4.50023,0.22827},{4.51660,0.22338},{4.53308,0.21829},{4.54968,0.21317},{4.56641,0.20867},{4.58326,0.20407},{4.60024,0.19900},{4.61734,0.19295},{4.63457,0.18653},{4.65193,0.18035},{4.66941,0.17436},{4.68703,0.16839},{4.70479,0.16240},{4.72268,0.15633},{4.74070,0.15000},{4.75887,0.14348},{4.77717,0.13683},{4.79561,0.13005},{4.81420,0.12313},{4.83293,0.11607},{4.85181,0.10887},{4.87084,0.10153},{4.89002,0.09405},{4.90934,0.08643},{4.92883,0.07866},{4.94846,0.07074},{4.96826,0.06268},{4.98821,0.05447},{5.00832,0.04611},{5.02860,0.03578},{5.04904,0.02523},{5.06965,0.01555},{5.09043,0.00729},{5.11137,0.00104},{5.13250,0.00000},{5.15379,0.00000},{5.17527,0.00000},{5.19692,0.00000},{5.21876,0.00000},{5.24078,0.00000},{5.26298,0.00000},{5.28538,0.00000},{5.30797,0.00000},{5.33075,0.00000},{5.35372,0.00000},{5.37690,0.00000},{5.40028,0.00000},{5.42386,0.00000},{5.44765,0.00000},{5.47165,0.00000},{5.49586,0.00000},{5.52028,0.00000},{5.54493,0.00000},{5.56979,0.00000},{5.59488,0.00000},{5.62020,0.00000},{5.64575,0.00000},{5.67153,0.00000},{5.69754,0.00000},{5.72380,0.00000},{5.75030,0.00000},{5.77704,0.00000},{5.80404,0.00000},{5.83129,0.00000},{5.85879,0.00000},{5.88656,0.00000},{5.91459,0.00000},{5.94289,0.00000},{5.97146,0.00000},{6.00031,0.00000},{6.02944,0.00000},{6.05885,0.00000},{6.08855,0.00000},{6.11854,0.00000},{6.14883,0.00000},{6.17942,0.00000},{6.21032,0.00000}};
(**)


(* ::Input::Initialization:: *)
(**)
MaPMTSBAUVGlassEffEnergyDataRawSE={{1.5,0},{1.6,0},{1.61445,0.0},{1.63569,0.0},{1.6575,0.0007},{1.6799,0.0014},{1.70291,0.0028},{1.72656,0.0056},{1.75088,0.01},{1.77589,0.0181},{1.80163,0.03},{1.82812,0.06},{1.85541,0.1},{1.88352,0.18},{1.9125,0.3},{1.94238,0.49},{1.97321,0.77},{2.00504,1.21},{2.03791,1.71},{2.07187,2.29},{2.10699,3.0},{2.14332,3.7},{2.18092,4.5},{2.21987,5.2},{2.26023,6.1},{2.30208,7.0},{2.34552,8.3},{2.39062,10.8},{2.4375,13.6},{2.48625,17.5},{2.53699,19.6},{2.58984,21.7},{2.64495,23.8},{2.70245,25.9},{2.7625,28.0},{2.82528,30.0},{2.89099,31.2},{2.95982,32.0},{3.03201,32.5},{3.10781,33.0},{3.1875,33.5},{3.27138,34.0},{3.3598,34.5},{3.45312,35.0},{3.55179,35.0},{3.65625,34.9},{3.76705,34.3},{3.88477,33.5},{4.01008,32.8},{4.14375,32.1},{4.28664,29.2},{4.43973,26.9},{4.60417,24.4},{4.78125,23.0},{4.9725,21.0},{5.17969,17.0},{5.40489,7.8},{5.65057,6.1},{5.91964,5.2},{6.21563,3.9},{6.54276,2.7},{6.90625,0.0},{6.95,0},{7.0,0}};
(**)
MaPMTSBAUVGlassEffEnergyDataSE=Transpose[{Transpose[MaPMTSBAUVGlassEffEnergyDataRawSE][[1]],Transpose[MaPMTSBAUVGlassEffEnergyDataRawSE][[2]]/100}];
(**)
MaPMTSBABSGlassEffEnergyDataRawSE={{1.5,0},{1.6,0},{1.61445,0.0},{1.63569,0.0},{1.6575,0.0007},{1.6799,0.0014},{1.70291,0.0028},{1.72656,0.0056},{1.75088,0.01},{1.77589,0.0181},{1.80163,0.03},{1.82812,0.06},{1.85541,0.1},{1.88352,0.18},{1.9125,0.3},{1.94238,0.49},{1.97321,0.77},{2.00504,1.21},{2.03791,1.71},{2.07187,2.29},{2.10699,3.0},{2.14332,3.7},{2.18092,4.5},{2.21987,5.2},{2.26023,6.1},{2.30208,7.0},{2.34552,8.3},{2.39062,10.8},{2.4375,13.6},{2.48625,17.5},{2.53699,19.6},{2.58984,21.7},{2.64495,23.8},{2.70245,25.9},{2.7625,28.0},{2.82528,30.0},{2.89099,31.2},{2.95982,32.0},{3.03201,32.5},{3.10781,33.0},{3.1875,33.5},{3.27138,34.0},{3.3598,34.5},{3.45312,35.0},{3.55179,35.0},{3.65625,35.0},{3.76705,34.0},{3.88477,33.0},{4.01008,32.0},{4.14375,31.0},{4.28664,27.2},{4.43973,23.6},{4.60417,20.0},{4.78125,16.5},{4.9725,13.0},{5.17969,10.0},{5.40489,1.5},{5.65057,1.0},{5.91964,0.5},{6.21563,0.0},{6.54276,0.0},{6.90625,0.0},{6.95,0},{7.0,0}};
(**)
MaPMTSBABSGlassEffEnergyDataSE=Transpose[{Transpose[MaPMTSBABSGlassEffEnergyDataRawSE][[1]],Transpose[MaPMTSBABSGlassEffEnergyDataRawSE][[2]]/100}];
(**)
MaPMTSBAUVGlassEffEnergyData=R11265SBAUVdata;
MaPMTSBABSGlassEffEnergyData=R11265SBABSdata;


(* ::Input::Initialization:: *)
debugMakePlots@ListPlot[{MaPMTSBAUVGlassEffEnergyDataSE,R11265SBAUVdata},PlotRange->All,GridLines->Automatic,AxesLabel->labelEffVsEv];
debugMakePlots@ListPlot[{MaPMTSBABSGlassEffEnergyDataSE,R11265SBABSdata},PlotRange->All,GridLines->Automatic,AxesLabel->labelEffVsEv];
(**)


(* ::Subsubtitle::Initialization:: *)
(*(*(*(*(*MAPMT OLD22*)*)*)*)*)


(* ::Input::Initialization:: *)
tagDataPlot="MAPMT OLD22";
debugDoVerbose[" tagDataPlot           = ",tagDataPlot];
debugDoVerbose[" thisDataPlotInset     = ",thisDataPlotInset];
debugDoVerbose[" thisGraphicsInsetText = ",thisGraphicsInsetText];
debugDoVerbose[" thisGraphicsInset     = ",thisGraphicsInset];


(* ::Input::Initialization:: *)
rawDatMAPMTOLD22={{1.61445,0.00/100},{1.65750,0.00/100},{1.70291,0.00/100},{1.72656,0.01/100},{1.77589,0.01/100},{1.82813,0.11/100},{1.88352,0.36/100},{1.94238,0.91/100},{2.00504,1.93/100},{2.07188,3.32/100},{2.14332,5.02/100},{2.21987,6.97/100},{2.30208,9.47/100},{2.39063,12.31/100},{2.48625,17.96/100},{2.58984,22.80/100},{2.70245,25.57/100},{2.82528,28.72/100},{2.95982,31.32/100},{3.10781,33.03/100},{3.27138,33.93/100},{3.45313,37.01/100},{3.65625,38.29/100},{3.88477,39.29/100},{4.14375,38.72/100},{4.43973,34.83/100},{4.78125,32.23/100},{5.17969,26.65/100},{5.65057,20.72/100},{6.21563,15.29/100},{6.23000,0.00/100},{6.25000,0.00/100},{6.50000,0.00/100},{6.54276,0.00/100},{6.90625,0.00}};
debugMakePlots@ListPlot[rawDatMAPMTOLD22,Joined->True,AxesLabel->labelEffVsEv];
debugDoVerbose[rawDatMAPMTOLD22//TableForm];
debugDoVerbose[rawDatMAPMTOLD22=Drop[rawDatMAPMTOLD22,-5]];
debugDoVerbose[rawDatMAPMTOLD22=Drop[rawDatMAPMTOLD22,+5]];
debugDoVerbose[rawDatMAPMTOLD22//TableForm];


(* ::Input::Initialization:: *)
eneMin=Min[Map[#[[1]]&,rawDatMAPMTOLD22]];
eneMax=Max[Map[#[[1]]&,rawDatMAPMTOLD22]];
debugDoVerbose@(lamMin=Ceiling@\[Lambda][eneMax]);
debugDoVerbose@(lamMax=Floor@\[Lambda][eneMin]);
debugDoVerbose@(minE=\[Epsilon][\[Lambda][eneMin]]);
debugDoVerbose@(maxE=\[Epsilon][\[Lambda][eneMax]]);
MAPMTOLD22EnergyFunc=Interpolation[rawDatMAPMTOLD22];
debugMakePlots@Plot[MAPMTOLD22EnergyFunc[inputDataForRICH`Private`s],{inputDataForRICH`Private`s,minE,maxE},AxesLabel->labelEffVsEv];
MAPMTOLD22EnergyData=Table[{inputDataForRICH`Private`s,MAPMTOLD22EnergyFunc[inputDataForRICH`Private`s]},{inputDataForRICH`Private`s,minE,maxE,0.01}];
debugMakePlots@ListPlot[MAPMTOLD22EnergyData,AxesLabel->labelEffVsEv];
debugDoVerbose[(deltaE=(maxE-minE))];
debugDoVerbose[(energyAveragedMAPMTOLD22=NIntegrate[MAPMTOLD22EnergyFunc[inputDataForRICH`Private`s],{inputDataForRICH`Private`s,minE,maxE}]/(maxE-minE))];
debugDoVerbose[(37000*0.05^2*deltaE*energyAveragedMAPMTOLD22)];


(* ::Subsubtitle::Initialization:: *)
(*(*(*(*(*MAPMT22 - EDI22*)*)*)*)*)


(* ::Input::Initialization:: *)
(*MAPMT EDI22 -  should be similar to MAPMT2022*)
tagDataPlot="MAPMT2022";
debugDoVerbose[" tagDataPlot           = ",tagDataPlot];
debugDoVerbose[" thisDataPlotInset     = ",thisDataPlotInset];
debugDoVerbose[" thisGraphicsInsetText = ",thisGraphicsInsetText];
debugDoVerbose[" thisGraphicsInset     = ",thisGraphicsInset];


(* ::Input::Initialization:: *)
(*rawDatMAPMT22A={};
{{221.85906059393105`,12.76062120482213`},{213.5858824487254`,13.236393809662314`},{205.31270430351978`,14.001597926602969`},{197.17741246073425`,15.932006160484278`},{189.59366582762908`,19.241277418566533`},{181.32048768242345`,24.06729800326982`},{173.32308214205798`,30.54795421701423`},{164.77413139201218`,37.02861043075864`},{156.63883954922665`,45.81544748322456`},{148.77932031128128`,55.64326125747134`},{140.36825586365555`,74.94734359628447`},{132.5087366257102`,91.76947249153594`},{124.78710369018495`,99.76687803190137`},{115.96238033529896`,111.76298634244955`},{108.79229260945407`,120.58770969733553`},{99.69179664972786`,127.89568372560052`},{91.97016371420261`,131.89438649578324`},{83.55909926657688`,135.89308926596595`},{75.56169372621144`,139.0644742216281`},{67.6264018834259`,144.0283811087515`},{59.29111004064036`,144.4420400160118`},{43.15841265748938`,129.27454674980146`},{31.30019064936131`,105.9717616408056`},{23.027012504155675`,74.8094572938644`},{35.023120814703844`,117.1784384392533`},{27.0257152743384`,93.97565333025744`},{18.89042343155286`,52.0582173945489`}};*)
rawDatMAPMT22={{220.98381839766935`,12.554706795254475`},{213.67252581213853`,13.042126300956511`},{204.89897470950157`,14.504384818062675`},{197.10026261826866`,15.2355140766158`},{189.54526027988678`,19.1348701222322`},{181.01541893010082`,24.009065179252758`},{172.72928733316587`,30.34551875337948`},{164.44315573623095`,37.169391833208266`},{157.13186315070013`,45.69923318299422`},{147.13976328380798`,55.20391354418433`},{140.0721804511282`,75.1881132779686`},{132.2734683598953`,91.2729569661364`},{124.71846602151344`,99.55908856307136`},{117.40717343598261`,111.5008664527717`},{106.92765406338842`,121.73667607251487`},{99.12894197215553`,128.3168393994926`},{91.33022988092264`,130.9976466808539`},{82.80038853113666`,136.11555149072552`},{74.75796668705274`,138.55264901923576`},{67.44667410152192`,144.64539284051145`},{58.91683275173595`,144.50168308766044`},{51.11812066050307`,133.92216371506626`},{43.319408569270166`,129.0479686580457`},{35.23327697233523`,117.34990052119637`},{26.74714537540029`,94.19747400034875`},{19.19214303701843`,51.79197700426994`}
};
(*(**)
rawDatMAPMT22=Round[Join[rawDatMAPMT22A,rawDatMAPMT22B],0.01]*)
(**)
border=Round[{{17.5`,157.9`},{222.4`,157.9`},{222.4`,12.5`},{17.5`,12.5`}},0.1];
Graphics[{Point[rawDatMAPMT22],Point@border}];
(**)
Off[InterpolatingFunction::dmval];
WithCleanup[
ClearAll[aaa,bbb];(*2026-12-01: aaa and bbb are the unknowns of Solve below; a value left in the kernel (the CALCULATOR BODY cell "aaa = {...}" writes inputDataForRICH`aaa, which is on $ContextPath) made a second SETUP fail here*)
inputDataForRICH`Private`x=Map[Round,Transpose[rawDatMAPMT22][[1]]];
y=Map[Round,Transpose[rawDatMAPMT22][[2]]];
solX=N@Solve[200==17.5*aaa+bbb&&700==222.4*aaa+bbb,{aaa,bbb}];
solY=N@Solve[0==12.5*aaa+bbb&&42.5==157.9*aaa+bbb,{aaa,bbb}];
mapX:=aaa*#1+bbb&/.First@solX;
lambdaData=Round[mapX/@inputDataForRICH`Private`x,0.01];
mapY:=aaa*#1+bbb&/.First@solY;
rawDatMAPMT22Data=Round[mapY/@y,0.01];
lambdaMinPlot=170;
lambdaMaxPlot=730;
rawDatMAPMT22WavLenRaw=Transpose[{lambdaData,rawDatMAPMT22Data}];
debugDoVerbose[lambdaMin=Min[Map[#[[1]]&,rawDatMAPMT22WavLenRaw]]];
debugDoVerbose[lambdaMax=Max[Map[#[[1]]&,rawDatMAPMT22WavLenRaw]]];
rawDatMAPMT22WavLen=Round[MovingAverage[rawDatMAPMT22WavLenRaw,4],0.01];
func=Interpolation[rawDatMAPMT22WavLen];
debugMakePlotsPrint@Plot[func[inputDataForRICH`Private`x],{inputDataForRICH`Private`x,lambdaMin+1,lambdaMax-1},AxesLabel->labelEffVsNm];
additionalFakeData=Join[Table[{\[Lambda],0},{\[Lambda],lambdaMax+1,lambdaMaxPlot,+5}],Table[{\[Lambda],0},{\[Lambda],lambdaMin-1,lambdaMinPlot,-5}]];
debugDoVerbose@additionalFakeData;
(*additionalFakeData={};*)
rawDatMAPMT22WavLenRaw=Transpose[{lambdaData,rawDatMAPMT22Data}];
rawDatMAPMT22WavLenRaw=DeleteDuplicates[Join[additionalFakeData,rawDatMAPMT22WavLenRaw]];
rawDatMAPMT22WavLenRaw=Sort[rawDatMAPMT22WavLenRaw,#1[[1]]<#2[[1]]&];
rawDatMAPMT22WavLen=Round[MovingAverage[rawDatMAPMT22WavLenRaw,4],0.01];
debugMakePlotsPrint@ListPlot[{Style[rawDatMAPMT22WavLenRaw,Red],Style[rawDatMAPMT22WavLen,Green],Style[additionalFakeData,Blue]},PlotRange->{{lambdaMinPlot,lambdaMaxPlot},All},AxesLabel->labelEffVsNm];
MAPMT22EnergyData=Map[{\[Epsilon][#[[1]]],#[[2]]/100}&,rawDatMAPMT22WavLen];
debugMakePlotsPrint@ListPlot[MAPMT22EnergyData,PlotRange->{{\[Epsilon][lambdaMaxPlot],\[Epsilon][lambdaMinPlot]},All},AxesLabel->labelEffVsEv];
debugDoVerbose[" RAW DATA \n",TableForm@nf@rawDatMAPMT22WavLenRaw];
debugDoVerbose[" CLEAN DATA \n",TableForm@nf@rawDatMAPMT22WavLen];
,
ClearAll[inputDataForRICH`Private`x,y,solX,solY,mapX,mapY,aaa,bbb]
];
On[InterpolatingFunction::dmval];
(**)


pdeMAPMT22WavLen=rawDatMAPMT22WavLen;




(* ::Subsubtitle::Initialization:: *)
(*(*(*(*(*TB2021A*)*)*)*)*)


(* ::Input::Initialization:: *)
tagDataPlot="TB2021A";
debugDoVerbose[" tagDataPlot           = ",tagDataPlot];
debugDoVerbose[" thisDataPlotInset     = ",thisDataPlotInset];
debugDoVerbose[" thisGraphicsInsetText = ",thisGraphicsInsetText];
debugDoVerbose[" thisGraphicsInset     = ",thisGraphicsInset];


(* ::Input::Initialization:: *)
R5900WavLenRawData={{200.`,0.`},{210.`,0.`},{220.`,0.`},{230.`,0.`},{240.`,0.`},{250.`,0.`},{260.`,0.01`},{270.`,0.04`},{280.`,0.09`},{290.`,0.12`},{300.`,0.15`},{310.`,0.17`},{320.`,0.18`},{330.`,0.19`},{340.`,0.197`},{350.`,0.2`},{360.`,0.202`},{370.`,0.203`},{380.`,0.204`},{390.`,0.203`},{400.`,0.202`},{410.`,0.201`},{420.`,0.2`},{430.`,0.197`},{440.`,0.19`},{450.`,0.18`},{460.`,0.17`},{470.`,0.16`},{480.`,0.145`},{490.`,0.135`},{500.`,0.12`},{510.`,0.11`},{520.`,0.1`},{530.`,0.09`},{540.`,0.07`},{550.`,0.05`},{560.`,0.04`},{570.`,0.035`},{580.`,0.03`},{590.`,0.025`},{600.`,0.02`},{610.`,0.017`},{620.`,0.01`},{630.`,0.007`},{640.`,0.004`},{650.`,0.002`},{660.`,0.001`},{670.`,0.0008`},{680.`,0.0004`},{690.`,0.0002`},{700.`,0.0001`},{710.`,0.`},{720.`,0.`},{800.`,0.`}};
R5900WavLenData=R5900WavLenRawData;
R5900EnergyData=Transpose[{\[Epsilon][Transpose[R5900WavLenData][[1]]],Transpose[R5900WavLenData][[2]]}];
R5900EnergyFunc=Interpolation[R5900EnergyData];
debugMakePlots@Plot[R5900EnergyFunc[\[FormalX]],{\[FormalX],1.8,6.2},AxesLabel->labelEffVsEv];


(* ::Input::Initialization:: *)
lensTransWavLen={{800.,0.6496},{799.,0.6516},{798.,0.6505},{797.,0.6506},{796.,0.6522},{795.,0.6514},{794.,0.6525},{793.,0.6523},{792.,0.6528},{791.,0.6531},{790.,0.6539},{789.,0.6535},{788.,0.6534},{787.,0.6552},{786.,0.6543},{785.,0.6538},{784.,0.6531},{783.,0.655},{782.,0.6545},{781.,0.6557},{780.,0.6559},{779.,0.6543},{778.,0.6556},{777.,0.6567},{776.,0.6573},{775.,0.6576},{774.,0.6582},{773.,0.6568},{772.,0.658},{771.,0.6584},{770.,0.6594},{769.,0.6591},{768.,0.6594},{767.,0.6585},{766.,0.6593},{765.,0.6603},{764.,0.6598},{763.,0.6593},{762.,0.6612},{761.,0.6608},{760.,0.6607},{759.,0.6616},{758.,0.6612},{757.,0.662},{756.,0.6627},{755.,0.6623},{754.,0.6618},{753.,0.6629},{752.,0.6637},{751.,0.6637},{750.,0.6645},{749.,0.6633},{748.,0.6637},{747.,0.6644},{746.,0.665},{745.,0.665},{744.,0.6666},{743.,0.6656},{742.,0.6666},{741.,0.6671},{740.,0.6669},{739.,0.6667},{738.,0.667},{737.,0.6668},{736.,0.668},{735.,0.6682},{734.,0.6679},{733.,0.6684},{732.,0.6688},{731.,0.6687},{730.,0.6691},{729.,0.6695},{728.,0.6702},{727.,0.6708},{726.,0.6708},{725.,0.6702},{724.,0.671},{723.,0.6714},{722.,0.6721},{721.,0.6728},{720.,0.6721},{719.,0.6711},{718.,0.6716},{717.,0.6728},{716.,0.6732},{715.,0.6727},{714.,0.6725},{713.,0.6725},{712.,0.6731},{711.,0.6736},{710.,0.674},{709.,0.6744},{708.,0.6741},{707.,0.6736},{706.,0.6742},{705.,0.675},{704.,0.6749},{703.,0.675},{702.,0.6747},{701.,0.6743},{700.,0.6748},{699.,0.6755},{698.,0.6758},{697.,0.6756},{696.,0.6749},{695.,0.6754},{694.,0.6765},{693.,0.676},{692.,0.6758},{691.,0.676},{690.,0.6758},{689.,0.6757},{688.,0.6762},{687.,0.6762},{686.,0.676},{685.,0.6764},{684.,0.6771},{683.,0.6773},{682.,0.6771},{681.,0.6765},{680.,0.6764},{679.,0.6776},{678.,0.678},{677.,0.6778},{676.,0.6776},{675.,0.6768},{674.,0.6767},{673.,0.6775},{672.,0.6776},{671.,0.6771},{670.,0.6767},{669.,0.6759},{668.,0.6759},{667.,0.6765},{666.,0.6767},{665.,0.6763},{664.,0.6766},{663.,0.6757},{662.,0.6755},{661.,0.6762},{660.,0.6764},{659.,0.6764},{658.,0.6767},{657.,0.6761},{656.,0.6759},{655.,0.6765},{654.,0.677},{653.,0.6773},{652.,0.6771},{651.,0.6765},{650.,0.6765},{649.,0.6774},{648.,0.6775},{647.,0.6781},{646.,0.6781},{645.,0.6776},{644.,0.6775},{643.,0.6783},{642.,0.6788},{641.,0.6788},{640.,0.6785},{639.,0.6779},{638.,0.6782},{637.,0.6792},{636.,0.6798},{635.,0.6798},{634.,0.6796},{633.,0.6793},{632.,0.6798},{631.,0.6809},{630.,0.6809},{629.,0.6814},{628.,0.6809},{627.,0.6808},{626.,0.6811},{625.,0.6825},{624.,0.6829},{623.,0.6832},{622.,0.6835},{621.,0.6822},{620.,0.6829},{619.,0.6838},{618.,0.6844},{617.,0.6848},{616.,0.6848},{615.,0.6843},{614.,0.6847},{613.,0.6857},{612.,0.6854},{611.,0.6861},{610.,0.6861},{609.,0.6858},{608.,0.6864},{607.,0.6875},{606.,0.6875},{605.,0.6878},{604.,0.6875},{603.,0.6877},{602.,0.6876},{601.,0.6886},{600.,0.6894},{599.,0.6889},{598.,0.6896},{597.,0.6881},{596.,0.6892},{595.,0.6894},{594.,0.6902},{593.,0.69},{592.,0.6899},{591.,0.6896},{590.,0.6901},{589.,0.691},{588.,0.6918},{587.,0.6916},{586.,0.6917},{585.,0.6911},{584.,0.6921},{583.,0.6931},{582.,0.693},{581.,0.6936},{580.,0.6939},{579.,0.6934},{578.,0.6943},{577.,0.6946},{576.,0.6953},{575.,0.6953},{574.,0.6957},{573.,0.6952},{572.,0.6957},{571.,0.696},{570.,0.6968},{569.,0.6972},{568.,0.6974},{567.,0.6965},{566.,0.6973},{565.,0.6979},{564.,0.6979},{563.,0.698},{562.,0.6981},{561.,0.6979},{560.,0.6981},{559.,0.6976},{558.,0.6978},{557.,0.6982},{556.,0.6979},{555.,0.6985},{554.,0.6981},{553.,0.6971},{552.,0.6975},{551.,0.6977},{550.,0.698},{549.,0.698},{548.,0.6977},{547.,0.6973},{546.,0.6977},{545.,0.698},{544.,0.6975},{543.,0.6974},{542.,0.6969},{541.,0.6968},{540.,0.6967},{539.,0.6969},{538.,0.6965},{537.,0.6963},{536.,0.6956},{535.,0.6956},{534.,0.6955},{533.,0.6955},{532.,0.695},{531.,0.6947},{530.,0.6943},{529.,0.6937},{528.,0.6939},{527.,0.6935},{526.,0.6932},{525.,0.6927},{524.,0.692},{523.,0.6917},{522.,0.6917},{521.,0.691},{520.,0.6903},{519.,0.6896},{518.,0.6889},{517.,0.6883},{516.,0.6882},{515.,0.6875},{514.,0.6871},{513.,0.6864},{512.,0.6855},{511.,0.685},{510.,0.685},{509.,0.6845},{508.,0.684},{507.,0.6836},{506.,0.6832},{505.,0.6833},{504.,0.6836},{503.,0.6834},{502.,0.6836},{501.,0.6835},{500.,0.6832},{499.,0.6833},{498.,0.6836},{497.,0.6834},{496.,0.6833},{495.,0.6835},{494.,0.6833},{493.,0.6833},{492.,0.6835},{491.,0.6833},{490.,0.6829},{489.,0.6829},{488.,0.6827},{487.,0.6825},{486.,0.6823},{485.,0.682},{484.,0.6814},{483.,0.6811},{482.,0.6809},{481.,0.6809},{480.,0.6803},{479.,0.6794},{478.,0.6787},{477.,0.6777},{476.,0.6765},{475.,0.6761},{474.,0.6758},{473.,0.6751},{472.,0.6744},{471.,0.6731},{470.,0.6724},{469.,0.672},{468.,0.6711},{467.,0.6704},{466.,0.6699},{465.,0.669},{464.,0.6676},{463.,0.6678},{462.,0.6676},{461.,0.6669},{460.,0.6662},{459.,0.6651},{458.,0.6643},{457.,0.6645},{456.,0.6636},{455.,0.6626},{454.,0.6623},{453.,0.6609},{452.,0.6599},{451.,0.6595},{450.,0.6587},{449.,0.6577},{448.,0.6569},{447.,0.6558},{446.,0.655},{445.,0.655},{444.,0.654},{443.,0.6528},{442.,0.6519},{441.,0.6512},{440.,0.6504},{439.,0.6507},{438.,0.6506},{437.,0.651},{436.,0.6506},{435.,0.6498},{434.,0.6499},{433.,0.6509},{432.,0.6511},{431.,0.6507},{430.,0.6512},{429.,0.6506},{428.,0.6504},{427.,0.6512},{426.,0.651},{425.,0.6507},{424.,0.6501},{423.,0.6501},{422.,0.6497},{421.,0.6504},{420.,0.6492},{419.,0.6492},{418.,0.6495},{417.,0.6492},{416.,0.6489},{415.,0.6495},{414.,0.6495},{413.,0.6498},{412.,0.6507},{411.,0.6502},{410.,0.6494},{409.,0.6508},{408.,0.6504},{407.,0.6504},{406.,0.6501},{405.,0.6493},{404.,0.6486},{403.,0.648},{402.,0.6468},{401.,0.6455},{400.,0.6433},{399.,0.6405},{398.,0.6382},{397.,0.6355},{396.,0.6327},{395.,0.6289},{394.,0.6246},{393.,0.6201},{392.,0.6141},{391.,0.6098},{390.,0.6025},{389.,0.596},{388.,0.5876},{387.,0.5797},{386.,0.5707},{385.,0.5633},{384.,0.5545},{383.,0.546},{382.,0.5386},{381.,0.5321},{380.,0.528},{379.,0.5261},{378.,0.5295},{377.,0.5293},{376.,0.5314},{375.,0.5326},{374.,0.5335},{373.,0.5332},{372.,0.5317},{371.,0.5288},{370.,0.5243},{369.,0.5202},{368.,0.5126},{367.,0.5065},{366.,0.4982},{365.,0.4899},{364.,0.4799},{363.,0.4706},{362.,0.4592},{361.,0.4481},{360.,0.4363},{359.,0.4231},{358.,0.4102},{357.,0.3966},{356.,0.3821},{355.,0.3669},{354.,0.3518},{353.,0.3358},{352.,0.3193},{351.,0.3028},{350.,0.2855},{349.,0.268},{348.,0.2505},{347.,0.2326},{346.,0.2148},{345.,0.1973},{344.,0.1796},{343.,0.162},{342.,0.1454},{341.,0.1291},{340.,0.1137},{339.,0.0989},{338.,0.0849},{337.,0.0721},{336.,0.0603},{335.,0.0497},{334.,0.0403},{333.,0.0322},{332.,0.0251},{331.,0.0192},{330.,0.0144},{329.,0.0105},{328.,0.0075},{327.,0.0052},{326.,0.0035},{325.,0.0022},{324.,0.0014},{323.,0.0008},{322.,0.0005},{321.,0.0003},{320.,0.0001},{319.,0.},{318.,0.},{317.,0.},{316.,0.},{315.,0.},{314.,0.},{313.,0.},{312.,0.},{311.,0.},{310.,0.},{309.,0.},{308.,0.},{307.,0.},{306.,0.},{300.,0.},{275.,0.},{250.,0.},{225.,0.},{200.,0.}};
lensTransWavLenData=lensTransWavLen;
lensTransEnergyData=Transpose[{\[Epsilon][Transpose[lensTransWavLenData][[1]]],Transpose[lensTransWavLenData][[2]]}];
lensTransEnergyFunc=Interpolation[lensTransEnergyData];
debugMakePlots@Plot[lensTransEnergyFunc[\[FormalX]],{\[FormalX],1.8,6.2}];


(* ::Input::Initialization:: *)
mminE=\[Epsilon][\[Lambda]ThisMaxRef];
mmaxE=\[Epsilon][\[Lambda]ThisMinRef];
TB2021AEnergyFunc[inputDataForRICH`Private`s_]=lensTransEnergyFunc[inputDataForRICH`Private`s]*R5900EnergyFunc[inputDataForRICH`Private`s]*window[inputDataForRICH`Private`s,mminE,mmaxE];
debugMakePlots@Plot[TB2021AEnergyFunc[inputDataForRICH`Private`s],{inputDataForRICH`Private`s,mminE,mmaxE},AxesLabel->labelEffVsEv];
TB2021AEnergyData=Table[   {inputDataForRICH`Private`s,                TB2021AEnergyFunc[inputDataForRICH`Private`s]},{inputDataForRICH`Private`s,mminE,mmaxE,0.01}];
debugMakePlots@ListPlot[TB2021AEnergyData,AxesLabel->labelEffVsEv];


(* ::Subtitle:: *)
(*MPPC/SIPM*)


(* ::Subsubtitle::Initialization:: *)
(*(*(*(*(*SIPMFBK*)*)*)*)*)


(* ::Input::Initialization:: *)
tagDataPlot="SIPMFBK";
debugDoVerbose[" tagDataPlot           = ",tagDataPlot];
debugDoVerbose[" thisDataPlotInset     = ",thisDataPlotInset];
debugDoVerbose[" thisGraphicsInsetText = ",thisGraphicsInsetText];
debugDoVerbose[" thisGraphicsInset     = ",thisGraphicsInset];


(* ::Input::Initialization:: *)
(*rawDatSIPMFBK={
{78.06486486486486`,126.0297297297288`},{84.02162162162162`,128.164864864864`},{94.36756756756756`,140.08405405405398`},{104.4`,153.25162162162155`},
{106.90810810810811`,156.07324324324316`},{110.67027027027027`,156.07324324324316`},{115.37297297297297`,151.68405405405397`},{121.32972972972973`,142.59216216216208`},{126.03243243243242`,136.0083783783783`},
{146.4108108108108`,110.30027027027022`},{181.2108108108108`,78.32189189189185`},{223.53513513513516`,50.10567567567563`},
{128.23699421965318`,131.9267493979741`},
{137.49017341040468`,115.23079564074868`},{139.09942196531796`,113.82270315519955`},{140.10520231213877`,113.21923494710705`},{143.92716763005785`,111.60998639219376`},{149.7606936416185`,107.38570893554636`},{153.1803468208093`,104.5695239644481`},{159.21502890173412`,98.7359979528874`},{165.65202312138734`,92.29900373323423`},{173.6982658959538`,85.25854130548856`},{188.3826589595376`,73.390333213003`},{198.03815028901738`,66.5510268546215`},{215.33757225433533`,55.889755178320925`},
{61.1927321668907`,34.486594885599686`},{61.54401076715988`,37.82374158815688`},{61.89528936742905`,44.322395693136656`},{62.07092866756364`,49.59157469717432`},{62.597846567967416`,60.481211305518826`},{63.827321668909526`,65.39911170928731`},{63.827321668909526`,69.26317631224826`},{64.70551816958249`,73.65415881561297`},{65.05679676985164`,78.57205921938146`},{65.40807537012083`,85.24635262449583`},{66.28627187079377`,90.5155316285335`},{66.98882907133213`,97.54110363391705`},{67.16446837146671`,102.45900403768552`},{68.21830417227426`,106.67434724091565`},{69.27213997308178`,111.24096904441495`},{70.67725437415848`,114.75375504710674`},{71.37981157469684`,116.68578734858721`},{72.25800807536979`,118.61781965006769`},{73.31184387617733`,121.25240915208651`},{73.8387617765811`,123.18444145356699`},{74.71695827725404`,124.58955585464369`},{83.85020188425264`,127.04850605652798`},{81.74253028263757`,126.6972274562588`},{80.33741588156087`,126.34594885598963`},{78.75666218034957`,125.99467025572045`},{76.29771197846534`,125.64339165545127`}};
*)
rawDatSIPMFBK={
{61.2,34.5},{61.5,37.8},{61.9,44.3},{62.1,49.6},{62.6,60.5},{63.8,69.3},{63.8,65.4},{64.7,73.7},{65.1,78.6},{65.4,85.2},{66.3,90.5},{67.,97.5},{67.2,102.5},{68.2,106.7},{69.3,111.2},{70.7,114.8},{71.4,116.7},{72.3,118.6},{73.3,121.3},{73.8,123.2},{74.7,124.6},{76.3,125.6},{78.1,126.},{78.8,126.},{80.3,126.3},{81.7,126.7},{83.9,127.},{84.,128.2},{94.4,140.1},{104.4,153.3},{106.9,156.1},{110.7,156.1},{115.4,151.7},{121.3,142.6},{126.,136.},{128.2,131.9},{137.5,115.2},{139.1,113.8},{140.1,113.2},{143.9,111.6},{146.4,110.3},{149.8,107.4},{153.2,104.6},{159.2,98.7},{165.7,92.3},{173.7,85.3},{181.2,78.3},{188.4,73.4},{198.,66.6},{215.3,55.9},{223.5,50.1}
};
(**)
rawDatSIPMFBK=Sort[Round[rawDatSIPMFBK,0.01],#1[[1]]<#2[[1]]&];
(**)
border={{50.16,197.14},{242.03,198.4},{242.03,32.86},{49.22,31.92}};
Show[Graphics[{Point[rawDatSIPMFBK],Point@border}],PlotLabel->"raw points",AxesOrigin->{0,0}];
(**)
Off[InterpolatingFunction::dmval];
WithCleanup[
ClearAll[aaa,bbb];(*2026-12-01: aaa and bbb are the unknowns of Solve below; a value left in the kernel (the CALCULATOR BODY cell "aaa = {...}" writes inputDataForRICH`aaa, which is on $ContextPath) made a second SETUP fail here*)
inputDataForRICH`Private`x=Map[Round,Transpose[rawDatSIPMFBK][[1]]];
y=Map[Round,Transpose[rawDatSIPMFBK][[2]]];
solX=N@Solve[250==50aaa+bbb&&750==244aaa+bbb,{aaa,bbb}];
solY=N@Solve[10==32aaa+bbb&&65==198aaa+bbb,{aaa,bbb}];
mapX:=aaa*#1+bbb&/.First@solX;
lambdaData=Round[mapX/@inputDataForRICH`Private`x,0.01];
mapY:=aaa*#1+bbb&/.First@solY;
rawDatSIPMFBKData=Round[mapY/@y,0.01];
lambdaMinPlot=170;
lambdaMaxPlot=730;
rawDatSIPMFBKWavLenRaw=Transpose[{lambdaData,rawDatSIPMFBKData}];
debugDoVerbose[lambdaMin=Min[Map[#[[1]]&,rawDatSIPMFBKWavLenRaw]]];
debugDoVerbose[lambdaMax=Max[Map[#[[1]]&,rawDatSIPMFBKWavLenRaw]]];
pdeSIPMFBKWavLen=Round[MovingAverage[rawDatSIPMFBKWavLenRaw,4],0.01];
func=Interpolation[pdeSIPMFBKWavLen];
debugMakePlotsPrint@Plot[func[inputDataForRICH`Private`x],{inputDataForRICH`Private`x,lambdaMin+1,lambdaMax-1}];
(**)
additionalFakeData=Join[Table[{\[Lambda],func[\[Lambda]]},{\[Lambda],lambdaMax+1,lambdaMaxPlot,+5}],Table[{\[Lambda],0},{\[Lambda],lambdaMin-1,lambdaMinPlot,-5}]];
debugDoVerbose@additionalFakeData;
(**)
rawDatSIPMFBKWavLenRaw=Transpose[{lambdaData,rawDatSIPMFBKData}];
rawDatSIPMFBKWavLenRaw=DeleteDuplicates[Join[additionalFakeData,rawDatSIPMFBKWavLenRaw]];
rawDatSIPMFBKWavLenRaw=Sort[rawDatSIPMFBKWavLenRaw,#1[[1]]<#2[[1]]&];
pdeSIPMFBKWavLen=Round[MovingAverage[rawDatSIPMFBKWavLenRaw,5],0.01];
debugMakePlotsPrint@ListPlot[{Style[rawDatSIPMFBKWavLenRaw,Red],Style[pdeSIPMFBKWavLen,Green],Style[additionalFakeData,Blue]},PlotRange->{{lambdaMinPlot,lambdaMaxPlot},All}];
SIPMFBKEnergyData=Map[{\[Epsilon][#[[1]]],#[[2]]/100}&,pdeSIPMFBKWavLen];
debugMakePlotsPrint@ListPlot[SIPMFBKEnergyData,PlotRange->{{\[Epsilon][lambdaMaxPlot],\[Epsilon][lambdaMinPlot]},All}];
debugDoVerbose[" RAW DATA \n ",TableForm@nf@rawDatSIPMFBKWavLenRaw];
debugDoVerbose[" CLEAN DATA \n ",TableForm@nf@pdeSIPMFBKWavLen];
,
ClearAll[inputDataForRICH`Private`x,y,solX,solY,border,mapX,mapY,aaa,bbb]
];
On[InterpolatingFunction::dmval]


(* ::Subsubtitle::Initialization:: *)
(*(*(*(*(*MPPCHPK (S14160-S14161)*)*)*)*)*)


(* ::Input::Initialization:: *)
tagDataPlot="HPK S14160-S14161";
debugDoVerbose[" tagDataPlot           = ",tagDataPlot];
debugDoVerbose[" thisDataPlotInset     = ",thisDataPlotInset];
debugDoVerbose[" thisGraphicsInsetText = ",thisGraphicsInsetText];
debugDoVerbose[" thisGraphicsInset     = ",thisGraphicsInset];


(* ::Input::Initialization:: *)
border=
{{69.62990268357444`,415.5770665533149`},{375.9702152757313`,414.95188224190235`},{376.28280743143756`,109.54934611686443`},{68.37953406074931`,109.54934611686443`}};
data={
{101.22118470965898`,109.05004362891941`},{85.6`,109.05`},{76.24`,108.9`},{78.18`,108.9`},{80.96`,109.05`},{375.84`,129.05`},{376.69`,127.97`},{365.78299776286497`,135.23815762561242`},{367.32953992802396`,134.46488654303292`},{368.876082093183`,133.6916154604534`},{370.1133158253102`,132.60903594484208`},{371.96916642350106`,131.68111064574663`},{373.3610543721442`,130.7531853466512`},{376.3`,128.59`},{68.74379924131921`,108.79228660139289`},{70.13568718996234`,108.94694081790881`},{71.52757513860547`,108.94694081790881`},{73.15`,108.95`},{75.01`,108.87`},{77.4`,108.95`},{79.34`,109.02`},{82.82`,109.1`},{84.21`,109.1`},{87.14765100671173`,108.94694081790881`},{89.31281003793438`,108.94694081790881`},{91.4`,109.1`},{94.03`,109.1`},{96.27224978115007`,109.25624925094061`},{97.97`,109.18`},{99.95`,109.22`},{109.17`,136.59`},{101.83`,110.33`},{102.29`,112.13`},{102.6`,113.53`},{103.14`,114.87`},{103.54`,116.19`},{104.01`,117.6`},{107.60984960188776`,125.96043429144423`},{145.2772043644948`,320.2364590628987`},{139.49424948392857`,313.0468394816542`},{138.40017693895658`,311.4838787031228`},{182.63196697139554`,368.06305888595995`},{176.3801238572699`,368.5319471195194`},{178.09938071365445`,368.6882431973725`},{104.64022412267806`,119.1355055585237`},{105.57800058979691`,121.94883495988023`},{106.82836921262205`,123.82438789411796`},{107.76614567974087`,128.20067807400588`},{108.39132999115347`,131.32659963106872`},{109.64169861397858`,142.2673250807886`},{109.95429076968489`,155.39619562045246`},{110.57947508109746`,168.8376583158226`},{110.26688292539114`,191.9694778380875`},{111.51725154821631`,211.35019149187704`},{112.76762017104141`,231.6686816127854`},{113.39280448245398`,247.9234737095121`},{116.8313181952231`,267.3041873633016`},{119.33205544087335`,279.4952814358466`},{123.70834562076129`,290.12341472986026`},{127.77204364494298`,298.2508107782236`},{131.37`,303.41`},{134.02388675906863`,307.9411676051184`},{137.14980831613147`,310.12931269506237`},{141.21350634031313`,314.50560287495034`},{144.33942789737597`,317.6315244320131`},{145.75`,322.32`},{147.1527572987325`,327.0092891032016`},{148.87`,331.85`},{151.21645532291416`,338.2626067086278`},{154.0297847242707`,343.88926551134085`},{157.15570628133352`,350.76629293687904`},{159.81`,354.99`},{162.7823650840466`,357.95591251812357`},{165.59569448540316`,360.7692419194801`},{169.03420819817225`,364.8329399436618`},{174.97345915659162`,368.2714536564309`},{180.6001179593047`,368.58404581213716`},{184.3512238277801`,367.333677189312`},{187.16455322913666`,364.8329399436618`},{191.5408434090246`,361.0818340751864`},{193.72898849896856`,357.0181360510047`},{198.10527867885654`,347.64037137981626`},{206.54526688292617`,329.51002634885185`},{216.86080802123348`,310.4419048507686`},{228.7393099380722`,287.62267748421`},{238.11707460926067`,270.11751676465815`},{249.99557652609946`,251.98717173369377`},{265.9377764671198`,225.1042463429535`},{288.7570038336785`,196.65836017368179`},{323.76732527278205`,164.14877598022838`},{336.5836036567397`,153.83323484192107`},{357.2146859333543`,140.07917999084464`},{375.03243880861237`,129.76363885253733`}
};
debugDoVerbose[Length[data]];
debugDoVerbose[Length[DeleteDuplicates@data]];
data=Round[Sort[Sort[data,#1[[2]]<#2[[2]]&],#1[[1]]<#2[[1]]&],0.001];
debugDoVerbose[data];
TableForm[data];
debugMakePlots@ListPlot[data,PlotLabel->"raw points",AxesLabel->{"",""}];
Length[data];
Length[DeleteDuplicates@data];


(* ::Input::Initialization:: *)
Off[InterpolatingFunction::dmval];
xDataMinPlot=\[Lambda]ThisMinRef;
xDataMaxPlot=\[Lambda]ThisMaxRef;
xDataPlotRangeMin=xDataMinPlot-5;
xDataPlotRangeMax=xDataMaxPlot+5;
typicalHPKMPPCPDE=window[inputDataForRICH`Private`x,\[Lambda]ThisMinRef,\[Lambda]ThisMaxRef]*doInterpolateFromGraphicsData[200,900,0,60,69.5,375.6,109.,414.6,data,False];
debugMakePlots@ListPlot[data,PlotLabel->"raw points",AxesLabel->{"",""}];
debugMakePlotsPrint@Plot[typicalHPKMPPCPDE[inputDataForRICH`Private`x],{inputDataForRICH`Private`x,xDataPlotRangeMin,xDataPlotRangeMax},
PlotRange->{{xDataPlotRangeMin,xDataPlotRangeMax},{0,100}},AxesLabel->labelEffVsNm];
pdeMPPCHPKWavLen=Table[ {inputDataForRICH`Private`x,   Max[0,typicalHPKMPPCPDE[inputDataForRICH`Private`x]]},{inputDataForRICH`Private`x,\[Lambda]ThisMinRef,\[Lambda]ThisMaxRef,5}];
debugMakePlots@ListPlot[pdeMPPCHPKWavLen];
MPPCHPKEnergyData=Map[{\[Epsilon][#[[1]]],#[[2]]/100}&,pdeMPPCHPKWavLen];
debugMakePlots@ListPlot[MPPCHPKEnergyData];
On[InterpolatingFunction::dmval];


(* ::Subtitle:: *)
(*LAPPD*)


(* ::Text:: *)
(*https://arxiv.org/abs/2212.03208*)
(**)
(*Photon detection efficiency (PDE) is one of the most important characteristics of a photosensor. *)
(*In PMTs, PDE is defined as the product of the photocathode QE and the photoelectron collection *)
(*efficiency (CE). The CE is the probability that the PE emitted from the photocathode hits on the first *)
(*dynode or the microchannel, initiating an electron avalanche and subsequently resulting in an output *)
(*pulse from the anode. The latter is usually 60-90% depending on the type of MCPs and operating *)
(*voltage for MCP-PMTs, making QE a driving factor for achieving a high PDE.*)
(**)
(*==>> Add CE 0.9 optimistic*)
(**)
(*This seems to be a dream detector: other measurements far lower.... add by hand later a global efficency penalty *)


(* ::Input::Initialization:: *)
tagDataPlot="LAPPD126";
debugDoVerbose[" tagDataPlot           = ",tagDataPlot];
debugDoVerbose[" thisDataPlotInset     = ",thisDataPlotInset];
debugDoVerbose[" thisGraphicsInsetText = ",thisGraphicsInsetText];
debugDoVerbose[" thisGraphicsInset     = ",thisGraphicsInset];


(* ::Input::Initialization:: *)
border={{620,2749},{3536,2749},{3541,453},{615,451}};
data={{2633,1273},{2604,1310},{2531,1390},{2492,1448},{2427,1557},{2401,1599},{2331,1690},{2315,1750},{2240,1872},{2216,1932},{2201,1966},{2130,2119},{2102,2169},{2057,2302},{2011,2421},{2037,2364},{1985,2473},{1914,2549},{1828,2557},{1735,2533},{1641,2528},{1545,2531},{1427,2518},{1037,2153},{1079,2169},{3533,662},{3497,672},{3450,683},{3398,698},{3344,722},{3252,755},{3161,823},{3047,896},{2966,961},{2854,1042},{2758,1135},{2664,1224},{2568,1354},{2466,1495},{2367,1646},{2276,1810},{2175,2010},{2083,2239},{1956,2520},{1883,2567},{1792,2546},{1690,2533},{1586,2528},{1485,2536},{1378,2505},{1347,2481},{1305,2481},{1279,2455},{1256,2403},{1237,2364},{1219,2335},{1198,2309},{1170,2268},{1154,2239},{1115,2200},{1102,2177}};
debugDoVerbose[Length[data]];
debugDoVerbose[Length[DeleteDuplicates@data]];
data=Round[Sort[Sort[data,#1[[2]]<#2[[2]]&],#1[[1]]<#2[[1]]&],0.001];
debugDoVerbose[data];
TableForm[data];
debugMakePlots@ListPlot[data,PlotLabel->"raw points",AxesLabel->{"",""}];
debugMakePlots@Length[data];
debugMakePlots@Length[DeleteDuplicates@data];


(* ::Input::Initialization:: *)
LAPPDTMCE=0.9;
Off[InterpolatingFunction::dmval];
xDataMinPlot=\[Lambda]ThisMinRef;
xDataMaxPlot=\[Lambda]ThisMaxRef;
xDataPlotRangeMin=xDataMinPlot-5;
xDataPlotRangeMax=xDataMaxPlot+5;
typicalLAPPDTMPDE=window[inputDataForRICH`Private`x,\[Lambda]ThisMinRef,\[Lambda]ThisMaxRef]*doInterpolateFromGraphicsData[100,700,0,0.4,618,3539,452,2749,data,False];
debugMakePlots@ListPlot[data,PlotLabel->"raw points",AxesLabel->{"",""}];
debugMakePlotsPrint@Plot[typicalLAPPDTMPDE[inputDataForRICH`Private`x],{inputDataForRICH`Private`x,xDataPlotRangeMin,xDataPlotRangeMax},
PlotRange->{{xDataPlotRangeMin,xDataPlotRangeMax},{0,1}},AxesLabel->labelEffVsNm];
(*MUST INSERT LAPPDTMCE: IN DEFINITION OF typicalLAPPDTMPDE DOES NOT WORK*)
pdeLAPPDTMWavLen=Table[ {inputDataForRICH`Private`x,   Max[0,LAPPDTMCE*typicalLAPPDTMPDE[inputDataForRICH`Private`x]]},{inputDataForRICH`Private`x,\[Lambda]ThisMinRef,\[Lambda]ThisMaxRef,5}];
debugMakePlots@ListPlot[pdeLAPPDTMWavLen];
LAPPDTMEnergyData=Map[{\[Epsilon][#[[1]]],#[[2]]}&,pdeLAPPDTMWavLen];
debugMakePlots@ListPlot[LAPPDTMEnergyData];
On[InterpolatingFunction::dmval];


(* ::Subtitle::Initialization:: *)
(*(*(*(*(*Mirror reflectivity RICH1 sample*)*)*)*)*)


(* ::Input::Initialization:: *)
tagDataPlot="Mirror reflectivity RICH1 2022 sample";
debugDoVerbose[" tagDataPlot           = ",tagDataPlot];
debugDoVerbose[" thisDataPlotInset     = ",thisDataPlotInset];
debugDoVerbose[" thisGraphicsInsetText = ",thisGraphicsInsetText];
debugDoVerbose[" thisGraphicsInset     = ",thisGraphicsInset];


(* ::Input::Initialization:: *)
data={
(*{024.141,044.687},{030.176,044.687},{035.876,045.357},*)
{030.000,186.000},(*set by hand*)
{031.000,187.000},(*set by hand*)
{032.000,188.000},(*set by hand*)
{033.000,189.000},(*set by hand*)
{034.000,190.000},(*set by hand*)
{035.000,191.000},(*set by hand*)
{036.000,192.000},(*set by hand*)
{038.559,193.894},{042.917,196.241},(*{046.270,198.588},*){051.970,212.335},{053.647,222.729},{055.659,238.153},{061.024,266.318},{062.029,270.677},{066.053,281.406},{069.071,287.441},{074.100,293.812},{078.794,297.500},{086.506,300.853},{093.547,303.536},{103.941,306.218},{113.665,306.889},{124.395,306.218},{135.124,305.883},{143.842,303.200},{155.912,302.530},{161.948,300.853},{173.683,299.512},{178.713,298.506},{190.113,295.824},{201.513,292.136},{211.236,289.453},{218.948,287.441},{226.660,282.077},{234.372,281.071},{242.084,278.053},{250.466,274.030},{258.178,270.006},{267.566,267.324},{273.937,266.318},{279.972,265.312},{288.019,262.965},{295.396,261.288},{305.790,257.600},{310.484,255.588},{316.184,253.912},{319.873,253.576},{325.573,251.229},{333.955,248.212},{339.990,245.529},{347.367,244.859},{352.732,242.176},{362.791,238.488},{375.197,232.453}
};
data=Sort[Sort[data,#1[[2]]<#2[[2]]&],#1[[1]]<#2[[1]]&];
TableForm[data];
debugMakePlots@ListPlot[data,PlotLabel->"raw points",AxesLabel->{"",""}];


(* ::Input::Initialization:: *)
(*=============================================================================================================*)(*DO NOT TOUCH: ALL VARIABLES MANAGEMENT IS  CRITICAL*)
(*=============================================================================================================*)
xDataMinPlot=\[Lambda]ThisMinRef-1;
xDataMaxPlot=\[Lambda]ThisMaxRef+1;
Clear@averageMirrorReflectivityFunctionWavLen;


(* ::Input::Initialization:: *)
averageMirrorReflectivityFunctionWavLen[inputDataForRICH`Private`x_]=window[inputDataForRICH`Private`x,\[Lambda]ThisMinRef,\[Lambda]ThisMaxRef]*doInterpolateFromGraphicsData[180,880,0,1,24,420,44,315,data,False,{{180,0},{185,0},{190,0}}][inputDataForRICH`Private`x];


(* ::Input::Initialization:: *)
debugDoVerbose[averageMirrorReflectivityFunctionWavLen];


(* ::Input::Initialization:: *)
debugDoVerbose[plotRefl=debugMakePlots@Plot[averageMirrorReflectivityFunctionWavLen[inputDataForRICH`Private`x],{inputDataForRICH`Private`x,xDataMinPlot,xDataMaxPlot},AxesLabel->{"\[Lambda] (nm)","reflectivity"},PlotRange->{0,1},PlotLabel->"mirrors"]];


(* ::Input::Initialization:: *)
(*patch: change to Report.nb and goes back after // messes-up grouping? *)
(*newStyleSheet["Report.nb"];*)





If[TrueQ[inputDataForRICH$MakePlots],exportGraphicsToPDF[plotRefl,"mirror-reflectivity","",""]](*2026-12-01: only with the plots on (inputDataForRICH$MakePlots): it printed an export button at each SETUP*)



(*newStyleSheet["myStyle.nb"];*)


(* ::Input::Initialization:: *)
averageMirrorReflectivityFunctionEnergy[\[Epsilon]_]=averageMirrorReflectivityFunctionWavLen[inputDataForRICH`Private`x]/.inputDataForRICH`Private`x->\[Lambda][\[Epsilon]];
debugMakePlotsPrint@Plot[averageMirrorReflectivityFunctionEnergy[inputDataForRICH`Private`x],{inputDataForRICH`Private`x,\[Epsilon][xDataMinPlot],\[Epsilon][xDataMaxPlot]},AxesLabel->{"\[Lambda] (nm)","reflectivity"},PlotRange->{0,1}];


(* ::Input::Initialization:: *)
debugMakePlots@\[Epsilon][xDataMinPlot];
debugMakePlots@\[Epsilon][xDataMaxPlot];


(* ::Subtitle::Initialization:: *)
(*(*(*(*(*AEROGEL radiator*)*)*)*)*)


(* ::Input::Initialization:: *)
tagDataPlot="AEROGEL radiator";
debugDoVerbose[" tagDataPlot           = ",tagDataPlot];
debugDoVerbose[" thisDataPlotInset     = ",thisDataPlotInset];
debugDoVerbose[" thisGraphicsInsetText = ",thisGraphicsInsetText];
debugDoVerbose[" thisGraphicsInset     = ",thisGraphicsInset];


(* ::Section:: *)
(*OLD*)


(* ::Input::Initialization:: *)
(*nRefrAerglDat={
{0.18`,1.0310229783854632`},{0.2`,1.0308706786392787`},{0.22`,1.0307589532854349`},{0.24`,1.0306745170777567`},{0.26`,1.0306091260056796`},{0.28`,1.030557438274302`},{0.3`,1.0305158663268024`},{0.32`,1.03048192682945`},{0.34`,1.030453855775805`},{0.36`,1.0304303717552123`},{0.38`,1.0304105255135798`},{0.4`,1.0303936015933821`},{0.405`,1.0303897600770604`},{0.42`,1.030379052396211`},{0.44`,1.030366452990163`},{0.46`,1.0303554695166923`},{0.48`,1.0303458367084932`},{0.5`,1.0303373416318722`},{0.52`,1.0303298117574788`},{0.54`,1.03032310608971`},{0.56`,1.0303171084895593`},{0.58`,1.030311722591812`},{0.6`,1.0303068678955958`},{0.62`,1.030302476728433`},{0.64`,1.0302984918675266`},{0.66`,1.0302948646604657`},{0.68`,1.0302915535289543`},{0.7`,1.030288522768825`}
};
Map[{#[[1]],nf@#[[2]]}&,nRefrAerglDat]//TableForm*)


(* ::Section:: *)
(*TB July-2021*)


(* ::Input::Initialization:: *)
nRefrAergl[\[Lambda]_]:= Sqrt[1 +((  0.05639+0.005)*(\[Lambda]/1000)^2)/((\[Lambda]/1000)^2-0.0008322)];


(* ::Section:: *)
(*new aerogel data by Serena - Jan-2025*)


(* ::Input::Initialization:: *)
nRefrAerglDat={
{1.77114`,1.03054`},{1.79681`,1.03054`},{1.82324`,1.03055`},{1.85045`,1.03055`},{1.87848`,1.03056`},{1.90738`,1.03057`},{1.93719`,1.03057`},{1.96794`,1.03058`},{1.99968`,1.03059`},{2.03246`,1.0306`},{2.06633`,1.03061`},{2.10136`,1.03062`},{2.13759`,1.03063`},{2.17509`,1.03064`},{2.21393`,1.03065`},{2.25418`,1.03066`},{2.29593`,1.03067`},{2.33925`,1.03068`},{2.38423`,1.0307`},{2.43098`,1.03071`},{2.4796`,1.03073`},{2.5302`,1.03074`},{2.58292`,1.03076`},{2.63787`,1.03078`},{2.69522`,1.0308`},{2.75511`,1.03082`},{2.81773`,1.03084`},{2.88326`,1.03086`},{2.9519`,1.03089`},{3.0239`,1.03092`},{3.0995`,1.03095`},{3.17897`,1.03098`},{3.26263`,1.03102`},{3.35081`,1.03105`},{3.44389`,1.03109`},{3.54229`,1.03114`},{3.64647`,1.03119`},{3.75697`,1.03124`},{3.87437`,1.0313`},{3.99935`,1.03137`},{4.13267`,1.03144`},{4.27517`,1.03152`},{4.42786`,1.03161`},{4.59185`,1.03171`},{4.76846`,1.03182`},{4.9592`,1.03195`},{5.16583`,1.03209`},{5.39043`,1.03226`},{5.63545`,1.03245`},{5.90381`,1.03267`},{6.199`,1.03293`}
};
debugMakePlots[TableForm@Map[{#[[1]],nf@#[[2]]}&,nRefrAerglDat]];


(* ::Input::Initialization:: *)
debugMakePlots@Plot[{nRefrAergl[\[Lambda]]},{\[Lambda],\[Lambda]ThisMinRef,\[Lambda]ThisMaxRef},AxesLabel->{"\[Lambda] (nm)","refractive index"}];


(* ::Subtitle::Initialization:: *)
(*(*(*(*(*QUARTZ*)*)*)*)*)


(* ::Input::Initialization:: *)
tagDataPlot="QUARTZ";
debugDoVerbose[" tagDataPlot           = ",tagDataPlot];
debugDoVerbose[" thisDataPlotInset     = ",thisDataPlotInset];
debugDoVerbose[" thisGraphicsInsetText = ",thisGraphicsInsetText];
debugDoVerbose[" thisGraphicsInset     = ",thisGraphicsInset];


(* ::Input::Initialization:: *)
(*=============================================================================================================*)
(*Fused silica*)
(*=============================================================================================================*)
(*https://refractiveindex.info/?shelf=glass&book=fused_silica&page=Malitson*)
(*n_absolute:false//wavelength_vacuum:false//temperature:20 \[Degree]C*)
nRefrFQrtz[\[Lambda]_]:=Sqrt[1+0.6961663/(1-(0.0684043/(\[Lambda]/1000))^2)+0.4079426/(1-(0.1162414/(\[Lambda]/1000))^2)+0.8974794/(1-(9.896161/(\[Lambda]/1000))^2)];


(* ::Input::Initialization:: *)
debugMakePlots@Plot[{nRefrFQrtz[\[Lambda]]},{\[Lambda],\[Lambda]ThisMinRef,\[Lambda]ThisMaxRef},PlotRange->{0.999,All}];


(* ::Subtitle::Initialization:: *)
(*(*(*(*(*Gas Radiators*)*)*)*)*)


(* ::Section:: *)
(*init*)


(* ::Text::Initialization:: *)
(*(*(*(*(*(* \[Lambda] in VACUUM or MEDIUM ??? ASSUME in VACUUM - see case by case the refractive index ... *)*)*)*)*)*)
(*(*(*(*(*(* for Cherenkov must be medium !!!??? check it is a convention .... *)*)*)*)*)*)


(* ::Input::Initialization:: *)
tagDataPlot="Gas Radiators";
debugDoVerbose[" tagDataPlot           = ",tagDataPlot];
debugDoVerbose[" thisDataPlotInset     = ",thisDataPlotInset];
debugDoVerbose[" thisGraphicsInsetText = ",thisGraphicsInsetText];
debugDoVerbose[" thisGraphicsInset     = ",thisGraphicsInset];


(* ::Input::Initialization:: *)
(*=============================================================================================================*)
(*ALL TO CHECK*)
(*=============================================================================================================*)
(*
In its original and the most general form, the Sellmeier equation is given as... 
where n is the refractive index, \[Lambda] is the WaveLength, and Bi and Ci are experimentally determined Sellmeier coefficients.
These coefficients are usually quoted for \[Lambda] in micrometres.
Note that this \[Lambda] is the vacuum wavelength, not that in the material itself which is \[Lambda]/n.
*)
(**)
(**)
(*superClearSet[theRealCf];
superClearSet[theFullCf];*)
Unprotect[theRealCf,theFullCf,cfFromSTPToReferenceCavern,referenceCavernTemp,referenceCavernPres];
ClearAll[theRealCf,theFullCf,cfFromSTPToReferenceCavern,referenceCavernTemp,referenceCavernPres];
(**)
presSTP=1013.25;(*mbar*)
tempSTP=273.15;(*K*)
(**)
referenceCavernPres=presSTP;(*assumed default/nominal for the cavern*)
referenceCavernTemp=tempSTP+25.00;(*assumed default/nominal for the cavern*)
(**)
gasRefrIndexCorrectionFactorFunction[pres_,temp_,refPres_:referenceCavernPres,refTemp_:referenceCavernTemp]:=
precisionify[(pres/refPres)/(temp/refTemp)];
(**)
cfFromSTPToReferenceCavern=gasRefrIndexCorrectionFactorFunction[referenceCavernPres,referenceCavernTemp,presSTP,tempSTP];(*default/nominal*)
(**)
(* when changing temperature/pression from the nominal referenceCavernTemp/referenceCavernPres *)
(**)
(*real Pres, generic variable*)(*here default to cavern, to be changed later when gas p/T are defined*)
(*DO NOT PROTECT theRealGas ... can  be changed later*)
theRealGasPresMbar=referenceCavernPres;
(*real Temp, generic variable*)(*here default to cavern, to be changed later when gas p/T are defined*)
(*DO NOT PROTECT theRealGas ... can  be changed later*)
theRealGasTempKelv=referenceCavernTemp;
(**)
theRealCf:=gasRefrIndexCorrectionFactorFunction[theRealGasPresMbar,theRealGasTempKelv];(*here default to cavern*)
theFullCf:=cfFromSTPToReferenceCavern*theRealCf;
(**)
debugPrintD@referenceCavernPres;
debugPrintD@referenceCavernTemp;
debugPrintD@theRealGasPresMbar;
debugPrintD@theRealGasTempKelv;
debugPrintD@theFullCf;
debugDoVerbose[" gasCorrFactFromSTPToReferenceCavern : ",cfFromSTPToReferenceCavern];
debugDoVerbose[" gasCorrFactToRealFromCavern         : ",theRealCf];
debugDoVerbose[" gasCorrFactFull                     : ",theFullCf];
(**)
Protect[theRealCf,theFullCf,cfFromSTPToReferenceCavern,referenceCavernTemp,referenceCavernPres
(*,theRealGasTempKelv,theRealGasPresMbar*)(*DO NOT PROTECT theRealGas ... can  be changed later*)];


(* ::Input::Initialization:: *)
cfToReferenceCavernTest={
gasRefrIndexCorrectionFactorFunction[referenceCavernPres+15,referenceCavernTemp+25],
gasRefrIndexCorrectionFactorFunction[referenceCavernPres+00,referenceCavernTemp+25],
gasRefrIndexCorrectionFactorFunction[referenceCavernPres-15,referenceCavernTemp+25],
gasRefrIndexCorrectionFactorFunction[referenceCavernPres+15,referenceCavernTemp+25],
gasRefrIndexCorrectionFactorFunction[referenceCavernPres+00,referenceCavernTemp+25],
gasRefrIndexCorrectionFactorFunction[referenceCavernPres-15,referenceCavernTemp+25]
};
debugDoVerbose[(Max@cfToReferenceCavernTest-Min@cfToReferenceCavernTest)/Mean@cfToReferenceCavernTest];


(* ::Section:: *)
(*Helium*)


(* ::Input::Initialization:: *)
tagDataPlot="Helium";
debugDoVerbose[" tagDataPlot           = ",tagDataPlot];
debugDoVerbose[" thisDataPlotInset     = ",thisDataPlotInset];
debugDoVerbose[" thisGraphicsInsetText = ",thisGraphicsInsetText];
debugDoVerbose[" thisGraphicsInset     = ",thisGraphicsInset];


(* ::Input::Initialization:: *)
(*=============================================================================================================*)
(*Helium*)
(*=============================================================================================================*)
(*???*)
(*=============================================================================================================*)
(*https://refractiveindex.info/?shelf=main&book=He&page=Borzsonyi*)
(*He*)
ClearAll[nRefrHe0];
(*theRealGasPresMbarHe= 1*theRealGasPresMbar;*)(*real Pres, specific gas variable*)
(*theRealGasTempKelvHe= 1*theRealGasTempKelv;*)(*real Temp, specific gas variable*)
nRefrHe0[\[Lambda]_]:=precisionify[1+((0.01470091)/((423.98)-(\[Lambda]/1000)^-2))*theFullCf];(*use =, not := if you change cfHe later!*)
nf[nRefrHe0[\[Lambda]ThisMinRef],11,8];
nf[nRefrHe0[\[Lambda]ThisMaxRef],11,8];
debugMakePlots@Plot[nRefrHe0[\[Lambda]]-1,{\[Lambda],400,999},Ticks->Automatic];


(* ::Input::Initialization:: *)
(*=============================================================================================================*)
(*ANOTHER*)
(*273 K (0 \[Degree]C),1000 mbar.*)
(*FROM FORMULA FOR n**2-1*)
(*=============================================================================================================*)
ClearAll[nRefrHe];
ClearAll[ff,gg,cfHe];
cfHe=gasRefrIndexCorrectionFactorFunction[presSTP,tempSTP,1000,273];
ff[\[Lambda]_]:=1+(1/2)ReleaseHold[(\!\(\*
TagBox[
RowBox[{
FractionBox[
RowBox[{"4977.77`", " ", "*", " ", 
SuperscriptBox["\[Lambda]", "2"]}], 
RowBox[{
SuperscriptBox["10", "8"], " ", 
RowBox[{"(", 
RowBox[{
SuperscriptBox["\[Lambda]", "2"], "-", 
FractionBox[
RowBox[{"28.54`", " "}], 
SuperscriptBox["10", "6"]]}], ")"}]}]], "+", 
FractionBox[
RowBox[{"1856.94`", " ", "*", 
SuperscriptBox["\[Lambda]", "2"]}], 
RowBox[{
SuperscriptBox["10", "8"], " ", 
RowBox[{"(", 
RowBox[{
SuperscriptBox["\[Lambda]", "2"], "-", 
FractionBox[
RowBox[{"7.76`", " "}], 
SuperscriptBox["10", "3"]]}], ")"}]}]]}],
HoldForm]\))]*cfHe*theFullCf;
gg[\[Lambda]_]:=ff[\[Lambda]/1000];

debugDoVerbose[ff[300/1000]//NumberForm[#,16]&];
debugDoVerbose[gg[300]//NumberForm[#,16]&];
debugDoVerbose[ff[600/1000]//NumberForm[#,16]&];
debugDoVerbose[gg[600]//NumberForm[#,16]&];
debugDoVerbose[ff[800/1000]//NumberForm[#,16]&];
debugDoVerbose[gg[800]//NumberForm[#,16]&];
debugMakePlots@Plot[gg[\[Lambda]]-1,{\[Lambda],400,999},Ticks->Automatic];
debugDoVerbose[nf[gg[\[Lambda]ThisMinRef],11,8]];
debugDoVerbose[nf[gg[\[Lambda]ThisMaxRef],11,8]];


(* ::Input::Initialization:: *)
(*=============================================================================================================*)
(*compare*)
(*=============================================================================================================*)
Table[(gg[\[Lambda]]-1)/(nRefrHe0[\[Lambda]]-1),{\[Lambda],400,999,50}];


(* ::Input::Initialization:: *)
(*=============================================================================================================*)
(*USE*)
(*=============================================================================================================*)
ClearAll[nRefrHe];
nRefrHe[\[Lambda]_]:=precisionify[gg[\[Lambda]]];
nf[nRefrHe[\[Lambda]ThisMinRef],11,8];
nf[nRefrHe[\[Lambda]ThisMaxRef],11,8];
(*printD@theRealGasPresMbarHe;
printD@theRealGasTempKelvHe;
printD@cfHe;*)
debugMakePlots@Plot[nRefrHe[\[Lambda]]-1,{\[Lambda],400,999},Ticks->Automatic];


(* ::Section:: *)
(*Neon*)


(* ::Input::Initialization:: *)
tagDataPlot="Neon";
debugDoVerbose[" tagDataPlot           = ",tagDataPlot];
debugDoVerbose[" thisDataPlotInset     = ",thisDataPlotInset];
debugDoVerbose[" thisGraphicsInsetText = ",thisGraphicsInsetText];
debugDoVerbose[" thisGraphicsInset     = ",thisGraphicsInset];


(* ::Input::Initialization:: *)
(*=============================================================================================================*)
(*Neon*)
(*=============================================================================================================*)(*refractive index at T=0 degrees Centigrade and p = 101325 Pa = 1013.25 mbar ==>> by def == STP *)
(*=============================================================================================================*)
(*https://refractiveindex.info/?shelf=main&book=Ne&page=Bideau-Mehu*)
(*Ne*)
(*theRealGasPresMbarNe= 1*theRealGasPresMbar;*)(*real Pres, specific gas variable*)
(*theRealGasTempKelvNe= 1*theRealGasTempKelv;*)(*real Temp, specific gas variable*)
(*cfNe=gasRefrIndexCorrectionFactorFunction[theRealGasPresMbarNe,theRealGasTempKelvNe];*)
ClearAll[nRefrNe];
nRefrNe[\[Lambda]_]:=precisionify[1+((0.00128145)/((184.661)-(\[Lambda]/1000)^-2)+(0.0220486)/((376.840)-(\[Lambda]/1000)^-2))*theFullCf];
nf[nRefrNe[\[Lambda]ThisMinRef],11,8];
nf[nRefrNe[\[Lambda]ThisMaxRef],11,8];
(*printD@theRealGasPresMbarNe;
printD@theRealGasTempKelvNe;
printD@cfNe;*)
debugMakePlots@Plot[nRefrNe[\[Lambda]]-1,{\[Lambda],140,546},Ticks->Automatic];


(* ::Section:: *)
(*AIR*)


(* ::Input::Initialization:: *)
tagDataPlot="AIR";
debugDoVerbose[" tagDataPlot           = ",tagDataPlot];
debugDoVerbose[" thisDataPlotInset     = ",thisDataPlotInset];
debugDoVerbose[" thisGraphicsInsetText = ",thisGraphicsInsetText];
debugDoVerbose[" thisGraphicsInset     = ",thisGraphicsInset];


(* ::Input::Initialization:: *)
(*AIR*)


(* ::Section:: *)
(*Hexafluoroethane*)


(* ::Input::Initialization:: *)
tagDataPlot=" \!\(\*SubscriptBox[\(C\), \(2\)]\)\!\(\*SubscriptBox[\(F\), \(6\)]\) ";
debugDoVerbose[" tagDataPlot           = ",tagDataPlot];
debugDoVerbose[" thisDataPlotInset     = ",thisDataPlotInset];
debugDoVerbose[" thisGraphicsInsetText = ",thisGraphicsInsetText];
debugDoVerbose[" thisGraphicsInset     = ",thisGraphicsInset];


(* ::Input::Initialization:: *)
(* 0 C, 1 atm ==>> by def == STP *)
(*https://doi.org/10.1016/0168-9002(94)01006-4*)
(*OK formula con \[Lambda] in nm!!!*)
ClearAll[nRefrC2F06];
nRefrC2F06[\[Lambda]_]:=precisionify[1+((0.18994*10^-6)/((65.47)^-2-(\[Lambda])^-2))*theFullCf];
debugMakePlots@Plot[nRefrC2F06[\[Lambda]],{\[Lambda],\[Lambda]ThisMinRef,\[Lambda]ThisMaxRef}];


(* ::Section:: *)
(*Carbon Dioxide*)


(* ::Input::Initialization:: *)
tagDataPlot=" \!\(\*SubscriptBox[\(CO\), \(2\)]\) ";
debugDoVerbose[" tagDataPlot           = ",tagDataPlot];
debugDoVerbose[" thisDataPlotInset     = ",thisDataPlotInset];
debugDoVerbose[" thisGraphicsInsetText = ",thisGraphicsInsetText];
debugDoVerbose[" thisGraphicsInset     = ",thisGraphicsInset];


(* ::Input::Initialization:: *)
(*=============================================================================================================*)
(*Carbon Dioxide*)
(*=============================================================================================================*)
(*https://refractiveindex.info/?shelf=main&book=CO2&page=Bideau-Mehu*)
(*n_absolute:true//wavelength_vacuum:true//temperature:0\[Degree]C//pressure:101325Pa*)
(*refractive index at T=0 degrees Centigrade and p = 101325 Pa = 1013.25 mbar ==>> by def == STP *)
ClearAll[nRefrC1O02,nRefrC1O02All];
WithCleanup[
inputDataForRICH`Private`w={1,1,1,1,1};(*default start: all terms*)
nRefrC1O02All[\[Lambda]_]:=precisionify[1+(
inputDataForRICH`Private`w[[1]]*6.99100*10^-2/(166.175-(\[Lambda]/1000)^-2)+inputDataForRICH`Private`w[[2]]*1.44720*10^-3/(79.609-(\[Lambda]/1000)^-2)+
(* ONLY USE THE FIRST TWO TERMS.... // OTHERWISE NEED TO GO TO NUMERICAL INTEGRATIONS *)
inputDataForRICH`Private`w[[3]]*6.42941*10^-5/(56.3064-(\[Lambda]/1000)^-2)+inputDataForRICH`Private`w[[4]]*5.21306*10^-5/(46.0196-(\[Lambda]/1000)^-2)+inputDataForRICH`Private`w[[5]]*1.46847*10^-6/(0.0584738-(\[Lambda]/1000)^-2)
)*theFullCf];
Simplify[FunctionDomain[nRefrC1O02All[\[Lambda]],\[Lambda]],\[Lambda]>0];
Do[
inputDataForRICH`Private`w={0,0,0,0,0};
inputDataForRICH`Private`w[[k]]=1;
debugDoVerbose["   ",nf[nRefrC1O02All[\[Lambda]ThisMinRef],15,11],"   ",nf[nRefrC1O02All[450],15,11],"   ",nf[nRefrC1O02All[\[Lambda]ThisMaxRef],15,11]];
debugDoVerbose[Simplify[FunctionDomain[nRefrC1O02All[\[Lambda]],\[Lambda]],\[Lambda]>0]];
debugMakePlotsPrint@Plot[nRefrC1O02All[\[Lambda]],{\[Lambda],\[Lambda]ThisMinRef,\[Lambda]ThisMaxRef},GridLines->Automatic,PlotRange->{0.998,1.002}];
,{k,1,5}
];
inputDataForRICH`Private`w={1,1,0,0,0};(* ONLY USE THE FIRST TWO TERMS.... // OTHERWISE NEED TO GO TO NUMERICAL INTEGRATIONS *)
nRefrC1O02[\[Lambda]_]=nRefrC1O02All[\[Lambda]];
(*debugDoVerbose[nRefrC1O02All[\[Lambda]]];*)
(*debugDoVerbose[nRefrC1O02[\[Lambda]]];*)
,
ClearAll[inputDataForRICH`Private`w]
];
nf[nRefrC1O02[\[Lambda]ThisMinRef],11,8];
nf[nRefrC1O02[\[Lambda]ThisMaxRef],11,8];


(* ::Section:: *)
(*Perfluorobutane*)


(* ::Input::Initialization:: *)
tagDataPlot=" \!\(\*SubscriptBox[\(C\), \(4\)]\)\!\(\*SubscriptBox[\(F\), \(10\)]\) ";
debugDoVerbose[" tagDataPlot           = ",tagDataPlot];
debugDoVerbose[" thisDataPlotInset     = ",thisDataPlotInset];
debugDoVerbose[" thisGraphicsInsetText = ",thisGraphicsInsetText];
debugDoVerbose[" thisGraphicsInset     = ",thisGraphicsInset];


(* ::Input::Initialization:: *)
(*=============================================================================================================*)(*C4F10*)
(*=============================================================================================================*)(* The refractive indices at T=0 degrees Centigrade and p = 101325 Pa = 1013.25 mbar are parameterized by: (LHCb detector paper); \[Lambda] in nm *)
(*==>> by def == STP *)
(*=============================================================================================================*)(*vacuum wavelength*)
ClearAll[nRefrC4F10];
nRefrC4F10[\[Lambda]_]:=precisionify[1+((0.25324*10^-6)/((73.7)^-2-(\[Lambda])^-2))*theFullCf];
nf[nRefrC4F10[\[Lambda]ThisMinRef],11,8];
nf[nRefrC4F10[\[Lambda]ThisMaxRef],11,8];


(* ::Section:: *)
(*Perfluoromethane*)


(* ::Input::Initialization:: *)
tagDataPlot=" \!\(\*SubscriptBox[\(CF\), \(4\)]\) ";
debugDoVerbose[" tagDataPlot           = ",tagDataPlot];
debugDoVerbose[" thisDataPlotInset     = ",thisDataPlotInset];
debugDoVerbose[" thisGraphicsInsetText = ",thisGraphicsInsetText];
debugDoVerbose[" thisGraphicsInset     = ",thisGraphicsInset];


(* ::Input::Initialization:: *)
(*=============================================================================================================*)(*C1F04*)
(*=============================================================================================================*)(* The refractive indices at T=0 degrees Centigrade and p = 101325 Pa = 1013.25 mbar are parameterized by: (LHCb detector paper); \[Lambda] in nm *)
(*==>> by def == STP *)
(*=============================================================================================================*)(*vacuum wavelength*)
ClearAll[nRefrC1F04];
nRefrC1F04[\[Lambda]_]:=precisionify[1+((0.12489*10^-6)/((61.8)^-2-(\[Lambda])^-2))*theFullCf];
nf[nRefrC1F04[\[Lambda]ThisMinRef],11,8];
nf[nRefrC1F04[\[Lambda]ThisMaxRef],11,8];


(* ::Section:: *)
(*plot refrIndex*)


(* ::Input::Initialization:: *)
tagDataPlot="Gas Radiators";
debugDoVerbose[" tagDataPlot           = ",tagDataPlot];
debugDoVerbose[" thisDataPlotInset     = ",thisDataPlotInset];
debugDoVerbose[" thisGraphicsInsetText = ",thisGraphicsInsetText];
debugDoVerbose[" thisGraphicsInset     = ",thisGraphicsInset];


(* ::Input::Initialization:: *)
debugDoVerbose[" gasCorrFactFromSTPToReferenceCavern : ",cfFromSTPToReferenceCavern];
debugDoVerbose[" gasCorrFactToRealFromCavern         : ",theRealCf];
debugDoVerbose[" gasCorrFactFull                     : ",theFullCf];


(* ::Input::Initialization:: *)
debugDoVerbose[debugMakePlots@Plot[{nRefrC4F10[\[Lambda]],nRefrC1F04[\[Lambda]],nRefrC1O02[\[Lambda]]},{\[Lambda],\[Lambda]ThisMinRef,\[Lambda]ThisMaxRef},
PlotRange->{0.999,All},PlotLegends->{Placed["Expressions",After]},Filling->None]];


(* ::Input::Initialization:: *)
debugDoVerbose[debugMakePlots@Plot[{nRefrC4F10[\[Lambda]]},{\[Lambda],\[Lambda]ThisMinRef,\[Lambda]ThisMaxRef},
PlotRange->{nRefrC4F10[\[Lambda]ThisMaxRef],nRefrC4F10[\[Lambda]ThisMinRef]},PlotLegends->{Placed["Expressions",After]},Filling->None]];
debugDoVerbose[debugMakePlots@Plot[ArcCos[1/inputDataForRICH`Private`x],{inputDataForRICH`Private`x,nRefrC4F10[\[Lambda]ThisMinRef],nRefrC4F10[\[Lambda]ThisMaxRef]},GridLines->Automatic]];
(**)
coeffDeltaThetaPerRefrIndex=(nRefrC4F10[\[Lambda]ThisMinRef]-nRefrC4F10[\[Lambda]ThisMaxRef])/(nRefrC4F10[\[Lambda]ThisMinRef]+nRefrC4F10[\[Lambda]ThisMaxRef]);
debugDoVerbose@coeffDeltaThetaPerRefrIndex;


(* ::Input::Initialization:: *)
debugMakePlots@Plot[{nRefrC1F04[\[Lambda]]},{\[Lambda],\[Lambda]ThisMinRef,\[Lambda]ThisMaxRef},PlotRange->{nRefrC1F04[\[Lambda]ThisMaxRef],nRefrC1F04[\[Lambda]ThisMinRef]},PlotLegends->{Placed["Expressions",After]},Filling->None];
debugDoVerbose[debugMakePlots@Plot[{nRefrC1F04[\[Lambda]]},{\[Lambda],\[Lambda]ThisMinRef,\[Lambda]ThisMaxRef},
PlotRange->{nRefrC1F04[\[Lambda]ThisMaxRef],nRefrC1F04[\[Lambda]ThisMinRef]},PlotLegends->{Placed["Expressions",After]},Filling->None]];
debugDoVerbose[debugMakePlots@Plot[ArcCos[1/inputDataForRICH`Private`x],{inputDataForRICH`Private`x,nRefrC1F04[\[Lambda]ThisMinRef],nRefrC1F04[\[Lambda]ThisMaxRef]},GridLines->Automatic]];
(**)
coeffDeltaThetaPerRefrIndex=(nRefrC1F04[\[Lambda]ThisMinRef]-nRefrC1F04[\[Lambda]ThisMaxRef])/(nRefrC1F04[\[Lambda]ThisMinRef]+nRefrC1F04[\[Lambda]ThisMaxRef]);
debugDoVerbose@coeffDeltaThetaPerRefrIndex;


(* ::Section:: *)
(*plot velocities*)


(* ::Input::Initialization:: *)
tagDataPlot="Gas Radiators - velocities";
debugDoVerbose[" tagDataPlot           = ",tagDataPlot];
debugDoVerbose[" thisDataPlotInset     = ",thisDataPlotInset];
debugDoVerbose[" thisGraphicsInsetText = ",thisGraphicsInsetText];
debugDoVerbose[" thisGraphicsInset     = ",thisGraphicsInset];


(* ::Subsection::Initialization:: *)
(*(*(*(*(*phase velocity*)*)*)*)*)


(* ::Input::Initialization:: *)
(**)
vpC4F10[\[Lambda]_]:=1/nRefrC4F10[\[Lambda]];
vpC1F04[\[Lambda]_]:=1/nRefrC1F04[\[Lambda]];
vpC1O02[\[Lambda]_]:=1/nRefrC1O02[\[Lambda]];
vpFQrtz[\[Lambda]_]:=1/nRefrFQrtz[\[Lambda]];
vpAergl[\[Lambda]_]:=1/nRefrAergl[\[Lambda]];
vpC2F06[\[Lambda]_]:=1/nRefrC2F06[\[Lambda]];
vpHe[\[Lambda]_]:=1/nRefrHe[\[Lambda]];
vpNe[\[Lambda]_]:=1/nRefrNe[\[Lambda]];


(* ::Subsection::Initialization:: *)
(*(*(*(*(*group velocity*)*)*)*)*)


(* ::Input::Initialization:: *)
(**)
vgC4F10[\[Lambda]_]:=Evaluate[1/(nRefrC4F10[\[Lambda]]-\[Lambda]*D[nRefrC4F10[\[Lambda]],\[Lambda]])](*Evaluate to avoid problems later with Plot || := -->> =*);
vgC1F04[\[Lambda]_]:=Evaluate[1/(nRefrC1F04[\[Lambda]]-\[Lambda]*D[nRefrC1F04[\[Lambda]],\[Lambda]])](*Evaluate to avoid problems later with Plot || := -->> =*);
vgC1O02[\[Lambda]_]:=Evaluate[1/(nRefrC1O02[\[Lambda]]-\[Lambda]*D[nRefrC1O02[\[Lambda]],\[Lambda]])](*Evaluate to avoid problems later with Plot || := -->> =*);
vgFQrtz[\[Lambda]_]:=Evaluate[1/(nRefrFQrtz[\[Lambda]]-\[Lambda]*D[nRefrFQrtz[\[Lambda]],\[Lambda]])](*Evaluate to avoid problems later with Plot || := -->> =*);
vgAergl[\[Lambda]_]:=Evaluate[1/(nRefrAergl[\[Lambda]]-\[Lambda]*D[nRefrAergl[\[Lambda]],\[Lambda]])](*Evaluate to avoid problems later with Plot || := -->> =*);
vgC2F06[\[Lambda]_]:=Evaluate[1/(nRefrC2F06[\[Lambda]]-\[Lambda]*D[nRefrC2F06[\[Lambda]],\[Lambda]])](*Evaluate to avoid problems later with Plot || := -->> =*);
vgHe[\[Lambda]_]:=Evaluate[1/(nRefrHe[\[Lambda]]-\[Lambda]*D[nRefrHe[\[Lambda]],\[Lambda]])](*Evaluate to avoid problems later with Plot || := -->> =*);
vgNe[\[Lambda]_]:=Evaluate[1/(nRefrNe[\[Lambda]]-\[Lambda]*D[nRefrNe[\[Lambda]],\[Lambda]])](*Evaluate to avoid problems later with Plot || := -->> =*);


(* ::Subsection:: *)
(*plots*)


(* ::Input::Initialization:: *)
(**)
debugMakePlots@Plot[{1000000*(vpC4F10[\[Lambda]]-vgC4F10[\[Lambda]])/(vpC4F10[\[Lambda]]+vgC4F10[\[Lambda]])/2},{\[Lambda],\[Lambda]ThisMinRef,\[Lambda]ThisMaxRef},PlotRange->All,PlotLegends->{Placed["Expressions",After]},Filling->None];
debugMakePlots@Plot[{1000000*(vpFQrtz[\[Lambda]]-vgFQrtz[\[Lambda]])/(vpFQrtz[\[Lambda]]+vgFQrtz[\[Lambda]])/2},{\[Lambda],\[Lambda]ThisMinRef,\[Lambda]ThisMaxRef},PlotRange->All,PlotLegends->{Placed["Expressions",After]},Filling->None];


(* ::Input::Initialization:: *)
debugMakePlots@Plot[{vpC1O02[\[Lambda]],vpC4F10[\[Lambda]],vpC1F04[\[Lambda]],vgC1O02[\[Lambda]],vgC4F10[\[Lambda]],vgC1F04[\[Lambda]]},{\[Lambda],\[Lambda]ThisMinRef,\[Lambda]ThisMaxRef},PlotRange->{0.997,1},PlotLegends->{Placed["Expressions",After]},Filling->None];
(**)


(* ::Section:: *)
(*plot yields*)


(* ::Input::Initialization:: *)
tagDataPlot="Gas Radiators - yields";
debugDoVerbose[" tagDataPlot           = ",tagDataPlot];
debugDoVerbose[" thisDataPlotInset     = ",thisDataPlotInset];
debugDoVerbose[" thisGraphicsInsetText = ",thisGraphicsInsetText];
debugDoVerbose[" thisGraphicsInset     = ",thisGraphicsInset];


(* ::Input::Initialization:: *)
debugDoVerbose[theChrYieldConstant*NIntegrate[1-(1/nRefrC4F10[\[Lambda][ene]])^2,{ene,\[Epsilon]Min,\[Epsilon]Max}]*lengthRich1/1000];
debugDoVerbose[theChrYieldConstant*theConstantWavLenFromToEnergy*NIntegrate[(1-(1/nRefrC4F10[\[CapitalLambda]])^2)/\[CapitalLambda]^2,{\[CapitalLambda],\[Lambda]ThisMinRef,\[Lambda]ThisMaxRef}]*lengthRich1/1000];


(* ::Input::Initialization:: *)
debugDoVerbose[theChrYieldConstant*NIntegrate[1-(1/nRefrC1F04[\[Lambda][ene]])^2,{ene,\[Epsilon]Min,\[Epsilon]Max}]*lengthRich2/1000];
debugDoVerbose[theChrYieldConstant*theConstantWavLenFromToEnergy*NIntegrate[(1-(1/nRefrC1F04[\[CapitalLambda]])^2)/\[CapitalLambda]^2,{\[CapitalLambda],\[Lambda]ThisMinRef,\[Lambda]ThisMaxRef}]*lengthRich2/1000];


(* ::Input::Initialization:: *)
debugDoVerbose[theChrYieldConstant*NIntegrate[1-(1/nRefrC1O02[\[Lambda][ene]])^2,{ene,\[Epsilon]Min,\[Epsilon]Max}]*lengthRich2/1000];
debugDoVerbose[theChrYieldConstant*theConstantWavLenFromToEnergy*NIntegrate[(1-(1/nRefrC1O02[\[CapitalLambda]])^2)/\[CapitalLambda]^2,{\[CapitalLambda],\[Lambda]ThisMinRef,\[Lambda]ThisMaxRef}]*lengthRich2/1000];


(* ::Subtitle:: *)
(*Cleanup of the different PDE*)


(* ::Input::Initialization:: *)
debugDoVerbose[tagDataPlot="PDE"];
debugDoVerbose[" tagDataPlot           = ",tagDataPlot];
debugDoVerbose[" thisDataPlotInset     = ",thisDataPlotInset];
debugDoVerbose[" thisGraphicsInsetText = ",thisGraphicsInsetText];
debugDoVerbose[" thisGraphicsInset     = ",thisGraphicsInset];


(* ::Input::Initialization:: *)


(* ::Input::Initialization:: *)
LAPPDTMEnergyDataSave=LAPPDTMEnergyData;
MAPMT22EnergyDataSave=MAPMT22EnergyData;
MPPCHPKEnergyDataSave=MPPCHPKEnergyData;
SIPMFBKEnergyDataSave=SIPMFBKEnergyData;



(* ::Input::Initialization:: *)
debugMakePlotsPrint@ListPlot[{
LAPPDTMEnergyData,
MAPMT22EnergyData,
MPPCHPKEnergyData,
SIPMFBKEnergyData
}];
(**)
debugMakePlotsPrint@ListPlot[{
LAPPDTMEnergyDataToWavLen=Map[{\[Lambda][#[[1]]],#[[2]]}&,LAPPDTMEnergyData],
MAPMT22EnergyDataToWavLen=Map[{\[Lambda][#[[1]]],#[[2]]}&,MAPMT22EnergyData],
MPPCHPKEnergyDataToWavLen=Map[{\[Lambda][#[[1]]],#[[2]]}&,MPPCHPKEnergyData],
SIPMFBKEnergyDataToWavLen=Map[{\[Lambda][#[[1]]],#[[2]]}&,SIPMFBKEnergyData]
}];
(**)


(* ::Input::Initialization:: *)
LAPPDTMEnergyDataToWavLenInterpol=Interpolation[LAPPDTMEnergyDataToWavLen];
MAPMT22EnergyDataToWavLenInterpol=Interpolation[MAPMT22EnergyDataToWavLen];
MPPCHPKEnergyDataToWavLenInterpol=Interpolation[MPPCHPKEnergyDataToWavLen];
SIPMFBKEnergyDataToWavLenInterpol=Interpolation[SIPMFBKEnergyDataToWavLen];
(**)
LAPPDTMEnergyDataToWavLenInterpolFix[\[FormalX]_]:=Max[0,LAPPDTMEnergyDataToWavLenInterpol[\[FormalX]]];
MAPMT22EnergyDataToWavLenInterpolFix[\[FormalX]_]:=Max[0,MAPMT22EnergyDataToWavLenInterpol[\[FormalX]]];
MPPCHPKEnergyDataToWavLenInterpolFix[\[FormalX]_]:=Max[0,MPPCHPKEnergyDataToWavLenInterpol[\[FormalX]]];
SIPMFBKEnergyDataToWavLenInterpolFix[\[FormalX]_]:=Max[0,SIPMFBKEnergyDataToWavLenInterpol[\[FormalX]]];
(**)
debugMakePlotsPrint@Plot[{
LAPPDTMEnergyDataToWavLenInterpol[\[FormalX]],
MAPMT22EnergyDataToWavLenInterpol[\[FormalX]],
MPPCHPKEnergyDataToWavLenInterpol[\[FormalX]],
SIPMFBKEnergyDataToWavLenInterpol[\[FormalX]]
},{\[FormalX],\[Lambda]MinRef,\[Lambda]MaxRef},PlotLegends->"Expressions"];


(* ::Input::Initialization:: *)
(**)
data=Transpose[{theLambda,
LAPPDTMEnergyDataToWavNewTable,
MAPMT22EnergyDataToWavNewTable,
MPPCHPKEnergyDataToWavNewTable,
SIPMFBKEnergyDataToWavNewTable
}=Transpose@Table[{\[FormalX],
LAPPDTMEnergyDataToWavLenInterpolFix[\[FormalX]],
MAPMT22EnergyDataToWavLenInterpolFix[\[FormalX]],
MPPCHPKEnergyDataToWavLenInterpolFix[\[FormalX]],
SIPMFBKEnergyDataToWavLenInterpolFix[\[FormalX]]
},{\[FormalX],\[Lambda]MinRef,\[Lambda]MaxRef,1}]
];
(**)
resExport=Join[{{"\[Lambda] (nm)","LAPPDTM","MAPMT22","MPPCHPK","SIPMFBK"}},
Transpose@Join[{theLambda},Transpose[Round[data[[;;,2;;]],0.00001]]]];
(**)


(* ::Input::Initialization:: *)
LAPPDTMEnergyDataNew=LAPPDTMEnergyDataToWavNewTable;
MAPMT22EnergyDataNew=MAPMT22EnergyDataToWavNewTable;
MPPCHPKEnergyDataNew=MPPCHPKEnergyDataToWavNewTable;
SIPMFBKEnergyDataNew=SIPMFBKEnergyDataToWavNewTable;
(**)
debugMakePlotsPrint@ListPlot[{LAPPDTMEnergyData,LAPPDTMEnergyDataNew=Map[{\[Epsilon][#[[1]]],#[[2]]}&,Transpose@{theLambda,LAPPDTMEnergyDataToWavNewTable}]}];
debugMakePlotsPrint@ListPlot[{MAPMT22EnergyData,MAPMT22EnergyDataNew=Map[{\[Epsilon][#[[1]]],#[[2]]}&,Transpose@{theLambda,MAPMT22EnergyDataToWavNewTable}]}];
debugMakePlotsPrint@ListPlot[{MPPCHPKEnergyData,MPPCHPKEnergyDataNew=Map[{\[Epsilon][#[[1]]],#[[2]]}&,Transpose@{theLambda,MPPCHPKEnergyDataToWavNewTable}]}];
debugMakePlotsPrint@ListPlot[{SIPMFBKEnergyData,SIPMFBKEnergyDataNew=Map[{\[Epsilon][#[[1]]],#[[2]]}&,Transpose@{theLambda,SIPMFBKEnergyDataToWavNewTable}]}];
(**)

LAPPDTMEnergyData=LAPPDTMEnergyDataNew;
MAPMT22EnergyData=MAPMT22EnergyDataNew;
MPPCHPKEnergyData=MPPCHPKEnergyDataNew;
SIPMFBKEnergyData=SIPMFBKEnergyDataNew;
(**)
Protect[LAPPDTMEnergyData,MAPMT22EnergyData,MPPCHPKEnergyData,SIPMFBKEnergyData];


(* ::Input::Initialization:: *)
(* DEBUG *)
(*Print@TableForm[Short@resExport,TableAlignments->Center];*)
(*Print@Iconize[TableForm@resExport];*)


(* ::Subtitle::Initialization:: *)
(*(*(*(*(*post-eval checks*)*)*)*)*)


(* ::Input::Initialization:: *)
debugDoVerbose["post-eval checks"];


(* ::Input::Initialization:: *)
Clear[tagDataPlot,thisDataPlotInset];


(* ::Input::Initialization:: *)
debugDoVerbose[tagDataPlot=""];


(* ::Input::Initialization:: *)
(* !@#$% ??? Do not bulk protect still undefined variables inside := *)


(* ::Subtitle::Initialization:: *)
(*(*(*(*(*END*)*)*)*)*)


(* ::Input::Initialization:: *)
EndPackage[];


(* ::Input::Initialization:: *)
myNotebookInit`endEvalPrintOut[];

myNotebookInit`packageBanner["END inputDataForRICH"];
