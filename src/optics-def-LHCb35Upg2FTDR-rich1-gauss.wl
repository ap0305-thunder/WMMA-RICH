(* ::Package:: *)

(* ::Subsection::Initialization:: *)
(*(* GAUSS Rich_Run5_v3 OPTICS for RICH = 1 (DD4hep description of the LHCb simulation, 2026-12-27) *)*)


(* ::Input::Initialization:: *)
(* 2026-12-30: the names of the axes in this file. z...: along the beam. x..., ...Trnsvrs...: transverse, in the tilt plane; it is y of LHCb (vertical, up).
   y..., ...ThrdDim...: third dimension; it is -x of LHCb (horizontal). So these x and y are not the LHCb ones. See the table at the top of optics.wl *)
(**************************************************************************************************)

bigBanner[" loading optics : "<>ToString[whichOptics]<>"-"<>ToString[opticsType]<>" for RICH : "<>ToString[iRICH]];
doResetAllVariables[];
setExternalParameters[];
(**************************************************************************************************)(**************************************************************************************************)
checkNewCreatedSymbols[];
(*=========================================================================*)
(* SWITCHES *)
(*=========================================================================*)
useQuartzPlate=True;(*the quartz window in front of the photodetector plane is part of this optics*)
miniBanner["\n",
"  component #  ==>>  ","PRI-MIR","\n",
"  component #  ==>>  ","SEC-MIR","\n",
If[useQuartzPlate,Sequence["  component #  ==>>  ","QUA-PLA","\n"],Sequence[]],
"  component #  ==>>  ","PD","\n",
"  component #  ==>>  ","BOX"
];


(* ::Input::Initialization:: *)
(**)
(*=========================================================================*)
(* NON-SPLIT OPTICS TEMPLATE (2026-11-08): the same sections and conventions in every non-split optics-def file *)
(* - the tilts are the Optica rotations given to Move: input in degrees (tilt...Degree), tilt... in radians *)
(* - the primary mirror is placed by calcSphericalPrimaryMirror from its size, tilt, radius, thetaMinPriMir and p2z *)
(* - the secondary mirror and the photodetector plane are placed by their centres {z,x} *)
(* - the derived geometry (secondary-mirror edges and normal, paraxial focal surface, reflected points) is computed by the same block in every file *)
(* - the quartz plate is included when useQuartzPlate==True *)
(* - TO DO (later): one resonate==True strategy for all the non-split optics; until then the resonate==True branch of the numbering is specific to each file *)
(*=========================================================================*)
(**)
(*=========================================================================*)
(* GEOMETRY OF THE GAUSS RICH1: Rich_Run5_v3, the FTDR-like optics (the DD4hep description used by the LHCb simulation) *)
(* 2026-12-27: written from the compact XML of the LHCb Detector project, branch Rich-Run3-Run5-StackGlue-August29-2026,
   commit 3d783238a5e0, compact/components/Rich/Rich_Run5_v3/Rich1, with the beam-pipe constants of
   compact/components/Pipe/proto-run5-v00.00 (they fix the lower end of the flat mirror).
   The placements are composed as dd4hep::xml::createTransformation does, the PMT array as RichPmtGeoAux.cpp builds it.
   Top half; the transverse coordinate x of this template is the LHCb y; lengths in mm.
   The 3D data (the 4 quadrants, the 16 flat-mirror segments, the quartz windows, the 1888 MaPMTs) are in
   data/gauss-geometry/gauss-Rich_Run5_v3-rich1-geometry_2026-12-27.wl.
   Below the parameters this file is optics-def-LHCb22Upg1-rich1.wl (it has the quartz window, the FTDR file does not).
   Against optics-def-LHCb35Upg2FTDR-rich1.wl:
   - primary mirror: radius 3800 (there: 3650), axis at 3.02 degrees to z (there: 0), centre of curvature {-1653.112, 529.271} (there: {-1490.6, 325.6});
   - secondary (flat) mirror: normal at 23.75 degrees to z (there: 31), lower end at x = 61.6, z = 1330 (there: x = 0, z = 1480), 883 mm long (there: 940);
   - photodetector plane: normal at 63.03 degrees to z (there: 62.5), centre {1497.2, 1285.7} (there: {1485, 1295}), 621.5 x 1232 (there: 700 x 1500);
   - quartz window: 6 mm thick, its entry face 186.1 mm before the photodetector plane (there: none). *)
