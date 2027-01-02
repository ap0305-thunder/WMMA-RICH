(* ::Package:: *)

(* ::Subsection::Initialization:: *)
(*(*(*(*(*(*(*(* SPLIT OPTICS for RICH=2 *)*)*)*)*)*)*)*)


(* ::Input::Initialization:: *)
(* 2026-12-30: the names of the axes in this file. z...: along the beam. x..., ...Trnsvrs...: transverse, in the tilt plane; it is x of LHCb (horizontal).
   y..., ...ThrdDim...: third dimension; it is y of LHCb (vertical, up). So these x and y are not the LHCb ones. See the table at the top of optics.wl *)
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
(**)
(*=======================================================================*)
(*helpers consistent with tuple order {z,x,y}*)
(*=======================================================================*)
azL=0 Degree;
(*LOW and HIGH remain in the z-x plane in this 2D definition*)
azH=0 Degree;
tiltVectorFromAzimuth[az_,tilt_]:=Normalize[{Cos[tilt],Sin[tilt] Cos[az],Sin[tilt] Sin[az]}];
shiftAlongTilt[{z_,x_,y_},d_,az_,tilt_]:=N[{z,x,y}+d*tiltVectorFromAzimuth[az,tilt]];
(**)
(*=========================================================================*)
(* SIZE TRNSVRS DIM *)
(*=========================================================================*)
(* 2027-01-02 (owner): THE BORDER BETWEEN L AND H AT 1/3 OF THE ACCEPTANCE: 40 mrad of the 120 mrad of the horizontal plane, where RICH2 is split
   (the tilt plane). It is the angle of the straight track from the origin that arrives on the far edge of PRI-MIR-L: x 462 at z 11527. It was 23 mrad.
   The rule of RICH1 for the border is another one: see optics-def-LHCb35Upg2Split-rich1.wl.
   NO SHADOWING OF THE PRIMARY MIRRORS (owner, 2027-01-02): the upper edge of L must be in front of the lower edge of H (in front: nearer to the
   origin, smaller z). Tracks and photons go outwards: those that pass just above the edge of L then find H behind it. With H in front, either H
   makes a shadow on L (if they overlap) or some light passes between the two and is lost (if they do not).
   Here L is in front of H: by 23 mm at y 0, by 7 mm at y 1150 (the top of the acceptance). Before, H was 56 mm in front of L.
   These values go together, all marked 2027-01-02:
     PRI-MIR-L  longer, 462 (was 265), and 80 mm nearer to the origin;
     PRI-MIR-H  starts 25 mm before the end of L, behind it (overlapPriMirLH, below): H is curved and tilted, and with less the two edges would
                leave a gap far from y 0. Length 1063 (was 1240): its far end stays at x 1496, z 11702;
     SEC-MIR-L  not changed: it is large enough for the new L light;
     SEC-MIR-H  185 mm less on the beam side, where no light arrives any more; its beam-side edge is now at 117 mrad (was 99);
     PDA-L      60 mm more on the upper side, for the L light of 25 to 40 mrad, and 250 mm further along its normal: the focus of L;
     PDA-H      65 mm less on the lower side, where no light arrives any more.
   Tilts and radii of the mirrors and tilts of the planes are the same as before; the surface of PRI-MIR-H and the planes of SEC-MIR-H and PDA-H too. *)
sizeTrnsvrsPriMirL=462.;(* 2027-01-02: was 265 *)
(* 2026-12-22 (owner): H half extended to the whole acceptance (120 mrad). Before, no light above ~81 mrad: PRI-MIR-H was too short
   (to x 978) and so was SEC-MIR-H, which lost light already from ~55 mrad; the two must grow together, a longer PRI-MIR-H alone
   changes nothing. The changes of 2026-12-22 below go together: PRI-MIR-H, SEC-MIR-H, PDA-H, PDA-L (sizes, positions, tilt of PDA-H);
   tilts and radii of the mirrors as before. Checked in Optica: all the light of the 32, 62 and 92 mrad gun tracks on PDA-H.
   Still to optimize: docs/TODO.md, item 28 *)
