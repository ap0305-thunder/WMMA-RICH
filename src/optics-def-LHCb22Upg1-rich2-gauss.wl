(* ::Package:: *)

(* ::Subsection::Initialization:: *)
(* GAUSS Rich_Run5_v4 OPTICS for RICH = 2 (DD4hep description of the LHCb simulation, 2026-12-27) *)


(* ::Input::Initialization:: *)
(* 2026-12-30: the names of the axes in this file. z...: along the beam. x..., ...Trnsvrs...: transverse, in the tilt plane; it is x of LHCb (horizontal).
   y..., ...ThrdDim...: third dimension; it is y of LHCb (vertical, up). So these x and y are not the LHCb ones. See the table at the top of optics.wl *)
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
(* GEOMETRY OF THE GAUSS RICH2: Rich_Run5_v4 (the same in Rich_Run5_v3 and in the Run 3 trunk of that branch) *)
(* 2026-12-27: written from the compact XML of the LHCb Detector project, branch Rich-Run3-Run5-StackGlue-August29-2026,
   commit 3d783238a5e0, compact/components/Rich/Rich_Run5_v4/Rich2, with the placements as Detector/Rich2 (C++) composes them.
   Side x_LHCb > 0; the transverse coordinate x of this template is the LHCb x; lengths in mm.
   The 3D data (56 + 40 mirror segments, quartz windows, 1152 MaPMTs) are in
   data/gauss-geometry/gauss-Rich_Run5_v4-rich2-geometry_2026-12-27.wl.
   Below the parameters this file is optics-def-LHCb22Upg1-rich2.wl. Against that file:
   - Gauss has the survey position of RICH2 (0.27, -4.32, 10664.35), tilted by 2.935 mrad about x: this template holds the z and x
     coordinates, not the y ones (centre of curvature at y = 17.4, photodetector plane centre at y = 10.3);
   - primary mirror: the same radius, centre of curvature {3287.770, 3269.005} (there: {3291, 3270});
   - secondary mirror: the same position and tilt within 0.3 mm and 0.2 mrad;
   - photodetector plane: 4.95 mm nearer to the mirrors along its normal (there: {10761, 3892});
   - quartz window: 6 mm, its entry face 44.8 mm before the photodetector plane (there: 8 mm at 200 mm). *)
(*=========================================================================*)
(**)
(*=========================================================================*)
(* BOUNDARY AND ACCEPTANCE *)
(*=========================================================================*)
(* 2026-12-22, clean-up (no result changes): taken out theSensorPitch, minZ, maxZ, thrdDimMinAcc, trnsvrsMinAcc, minThetaTrsvrsTrack
   (not used, or set to the same value by setExternalParameters of optics.nb, called above) and theTrackOrigin (not used) *)
pixelSize=3;(*Gauss: 2.875 mm in the 1-inch MaPMTs (the 2 central module rows), 6 mm in the 2-inch ones (the 4 outer rows)*)
zBoxMin=9497.35;(*start of the Gauss gas. Upgrade I file: 9450 (9578 until 2026-12-29); here the near end of the secondary mirror is at z = 9577.03. 2026-12-29: the emission starts here too (zFrstEmission = zBoxMin); before, at zMin = 9578*)
zBoxMax=11829.35;(*end of the Gauss gas. Upgrade I file: 11705; here the primary mirror goes up to z = 11746*)
(*+/- 120 mrad acceptance real-HOR*)
thrdDimAcc=100/1000.0;
trnsvrsAcc=120/1000.0;
minAcc=15.0/1000.0;



maxXAcc:=trnsvrsAcc;(*X<->Y swapped between the two riches*)
maxYAcc:=thrdDimAcc;(*X<->Y swapped between the two riches*)
(*=========================================================================*)
(*=========================================================================*)