(*=========================================================================*)
(**)
(*=========================================================================*)
(* BOUNDARY AND ACCEPTANCE *)
(*=========================================================================*)
(*not Gauss values: as in optics-def-LHCb35Upg2FTDR-rich1.wl, but zBoxMin*)
pixelSize=3;(*Gauss MaPMT: 8 x 8 pixels of 2.875 mm, active photocathode 23.0 mm*)
zBoxMin=970;(*there: 985. The upper end of the flat mirror is at z = 974.3, it must be inside the box; in Gauss the gas starts at the end of the VELO tank, z = 970*)
zBoxMax=2245;
(*+/- 300 mrad acceptance real-HOR*)
thrdDimAcc=0.300;
trnsvrsAcc=0.250;
minAcc=0.025;
maxYAcc:=trnsvrsAcc;(*X<->Y swapped between the two riches*)
maxXAcc:=thrdDimAcc;(*X<->Y swapped between the two riches*)
(**)
(*=========================================================================*)
(* SIZE TRNSVRS DIM *)
(*=========================================================================*)
sizeTrnsvrsPriMir=655.7734;(*2026-12-27: chord of the section x_LHCb = 0 of the top mirror, prolonged on the same sphere to x = 0: from {2109.849,0} to {2144.813,654.841}. In Gauss it starts at {2110.596,5.339} and is 650.402 long. FTDR file: 650*)
sizeTrnsvrsSecMir=883.003;(*2 rows of 440 mm segments, 3 mm gap. FTDR file: 940*)
sizeTrnsvrsScreen=621.5;(*11 module rows at 56.5 mm pitch; active photocathodes within +/- 308.0. FTDR file: 700*)
(**)
(*=========================================================================*)
(* SIZE THIRD DIM *)
(*=========================================================================*)
sizeThrdDimPriMir=1484.52;(*outermost corners at x_LHCb = -742.46 and 742.07; 2026-12-27: was 1481.42, from a wrong rotation order in the extraction. FTDR file: 1500*)
sizeThrdDimSecMir=1489.0;(*4 columns of 370 mm segments, 3 mm gaps*)
sizeThrdDimScreen=1232.0;(*PMT centres within +/- 602 at 28 mm pitch; active photocathodes within +/- 613.5. FTDR file: 1500*)
(**)
(*=========================================================================*)
(* TILT (Optica rotations, in degrees) *)
(*=========================================================================*)
tiltPriMirDegree=180+176.9436867;(*tilt of that chord; the mirror axis is at 3.06 degrees to z (3.02 for the Gauss chord). FTDR file: -0.01, the axis along z*)
tiltSecMirDegree=180+0.41457*180/Pi;(*Rh1Mirror2TopVertTilt = 0.41457 rad = 23.75 degrees. FTDR file: 31*)
tiltScreenDegree=90-0.4707971*180/Pi;(*normal {0, 0.891207, 0.453596}: 63.03 degrees. FTDR file: 62.5*)
tiltPriMir=tiltPriMirDegree Degree;
tiltSecMir=tiltSecMirDegree Degree;
tiltScreen=tiltScreenDegree Degree;
thetaMinSecMir=trnsvrsAcc;(*not used by this template (the secondary mirror is placed by its centre), kept for reference*)
theThetaMinSecMir=thetaMinSecMir;(*duplicate info... why ? cleanup*)
(**)
(*=========================================================================*)
(* ABSCISSA AND ORDINATE *)
(*=========================================================================*)
p2z=2144.813;(*primary mirror: z of the far end of the chord, input of calcSphericalPrimaryMirror; the Gauss centre of curvature comes out: {-1653.112,529.271}*)
p4z=974.306;(*z of the near end of the secondary mirror (reflecting face): not used by this template, kept for reference*)
(*secondary-mirror centre: the centre of the reflecting face of the 8 top segments; its ends {974.306,869.842} and {1329.991,61.645}
  (FTDR file: {1238,403}, ends {996,806} and {1480,0}). In Gauss the mirror plane would reach the z axis at z = 1454.459 (Rh1Mirror2BotCornerOfTopMirrNominalLHCbZ)
  and is cut at the beam-pipe hole, y = 58.21 (Rh1Mirror2BeamPipeHoleRad); the reflecting face is then 0.5*(11+6) - 0.077 = 8.42 mm further along the normal, as in Rich_Run5_v4*)