sizeTrnsvrsPriMirH=1063.;(* 2027-01-02: was 1240; 2026-12-22: was 700 *)
(**)
sizeTrnsvrsSecMirL=500.;
sizeTrnsvrsSecMirH=1085.;(* 2027-01-02: was 1270; 2026-12-22: was 600; 2026-12-20: was 400 *)
(**)
(*sizeTrnsvrsTerMir=500;*)
(**)
sizeTrnsvrsScreenL=520.;(* 2027-01-02: was 460; it does not stop H light, because the H light starts higher now *)(* 2026-12-22: was 520; its upper edge stopped H light on its way to PDA-H; the lower edge is where it was *)(* 2026-12-20: back to 520; 800 was temporary (to see nothing lost between the two screens), but at 800 PDA-L stops H light about 160 mm before it reaches PDA-H *)
sizeTrnsvrsScreenH=615.;(* 2027-01-02: was 680; 2026-12-22: was 900 *)
(*sizeTrnsvrsScreenT=430.;*)
(**)
(*=========================================================================*)
(* SIZE THIRD DIM // MANY RELATIVIZED *)
(*=========================================================================*)
(**)
sizeThrdDimPriMir0=1250.;(* according to aperture this is half-size by def. *)(* 2026-12-22 (owner): it was 2000, a mix-up between half and full length: primaries and secondaries were 4000 mm long, now 2500 mm, as the primaries of RICH2 Upgrade I and FTDR. At 2000 mm the tracks above about 85 mrad in the third dimension missed the primaries (acceptance 100 mrad) *)
sizeThrdDimPriMirL:=sizeThrdDimPriMir0;(* apertPriMirL: this is half-size by def. *)
sizeThrdDimPriMirH:=sizeThrdDimPriMir0;(* apertPriMirH: this is half-size by def. *)
(**)
sizeThrdDimSecMir0:=2*sizeThrdDimPriMir0;(*need the 2* due to different definitions of PriMir/SecMir*)
sizeThrdDimSecMirL:=sizeThrdDimSecMir0;
sizeThrdDimSecMirH:=sizeThrdDimSecMir0;
(**)
sizeThrdDimTerMir:=sizeThrdDimSecMir0;
(**)
sizeThrdDimScreen0=1600.;
sizeThrdDimScreenL:=sizeThrdDimScreen0;
sizeThrdDimScreenH:=sizeThrdDimScreen0;
sizeThrdDimScreenT:=sizeThrdDimScreen0;
(**)
(* 2026-12-22, clean-up (no result changes): taken out roll... (6), yPriMirL/H, ySecMirL/H, theTrackOrigin: not used;
   thetaMinPriMirL: only printed by the run summary, now "(not defined)" there as thetaMinPriMirH always was *)
(**)
(*=======================================================================*)
(*tilt*)
(*=======================================================================*)
tiltPriMirLDegree=-1.;
tiltPriMirL:=tiltPriMirLDegree Degree; (* to radian *)
tiltPriMirHDegree=-15.;
tiltPriMirH:=tiltPriMirHDegree Degree;
(**)
tiltSecMirLDegree=30.;
tiltSecMirL:=tiltSecMirLDegree Degree;(* to radian *)
tiltSecMirHDegree=18.;
tiltSecMirH:=tiltSecMirHDegree Degree;(* to radian *)
(**)
tiltTerMirDegree=385.;
tiltTerMir:=tiltTerMirDegree Degree; (* to radian *)
(**)
tiltScreenL=60. Degree;
tiltScreenH=46.6 Degree;(* 2026-12-22: was 56; best focus over 25-120 mrad *)
(**)
tiltScreenTDegree=125.;
tiltScreenT:=tiltScreenTDegree Degree;
(**)
(*=========================================================================*)
(* ABSCISSA AND ORDINATE *)
(*positions in physical axes,stored as z,x,y*)
(*=========================================================================*)
(**)
zPriMirL=11529.;(* 2027-01-02: was 11609; L in front of H *)
xPriMirL=0.;
zPriMirH=11440.;(* 2026-12-22: was 11559; moved so that the longer mirror stays inside the gas box (its far end at z 11702) *)
xPriMirH=0.;
zSecMirL=9730.;
xSecMirL=300.;
(* 2026-12-22: SEC-MIR-H for all the H light to 120 mrad, upstream end at z 9582, just inside the gas box. It was at {9827.25, 1362.24}, 600 wide
   (2026-12-20), and at {9750, 1600}, 400 wide, before.
   2027-01-02: moved along its own plane and 185 mm shorter: same plane, same upstream end. Its beam-side edge is at z 9917, x 1167, 117 mrad
   (was 99): the tracks between 99 and 117 mrad do not cross it any more, so their useful path starts at the gas entrance, about 500 mm longer.
   Of the light of the tracks that pass just under this edge (115 to 117 mrad) a part, up to 10 %, is stopped by its back *)
zSecMirH=9749.3;(* 2027-01-02: was 9778; 2026-12-22: was 9827.25 *)
xSecMirH=1682.9;(* 2027-01-02: was 1595; 2026-12-22: was 1362.24 *)
(**)
zScreenL0=11465.;(* 2027-01-02: was 11366; new size, and 250 mm further along its normal, at the focus of L (it was about 150 mm before the focus,
   and L moved by 80 mm). 2026-12-22: was 11340 *)
xScreenL0=3317.;(* 2027-01-02: was 3085; 2026-12-22: was 3100 *)
yScreenL0=0.;
zScreenH0=10949.6;(* 2027-01-02: was 10973; moved along its own plane with the new size, the upper edge is where it was. 2026-12-22: was 10820 *)
xScreenH0=3600.6;(* 2027-01-02: was 3578; 2026-12-22: was 3610 *)
yScreenH0=0.;
(**)
(*=========================================================================*)
(*screen positions*)
(*=========================================================================*)
theShiftOfThePDAL=0.;
theShiftOfThePDAH=0.;
{zScreenL,xScreenL,yScreenL}=shiftAlongTilt[{zScreenL0,xScreenL0,yScreenL0},theShiftOfThePDAL,azL,tiltScreenL];
{zScreenH,xScreenH,yScreenH}=shiftAlongTilt[{zScreenH0,xScreenH0,yScreenH0},theShiftOfThePDAH,azH,tiltScreenH];
(**)
(*Preserve an externally supplied top-plane position when one exists.*)
If[!ValueQ[zScreenT0]&&ValueQ[zScreenT],zScreenT0=zScreenT];
If[!ValueQ[xScreenT0]&&ValueQ[xScreenT],xScreenT0=xScreenT];
If[!ValueQ[yScreenT0],yScreenT0=0.];
If[!ValueQ[theShiftOfThePDAT],theShiftOfThePDAT=0.];
If[ValueQ[zScreenT0]&&ValueQ[xScreenT0],{zScreenT,xScreenT,yScreenT}=shiftAlongTilt[{zScreenT0,xScreenT0,yScreenT0},theShiftOfThePDAT,azH,tiltScreenT]];
(**)
(*=========================================================================*)
(*edges (needed here????*)
(*=========================================================================*)
edgeParaFSNear={0.,0.};
edgeParaFSAway={0.,0.};
(**)
(*=========================================================================*)
(*radii*)
(*=========================================================================*)
centerPriMirL={0.,0.};(*needed to define as a 2D pair*)
centerPriMirH={0.,0.};(*needed to define as a 2D pair*)
centerPriMirLRefl={0.,0.};(*needed to define as a 2D pair*)
centerPriMirHRefl={0.,0.};(*needed to define as a 2D pair*)
(**)
radiusSecMir=0.;
radiusSecMirL:=radiusSecMir;
radiusSecMirH:=radiusSecMir;
radiusRefToday=8600.;
deltaRadiusPriMirL=0.;(*BETTER TO AVOID...*)
deltaRadiusPriMirH=0.;(*BETTER TO AVOID...*)
radiusPriMirL:=radiusRefToday*N[Sqrt[1.5]];
radiusPriMirH:=radiusRefToday;
(**)
(*=========================================================================*)
(* APERTURES *)
(*=========================================================================*)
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
(*sizeThrdDimPriMirL=1500/3;*)
(*sizeTrnsvrsPriMir=325;*)
(*sizeTrnsvrsPriMirL:=sizeTrnsvrsPriMir;*)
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
(* 2026-12-20: PRI-MIR-H starts in x where PRI-MIR-L ends (split RICH2 check D2); since 2027-01-02, overlapPriMirLH before it, behind L.
   Before, both primaries started at x = 0, so they overlapped for x < 265 mm; Optica gives a ray to the first listed
   component it meets, not to the nearest one, and the L light was lost on H.
   startPriMirH: local transverse coordinate of PRI-MIR-H whose global x is the x of the far end of PRI-MIR-L
   (local sizeTrnsvrsPriMirL) minus overlapPriMirLH; about 449.4 mm (x 437 mm) with the values above (2027-01-02). It follows L and H when they move.
   H keeps its transverse size: from startPriMirH to startPriMirH+sizeTrnsvrsPriMirH (x 437 to 1496 mm; 2027-01-02, was from 265).
   priMirPointZX: global {z, x} of the point of a spherical primary at local transverse coordinate rtLoc (y = 0);
   vertex {zVert, xVert}, tilt, radius rad; as Move places it: the local point {-sag, rtLoc} rotated by the tilt.
   To set the start by hand, replace the FindRoot line with startPriMirH = <value in mm>; *)
priMirPointZX[zVert_,xVert_,tilt_,rad_,rtLoc_]:=Module[{sag=rad-Sqrt[rad^2-rtLoc^2]},
{zVert-sag*Cos[tilt]-rtLoc*Sin[tilt],xVert-sag*Sin[tilt]+rtLoc*Cos[tilt]}];
overlapPriMirLH=25.;(* 2027-01-02: PRI-MIR-H starts this much (mm, in x) before the end of PRI-MIR-L; no gap between the two up to y 1150 *)
xEndPriMirL=priMirPointZX[zPriMirL,xPriMirL,tiltPriMirL,radiusPriMirL,sizeTrnsvrsPriMirL][[2]];
startPriMirH=rtH/.FindRoot[priMirPointZX[zPriMirH,xPriMirH,tiltPriMirH,radiusPriMirH,rtH][[2]]==xEndPriMirL-overlapPriMirLH,{rtH,sizeTrnsvrsPriMirL}];
Print["PRI-MIR-L ends at x ",xEndPriMirL," mm; PRI-MIR-H starts ",overlapPriMirLH," mm before, behind it; H local start ",startPriMirH," mm, end ",startPriMirH+sizeTrnsvrsPriMirH," mm"];
(**)
(*BE CAREFUL NOT TO HAVE DUPLICATE POINTS IN THE APERTURE!!!*)
(*OPTICA joins the first and last point of the aperture*)
If[fullBackMirror==True,
apertPriMirH:={(* 2026-12-20: from startPriMirH, was from 0. *)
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
   terMirror, and sizeTrnsvrsScreenT, zScreenT0, xScreenT0 for thePDAT *)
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
