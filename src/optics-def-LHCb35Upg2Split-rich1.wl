(* ::Package:: *)

(* ::Subsection::Initialization:: *)
(*(*(*(*(*(*(* SPLIT OPTICS for RICH = 1 *)*)*)*)*)*)*)


(* ::Input::Initialization:: *)
(* 2026-12-30: the names of the axes in this file. z...: along the beam. x..., ...Trnsvrs...: transverse, in the tilt plane; it is y of LHCb (vertical, up).
   y..., ...ThrdDim...: third dimension; it is -x of LHCb (horizontal). So these x and y are not the LHCb ones. See the table at the top of optics.wl *)
(**************************************************************************************************)

bigBanner[" loading optics : "<>ToString[whichOptics]<>"-"<>ToString[opticsType]<>" for RICH : "<>ToString[iRICH]];
doResetAllVariables[];
setExternalParameters[];
debugThisOptics=False;
fullBackMirror=True;
(**************************************************************************************************)(**************************************************************************************************)
checkNewCreatedSymbols[];
miniBanner["TO ADD CONSISTENTlY THE QUARTZ PLATE"];
(* 2026-12-22: the list is the one of myOptics for resonate == False, plus the box; TER-MIR and QUA-PLA taken out (not in this optics) *)
useQuartzPlate=False;(*no quartz plate in this optics yet; set here, so that the value of the optics loaded before is not kept*)
miniBanner["\n",
"  component 1  ==>>  ","SEC-MIR-BACK-L","\n",
"  component 2  ==>>  ","SEC-MIR-BACK-H","\n",
"  component 3  ==>>  ","PRI-MIR-L","\n",
"  component 4  ==>>  ","PRI-MIR-H","\n",
"  component 5  ==>>  ","SEC-MIR-L","\n",
"  component 6  ==>>  ","SEC-MIR-H","\n",
"  component 7  ==>>  ","PDA-L","\n",
"  component 8  ==>>  ","PDA-H","\n",
"  component 9  ==>>  ","BOX"
];


(* ::Input::Initialization:: *)
(**)
(*=========================================================================*)
(**)
(*=======================================================================*)
(*helpers consistent with tuple order {z,x,y}*)
(*=======================================================================*)
azL=0 Degree;
(*LOW in z-x plane*)
azH=0 Degree;(* 2026-12-22: HIGH in the z-x plane too, as in RICH2; it was 90 Degree (z-y plane), right only for the butterfly version: the x part of a PDA-H shift went into y, which is not used here *)
tiltVectorFromAzimuth[az_,tilt_]:=Normalize[{Cos[tilt],Sin[tilt] Cos[az],Sin[tilt] Sin[az]}];
shiftAlongTilt[{z_,x_,y_},d_,az_,tilt_]:=N[{z,x,y}+d*tiltVectorFromAzimuth[az,tilt]];