zSecMir=1152.1486;
xSecMir=465.7431;
zScreen=1497.245;(*photocathode plane (inner face of the 0.8 mm MaPMT windows) at the centre of the PMT array*)
xScreen=1285.736;
(**)
(*=========================================================================*)
(* RADII *)
(*=========================================================================*)
radiusPriMir=3800.0;(*Rh1Mirror1InnerR, the same for the 4 quadrants. FTDR file: 3650*)
radiusSecMir=0.0;(*flat; in Gauss each of the 16 segments is a sphere, radius 632.6 m to 2654.1 m*)
thetaMinPriMir=0.0;(*2026-12-27: not 0.0025298, the angle of the Gauss lower end (x = 5.339): calcSphericalPrimaryMirror took the first of two solutions (corrected 2026-12-28), and with an angle different from 0 that was the mirror turned around (centre of curvature at z > 0, no hits). In Gauss the two halves leave a gap around y = 0, with a hole of radius 63.98 mm at the beam pipe*)
thickSecMir=0;(*ok for rich, zero dielectric substrate
it screams if thickness is in SphericalMirror*)
thickPriMir=0;(*ok for rich, zero dielectric substrate
it screams if thickness is in SphericalMirror*)
(**)
(*=========================================================================*)
(* QUARTZ PLATE PARAMETERS (used only if useQuartzPlate) *)
(*=========================================================================*)
testQuartzPlate=False;
tiltQuartzPlate=0;
distanceQuartzPlateFromPD=-186.053;(*entry face of the gas quartz window, along the normal of the photodetector plane. Its centre is 6.8 mm off the axis of the photodetector plane, along the plane: this template does not represent that*)
quartzPlateThick=6.0;(*Rh1QuartzWindowZSize; the window is 1550 x 800 mm*)
tiltScreenAddToQuartzPlateDegrees=0;(*parallel to the photodetector plane*)
(**)
(*=========================================================================*)
(* PHOTODETECTOR DEPTH *)
(*=========================================================================*)
PDADepth=300;(* Rough Estimate // Graphics Only *)
(**)
(*=========================================================================*)
(* NO MORE CHANGES OF PARAMETERS AFTER HERE *)
(*=========================================================================*)















(* ::Input::Initialization:: *)

(**)
calcSphericalPrimaryMirror[sizeTrnsvrsPriMir,tiltPriMir,radiusPriMir,thetaMinPriMir,p2z];
(**)
(*=========================================================================*)
(* DERIVED GEOMETRY (common block): secondary-mirror edges and normal, paraxial focal surface, reflected points *)
(*=========================================================================*)
(*replaces execDoCalc (used up to 2026-11-07 by LHCb22Upg1 only), which placed the secondary mirror from p4z and theThetaMinSecMir*)
centerPriMirRefl={0,0};
edgeParaFSNear={0,0};
edgeParaFSAway={0,0};
edgeParaFSNearRefl={0,0};
edgeParaFSAwayRefl={0,0};
(**)
secMirEdges=doCalcPlaneSidewiseCoords[zSecMir,xSecMir,tiltSecMir,sizeTrnsvrsSecMir,sizeThrdDimSecMir];(*edges ordered by increasing z*)
{{zSecMirMin,xSecMirMin},{zSecMirCen,xSecMirCen},{zSecMirMax,xSecMirMax}}=secMirEdges[[1]];
secMirNorm3D=Normalize[{-(xSecMirMax-xSecMirMin),+(zSecMirMax-zSecMirMin),0}];(*secondary-mirror normal, used by the back-tracing*)
(**)
(*angle between the primary-mirror axis and the beam line, from the Optica rotation (only printed through betaVrtx)*)
calcFS[centerPriMir[[1]],centerPriMir[[2]],radiusPriMir,Abs[Mod[tiltPriMir,2\[Pi],-\[Pi]]]];
(**)
reflect0[centerPriMir[[1]],centerPriMir[[2]],dirVect[zSecMirMin-zSecMirMax,xSecMirMin-xSecMirMax],zSecMir,xSecMir];
centerPriMirRefl[[1]]=reflectedPoint[[1]];
centerPriMirRefl[[2]]=reflectedPoint[[2]];
reflect0[edgeParaFSNear[[1]],edgeParaFSNear[[2]],dirVect[zSecMirMin-zSecMirMax,xSecMirMin-xSecMirMax],zSecMir,xSecMir];
edgeParaFSNearRefl[[1]]=reflectedPoint[[1]];
edgeParaFSNearRefl[[2]]=reflectedPoint[[2]];
reflect0[edgeParaFSAway[[1]],edgeParaFSAway[[2]],dirVect[zSecMirMin-zSecMirMax,xSecMirMin-xSecMirMax],zSecMir,xSecMir];
edgeParaFSAwayRefl[[1]]=reflectedPoint[[1]];
edgeParaFSAwayRefl[[2]]=reflectedPoint[[2]];
(**)
(*=========================================================================*)
(* PRIMARY MIRROR *)
(*=========================================================================*)
priMirror=Move[SphericalMirror[
{radiusPriMirVar,-radiusPriMir},
{sizeTrnsvrsPriMir,sizeThrdDimPriMir},
(*thickPriMir,*)
"PRI-MIR-NOW",
FlatSubstrate->False,
FrontSurface->True
],(*FlatSubstrate->False gives errors inside my routines???*)
{{zPriMirVar,zVrtxPriMir},{xPriMirVar,xVrtxPriMir}},{tiltPriMirVar,tiltPriMir/Degree}
];
(**)
(*=========================================================================*)
(* SECONDARY MIRROR *)
(*=========================================================================*)
secMirror=Move[SphericalMirror[
{radiusSecMirVar,radiusSecMir},
{sizeTrnsvrsSecMir,sizeThrdDimSecMir},
(*thickSecMir,*)
"SEC-MIR-NOW",
FlatSubstrate->False,
FrontSurface->True
],(*FlatSubstrate->False gives errors inside my routines???*)
{{zSecMirVar,zSecMir},{xSecMirVar,xSecMir}},{tiltSecMirVar,tiltSecMir/Degree}
];
(**)
(*=========================================================================*)
(* QUARTZ PLATE (only if useQuartzPlate) *)
(*=========================================================================*)
If[useQuartzPlate,
(* 2026-12-17: the window glass is set with ComponentMedium. OpticalMedium->"F_SILICA" was ignored (it is an option of rays,
   not of components), so the window was Optica's default BK7, valid from 350 nm only: below that the rays crossed it without
   refraction (docs/OPTICA_USAGE_REVIEW.md, A1; docs/TODO.md item 3). Optica's own F_SILICA stops at 210 nm (n = 1 below),
   so the window uses the project's fused-silica index nRefrFQrtz (Malitson 1965, src/inputDataForRICH.wl, lambda in nm),
   registered as an Optica medium as src/ARCBarrelOptica.wl does: Optica gives the model the rules of the ray, WaveLength in microns. *)
With[{wasProtected=MemberQ[Attributes[ModelRefractiveIndex],Protected]},
Unprotect[ModelRefractiveIndex];
ModelRefractiveIndex[fusedSilicaMalitson]=Function[nRefrFQrtz[1000.*(WaveLength/.#)]];
If[wasProtected,Protect[ModelRefractiveIndex]]
];
Print["Quartz window: fused silica, nRefrFQrtz (Malitson 1965): n(200 nm) = ",nRefrFQrtz[200.],", n(400 nm) = ",nRefrFQrtz[400.],", n(900 nm) = ",nRefrFQrtz[900.]];
quartzPlateDist:={zQuartzPlateDist,xQuartzPlateDist};
{zQuartzPlateDist,xQuartzPlateDist}=
distanceQuartzPlateFromPD*{Cos[tiltScreen],Sin[tiltScreen]}+{zScreen,xScreen};(*set delayed does not work*)
quartzPlate=Move[PlanoConvexLens[
0,{sizeTrnsvrsScreen,sizeThrdDimScreen},
quartzPlateThick,
"QUA-WIN-NOW",
Transmittance->100,
ComponentMedium->fusedSilicaMalitson,(*2026-12-17: was OpticalMedium->"F_SILICA", ignored on a component*)
DesignWaveLength->0.350],
{{zQuartzPlateDistVar,zQuartzPlateDist},{xQuartzPlateDistVar,xQuartzPlateDist}},{tiltQuartzPlateVar,tiltScreenAddToQuartzPlateDegrees+tiltScreen/Degree}(*here tiltScreen!*)
];
];
(*Transmittance\[Rule]0.5,Reflectance\[Rule]0.5,CurvatureDirection\[Rule]Back,SwitchDirectionOnReflection\[Rule]True*)
(**)
(*=========================================================================*)
(* PHOTODETECTOR PLANE *)
(*=========================================================================*)
thePDA=Move[Screen[
{sizeTrnsvrsScreen,sizeThrdDimScreen},
"THE-PDA-NOW",
Transmittance->0],
{{zScreenVar,zScreen},{xScreenVar,xScreen}},{tiltScreenVar,tiltScreen/Degree}];
(**)
(*=========================================================================*)
(* COMPONENT NUMBERING *)
(*=========================================================================*)
(* Sequential tracking follows the numbering here.... *)
(* If you use Resonate the component numbering changes!!! some functions may stop working *)
(* Boundary is the last one *)
(**)
printD@resonate;
Unprotect[onThePriMirror,onTheSecMirror,onTheTerMirror,onTheQuartzPlateFron,onTheQuartzPlateBack,onTheFS,onTheBox];
If[resonate==True
(*=========================================================================*)
,
(*==================================================================================================*)
(* resonate == True *)
(* TO DO (later): ONE resonate==True strategy for all the non-split optics (LHCb22Upg1 resonates {pri,sec,quartz} together, FTDR resonates each component); until then this branch is specific to this file *)
priMirrorNumber=1;
secMirrorNumber=1;
quartzPlateNumber=1;
focalSurfaceNumber=2;
boxNumber=3;
terMirrorNumber=0;
priMirrorSurfNumber=1;
secMirrorSurfNumber=2;
quartzPlateSurfNumberFron=3;
quartzPlateSurfNumberBack=4;
focalSurfaceSurfNumber=1;
terMirrorSurfNumber=0;
(**)
myOptics:={Resonate[{priMirror,secMirror,quartzPlate}],thePDA};(* with PDA in resonate.. strange traces appear *)
(**)
onThePriMirror:={ComponentNumber->priMirrorNumber,SurfaceNumber->priMirrorSurfNumber};
onTheSecMirror:={ComponentNumber->secMirrorNumber,SurfaceNumber->secMirrorSurfNumber};
onTheTerMirror:={ComponentNumber->terMirrorNumber,SurfaceNumber->terMirrorSurfNumber};
onTheQuartzPlateFron:={ComponentNumber->quartzPlateNumber,SurfaceNumber->quartzPlateSurfNumberFron};
onTheQuartzPlateBack:={ComponentNumber->quartzPlateNumber,SurfaceNumber->quartzPlateSurfNumberBack};
onTheFS:={ComponentNumber->focalSurfaceNumber,SurfaceNumber->focalSurfaceSurfNumber};
onTheBox:={ComponentNumber->boxNumber};
(**)
,
(*==================================================================================================*)
(* resonate == False: the same for every non-split optics *)
priMirrorNumber=1;
secMirrorNumber=2;
quartzPlateNumber=If[useQuartzPlate,3,0];
focalSurfaceNumber=If[useQuartzPlate,4,3];
boxNumber=focalSurfaceNumber+1;
terMirrorNumber=0;
priMirrorSurfNumber=1;
secMirrorSurfNumber=1;
quartzPlateSurfNumberFron=If[useQuartzPlate,1,0];
quartzPlateSurfNumberBack=If[useQuartzPlate,2,0];
focalSurfaceSurfNumber=1;
terMirrorSurfNumber=0;
(**)
myOptics:=Join[{priMirror,secMirror},If[useQuartzPlate,{quartzPlate},{}],{thePDA}];
(**)
onThePriMirror:={ComponentNumber->priMirrorNumber,SurfaceNumber->priMirrorSurfNumber};
onTheSecMirror:={ComponentNumber->secMirrorNumber,SurfaceNumber->secMirrorSurfNumber};
onTheTerMirror:={ComponentNumber->terMirrorNumber,SurfaceNumber->terMirrorSurfNumber};
onTheQuartzPlateFron:={ComponentNumber->quartzPlateNumber,SurfaceNumber->quartzPlateSurfNumberFron};
onTheQuartzPlateBack:={ComponentNumber->quartzPlateNumber,SurfaceNumber->quartzPlateSurfNumberBack};
onTheFS:={ComponentNumber->focalSurfaceNumber,SurfaceNumber->focalSurfaceSurfNumber};
onTheBox:={ComponentNumber->boxNumber};
(**)
];
(**)
Protect[onThePriMirror,onTheSecMirror,onTheTerMirror,onTheQuartzPlateFron,onTheQuartzPlateBack,onTheFS,onTheBox];
(**)

checkNewCreatedSymbols[];
