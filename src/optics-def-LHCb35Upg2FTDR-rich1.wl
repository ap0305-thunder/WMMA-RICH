(* ::Package:: *)

(* ::Subsection::Initialization:: *)
(*(*(*(*(*(*(*(* FTDR OPTICS for RICH=1 *)*)*)*)*)*)*)*)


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
useQuartzPlate=False;(*no quartz plate in this optics yet (TO ADD THE QUARTZ PLATE)*)
miniBanner["\n",
"  component #  ==>>  ","SEC-MIR-BACK","\n",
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
(* GEOMETRY OF THE FTDR (Upgrade II) RICH1 - first design (2026-12-20) *)
(*=========================================================================*)
(* 2026-12-20: first FTDR RICH1 geometry, made from the RICH1 of Upgrade I (optics-def-LHCb22Upg1-rich1.wl) the way the FTDR RICH2
   was made from the RICH2 of Upgrade I (primary axis 17.1 -> 0 degrees; flat normal 10.6 -> 31 degrees, lowered from x = 1234 to x = 132):
   - primary mirror: the radius and size of Upgrade I (3650, 650 x 1500), its axis at 0 degrees to the z axis (Upgrade I: 9.7 degrees);
     the tilt is -0.01 for 0, as in the FTDR RICH2 (calcSphericalPrimaryMirror has no solution for exactly 0);
   - flat mirror: lowered to touch the z axis (lower end at {1480, 0}), upper end at {996, 806}, just inside the box (zBoxMin = 985);
     normal at 31 degrees to the z axis, as in the FTDR RICH2 (Upgrade I: 14.7 degrees);
   - photodetector plane: at the best focus found by a 3D trace of the rings of the gun tracks (made outside Optica): tilt 62.5 degrees,
     centred on the image (550 mm x 1290 mm); no quartz window yet, as in the FTDR RICH2.
   The flat is inside the acceptance: the tracks cross it (at z = 1280 to 1480) and the photons emitted before it hit its back.
   2026-12-28: these photons are now absorbed (secMirrorBack). *)
(**)
(*=========================================================================*)
(* BOUNDARY AND ACCEPTANCE *)
(*=========================================================================*)
(*the values in this section are those of the RICH1 of Upgrade I (optics-def-LHCb22Upg1-rich1.wl)*)
(* 2026-12-22, clean-up (no result changes): taken out theSensorPitch, minZ, maxZ, thrdDimMinAcc, trnsvrsMinAcc, minThetaTrsvrsTrack
   (not used, or set to the same value by setExternalParameters of optics.nb, called above) and theTrackOrigin (not used) *)
pixelSize=3;
zBoxMin=985;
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
sizeTrnsvrsPriMir=650.;(*as Upgrade I*)
sizeTrnsvrsSecMir=940.;(*Upgrade I: 883. The photons hit the flat from 167 to 905 mm from its lower end*)
sizeTrnsvrsScreen=700.;(*Upgrade I: 821.5. The image is 550 mm long*)
(**)
(*=========================================================================*)
(* SIZE THIRD DIM *)
(*=========================================================================*)
sizeThrdDimPriMir=1500.;(*as Upgrade I*)
sizeThrdDimSecMir=1489.;(*as Upgrade I; the photons hit the flat within +/- 677 mm*)
sizeThrdDimScreen=1500.;(*as Upgrade I; the image is within +/- 643 mm*)
(**)
(*=========================================================================*)
(* TILT (Optica rotations, in degrees) *)
(*=========================================================================*)
tiltPriMirDegree=-0.01;(*axis at 0 degrees to the z axis (-0.01 for 0, as in the FTDR RICH2). Upgrade I: 180+170.3, the axis at 9.7 degrees*)
tiltSecMirDegree=31;(*normal at 31 degrees to the z axis, as in the FTDR RICH2. Upgrade I: 180+14.7*)
tiltScreenDegree=62.5;(*best focus of the 3D trace. Upgrade I: 57.8*)
(**)
tiltPriMir=tiltPriMirDegree Degree;
tiltSecMir=tiltSecMirDegree Degree;
tiltScreen=tiltScreenDegree Degree;
(**)
(*=========================================================================*)
(* ABSCISSA AND ORDINATE *)
(*=========================================================================*)
p2z=2145.001;(*as Upgrade I. Primary mirror: z of the far end of the mirror chord (zPriMirMax), input of calcSphericalPrimaryMirror*)
(*the chord is now at z = 2145, from x = 0 to 650; the vertex at {2159.4, 325}; the centre of curvature at {-1490.6, 325.6}*)
zSecMir=1238;(*secondary-mirror centre: the ends at {1480, 0} and {996, 806}*)
xSecMir=403;
zScreen=1485;(*photodetector-plane centre: the ends at {1175, 1457} and {1795, 1133}*)
xScreen=1295;
(**)
(*=========================================================================*)
(* RADII *)
(*=========================================================================*)
radiusPriMir=3650;(*as Upgrade I*)
radiusSecMir=0.0;
thetaMinPriMir=0.0;
(**)
thickSecMir=0;(*ok for rich, zero dielectric substrate*)(*it screams if thickness is in SphericalMirror*)
thickPriMir=0;(*ok for rich, zero dielectric substrate*)(*it screams if thickness is in SphericalMirror*)
(**)
(*=========================================================================*)
(* QUARTZ PLATE PARAMETERS (used only if useQuartzPlate) *)
(*=========================================================================*)
(*not used: useQuartzPlate==False*)
(**)
(*=========================================================================*)
(* PHOTODETECTOR DEPTH *)
(*=========================================================================*)
PDADepth=300;(* Rough Estimate // Graphics Only *)
(**)
(*=========================================================================*)
(* EXPERIMENTS (inactive): ellipsoidal/custom primary mirror // REMOVED *)
(*=========================================================================*)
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
(* 2026-12-28: BACK OF THE FLAT MIRROR. Optica follows the order of the list, so the photons went to the primary mirror even when they
   had to cross the flat, and the photon counts were too high (RICH1 35 %, RICH2 29 %, gun source). This absorbing plate, with the
   position, tilt and size of the flat, is the first component: it stops the photons that hit the back of the flat; those reflected by
   the primary mirror do not see it. The track does cross the flat: getTrackGeometry moves the plate away.
   Only for resonate == False. (No option of SphericalMirror makes one side absorbing in both PropagateSystem and TurboTrace.) *)
secMirrorBack=Move[Screen[{sizeTrnsvrsSecMir,sizeThrdDimSecMir},"SEC-MIR-BACK",Transmittance->0],{zSecMir,xSecMir},tiltSecMir/Degree];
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
secMirrorNumber=2;
terMirrorNumber=0;
focalSurfaceNumber=3;
boxNumber=4;
quartzPlateNumber=0;(*FIX 2026-11-07: no quartz plate in this optics (a stale value from a previous optics would point to another component)*)
priMirrorSurfNumber=0;
secMirrorSurfNumber=0;
quartzPlateSurfNumberFron=0;
quartzPlateSurfNumberBack=0;
focalSurfaceSurfNumber=0;
terMirrorSurfNumber=0;
(* !@#$% check/correct numbering above *)
(**)
(* redefine for resonate !@#$% to fix *)
onThePriMirror:={ComponentNumber->priMirrorNumber};
onTheSecMirror:={ComponentNumber->secMirrorNumber};
onTheTerMirror:={ComponentNumber->terMirrorNumber};
onTheQuartzPlateFron:={ComponentNumber->quartzPlateNumber};
onTheQuartzPlateBack:={ComponentNumber->quartzPlateNumber};
onTheFS:={ComponentNumber->focalSurfaceNumber};
onTheBox:={ComponentNumber->boxNumber};
(**)
myOptics:=
(*Resonate[ *)(* !@#$% NOT SURE WHETHER IT IS BETTER TO RESONATE THE WHOLE OR NOT... *)
{
(* component # 1 *)
Resonate[{priMirror},"PRI-MIR"]
,
(* component # 2 *)
Resonate[{secMirror},"SEC-MIR"]
(*,
(* component # 3 *)Resonate[{terMirror},"TER-MIR"]*)
,
(* component # 4 *)
Resonate[{thePDA(*,thePDAT*)},"PD"]
}
(*]*)
,
(*==================================================================================================*)
(* resonate == False: the same for every non-split optics, but here the back of the flat mirror is component 1 (2026-12-28) *)
priMirrorNumber=2;
secMirrorNumber=3;
quartzPlateNumber=If[useQuartzPlate,4,0];
focalSurfaceNumber=If[useQuartzPlate,5,4];
boxNumber=focalSurfaceNumber+1;
terMirrorNumber=0;
priMirrorSurfNumber=1;
secMirrorSurfNumber=1;
quartzPlateSurfNumberFron=If[useQuartzPlate,1,0];
quartzPlateSurfNumberBack=If[useQuartzPlate,2,0];
focalSurfaceSurfNumber=1;
terMirrorSurfNumber=0;
(**)
myOptics:=Join[{secMirrorBack,priMirror,secMirror},If[useQuartzPlate,{quartzPlate},{}],{thePDA}];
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