(*=======================================================================*)
(**)
(*=========================================================================*)
(* BOUNDARY AND ACCEPTANCE *)
(*=========================================================================*)
(**)
(*=========================================================================*)
(* SIZE TRNSVRS DIM *)
(*=========================================================================*)
(* 2027-01-02 (owner): WHERE THE BORDER BETWEEN L AND H IS. It is the far edge of PRI-MIR-L: PRI-MIR-H starts 25 mm before it, behind L.
   RULE: all the photons of the tracks in the acceptance of RICH2 must fall on PRI-MIR-L. In the vertical plane, where RICH1 is split (the tilt
   plane), the acceptance of RICH2 is 100 mrad; the 120 mrad are in the horizontal one. Radius of the ring: 55 mrad, that is about 51 mrad and
   some more for the single photon error.
   TAKE CARE, two different angles:
     155 mrad = 100 + 55   is the DIRECTION of the outermost photon, which starts from its emission point and not from the origin;
     130 mrad              is the POSITION of the edge of PRI-MIR-L seen from the origin: x 277 at z 2113.
   To compare them, follow the photon in mm:
     the track of 100 mrad crosses SEC-MIR-L at                      z 1096, x 110   (the light emitted before is lost on the back of the flat mirror)
     the photon emitted there goes 1017 mm in z at 155 mrad:                 x + 159
     it arrives on PRI-MIR-L at                                      z 2113, x 269   (127 mrad from the origin)
     edge of PRI-MIR-L                                               z 2113, x 277   (130 mrad from the origin)
   So the photon is 8 mm inside the edge: the rule is satisfied, up to tracks of about 103 mrad. Also a photon emitted at the entrance of the
   gas (z 985) would arrive on L, at x 275.
   If the flat mirror, the primary mirror or the gas entrance move, calculate these numbers again.
   NO SHADOWING OF THE PRIMARY MIRRORS (owner, 2027-01-02): the upper edge of L must be in front of the lower edge of H (in front: nearer to the
   origin, smaller z). Tracks and photons go outwards: those that pass just above the edge of L then find H behind it. With H in front, either H
   makes a shadow on L (if they overlap) or some light passes between the two and is lost (if they do not).
   Here it is so: the edge of L is at z 2113, and H at the same x is at z 2153, 41 mm behind (the thickness and the support of L must fit there).
   SPHERICAL MIRRORS AT LARGER z (owner, 2027-01-02), for a longer path of the track in the radiator. In the lines below the value before this change is
   in a comment after the new one: var=newVal(*oldVal*);
     PRI-MIR-L  90 mm farther, longer (265 -> 277 mm) to keep the border at 130 mrad;
     PRI-MIR-H  30 mm farther, same tilt: its farthest point is at z 2157, 88 mm before the end of the gas (2245), as in the 2022 and FTDR optics;
     SEC-MIR-L, SEC-MIR-H  turned by 2.5 deg, to separate better the light of L and H; both after the start of the gas (985);
     PDA-L, PDA-H  at the new focus. No photon crosses both planes: Optica would give the hit to the first one of the list, not to the nearest.
   The radii and tilts of the spherical mirrors are as before. EFFECT: useful path of the track of 100 mrad 1024 mm (was 919), of 200 mrad 1128 mm (1088);
   about 13 % more light on L and 6 % more on H; light lost near the border, tracks from 112 to 150 mrad, 4 to 12 % (was 10 to 22 %). Focusing errors: on L
   the same average, 0.05 mrad; on H the same average, 0.24 mrad, but larger near the border (track of 124 mrad: 0.29 mrad, was 0.22) and smaller at the large
   angles ({248, 298} mrad: 0.27, was 0.30).
   To check: the 88 mm behind PRI-MIR-H and the 41 mm between L and H, with the mechanics.
   SIZES, as since 2027-01-02 (aligned to split RICH2): PRI-MIR-H starts 25 mm before the end of L (overlapPriMirLH, below). The flat mirrors and the PDAs
   are as long as the light needs. Not longer: a longer inner side of SEC-MIR-H stops more L light than the H light it gains, and with a longer lower side
   of PDA-H, or upper side of PDA-L, some light crosses both planes. *)
