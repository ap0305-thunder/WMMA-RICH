(* ::Package:: *)

(* ===== RICH managed source =====
   Name: optics
   Role: interactive-top-level
   Context: Global` (legacy Optica-compatible source)
   Version symbol: optics`Private`versionTAG
*)
optics`Private`versionTAG = "v_16-06-2026";

(* Derived textually from validation/native-sources/optics-native.wl,
   produced by Wolfram Save As. Only the OPTICS Title section is selected;
   Wolfram expressions are neither parsed nor reserialized. Five explicit
   logical-disjunction heads from the notebook are rewritten as ||. *)

(* ::Title::Initialization:: *)
(*---... OPTICS*)


(* ::Subtitle::Initialization:: *)
(*INIT BASE*)


(* ::Input::Initialization:: *)
(*!@#$%I CANT GET THE PACKAGE TO WORK DUE TO SHADOWING WITH OPTICA EM:TO FIX!!!*)
(*BeginPackage["rich`optica`",{"Global`","rich`","base`","base`StatDataAnal`"}];*)
bigBanner[" loading optica "];

(*f::usage="text", \[Ellipsis]*)


(* ::Input::Initialization:: *)
(* ==================================================================================================================
   COORDINATES AND ANGLES OF THE TRACKS (2026-12-30, owner's request)

   LHCb: right-handed {x, y, z}. Origin: the nominal collision point. z along the beam, from the VELO to the muon chambers;
   y vertical, upwards; x horizontal, to the left when one looks along +z.
   Optica: right-handed {X, Y, Z}, the same origin, X along the beam. RICH1 is at about X = 1 to 2 m, RICH2 at 9.5 to 12 m.
   The centres of curvature of the mirrors are in the plane XY of Optica: this is the tilt plane, because all the components
   are tilted in it. The optics is one half of the detector: y > 0 (up) in RICH1, x > 0 in RICH2.

     direction         Optica   names of the positions     angle of the track   LHCb, RICH1   LHCb, RICH2
     along the beam      X      z...                       -                    +z            +z
     transverse          Y      x..., ...Trnsvrs...        thetaTrnsvrs         +y (up)       +x
     third dimension     Z      y..., ...ThrdDim...        thetaThrdDim         -x            +y (up)

   So the tilt plane is vertical (yz of LHCb) in RICH1 and horizontal (xz of LHCb) in RICH2: the two RICHes are the same layout,
   turned by 90 degrees around the beam.
   Take care: in the definition files the x and y of the positions (xPriMir, yPriMir, ...) are the transverse and the third
   dimension, not x and y of LHCb. Only maxXAcc and maxYAcc are along x and y of LHCb.
   Not checked: the butterfly optics of RICH1 has x horizontal and y vertical, as RICH2.

   A track starts at the origin. thetaTrnsvrs and thetaThrdDim are the angles between the beam and the projections of the track
   on the tilt plane (XY) and on the plane XZ, in rad (in mrad in the printed tables and in the track id):
     direction of the track = Normalize[{1, Tan[thetaTrnsvrs], Tan[thetaThrdDim]}]
     angle between track and beam: Tan[theta]^2 = Tan[thetaTrnsvrs]^2 + Tan[thetaThrdDim]^2
   In the arguments of the functions and in the lists of tracks thetaTrnsvrs is always the first of the two. Only the tables
   made for the plots over the tracks have thetaThrdDim first, because it is the abscissa.
   Until 2026-12-30 their names were thetaY and thetaX, from the Y of Optica and from the x of LHCb in RICH1.

   A photon around its track: the Cherenkov angle thetaC and the azimuth phiC, from the axes of localTrackUnitVectors:
   for a track along the beam phiC = 0 is towards -Y (smaller thetaTrnsvrs), phiC = 90 degrees towards +Z (larger thetaThrdDim).

   A point on a photodetector plane: {u, v} in mm, from the centre of the plane: the SurfaceCoordinates of Optica. u is in the tilt
   plane, v along the third dimension: the same order as thetaTrnsvrs, thetaThrdDim. In the split optics each half, L and H, has its
   own plane, so its own {u, v}.
   Take care: doEvalOpticsPerformance (optics.nb) swaps them with swapTheXYCoords, to have the tilt plane vertical in the plots:
   allPhotonHitsOnTheFS2D (photons), trackFootPrintUV, ...UVL, ...UVH (track) and meanXY are {v, u}.
   ================================================================================================================== *)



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

invalidMatrix[data_]:=With[{flattened=Flatten@data},{0}=!=Union@Im[flattened]||False===And@@NumericQ/@flattened];

invalidData[data_]:=False===MatrixQ[data]||2=!=Last@Dimensions@data||invalidMatrix@data;

notSymbolPair[e_]:=If[List=!=Head@e||2=!=Length@e,
True,
(* else *)
With[{x=First@e,y=Last@e},
If[Symbol=!=Head@x||Symbol=!=Head@y,
True,
(* else *)
"System`"===Context[x]||"System`"===Context[y]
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
(* 2026-12-29: angles deleted: only execBackTracing used it, and it could not work (its alpha was local, so the caller never got it) *)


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
(* 2026-12-30: the limits are those of the transverse and of the third dimension. Before, they were maxYAcc and maxXAcc, along y and x
   of LHCb: right for RICH1, exchanged for RICH2 *)
trackGen[num_,minAcc_,maxTrnsvrsAcc_,maxThrdDimAcc_]:=Module[{\[Theta],\[Phi],zeta,radius,theta0ThrdDim,theta0Trnsvrs},
zSphe[radius_,\[Theta]_,\[Phi]_]=radius*Cos[\[Theta]];
xSphe[radius_,\[Theta]_,\[Phi]_]=radius*Sin[\[Theta]]*Cos[\[Phi]];
ySphe[radius_,\[Theta]_,\[Phi]_]=radius*Sin[\[Theta]]*Sin[\[Phi]];
xRect[zeta_,thetaTrnsvrs_,thetaThrdDim_]=zeta*Tan[thetaThrdDim];
yRect[zeta_,thetaTrnsvrs_,thetaThrdDim_]=zeta*Tan[thetaTrnsvrs];
thetaThrdDim={};
thetaTrnsvrs={};
phi=RandomReal[{0,+\[Pi]},num];
theta=RandomReal[{minAcc,Sqrt[maxTrnsvrsAcc^2+maxThrdDimAcc^2]},num];
(*Print[Histogram[phi]];
Print[Histogram[theta]];*)theta0ThrdDim=ArcTan[xSphe[1,theta,phi]/zSphe[1,theta,phi]];
theta0Trnsvrs=ArcTan[ySphe[1,theta,phi]/zSphe[1,theta,phi]];
Do[If[Abs[theta0Trnsvrs[[k]]]>maxTrnsvrsAcc||Abs[theta0ThrdDim[[k]]]>maxThrdDimAcc,Null,AppendTo[thetaThrdDim,theta0ThrdDim[[k]]];AppendTo[thetaTrnsvrs,theta0Trnsvrs[[k]]];],{k,1,num}];
angle=Transpose[{thetaThrdDim,thetaTrnsvrs}];(*for the plot: abscissa ThrdDim, ordinate Trnsvrs*)
Length[angle];
Print[Graphics[Point[angle],GridLines->Automatic,Axes->True]];];


(* ::Input::Initialization:: *)

(*--------------------------------------------------------------------------------*)
(* Two unit vectors orthogonal to the track, the axes of the azimuth phiC of a photon. For a track along the beam (X of Optica):
   localPerpUnitVector is -Y (transverse), localThirdUnitVector is +Z (third dimension) *)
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
(* 2026-12-29: execBackTracing deleted: nothing called it any more; the quartic back-tracing is in quarticBackTrace.wl *)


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
(* 2026-12-29: the angle of the particle of the run, set by optics.nb; the old name halfOpenAngleMRad is also set by calcRICHYield *)
trnsvrsMagnification=sizeFSTrnsvrs/(2*halfOpenAnglePartMRad);
thrdDimMagnification=sizeFSThrdDim/(2*halfOpenAnglePartMRad);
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
cherenkovPhotonsRandomGenerate[nTot_,partMass_,partMomentum_,thetaTrnsvrs_,thetaThrdDim_,chromatic_:0,phiMin_:0,phiMax_:2\[Pi],zeta_:0]:=Module[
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
rStart=Transpose[{rChZet,rChZet*Tan[thetaTrnsvrs],rChZet*Tan[thetaThrdDim]}];
trackDir=Normalize[{1,Tan[thetaTrnsvrs],Tan[thetaThrdDim]}];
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
(*myTrack:=Move[SingleRay[],{zBoxMin,zBoxMin*Tan[thetaTrnsvrs],zBoxMin*Tan[thetaThrdDim]},trackDir];*)
(* !@#$% BEWARE: Optica wants waveln in microns *)
(* Save true values for later *)
exportTrueChPhi=rChPhi;
exportTrueChThe=rChThe;
exportTrueChZet=rChZet;
Return[CustomRays[{{RayStart,rStart},{RayTilt,photonDir},{WaveLength,N[rWaveLength/1000]}}]]
];



(* ::Input::Initialization:: *)
(* 2026-12-29: doExecBackTracingSimul deleted: nothing called it *)


(* ::Input::Initialization:: *)
(* 2026-12-29: backTracingSimul deleted: only doExecBackTracingSimul called it *)


(* ::Input::Initialization:: *)
(*--------------------------------------------------------------------------------*)
doExecGeneralForwardTrace[zetaStartTrack_,thetaTrnsvrs_,thetaThrdDim_,target3D_]:=Module[{newPhi,newThe,newZet},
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
{newPhi,newThe,newZet}=forwardTrace[zetaStartTrack,thetaTrnsvrs,thetaThrdDim,   newPhi,newThe,newZet,   nPhi1,0,0,   dPhi1,0,0,   target3D]
,Print[" Target goal reached: stop iterating .... "];
];
Print[" --- newPhi = ",nf1[newPhi]," --- newThe = ",nf1[newThe]," --- newZet = ",nf1[newZet]];
   (* At newPhi, scan along theta *)
If[bestFitTestForwardTraceCherenkovPhoton>bestFitTestForwardTraceCherenkovPhotonThr,
{newPhi,newThe,newZet}=forwardTrace[zetaStartTrack,thetaTrnsvrs,thetaThrdDim,   newPhi,newThe,newZet,   0,nThe1,0,   0,dThe1,0,   target3D]
,Print[" Target goal reached: stop iterating .... "];
];
Print[" --- newPhi = ",nf1[newPhi]," --- newThe = ",nf1[newThe]," --- newZet = ",nf1[newZet]];
   (* At newThe, rescan for phi *)
If[bestFitTestForwardTraceCherenkovPhoton>bestFitTestForwardTraceCherenkovPhotonThr,
{newPhi,newThe,newZet}=forwardTrace[zetaStartTrack,thetaTrnsvrs,thetaThrdDim,   newPhi,newThe,newZet,   nPhi2,0,0,   dPhi2,0,0,   target3D]
,Print[" Target goal reached: stop iterating .... "];
];
Print[" --- newPhi = ",nf1[newPhi]," --- newThe = ",nf1[newThe]," --- newZet = ",nf1[newZet]];

   (* At newPhi, scan along theta *)
If[bestFitTestForwardTraceCherenkovPhoton>bestFitTestForwardTraceCherenkovPhotonThr,
{newPhi,newThe,newZet}=forwardTrace[zetaStartTrack,thetaTrnsvrs,thetaThrdDim,   newPhi,newThe,newZet,   0,nThe2,0,   0,dThe2,0,   target3D]
,Print[" Target goal reached: stop iterating .... "];
];
Print[" --- newPhi = ",nf1[newPhi]," --- newThe = ",nf1[newThe]," --- newZet = ",nf1[newZet]];
   (* At newThe and newPhi, scan for z *)
If[bestFitTestForwardTraceCherenkovPhoton>bestFitTestForwardTraceCherenkovPhotonThr,
{newPhi,newThe,newZet}=forwardTrace[zetaStartTrack,thetaTrnsvrs,thetaThrdDim,   newPhi,newThe,newZet,   0,0,nZet1,   0,0,dZet1,   target3D]
,Print[" Target goal reached: stop iterating .... "];
];
Print[" --- newPhi = ",nf1[newPhi]," --- newThe = ",nf1[newThe]," --- newZet = ",nf1[newZet]];
   (* At newThe and newPhi, scan for z *)
If[bestFitTestForwardTraceCherenkovPhoton>bestFitTestForwardTraceCherenkovPhotonThr,
{newPhi,newThe,newZet}=forwardTrace[zetaStartTrack,thetaTrnsvrs,thetaThrdDim,   newPhi,newThe,newZet,   0,0,nZet2,   0,0,dZet2,   target3D]
,Print[" Target goal reached: stop iterating .... "];
];
Print[" --- newPhi = ",nf1[newPhi]," --- newThe = ",nf1[newThe]," --- newZet = ",nf1[newZet]];

(* Hypercube scan  *)
If[bestFitTestForwardTraceCherenkovPhoton>bestFitTestForwardTraceCherenkovPhotonThr,
{newPhi,newThe,newZet}=forwardTrace[zetaStartTrack,thetaTrnsvrs,thetaThrdDim,   newPhi,newThe,newZet,   nPhi3,nThe3,nZet3,   dPhi3,dThe3,dZet3,   target3D]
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
forwardTrace[zetaStartTrack_,alphaTrnsvrs_,alphaThrdDim_,phi0_,the0_,zet0_,nPhi_,nThe_,nZet_,dPhi_,dThe_,dZet_,rPD_]:=Module[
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
trackDir=Normalize[{1,Tan[alphaTrnsvrs],Tan[alphaThrdDim]}];
debugPrint[" trackDir = ",trackDir];
{localPerpUnitVector,localThirdUnitVector}=localTrackUnitVectors[trackDir];
debugPrint[" localPerpUnitVector = ",localPerpUnitVector];
debugPrint[" localThirdUnitVector = ",localThirdUnitVector];
myTrack:=Move[SingleRay[],{zetaStartTrack,zetaStartTrack*Tan[alphaTrnsvrs],zetaStartTrack*Tan[alphaThrdDim]},trackDir];
debugPrint[" myTrack = ",myTrack];
bigBanner[" Generate test photons "];
(*--------------------------------------------------------------------------------*)
(* Generate test photons *)
(*--------------------------------------------------------------------------------*)
rEmis={};
rTilt={};
Do[
zetaPhotonEmission=gridPhiTheZet[[j]][[3]];
AppendTo[rEmis,{zetaPhotonEmission,zetaPhotonEmission*Tan[alphaTrnsvrs],zetaPhotonEmission*Tan[alphaThrdDim]}];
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
(*Print[" iter ",nf0[k]," thetaThrdDim ",nf1[thetaThrdDim[[k]]]," thetaTrnsvrs ",nf1[thetaTrnsvrs[[k]]]," twist ",nf1[twist[[k]]]];*)mySource={CherenkovPhotonsXYUniformAlongTrack[halfOpenAngle,numPhoAlongTrack,1,thetaTrnsvrs[[k]],thetaThrdDim[[k]]]};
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
(*(*Choose thetaThrdDim and thetaTrnsvrs,use the below*)thetaTrnsvrs=Table[minAcc+k*(maxThetaTrnsvrs-minAcc)/numIters,{k,0,numIters}];
thetaThrdDim=Table[minAcc+k*(maxThetaThrdDim-minAcc)/numIters,{k,0,numIters}];
twist=Array[0 Degree&,Min[Length[thetaThrdDim],Length[thetaTrnsvrs]]];*)(*Random tracks,use the below*)trackGen[numIters,minAcc,trnsvrsAcc,thrdDimAcc];
twist=RandomReal[{0,360},Min[Length[thetaThrdDim],Length[thetaTrnsvrs]]];
Print["Length[thetaThrdDim]: ",Length[thetaThrdDim]," thetaThrdDim ",thetaThrdDim];
Print["Length[thetaTrnsvrs]: ",Length[thetaTrnsvrs]," thetaTrnsvrs ",thetaTrnsvrs];
Print["Length[twist]:  ",Length[twist]," twist ",twist];
dirScreen={Cos[tiltScreen],Sin[tiltScreen],0};
resThetaProj={};resNumPho={};resMaxDist={};resMaxDistRMS={};resTheta={};resSizeSpotTrnsvrs={};resSizeSpotThrdDim={};
maxTrnsvrs=-100000;maxThrdDim=-100000;minTrnsvrs=+100000;minThrdDim=+100000;
simul[Min[Length[thetaThrdDim],Length[thetaTrnsvrs]],numPhoAlongTrack];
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
lightGrid[gridSize_,gridPoints_,thetaTrnsvrs_,thetaThrdDim_]:=Module[{t,x0,y0,z0,zeta},
zeta=zFrstEmission;
x0=zeta*Tan[thetaThrdDim];y0=zeta*Tan[thetaTrnsvrs];z0=zeta;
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
rayFan[size_,thetaTrnsvrs_,thetaThrdDim_,zeta_,numRays_]:=Module[{t,x0,y0,z0},x0=zeta*Tan[thetaThrdDim];y0=zeta*Tan[thetaTrnsvrs];z0=zeta;
trackDir=Normalize[{z0,y0,x0}];
MoveDirected[GridOfRays[{size,size},NumberOfRays->numRays,RayLineRGB->Red],{1.*z0,1.*y0,1.*x0},{0.8*z0,0.8*y0,0.8*x0}]
];



(* ::Input::Initialization::"Tags"-><|"UnusedVariable" -> <|"Module" -> <||>|>|>:: *)
(**************************************************************************************************)
CherenkovPhotonsXYUniformAlongTrack[halfOpenAngle_,numPhoAlongTrack_,numPhoInAzimuth_,thetaTrnsvrs_,thetaThrdDim_,startSrc_:0,endSrc_:1,twist_:0]:=Module[{deltaZ},
deltaZ=(zLastEmission-zFrstEmission)/numPhoAlongTrack;
Table[chrPhoXYAtZ[halfOpenAngle,thetaTrnsvrs,thetaThrdDim,zFrstEmission+(k-1)*deltaZ,numPhoInAzimuth,startSrc,endSrc,twist],{k,1,numPhoAlongTrack}]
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
(* The cone of photons emitted at the distance zeta along the beam by the track {thetaTrnsvrs, thetaThrdDim} (rad); thetaCher in degrees.
   2026-12-30: thetaTrnsvrs is now the first of the two, as in all the other functions. It was the second, and CherenkovPhotonsXY and
   CherenkovPhotonsXYUniformAlongTrack (not used by the notebooks) gave them exchanged *)
chrPhoXYAtZ[thetaCher_,thetaTrnsvrs_,thetaThrdDim_,zeta_,numRays_,startSrc_:0,endSrc_:1,twist_:0,wl_:defaultWavLen,id_:1234567890]:=Module[{t,x0,y0,z0},
x0=zeta*Tan[thetaThrdDim];(*third dimension, Z of Optica*)
y0=zeta*Tan[thetaTrnsvrs];(*transverse, Y of Optica*)
z0=zeta;(*along the beam, X of Optica*)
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
(* The photons of one track, from the entrance in the gas to the primary mirror. halfOpenAngle: Cherenkov angle (degrees);
   thetaTrnsvrs, thetaThrdDim: the angles of the track (rad), see COORDINATES AND ANGLES OF THE TRACKS at the top of this file *)
CherenkovPhotonsXYTrack[halfOpenAngle_,numPhoAlongTrack_,numPhoInAzimuth_,thetaTrnsvrs_,thetaThrdDim_,startSrc_:0,endSrc_:1,twist_:0,wl_:defaultWavLen,id0_:1234567890]:=Module[{deltaZ,rEnt,rOFS,rStr,rMid,rEnd,w1,w2,y,zStart,theFirstZ,theLastZ,id},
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
id=encodeTrackId[Round[1000*thetaTrnsvrs],Round[1000*thetaThrdDim]],
id=id0
];
y=getTrackGeometry[thetaTrnsvrs,thetaThrdDim];
(*debugPrint[" get track geometry output ",y];*)
(* FIX 2026-12-18 (A3): getTrackGeometry returns Null for a track it skips. Length@Flatten@Null is 1 (Flatten[Null] stays unevaluated), so the old test let the track through: Part::partd on Null[[1]], ..., and some photons from a wrong geometry. *)
(* 2026-12-22: a skipped track returns Nothing, not Null: it leaves no entry in the source. The Null left in mySource gave
   tens of messages in ManipulateSystem (docs/OPTICA_USAGE_REVIEW.md). The traced rays are the same (tested: Optica
   ignored the Null). *)
If[!ListQ[y]||Length@Flatten@y<1,Print[" ERROR in CherenkovPhotonsXYTrack - geometry - RETURN "];Return[Nothing]];
(*If[Length@Flatten@y<1,Print[" ERROR in CherenkovPhotonsXYTrack - geometry - RETURN "];Return[]];*)
zStart=zFrstEmission;
rStr=y[[1]];
rEnt:={zStart,zStart*Tan[thetaTrnsvrs],zStart*Tan[thetaThrdDim]};
rEnd=y[[2]];
rOFS=y[[3]];
rMid:=(rEnt+rEnd)/2;
AppendTo[trackAngles,{thetaTrnsvrs,thetaThrdDim}];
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
chrPhoXYAtZ[halfOpenAngle,thetaTrnsvrs,thetaThrdDim,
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
(*getTrackGeometry::notOnPriMirror="track at (thetaTrnsvrs, thetaThrdDim) = (`1`, `2`) rad: its first segment ends on component `3`, not on a primary mirror (components `4`): the track is skipped.";*)
(*getTrackGeometry::notOnFS="track at (thetaTrnsvrs, thetaThrdDim) = (`1`, `2`) rad: its reflection reaches no focal surface (components `3`; it ends on component `4`): no ring centre from this track.";*)
(*getTrackGeometry::noComponents="the `1` component numbers are not known (`2` not defined): where the track ends is not checked.";*)
(* the component numbers in a list of selectors: {{ComponentNumber->5,SurfaceNumber->1},{ComponentNumber->6,SurfaceNumber->1}}
   gives {5,6}; a selector that is not defined stays a symbol and gives nothing *)
ClearAll[trackGeometryComponentNumbers];
trackGeometryComponentNumbers[selectors_List]:=DeleteDuplicates@Cases[selectors,HoldPattern[ComponentNumber->c_?NumericQ]:>Round[c],{2}];
(* theta0Trnsvrs, theta0ThrdDim: the angles of the track (rad), in the tilt plane and in the third dimension *)
getTrackGeometry[theta0Trnsvrs_,theta0ThrdDim_,localDebugPrintFlag_:False,opticalsystem_:myOptics]:=Module[
{rStartTrack,thetaThrdDim,thetaTrnsvrs,rStrTra,rEndTra,rOnTheFS,rOnTheFS2D,numHits,opticalSystemLHCbRICHTheTrack,uvL,uvH,
segments,priComponents,fsComponents,segmentsOnTheFS(*FIX 2026-12-18 (A3)*)},
(**)
getTrackGeometry::noPointOnFS= "WARNING on track geometry - no point on the FS (might be ok)";
(**)
Once[bigBanner[" WARNING : ONLY for high-momentum track this ring center is correct "],PersistenceTime->3600];
Once[miniBanner[ " getTrackGeometry - a straigth track as a photon to determine the ring center on the FS "],PersistenceTime->3600];
Once[miniBanner[ " !@#$% selection to be improved; also check for correctness when resonate or not "],PersistenceTime->3600];
(**)
thetaTrnsvrs=1.0*theta0Trnsvrs;(*must be real!*)
thetaThrdDim=1.0*theta0ThrdDim;(*must be real!*)
trackDir=Normalize[{1,Tan[thetaTrnsvrs],Tan[thetaThrdDim]}];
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
Print[" thetaThrdDim = ",thetaThrdDim];
Print[" thetaTrnsvrs = ",thetaTrnsvrs];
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
(*Message[getTrackGeometry::notOnPriMirror,thetaTrnsvrs,thetaThrdDim,Round[segments[[1,4]]],priComponents];*)
Print[" WARNING on track geometry - track at (thetaTrnsvrs, thetaThrdDim) = (",thetaTrnsvrs,", ",thetaThrdDim,") rad: its first segment ends on component ",Round[segments[[1,4]]],", not on a primary mirror (components ",priComponents,"): the track is skipped "];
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
(*Message[getTrackGeometry::notOnFS,thetaTrnsvrs,thetaThrdDim,fsComponents,Round[segments[[-1,4]]]];*)
Print[" WARNING on track geometry - track at (thetaTrnsvrs, thetaThrdDim) = (",thetaTrnsvrs,", ",thetaThrdDim,") rad: its reflection reaches no focal surface (components ",fsComponents,"; it ends on component ",Round[segments[[-1,4]]],"): no ring centre from this track "];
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

(* 2026-12-30 (owner's request): what uvL and uvH are. They are about the TRACK, not about the photons, and they are on the two
   photodetector planes (focal surfaces), not on the mirrors.
   The track is traced as if it were a photon: from the origin to the primary mirror, reflected, then to a photodetector plane.
   The point where it arrives is the centre of the ring (high-momentum tracks).
     uvL: where the reflected track meets the plane L (onTheFSL);     uvH: the same for the plane H (onTheFSH)
   Each one is a LIST OF POINTS, not one pair: {{u, v}} if the track arrives on that plane, {} if it does not. Only one of the two is
   filled, because the track is reflected by one mirror, L or H: hence First@Join[uvL,uvH].
   {u, v}: SurfaceCoordinates of Optica, in mm (table at the top of this file).
   Use: only the check below: the point must be rOnTheFS2D, the one returned ("pronti" if it is, "guai" if not).
   The same points are in rOnTheFS (in space) and, with u and v swapped, in trackFootPrintUVL and trackFootPrintUVH of
   doEvalOpticsPerformance (optics.nb). *)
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
(* The track id: 1 n ThrdDim Trnsvrs, with three digits each (mrad). 1007298124: n = 7, thetaThrdDim = 298, thetaTrnsvrs = 124 mrad.
   encodeTrackId[thetaTrnsvrs, thetaThrdDim, n] makes it, decodeTrackId gives {n, thetaTrnsvrs, thetaThrdDim}
   (2026-12-30: it was {n, thetaThrdDim, thetaTrnsvrs}, the order of the digits) *)
decodeTrackId[w_,offset_:offsetTrackId,scale_:scaleTrackId]:=Module[{z,t1,t2,t3},
z=w-offset;(*Print[z];*)
t1=Quotient[z,scale*scale];(*Print[t1];*)
t2=Quotient[Mod[z,scale*scale],scale];(*Print[t2];*)
t3=Mod[Mod[z,scale*scale],scale];(*Print[t3];*)
Return[{t1,t3,t2}]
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

myNotebookInit`endEvalPrintOut[];

myNotebookInit`packageBanner["END optics"];