(*
l000z=(11245-9450);
l000:=l000z;
l120z=(11705-9450);
l120:=l120z/Cos[.12];
halfOpenAngle=0.0313*(180/\[Pi]);
*)
(**)
(*=========================================================================*)
(* SIZE TRNSVRS DIM *)
(*=========================================================================*)
sizeTrnsvrsPriMir=1787.5692;(*chord of the nominal sphere from {11242.241,0} to {11746.212,1715.056}, the outermost corner of the hexagons. Upgrade I file: 1560.392*)
sizeTrnsvrsSecMir=1649.0;(*4 columns of 410 mm segments, 3 mm gaps. Upgrade I file: 1642.011*)
sizeTrnsvrsScreen=678.0;(*12 active module columns at 56.5 mm pitch; active photocathodes within +/- 336.25. Upgrade I file: 682*)
(**)
(*=========================================================================*)
(* SIZE THIRD DIM *)
(*=========================================================================*)
sizeThrdDimPriMir=2827.18;(*outermost corners of the hexagons. Upgrade I file: 2500*)
sizeThrdDimSecMir=1912.0;(*5 rows of 380 mm segments, 3 mm gaps. Upgrade I file: 2000*)
sizeThrdDimScreen=1344.0;(*6 module rows at 224 mm pitch; active photocathodes within +/- 668.25. Upgrade I file: 1500*)
(**)
(*=========================================================================*)
(* TILT (Optica rotations, in degrees) *)
(*=========================================================================*)
(*chord tilts plus 180 degrees for the two mirrors, as in optics-def-LHCb22Upg1-rich2.wl*)
tiltPriMirDegree=180+163.6245129;(*tilt of that chord. Upgrade I file: 180+162.857, for a shorter chord of nearly the same sphere*)
tiltSecMirDegree=180+0.18512*180/Pi;(*Rh2SecMirrorAngle = 0.185 rad plus Rich2MasterRotY = 0.12 mrad: 10.607 degrees. Upgrade I file: 10.598*)
tiltScreenDegree=1.06512/Degree;(*Rh2SideGasAngle = 1.065 rad plus Rich2MasterRotY = 0.12 mrad. Upgrade I file: 1.065 rad*)
(**)
tiltPriMir=tiltPriMirDegree Degree;
tiltSecMir=tiltSecMirDegree Degree;
tiltScreen=tiltScreenDegree Degree;
(**)
theThetaMinSecMir=0.12425533587803288;(*as in the Upgrade I file: not used by this template (the secondary mirror is placed by its centre), kept for reference*)
thetaMinSecMir=theThetaMinSecMir;
(**)
(*=========================================================================*)
(* ABSCISSA AND ORDINATE *)
(*=========================================================================*)
p2z=11746.21185;(*primary mirror: z of the far end of the chord, input of calcSphericalPrimaryMirror; the Gauss centre of curvature comes out: {3287.770,3269.005}*)
p4z=9577.034;(*z of the near end of the secondary mirror: not used by this template, kept for reference*)
zSecMir=9728.794;(*centre of the 20 segments, on the plane of their poles. Upgrade I file: {9729,2041}*)
xSecMir=2041.223;
zScreen=10754.738;(*photocathode plane (inner face of the 0.8 mm MaPMT windows) at the centre of the array, with the survey offsets of the panel. Upgrade I file: {10761,3892}*)
xScreen=3889.807;
(**)
(*=========================================================================*)
(* RADII *)
(*=========================================================================*)
radiusPriMir=8600;(*Rh2SphMirrorNomInnerROC; in Gauss each of the 56 hexagons has its own radius (8513 to 8654), and its centre of curvature moved so that the segment stays on the nominal sphere*)
radiusSecMir=0.0;(*flat; in Gauss each of the 40 segments is a sphere, radius 70.7 m to 96.4 m, all the axes parallel*)
thetaMinPriMir=0.0;
(*deltaSphMirr=0;*)
(**)
thickSecMir=0;(*ok for rich, zero dielectric substrate*)(*it screams if thickness is in SphericalMirror*)
thickPriMir=0;(*ok for rich, zero dielectric substrate*)(*it screams if thickness is in SphericalMirror*)
(**)
(*=========================================================================*)
(* QUARTZ PLATE PARAMETERS (used only if useQuartzPlate) *)
(*=========================================================================*)
testQuartzPlate=False;
tiltQuartzPlate=0;
distanceQuartzPlateFromPD=-44.813;(*entry face of the gas quartz window, along the normal of the photodetector plane; 1.3 mm off axis along the plane, not represented*)
quartzPlateThick=6.0;(*Rh2QuartzWindowSizeZ; the window is 750 x 1500 mm*)
tiltScreenAddToQuartzPlateDegrees=0;(*parallel to the photodetector plane*)
(**)
(*=========================================================================*)
(* PHOTODETECTOR DEPTH *)
(*=========================================================================*)
PDADepth=200;
(**)
(*=========================================================================*)
(* NO MORE CHANGES OF PARAMETERS AFTER HERE *)
(*=========================================================================*)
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