sizeTrnsvrsPriMirL=277.(*265.*);
sizeTrnsvrsPriMirH=457.(*459.*);
(**)
sizeTrnsvrsSecMirL=405.(*400.*);
sizeTrnsvrsSecMirH=402.(*400.*);
(**)
(*sizeTrnsvrsTerMir=500;*)
(**)
sizeTrnsvrsScreenL=511.(*528.*);
sizeTrnsvrsScreenH=379.(*364.*);
sizeTrnsvrsScreenT=450.;
(**)
(*=========================================================================*)
(* SIZE THIRD DIM // MANY RELATIVIZED *)
(*=========================================================================*)
(**)
sizeThrdDimPriMir0=800.;(* according to aperture this is half-size by def. *)
sizeThrdDimPriMirL:=sizeThrdDimPriMir0;(* apertPriMirL: this is half-size by def. *)
sizeThrdDimPriMirH:=sizeThrdDimPriMir0;(* apertPriMirH: this is half-size by def. *)
(**)
sizeThrdDimSecMir0:=2*sizeThrdDimPriMir0(*need 2* due to different definitions of PriMir/SecMir*);
sizeThrdDimSecMirL:=sizeThrdDimSecMir0;
sizeThrdDimSecMirH:=sizeThrdDimSecMir0;
(**)
sizeThrdDimTerMir:=sizeThrdDimSecMir0;
(**)
sizeThrdDimScreen0=2000.;
sizeThrdDimScreenL:=sizeThrdDimScreen0;
sizeThrdDimScreenH:=sizeThrdDimScreen0;
sizeThrdDimScreenT:=sizeThrdDimScreen0;
(**)
(* 2026-12-22, clean-up (no result changes): taken out roll... (6), yPriMirL/H, ySecMirL/H, theTrackOrigin: not used;
   thetaMinPriMirL: only printed by the run summary, now "(not defined)" there as thetaMinPriMirH always was *)
(*=======================================================================*)
(*tilt*)
(*=======================================================================*)
tiltPriMirLDegree=0.;
tiltPriMirL:=tiltPriMirLDegree Degree; (* to radian *)
tiltPriMirHDegree=-7.0;
tiltPriMirH:=tiltPriMirHDegree Degree;(* to radian *)
(**)
tiltSecMirLDegree=23.5(*26.*);
tiltSecMirL:=tiltSecMirLDegree Degree;(* to radian *)
tiltSecMirHDegree=20.5(*23.*);
tiltSecMirH:=tiltSecMirHDegree Degree;(* to radian *)
(**)
tiltTerMirDegree=385.;
tiltTerMir:=tiltTerMirDegree Degree; (* to radian *)
(**)
tiltScreenL=47.5 Degree(*50. Degree*);
tiltScreenH=52.5 Degree(*58. Degree*);
(**)
tiltScreenTDegree=125.;
tiltScreenT:=tiltScreenTDegree Degree;
(**)


(*=========================================================================*)
(* ABSCISSA AND ORDINATE positions in physical axes,stored as z,x,y*)
(*=========================================================================*)
(**)
zPriMirL=2120.(*2030.*);
xPriMirL=0.;

zPriMirH=2130.(*2100.*);
xPriMirH=0.;
zSecMirL=1069.3(*1084.9*);
xSecMirL=172.(*166.1*);
zSecMirH=1057.4(*1060.*);
xSecMirH=672.1(*668.*);


(**)

zScreenL0=2123.6(*2115.9*);
xScreenL0=1299.(*1429.6*);
yScreenL0=0;
zScreenH0=1497.4(*1453.9*);
xScreenH0=1243.8(*1296.2*);
yScreenH0=0;

(**)

(*=========================================================================*)
(*optional top plane*)
(*=========================================================================*)
If[!ValueQ[zScreenT0],zScreenT0=2065];
If[!ValueQ[xScreenT0],xScreenT0=0];
If[!ValueQ[yScreenT0],yScreenT0=1500];
(* shift of each PDA along its own normal, in mm, from {zScreen0,xScreen0}: applied here, once.
   2026-12-22 (owner): back to 0, as on 2026-08-14; they were -20 and -1, applied but reported as 0 *)
theShiftOfThePDAL=0.;
theShiftOfThePDAH=0.;
If[!ValueQ[theShiftOfThePDAT],theShiftOfThePDAT=0];
{zScreenL,xScreenL,yScreenL}=shiftAlongTilt[{zScreenL0,xScreenL0,yScreenL0},theShiftOfThePDAL,azL,tiltScreenL];
{zScreenH,xScreenH,yScreenH}=shiftAlongTilt[{zScreenH0,xScreenH0,yScreenH0},theShiftOfThePDAH,azH,tiltScreenH];
{zScreenT,xScreenT,yScreenT}=shiftAlongTilt[{zScreenT0,xScreenT0,yScreenT0},theShiftOfThePDAT,azH,tiltScreenT];



(*=========================================================================*)
(*edges (needed here????*)
(*=========================================================================*)

edgeParaFSNear={0.,0.};
edgeParaFSAway={0.,0.};
(**)









(*=======================================================================*)
(*radii*)
(*=======================================================================*)

centerPriMirL={0.,0.};(*needed to define as a 2D pair*)
centerPriMirH={0.,0.};(*needed to define as a 2D pair*)
centerPriMirLRefl={0.,0.};(*needed to define as a 2D pair*)
centerPriMirHRefl={0.,0.};(*needed to define as a 2D pair*)
(**)
radiusSecMir=0.0;
radiusSecMirL:=radiusSecMir;
radiusSecMirH:=radiusSecMir;

deltaRadiusPriMirL=0;(*BETTER TO AVOID...*)
deltaRadiusPriMirH=0;(*BETTER TO AVOID...*)

radiusRefToday=3650.;
radiusPriMirL:=radiusRefToday*N[Sqrt[2.0]];
radiusPriMirH:=radiusRefToday;



(*=======================================================================*)
(*apertures*)
(*=======================================================================*)

delta2PriMirHTrnsvrs=0.;
delta2PriMirHThrdDim=10.;
sizeTrnsvrsPriMirH2:=sizeTrnsvrsPriMirH;
delta1PriMirHTrnsvrs:=2.*sizeTrnsvrsPriMirH2/3;
delta1PriMirHThrdDim:=2.*sizeThrdDimPriMirH/3;





(**)
(*=========================================================================*)
(*SHIFT THE PDA*)(* ??? WRONG IMPLEMENTATION: TO FIX*)
(*=========================================================================*)
(* 2026-12-22: nothing is shifted here any more. The PDA shift is set and applied once, above, by shiftAlongTilt (checked: it moves
   the PDA by d along its own normal, d > 0 towards larger z and x). The old lines (deleted on 2026-12-31) set the two shifts back to 0
   after they had been applied, so the run reported a shift of 0 whatever its value; shiftThePDAL/H did the same as shiftAlongTilt,
   were not used, and would have shifted the PDA a second time. *)
(**)
(*=========================================================================*)
(* TESTING CHANGES : temporary modifying values already defined above *)
(*=========================================================================*)

(**)
















(*=========================================================================*)
(* NO MORE CHANGES OF PARAMETERS AFTER HERE *)
(*=========================================================================*)
(*=========================================================================*)
(**)
{zc0L,xc0L,yc0L}:={-radiusPriMirL-deltaRadiusPriMirL,0.,0.};(* The base surface vertex passes by the origin; then it is moved by Move *)
{a1,b1,c1}={1.,1.,1.};
Print[Plot3D[ellipse3D[a1,b1,c1,radiusPriMirL,rt,r3,zc0L,xc0L,yc0L],
{rt,-bigBox/10.,+bigBox/10.},{r3,-bigBox/10.,+bigBox/10.},
AspectRatio->Automatic,Axes->True,AxesLabel->Automatic]
];
(**)
(*=========================================================================*)
(*=========================================================================*)
(*BE CAREFUL NOT TO HAVE DUPLICATE POINTS IN THE APERTURE!!!*)
(*OPTICA joins the first and last point of the aperture*)
apertPriMirL:={
{0.,-sizeThrdDimPriMirL},
{+sizeTrnsvrsPriMirL,-sizeThrdDimPriMirL},
{+sizeTrnsvrsPriMirL,+sizeThrdDimPriMirL},
{0.,+sizeThrdDimPriMirL}
};
If[Length@apertPriMirL!=Length@DeleteDuplicates@apertPriMirL,miniBanner["STOP"];killStop];
If[debugThisOptics==True
,
apertPriMirL:=1.*sizeTrnsvrsPriMirL
];
priMirrorL:=Move[
CustomMirror[Function[Evaluate[ellipse3D[a1,b1,c1,radiusPriMirL,#1,#2,zc0L,xc0L,yc0L]]],
apertPriMirL,
"PRI-MIR-L",
SurfaceRayIntersections->Symbol,
LabelPositions->{{0.,0.,0.}}],
{{zPriMirLVar,zPriMirL},
{xPriMirLVar,xPriMirL}},
{tiltPriMirLVar,tiltPriMirL/Degree}];
(**)
(*=========================================================================*)
(**)
{zc0H,xc0H,yc0H}:={-radiusPriMirH-deltaRadiusPriMirH,0.,0.};(* The base surface vertex passes by the origin; then it is moved by Move *)
{a2,b2,c2}={1.,1.,1.};
Print[Plot3D[ellipse3D[a2,b2,c2,radiusPriMirH,rt,r3,zc0H,xc0H,yc0H],
{rt,-bigBox/10.,+bigBox/10.},{r3,-bigBox/10.,+bigBox/10.},AspectRatio->Automatic,Axes->True,AxesLabel->Automatic]];
(**)
(* 2027-01-02: PRI-MIR-H starts overlapPriMirLH before the end of PRI-MIR-L (in x), behind it, as in split RICH2; the explanation is in
   optics-def-LHCb35Upg2Split-rich2.wl. startPriMirH: local transverse coordinate of PRI-MIR-H where it starts, about 252.8 mm (x 252 mm).
   To set the start by hand, replace the FindRoot line with startPriMirH = <value in mm>; *)
priMirPointZX[zVert_,xVert_,tilt_,rad_,rtLoc_]:=Module[{sag=rad-Sqrt[rad^2-rtLoc^2]},
{zVert-sag*Cos[tilt]-rtLoc*Sin[tilt],xVert-sag*Sin[tilt]+rtLoc*Cos[tilt]}];
overlapPriMirLH=25.;(* mm in x; the sag of H at the ends of the mirror takes about 11 mm of it *)
xEndPriMirL=priMirPointZX[zPriMirL,xPriMirL,tiltPriMirL,radiusPriMirL,sizeTrnsvrsPriMirL][[2]];
startPriMirH=rtH/.FindRoot[priMirPointZX[zPriMirH,xPriMirH,tiltPriMirH,radiusPriMirH,rtH][[2]]==xEndPriMirL-overlapPriMirLH,{rtH,sizeTrnsvrsPriMirL}];
Print["PRI-MIR-L ends at x ",xEndPriMirL," mm; PRI-MIR-H starts ",overlapPriMirLH," mm before, behind it; H local start ",startPriMirH," mm, end ",startPriMirH+sizeTrnsvrsPriMirH," mm"];
(**)
(*BE CAREFUL NOT TO HAVE DUPLICATE POINTS IN THE APERTURE!!!*)
(*OPTICA joins the first and last point of the aperture*)
If[fullBackMirror==True,
apertPriMirH:={(* 2027-01-02: from startPriMirH, was from 0. *)
{startPriMirH,-sizeThrdDimPriMirH},
{startPriMirH+sizeTrnsvrsPriMirH,-sizeThrdDimPriMirH},
{startPriMirH+sizeTrnsvrsPriMirH,+sizeThrdDimPriMirH},
{startPriMirH,+sizeThrdDimPriMirH}
},
(*xPriMirH=0*)
apertPriMirH:={
{-sizeTrnsvrsPriMirH2+delta1PriMirHTrnsvrs-delta2PriMirHTrnsvrs,+delta2PriMirHThrdDim},
{-sizeTrnsvrsPriMirH2+delta1PriMirHTrnsvrs,+sizeThrdDimPriMirH-delta1PriMirHThrdDim},
{-sizeTrnsvrsPriMirH2,+sizeThrdDimPriMirH-delta1PriMirHThrdDim},
{-sizeTrnsvrsPriMirH2,+sizeThrdDimPriMirH},
{+sizeTrnsvrsPriMirH2,+sizeThrdDimPriMirH},
{+sizeTrnsvrsPriMirH2,-sizeThrdDimPriMirH},
{-sizeTrnsvrsPriMirH2,-sizeThrdDimPriMirH},
{-sizeTrnsvrsPriMirH2,-sizeThrdDimPriMirH+delta1PriMirHThrdDim},
{-sizeTrnsvrsPriMirH2+delta1PriMirHTrnsvrs,-sizeThrdDimPriMirH+delta1PriMirHThrdDim},
{-sizeTrnsvrsPriMirH2+delta1PriMirHTrnsvrs-delta2PriMirHTrnsvrs,-delta2PriMirHThrdDim}
}
];
If[Length@apertPriMirH!=Length@DeleteDuplicates@apertPriMirH,miniBanner["STOP"];killStop];
If[debugThisOptics==True
,
apertPriMirH:=1.*sizeTrnsvrsPriMirH
];
priMirrorH:=Move[
CustomMirror[Function[Evaluate[ellipse3D[a2,b2,c2,radiusPriMirH,#1,#2,zc0H,xc0H,yc0H]]],
apertPriMirH,
"PRI-MIR-H",
SurfaceRayIntersections->Symbol,
LabelPositions->{{0.,0.,0.}}],
{{zPriMirHVar,zPriMirH},
{xPriMirHVar,xPriMirH}},
{tiltPriMirHVar,tiltPriMirH/Degree}
];
(**)
miniBanner[" superimposed drawings of the apertures"];
Print@Graphics[
{{Pink,Thick,Dashed,Line[swapTheXYCoords/@apertPriMirL]},{Blue,Thick,Dashed,Line[swapTheXYCoords/@apertPriMirH]}},
Axes->None];
(**)
(*=========================================================================*)
apertSecMirL:={sizeTrnsvrsSecMirL,sizeThrdDimSecMirL};
secMirrorL:=Move[
SphericalMirror[{radiusSecMirLVar,radiusSecMirL},
apertSecMirL,
"SEC-MIR-L",
(*Transmittance->0.5,Reflectance->0.5,*)(*how it works?*)
FlatSubstrate->False,
FrontSurface->True],
{{zSecMirLVar,zSecMirL},
{xSecMirLVar,xSecMirL}},
{tiltSecMirLVar,tiltSecMirL/Degree}
];
(**)
(*=========================================================================*)
apertSecMirH:={sizeTrnsvrsSecMirH,sizeThrdDimSecMirH};
secMirrorH:=Move[
SphericalMirror[{radiusSecMirHVar,radiusSecMirH},
apertSecMirH,
"SEC-MIR-H",
FlatSubstrate->False,
FrontSurface->True],
{{zSecMirHVar,zSecMirH},
{xSecMirHVar,xSecMirH}},
{tiltSecMirHVar,tiltSecMirH/Degree}
];
(* 2026-12-29: BACKS OF THE FLAT MIRRORS, as in the FTDR optics (owner's request). Optica follows the order of the list, so the photons
   went to the primary mirrors even when they had to cross a flat mirror. These two absorbing plates, with the position, tilt and size of
   the flat mirrors, are the first components: they stop the photons that hit the back of a flat; those reflected by a primary mirror do not
   see them. The tracks and the helper rays do cross the flats: opticsWithoutMirrorBack (optics.wl) moves the plates away. Not in myOpticsL
   and myOpticsH (one half alone: optimization, paraxial matrix). Only for resonate == False. *)
secMirrorBackL:=Move[Screen[{sizeTrnsvrsSecMirL,sizeThrdDimSecMirL},"SEC-MIR-BACK-L",Transmittance->0],{zSecMirL,xSecMirL},tiltSecMirL/Degree];
secMirrorBackH:=Move[Screen[{sizeTrnsvrsSecMirH,sizeThrdDimSecMirH},"SEC-MIR-BACK-H",Transmittance->0],{zSecMirH,xSecMirH},tiltSecMirH/Degree];
(**)
(*=========================================================================*)
(* 2026-12-22: terMirror (TER-MIR) and thePDAT (PDA-T, the optional top plane) are options, not in myOptics. To switch one on:
   put it in myOptics with its component number and give the values not set here: sizeTrnsvrsTerMir, zTerMir, xTerMir for
   terMirror (thePDAT has all of them) *)
terMirror:=Move[
SphericalMirror[{radiusTerMirVar,0.},
{sizeTrnsvrsTerMir,sizeThrdDimTerMir},
"TER-MIR",
FlatSubstrate->False,
FrontSurface->True],
{{zTerMirVar,zTerMir},
{xTerMirVar,xTerMir}},
{tiltTerMirVar,tiltTerMir/Degree}];
(**)
(*=========================================================================*)
apertScreenL:={sizeTrnsvrsScreenL, sizeThrdDimScreenL};
thePDAL:=Move[
Screen[apertScreenL,
"PDA-L",
Transmittance->0.,
GraphicDesign->Wire
],{
{zScreenLVar,zScreenL},
{xScreenLVar,xScreenL}
},
{tiltScreenLVar,tiltScreenL/Degree}];
(**)
(*=========================================================================*)
apertScreenH:={sizeTrnsvrsScreenH, sizeThrdDimScreenH};
thePDAH:=Move[
Screen[apertScreenH,
"PDA-H",
Transmittance->0.,
GraphicDesign->Wire
],{
{zScreenHVar,zScreenH},
{xScreenHVar,xScreenH}
},
{tiltScreenHVar,tiltScreenH/Degree}];
(**)
(*=========================================================================*)
thePDAT:=Move[
Screen[{sizeTrnsvrsScreenT,sizeThrdDimScreenT},
"PDA-T",
Transmittance->0.,
GraphicDesign->Wire
],
{{zScreenTVar,zScreenT},
{xScreenTVar,xScreenT}},
{tiltScreenTVar,tiltScreenT/Degree}];
(**)
(*Print[" delta paraxial focal distance two mirrors  = ",(radiusPriMirL-radiusPriMirH)/2];*)
(**)
(*=========================================================================*)
(**)
printD@resonate;
(*???ELSEWHERE*)
(*=========================================================================*)
If[resonate==True
(*=========================================================================*)
,
(*==================================================================================================*)
(* resonate == True *)
priMirrorNumber=1;
secMirrorNumber=2;
terMirrorNumber=0;
focalSurfaceNumber=3;
boxNumber=4;
quartzPlateNumber=0;(*2026-12-22: no quartz plate in this optics*)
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
Resonate[{priMirrorL,priMirrorH},"PRI-MIR"]
,
(* component # 2 *)
Resonate[{secMirrorL,secMirrorH},"SEC-MIR"]
(*,
(* component # 3 *)Resonate[{terMirror},"TER-MIR"]*)
,
(* component # 4 *)
Resonate[{thePDAL,thePDAH(*,thePDAT*)},"PD"]
}
(*]*)
,
(*==================================================================================================*)
(* resonate == False *)
(*???ELSEWHERE*)
priMirrorNumber=3;(*2026-12-29: 1 and 2 are the backs of the flat mirrors. These numbers are for L; H is the next one (optics.nb, SPLIT optics > INIT)*)
secMirrorNumber=5;
terMirrorNumber=0;
focalSurfaceNumber=7;
boxNumber=9;
quartzPlateNumber=0;(*2026-12-22: no quartz plate in this optics*)
priMirrorSurfNumber=1;
secMirrorSurfNumber=1;
quartzPlateSurfNumberFron=0;
quartzPlateSurfNumberBack=0;
focalSurfaceSurfNumber=1;
terMirrorSurfNumber=0;
(* !@#$% check/correct numbering above *)
(**)
myOptics:={secMirrorBackL,secMirrorBackH,priMirrorL,priMirrorH,secMirrorL,secMirrorH,thePDAL,thePDAH};
myOpticsL:={priMirrorL,secMirrorL,thePDAL};
myOpticsH:={priMirrorH,secMirrorH,thePDAH};
];
(**)
(*=========================================================================*)
(*=========================================================================*)
(**)
centerPriMirL=doCalcSphereCenter[zc0L,xc0L,zPriMirL,xPriMirL,tiltPriMirL];
(**)
(*zSecMir,xSecMir,zSecMirMin,xSecMirMin,zSecMirMax,xSecMirMax*)
ecnfL=doCalcPlaneSidewiseCoords[zSecMirL,xSecMirL,tiltSecMirL,sizeTrnsvrsSecMirL,sizeThrdDimSecMirL];
zSecMirLMin=ecnfL[[1]][[1]][[1]];
xSecMirLMin=ecnfL[[1]][[1]][[2]];
zSecMirLMax=ecnfL[[1]][[3]][[1]];
xSecMirLMax=ecnfL[[1]][[3]][[2]];
(**)
calcFS[centerPriMirL[[1]],centerPriMirL[[2]],radiusPriMirL,Abs[\[Pi]-tiltPriMirL]];
(**)
dirVectToReflectOnSecMirL=dirVect[zSecMirLMin-zSecMirLMax,xSecMirLMin-xSecMirLMax];
(**)
(*edgeParaFSNear==???*)
(*edgeParaFSAway==???*)
(**)
reflect0[centerPriMirL[[1]],centerPriMirL[[2]],dirVectToReflectOnSecMirL,zSecMirL,xSecMirL];
centerPriMirLRefl[[1]]=reflectedPoint[[1]];(*bad to fix add as a return[] from reflect0*)
centerPriMirLRefl[[2]]=reflectedPoint[[2]];(*bad to fix add as a return[] from reflect0*)
centerPriMirReflL=centerPriMirLRefl;(*2026-12-22: the same point with the name read by the run summary of optics.nb*)
(**)
doCalcPlaneSidewiseCoords[zScreenL,xScreenL,tiltScreenL,sizeTrnsvrsScreenL,sizeThrdDimScreenL];
(**)
centerPriMirH=doCalcSphereCenter[zc0H,xc0H,zPriMirH,xPriMirH,tiltPriMirH];
(**)
(*zSecMir,xSecMir,zSecMirMin,xSecMirMin,zSecMirMax,xSecMirMax*)
ecnfH=doCalcPlaneSidewiseCoords[zSecMirH,xSecMirH,tiltSecMirH,sizeTrnsvrsSecMirH,sizeThrdDimSecMirH];
zSecMirHMin=ecnfH[[1]][[1]][[1]];
xSecMirHMin=ecnfH[[1]][[1]][[2]];
zSecMirHMax=ecnfH[[1]][[3]][[1]];
xSecMirHMax=ecnfH[[1]][[3]][[2]];
(**)
calcFS[centerPriMirH[[1]],centerPriMirH[[2]],radiusPriMirH,Abs[\[Pi]-tiltPriMirH]];
(**)
dirVectToReflectOnSecMirH=dirVect[zSecMirHMin-zSecMirHMax,xSecMirHMin-xSecMirHMax];
(**)
(*edgeParaFSNear==???*)
(*edgeParaFSAway==???*)
(**)
reflect0[centerPriMirH[[1]],centerPriMirH[[2]],dirVectToReflectOnSecMirH,zSecMirH,xSecMirH];
centerPriMirHRefl[[1]]=reflectedPoint[[1]];(*bad to fix add as a return[] from reflect0*)
centerPriMirHRefl[[2]]=reflectedPoint[[2]];(*bad to fix add as a return[] from reflect0*)
centerPriMirReflH=centerPriMirHRefl;(*2026-12-22: the same point with the name read by the run summary of optics.nb*)
(**)
doCalcPlaneSidewiseCoords[zScreenH,xScreenH,tiltScreenH,sizeTrnsvrsScreenH,sizeThrdDimScreenH];
(**)
(**)
(**)

checkNewCreatedSymbols[];

