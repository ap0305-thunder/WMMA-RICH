(* ::Package:: *)

(* ===== RICH managed source =====
   Name: geometricalOptics
   Role: interactive-top-level
   Context: geometricalOptics`
   Version symbol: geometricalOptics`Private`versionTAG
*)
geometricalOptics`Private`versionTAG = "v.16-01-2025";

(* Derived textually from validation/native-sources/geometricalOptics-native.wl,
   produced by Wolfram Save As. Only the geometricalOptics Title section is
   selected; Wolfram expressions are neither parsed nor reserialized. Legacy
   notebook-cleanup calls are suppressed during managed project loading. *)

(* ::Title::Initialization:: *)
(*---... geometricalOptics*)


(* ::Subtitle::Initialization:: *)
(*>>> INIT PACKAGE*)


(* ::Input::Initialization:: *)
BeginPackage["geometricalOptics`",{"rich`","base`","statDataAnal`"}]
(**)
Print[" loading geometricalOptics "]



(* ::Subsubtitle::Initialization::Closed:: *)
(*GENERAL DEFINITIONS FOR THIS NOTEBOOK*)


(* ::Section::Initialization::Closed:: *)
(*definitions*)


(* ::Input::Initialization:: *)
(* Temporary assumptions for the init part vector analysis *)
(* 2026-12-26: the assumptions found here are put back at the end of the package. Before, the temporary ones stayed after the load *)
geometricalOptics`Private`assumptionsBefore=$Assumptions;
$Assumptions={(a|b|c|\[Alpha]|\[Alpha]1|\[Alpha]2|\[Nu]|p0|x0|xp|rc|p1|p2|n|u|n0)\[Element]Vectors[3,Reals],(k|t|t1|t2)\[Element]Reals};


(* ::Section::Initialization::Closed:: *)
(*formulas*)


(* ::Input::Initialization:: *)
TensorExpand[(b\[Cross]c) . a,Assumptions->a\[Element]Vectors[3,Reals]]
(a\[Cross]b) . c//TensorExpand
a\[Cross](b\[Cross]c)//TensorExpand
(a\[Cross]b)\[Cross]c==-c\[Cross](a\[Cross]b)==-a(b . c)+b(a . c)//TensorExpand
a\[Cross](b\[Cross](c\[Cross]d))==b(a . (c\[Cross]d))-(a . b)c\[Cross]d//TensorExpand
ap=b\[Cross]c/a . b\[Cross]c;bp=c\[Cross]a/a . b\[Cross]c;cp=a\[Cross]b/a . b\[Cross]c;
Outer[Dot,{a,b,c},{ap,bp,cp}]//TensorExpand
TensorExpand[(p1\[Cross]p2) . (p1\[Cross]p2)]
assumptions=Element[#,Vectors[2,Reals]]&/@{a,b};
Reduce@TensorReduce[(a+b) . (a+b)==(a-b) . (a-b),Assumptions->assumptions]
ClearAll[pV1,pV2,pV3,qV1,m]
pV1/:pV1 . pV1:=m^2;
pV2/:pV1 . pV2:=0;
TensorExpand[2(pV1 . qV1)(pV3 . pV2)+(pV1 . pV2)^2+3(pV1 . pV1)^2,Assumptions->(pV1|pV2|pV3|qV1)\[Element]Vectors[d]]
TensorExpand[Dot[a,k(b)],Assumptions->k\[Element]Reals]
TensorExpand[Dot[a,(y . u)b],Assumptions->k\[Element]Reals]
TensorExpand[Dot[a,perpComp[a,n]]]/.n->UnitVector[3,2]


(* ::Input::Initialization:: *)
(**************************************************************************************************)
(**)
(**************************************************************************************************)
ClearAll[normalVector,fn];
fn[x_,y_,z_]:=(10r^2-r*x^2-5y^2-4z^2)
(* 2026-12-24: corrected. The surface is fn[x,y,z]==0: its normal is the gradient of fn, divided by its length. Before, func, that has
   three variables, was called with two, and the result contained derivatives that were not calculated *)
normalVector[fn_,x1_,y1_,z1_]:=Module[{nv,func,x,y,z},
func[x_,y_,z_]=fn[x,y,z];
nv={D[func[x,y,z],x],D[func[x,y,z],y],D[func[x,y,z],z]}/.{x->x1,y->y1,z->z1};
nv=nv/Sqrt[nv . nv];
Return[Assuming[r>0,Simplify@nv]]
]
normalVector[fn,110,0,6]/.r->10//FullSimplify//N


(* ::Input::Initialization:: *)
(**************************************************************************************************)
(**)
(**************************************************************************************************)
Clear[module];
module[x_]:=Sqrt[Dot[x,x]];
(**)
Clear[paraComp];
paraComp[\[Alpha]_,\[Nu]_]:=Module[{result,assumptions},
assumptions=(\[Alpha]|\[Nu])\[Element]Vectors[3,Reals];
If[assumptions!=True,Return["ERROR"]];
result=Simplify[TensorReduce[\[Nu] (\[Alpha] . \[Nu])/(\[Nu] . \[Nu])],assumptions];
Return[result]
];
(**)
Clear[perpComp];
perpComp[\[Alpha]_,\[Nu]_]:=Module[{result,assumptions},
assumptions=(\[Alpha]|\[Nu])\[Element]Vectors[3,Reals];
If[assumptions!=True,Return["ERROR"]];
result=Simplify[TensorReduce[(\[Nu]\[Cross](\[Alpha]\[Cross]\[Nu]))/(\[Nu] . \[Nu])],assumptions];
Return[result]
];
(**)
(* 2026-12-29: reflect[\[Alpha],\[Nu]] moved to base.wl, where it is one function with the reflect of optics.wl; as before, \[Nu] must be a unit vector *)
(**)
Clear[refract];
refract[\[Alpha]_,\[Nu]_,k_]:=Module[{\[Alpha]1,sinT},
(* k:= n2/n1 *)
(*sinT=Sqrt@Dot[perpComp[\[Alpha],\[Nu]],perpComp[\[Alpha],\[Nu]]];*)
sinT=module[perpComp[\[Alpha],\[Nu]]];
(*Print[sinT];*)
\[Alpha]1=(perpComp[\[Alpha],\[Nu]]/k)+\[Nu]*Sqrt[1-(sinT/k)^2]*Dot[\[Alpha],\[Nu]]/Abs[Dot[\[Alpha],\[Nu]]];
Return[\[Alpha]1]
];
refract[\[Alpha],+\[Nu],k]-refract[\[Alpha],-\[Nu],k]//TensorExpand
(**)


(* ::Input::Initialization:: *)
(**)
(* 2026-12-29: t is local. It was the public t: with a value for t in the kernel nothing was expanded, and a t in expr was expanded and set to 1 *)
taylorSeries[expr_,vars_,start_,order_Integer]:=Module[{t},Normal[Series[expr/. Thread[vars->t*(vars-start)+start],{t,0,order}]]/. t->1]
(**)
Normal[Series[f[(x-x0) t+x0,(y-y0) t+y0],{t,0,2}]]/. t->1
(**)
ser=Series[f[x,y],{x,x0,2},{y,y0,2}];
Normal[ser]/.Derivative[m__][f][args__]/;Plus[m]>2:>0
(**)
multiTaylor[f_,{vars_?VectorQ,pt_?VectorQ,n_Integer?NonNegative}]:=Sum[Nest[(vars-pt) . #&,(D[f,{vars,var}]/. Thread[vars->pt]),var]/var!,{var,0,n},Method->"Procedural"]
multiTaylor[f[x,y],{{x,y},{0,0},2}]
f[0,0]+y*Derivative[0,1][f][0,0]+x*Derivative[1,0][f][0,0]+(y*(y*Derivative[0,2][f][0,0]+x*Derivative[1,1][f][0,0])+x*(y*Derivative[1,1][f][0,0]+x*Derivative[2,0][f][0,0]))/2


(* ::Input::Initialization:: *)
(**************************************************************************************************)
(**)
(**************************************************************************************************)
cosAngleLineLine[u_,\[Nu]_]:=
FullSimplify[Cos[VectorAngle[u,\[Nu]]],(u|\[Nu])\[Element]Vectors[3,Reals]&&$Assumptions];
cosAngleLinePlane[u_,\[Nu]_]:=
FullSimplify[Dot[u,perpComp[u,\[Nu]]]/(Norm[u]*Norm[perpComp[u,\[Nu]]]),(u|\[Nu])\[Element]Vectors[3,Reals]&&$Assumptions];
cosAnglePlanePlane[\[Nu]a1_,\[Nu]a2_,\[Nu]b1_,\[Nu]b2_]:=
FullSimplify[Dot[\[Nu]a1\[Cross]\[Nu]a2,\[Nu]b1\[Cross]\[Nu]b2]/(Norm[\[Nu]a1\[Cross]\[Nu]a2]*Norm[\[Nu]b1\[Cross]\[Nu]b2]),(\[Nu]a1|\[Nu]a2|\[Nu]b1|\[Nu]b2)\[Element]Vectors[3,Reals]&&$Assumptions];


(* ::Input::Initialization:: *)
TensorExpand[Dot[perpComp[u,n],perpComp[u,n]],Assumptions->(u|n)\[Element]Vectors[d]]
TensorExpand[Dot[paraComp[u,n],paraComp[u,n]],Assumptions->(u|n)\[Element]Vectors[d]]
TensorReduce[Dot[paraComp[u,n],perpComp[u,n]],Assumptions->(u|n)\[Element]Vectors[d]]
TensorReduce[u-paraComp[u,n]-perpComp[u,n],Assumptions->(u|n)\[Element]Vectors[d]]


(* ::Input::Initialization:: *)
(* Beware: geodetic circles!!! *)
(* Spherical trigonometry // 3 common-origin unit vectors in space <==> angle between vectors is NOT the same as angle between planes containing vectors *)
(* Plane trigonometry// 3 common-origin unit vectors in plane <==> angle between vectors is ALL the story *)
rule={a . b->Cos[\[Gamma]],b . c->Cos[\[Alpha]],a . c->Cos[\[Beta]],a . a->1,b . b->1,c . c->1};
eq=FullSimplify[Cos[A]-TensorExpand[(a\[Cross]b) . (a\[Cross]c) /(Sqrt[(a\[Cross]b) . (a\[Cross]b)]Sqrt[(a\[Cross]c) . (a\[Cross]c)])]//.rule,Assumptions->{Sin[\[Beta]]>=0, Sin[\[Gamma]]>=0}]
Solve[eq==0,Cos[\[Alpha]]]//Expand


(* ::Input::Initialization:: *)
solSecDeg[a_,b_,c_]:=Module[{s, sol,sol1,sol2},
sol=Solve[a s^2+b s + c == 0,s,Reals];
Simplify[sol,Assumptions->{(a|b|c)\[Element]Reals,a!=0}];
sol1=s/.sol[[1]];
sol2=s/.sol[[2]];
Return[Normal[{sol1,sol2}]]
];
solSecDeg[a,b,c]


(* ::Input::Initialization:: *)
grids[min_,max_,step_:1]:=Table[If[EvenQ[i],{i,Red},{i,Blue}],{i,Ceiling[min],Floor[max],step}];
Graphics[{Circle[{0,0},30]},Frame->True,GridLines->grids]


(* ::Input::Initialization:: *)
(* 2026-12-29: swap[v], for one pair, moved to base.wl, where it is one function with the swap for a list of pairs *)


(* ::Input::Initialization:: *)
1/2 (-(-2 rc . u+2 u . p0)+Sqrt[(-2 rc . u+2 u . p0)^2- 4 (p0 . p0-2 rc . p0+rc . rc-r^2)])//FullSimplify
Dot[u,rc-p0]+Sqrt[  (rc . u-u . p0)^2     -(rc-p0)^2   +r^2  ]
-p0 . p0+2 rc . p0-rc . rc+(rc . u-u . p0)^2//TensorExpand//FullSimplify
solSecDeg[1,(-2 rc . u+2 u . p0),p0 . p0-2 rc . p0+rc . rc]


(* ::Input::Initialization:: *)
TensorReduce[cosAngleLinePlane[u,n],Assumptions->(u|n)\[Element]Vectors[d,Reals]]


(* ::Input::Initialization:: *)
EulerMatrix[{\[Alpha],\[Beta],\[Gamma]}]/.{Cos[x_]:>Subscript[c, x],Sin[x_]:>Subscript[s, x]}//MatrixForm
(* the 3D rotation matrix formed by rotating by \[Alpha] around the initial z axis, then by \[Beta] around the initial y axis, and then by \[Gamma] around the initial x axis *)
RollPitchYawMatrix[{\[Alpha],\[Beta],\[Gamma]}]/.{Cos[x_]:>Subscript[c, x],Sin[x_]:>Subscript[s, x]}//MatrixForm
tra=TranslationTransform[{x0,y0,z0}]
rot=RotationTransform[\[Theta], {{1,1, 1},{1,-2,1}}]


(* ::Input::Initialization:: *)
(* Rodrigues // unused so far *)
rotMat=TransformationMatrix[rot][[1;;3,1;;3]]
MatrixForm[rotMat]
Tr[rotMat]//FullSimplify
ArcCos[(Tr[rotMat]-1)/2]


(* ::Input::Initialization::"Tags"-><|"NoVariables" -> <|"Module" -> <||>|>|>:: *)
(*(*Block[{sol,x,x0,u,t,n,n0},*)
x[t_]:=x0+t*u;
sol=Solve[TensorExpand[Dot[n,(x[t]-n0)]]==0,{t},Reals];
thePoint:=TensorExpand[x[t]/.sol[[1]]];
theTime:=t/.sol[[1]];
Print[" { theTime , thePoint } = {",theTime,",{",thePoint,"}}"]
Clear[sol];
(*];*)
intersectLineToPlane[n_,n0_,x0_,u_]:=Module[{},Return[{(n.n0-n.x0)/n.u,x0+(u n.n0)/n.u-(u n.x0)/n.u}]];
intersectLineToPlane[n,n0,x0,u]
*)
(*Block[{sol,x,start,velo,t,norm,pnt0},*)
Clear[x,pnt0,norm,velo,start,intersectLineToPlane];
$Assumptions={(start|velo|norm|pnt0)\[Element]Vectors[3,Reals],(k|t|t1|t2)\[Element]Reals};
x[w_]:=start+w*velo;
sol=Solve[TensorExpand[Dot[norm,(x[w]-pnt0)]]==0,w,Reals];
thePoint:=TensorExpand[x[w]/.sol[[1]]];
theTime:=w/.sol[[1]];
Print[" { theTime , thePoint } = {",theTime,",{",thePoint,"}}"];
(*intersectLineToPlane[norm_,pnt0_,start_,velo_]:=Module[{},Return[{(norm.pnt0-norm.start)/norm.velo,start+(velo norm.pnt0)/norm.velo-(velo norm.start)/norm.velo}]];*)
intersectLineToPlane[norm_,pnt0_,start_,velo_]:={(norm . pnt0-norm . start)/norm . velo,start+(velo norm . pnt0)/norm . velo-(velo norm . start)/norm . velo}
(*];*)
intersectLineToPlane[norm,pnt0,start,velo]


(* ::Input::Initialization:: *)
blob[x_]:=Rationalize@Chop@FullSimplify[x,$Assumptions];


(* ::Input::Initialization:: *)
(* always check signs during use... *)
calcVectImpaPar[pole_,strt_,dir_]:=Cross[(strt-pole),dir]/Norm[dir];(* like angular momentum *)
(* calcVectImpaPar[{0,0,0},{1,0,0},{0,1,0}] = {0,0,1} *)
(* 2026-12-24: divided by Norm[dir] and no longer by Norm[dir]^2: calcVectImpaPar is already divided by Norm[dir] once.
   Before, it was right only for a direction of length 1 (half the value for a length of 2), and distancePointToLine below too *)
calcPeriCentPnt[pole_,strt_,dir_]:=Cross[dir,calcVectImpaPar[pole,strt,dir]]/Norm[dir]; (* To the axis/track from the point pole; regardless particle verse *)
(* Simplify[ calcPeriCentPnt[{0,0,0},{1,0,0},Normalize[{0,k,0}]] ,Assumptions->k>0] *)


(* ::Input::Initialization:: *)
distancePointToLine[xp_,x0_,n_]:=Norm[calcPeriCentPnt[xp,x0,n]]


(* ::Input::Initialization:: *)
(* 2026-12-24: where a photon hits a plane, after one reflection on a spherical mirror: the vector formula of
   geometricalOptics.nb, section "elab results", written as a function (step 2 of docs/archive/GEOMETRICAL_OPTICS_REVIEW.md).
   The origin of the coordinates is the centre of curvature of the mirror.
     strt     {x,y,z} of a point of the photon path before the mirror, for example the emission point
     dir      direction of the photon, of any length
     rMirr    radius of curvature of the mirror
     norm     normal to the plane, of any length
     hPlane   the plane is norm . {x,y,z} == hPlane; if pnt is a point of the plane: hPlane = norm . pnt
   It returns {x,y,z} of the hit. Example, the screen at z=f of the notebook: hitAfterMirror[strt,dir,r,{0,0,1},f]
   How the formula is found (u: unit direction; |strt|<rMirr, the photon starts inside the sphere):
     halfChord: half of the chord that the photon line cuts in the sphere; the mirror point is
                strt+(halfChord-strt . u)*u, and there the scalar product of the mirror point and u is halfChord;
     reflected direction: u-2*halfChord*(mirror point)/rMirr^2; its scalar product with norm is -sss/rMirr^2;
     the hit is the point of the reflected line that is on the plane.
   zzz and sss are ZZZ and SSS of the notebook.
   It uses no angles, so it works also for a photon parallel to the z axis. The formula result of the notebook needs the
   angles theta and phi of the photon, and toChrRule, which calculates them, gives 1/0 there.
   Not checked here: if the mirror and the screen are large enough to be hit; if the plane is before or behind the
   mirror point. If the reflected photon is parallel to the plane, sss is 0 and there is no hit (1/0). *)
Clear[hitAfterMirror];
hitAfterMirror[strt_,dir_,rMirr_,norm_,hPlane_]:=Module[{u,halfChord,zzz,sss},
u=dir/Sqrt[dir . dir];
halfChord=Sqrt[rMirr^2-strt . strt+(strt . u)^2];
zzz=rMirr^2-2*strt . strt+2*(strt . u)*(strt . u-halfChord);
sss=2*halfChord*(norm . strt)+zzz*(norm . u);
Return[((2*hPlane*halfChord-rMirr^2*(norm . u))*strt+(rMirr^2*(norm . strt)+hPlane*zzz)*u)/sss]
];

(* 2026-12-24: the paraxial matrix (docs/optics/optics.pdf, section 5) as formulas, for the same optics as hitAfterMirror: one reflection on
   a spherical mirror, then a flat screen. They are the first and second derivatives of hitAfterMirror around a central ray.
   Same arguments: strt and dir are now the start and the direction of the central ray. Use numbers, not symbols.
   The central ray:
     ci, si   cosine and sine of the angle of incidence
     ll, dd   path from the start to the mirror, and from the mirror to the screen
   Two directions perpendicular to the ray: 1 in the plane of incidence, on the side of the normal of the mirror (towards the
   centre of curvature); 2 across it. frameIn, frameOut: these two directions before and after the mirror.
   For a small sideways displacement x and a small change of direction a (tangents), both along frameIn:
     position at the screen  = A . x + B . a      (in the plane perpendicular to the central ray, along frameOut)
     direction at the screen = C . x + D . a
   A, B, C, D are diagonal, with the powers p: 2/(rMirr*ci) for 1 and 2*ci/rMirr for 2:
     A = 1-dd*p,  B = ll+dd-ll*dd*p,  C = -p,  D = 1-ll*p
   Second order: the position on the screen gets also x . dA . a + a . dB . a/2 (the hit is on the real, tilted screen, seen along
   the central ray); so, around a photon with the direction a, A becomes A + dA . a and B becomes B + dB . a.
     dA[[k,j,l]]: second derivative of the position k by the displacement j and the direction l;
     dB[[k,j,l]]: second derivative of the position k by the directions j and l.
   They have the factor si, and a part from the tilt of the screen; tilt: tangents of the tilt in the two directions.
   The names and the signs are those of paraxialMatrix and paraxialSecondOrder (paraxialMatrixOptics.wl), so the result can be
   given to paraxialFocus and paraxialErrorMrad; the frames are different: there direction 1 is in the plane x-y of Optica.
   Not included: the second order displacement x displacement. Flat mirror and quartz window: see mirrorImage and
   matrixAfterMirrorWindow below. *)
Clear[matrixAfterMirror];
matrixAfterMirror[strt_,dir_,rMirr_,norm_,hPlane_]:=Module[{u,halfChord,ci,si,ll,dd,mirr,refl,perp,e1,e2,f1,p,aa,bb,cc,dg,kk,tt,dA,dB},
(* the central ray, as in hitAfterMirror *)
u=dir/Sqrt[dir . dir];
halfChord=Sqrt[rMirr^2-strt . strt+(strt . u)^2];
ll=halfChord-strt . u;
mirr=strt+ll*u;
refl=u-2*halfChord*mirr/rMirr^2;
dd=(hPlane-norm . mirr)/(norm . refl);
perp=Cross[mirr,u];
ci=halfChord/rMirr;
si=Sqrt[perp . perp]/rMirr;
(* the two directions; at normal incidence there is no plane of incidence: any two directions are good *)
If[si<10^-9,perp=Cross[u,If[Abs[u[[1]]]<0.9,{1,0,0},{0,1,0}]]];
e2=perp/Sqrt[perp . perp];
e1=Cross[e2,u];
f1=e1-2*(mirr . e1)*mirr/rMirr^2;
(* first order: the two elements of the diagonal of A, B, C, D *)
p={2/(rMirr*ci),2*ci/rMirr};
aa=1-dd*p;
bb=ll+dd-ll*dd*p;
cc=-p;
dg=1-ll*p;
(* second order, screen perpendicular to the central ray *)
kk=2*si/rMirr^2;
dA=ConstantArray[0,{2,2,2}];
dB=ConstantArray[0,{2,2,2}];
dA[[1,1,1]]=kk*(ll*dd+(ll-dd)*rMirr*ci)/ci^3;
dA[[1,2,2]]=kk*(ll*dd*(1+2*ci^2)-(ll+dd)*rMirr*ci)/ci;
dA[[2,1,2]]=-kk*(ll*dd-(ll-dd)*rMirr*ci)/ci;
dA[[2,2,1]]=-kk*(ll*dd-(ll+dd)*rMirr*ci)/ci;
dB[[1,1,1]]=kk*ll*(ll*dd+(ll-2*dd)*rMirr*ci)/ci^3;
dB[[1,2,2]]=kk*ll*(ll*dd*(1+2*ci^2)-(ll+2*dd)*rMirr*ci)/ci;
dB[[2,1,2]]=dB[[2,2,1]]=kk*ll^2*(rMirr*ci-dd)/ci;
(* tilted screen: the ray stops tt . position before (or after), so its position changes by -(tt . position)*direction *)
tt={norm . f1,norm . e2}/(norm . refl);
Do[
If[k==l,dA[[k,j,l]]=dA[[k,j,l]]-tt[[j]]*aa[[j]]*dg[[k]];dB[[k,j,l]]=dB[[k,j,l]]-tt[[j]]*bb[[j]]*dg[[k]]];
If[k==j,dA[[k,j,l]]=dA[[k,j,l]]-cc[[k]]*tt[[l]]*bb[[l]];dB[[k,j,l]]=dB[[k,j,l]]-dg[[k]]*tt[[l]]*bb[[l]]],
{k,2},{j,2},{l,2}];
Return[<|"A"->DiagonalMatrix[aa],"B"->DiagonalMatrix[bb],"C"->DiagonalMatrix[cc],"D"->DiagonalMatrix[dg],"dA"->dA,"dB"->dB,
"incidence"->ArcCos[ci],"pathToMirror"->ll,"pathToScreen"->dd,"tilt"->tt,"mirror"->mirr,"hit"->mirr+dd*refl,
"dirIn"->u,"direction"->refl,"normal"->norm/Sqrt[norm . norm]*Sign[norm . refl],"frameIn"->{e1,e2},"frameOut"->{f1,e2}|>]
];

(* 2026-12-24: the flat mirror. The mirror image of a point in the plane through cenFlat with the normal normFlat.
   With one flat mirror after the spherical one, the hit on the real screen is found with the image of the screen (the virtual screen),
   as if the flat mirror were not there; the image of that hit is the real one. For a direction or a normal: cenFlat={0,0,0}. *)
Clear[mirrorImage];
mirrorImage[pnt_,cenFlat_,normFlat_]:=pnt-2*(normFlat . (pnt-cenFlat))/(normFlat . normFlat)*normFlat;


(* 2026-12-24: the quartz window: a flat plate in front of the screen, with the gas on both sides. In the functions below
     plate     {normal to the window, thickness (mm), index of the window divided by the index of the gas}
   With a flat mirror: the normal of the image of the window, as for the screen.
   The photon leaves the window parallel to itself. windowShift: its shift, along the window, for the direction dir. It does not
   depend on the position of the window. (With cosW=dir . normal: inside the window the photon goes sideways by thick*tang/Sqrt[n^2-1+cosW^2],
   without the window by thick*tang/cosW; tang: the part of dir along the window.) *)
Clear[windowShift];
windowShift[dir_,plate_]:=Module[{u,normWin,thick,nRel,cosW,tang},
u=dir/Sqrt[dir . dir];
{normWin,thick,nRel}=plate;
normWin=normWin/Sqrt[normWin . normWin];
cosW=u . normWin;
If[cosW<0,normWin=-normWin;cosW=-cosW];
tang=u-cosW*normWin;
Return[thick*(1/Sqrt[nRel^2-1+cosW^2]-1/cosW)*tang]
];


(* 2026-12-24: hitAfterMirror with the window: exact. plate=None: no window *)
Clear[hitAfterMirrorWindow];
hitAfterMirrorWindow[strt_,dir_,rMirr_,norm_,hPlane_,plate_]:=Module[{hit,u,halfChord,mirr,refl,shift},
hit=hitAfterMirror[strt,dir,rMirr,norm,hPlane];
If[plate===None,Return[hit]];
(* the direction of the reflected photon, as in hitAfterMirror *)
u=dir/Sqrt[dir . dir];
halfChord=Sqrt[rMirr^2-strt . strt+(strt . u)^2];
mirr=strt+(halfChord-strt . u)*u;
refl=u-2*halfChord*mirr/rMirr^2;
shift=windowShift[refl,plate];
(* back on the screen along the photon, if the window is not parallel to the screen *)
Return[hit+shift-(norm . shift)/(norm . refl)*refl]
];


(* 2026-12-24: matrixAfterMirror with the window, first order. The window adds ww . (direction at the screen) to the position: A becomes
   A + ww . C, B becomes B + ww . D; C and D do not change. ww is minus a length: for a photon perpendicular to the window, thick*(1/nRel-1),
   that is, the foci move farther by thick*(1-1/nRel).
   The second order (dA, dB) with the window is not calculated: they are taken out of the result, if there is a window. *)
Clear[matrixAfterMirrorWindow];
matrixAfterMirrorWindow[strt_,dir_,rMirr_,norm_,hPlane_,plate_]:=Module[{mat,refl,normWin,thick,nRel,cosW,tt,shiftFac,shiftFacDer,ww,shift},
mat=matrixAfterMirror[strt,dir,rMirr,norm,hPlane];
If[plate===None,Return[mat]];
refl=mat["direction"];
{normWin,thick,nRel}=plate;
normWin=normWin/Sqrt[normWin . normWin];
cosW=refl . normWin;
If[cosW<0,normWin=-normWin;cosW=-cosW];
tt=mat["frameOut"] . normWin;
(* the shift is shiftFac*(refl-cosW*normWin); shiftFacDer: derivative of shiftFac by cosW *)
shiftFac=thick*(1/Sqrt[nRel^2-1+cosW^2]-1/cosW);
shiftFacDer=thick*(1/cosW^2-cosW/(nRel^2-1+cosW^2)^(3/2));
shift=windowShift[refl,plate];
(* the last term: the path of the central ray changes, if the window is not parallel to the screen *)
ww=shiftFac*IdentityMatrix[2]-(shiftFac+cosW*shiftFacDer)*Outer[Times,tt,tt]-(norm . shift)/(norm . refl)*IdentityMatrix[2];
mat["A"]=mat["A"]+ww . mat["C"];
mat["B"]=mat["B"]+ww . mat["D"];
mat["hit"]=mat["hit"]+shift-(norm . shift)/(norm . refl)*refl;
Return[KeyDrop[mat,{"dA","dB"}]]
];

(* 2026-12-24: the emission-point error on thetaC (mrad) of one track, by exact tracing with hitAfterMirror.
     strt      the middle of the emission points of the track; the origin is the centre of curvature of the mirror
     trkDir    direction of the track, of any length
     chrAngle  Cherenkov angle (rad)
     emisLen   length of the track with emission (mm), uniform, half before and half after strt
     rMirr, norm, hPlane   the mirror and the screen, as in hitAfterMirror
     plate     the quartz window, as in windowShift; it can be left out: no window. The reconstruction knows the window
   As in calcFocusingError: the photon is emitted at any point of the track, but reconstructed as if from the middle point. For each
   azimuth of the photon around the track: the hit of the photon from its real emission point; then the direction that gives the same
   hit from the middle point; its angle with the track minus chrAngle is the error. RMS over the emission points, then mean over
   the azimuths.
   The direction is found in 3 steps, starting from the true one: the distance from the wanted hit, divided by the matrix B, is the
   correction to the direction.
   The RMS over the emission points: 3 points of Gauss (exact if the error is a polynomial up to the 2nd order in the position). *)
Clear[emissionPointError];
emissionPointError[strt_,trkDir_,chrAngle_,emisLen_,rMirr_,norm_,hPlane_,plate_:None]:=Module[
{u,mat,invB,frIn,frOut,hit0,position,emisPnt,emisWgt,nAzim=24,dirTrue,dirRec,wanted,errs,allErrs},
u=trkDir/Sqrt[trkDir . trkDir];
mat=matrixAfterMirrorWindow[strt,u,rMirr,norm,hPlane,plate];
invB=Inverse[mat["B"]];
frIn=mat["frameIn"];
frOut=mat["frameOut"];
hit0=mat["hit"];
(* position on the screen of the photon from the point pnt, with the direction dirXY (tangents along frIn) from the track *)
position[pnt_,dirXY_]:=frOut . (hitAfterMirrorWindow[pnt,u+dirXY . frIn,rMirr,norm,hPlane,plate]-hit0);
emisPnt=emisLen/2*{-Sqrt[0.6],0.,Sqrt[0.6]};
emisWgt={5.,8.,5.}/18;
allErrs=Table[
dirTrue=Tan[chrAngle]*{Cos[azim],Sin[azim]};
errs=Table[
wanted=position[strt+emis*u,dirTrue];
dirRec=dirTrue;
Do[dirRec=dirRec+invB . (wanted-position[strt,dirRec]),{3}];
ArcTan[Sqrt[dirRec . dirRec]]-chrAngle,
{emis,emisPnt}];
Sqrt[emisWgt . errs^2],
{azim,N[2*Pi*Range[0,nAzim-1]/nAzim]}];
Return[1000*Mean[allErrs]]
];


(* 2026-12-24: the flat screen that is best for many tracks together (docs/optics/optics.pdf, section 5.6):
   the smallest quadratic mean of the emissionPointError of the tracks, all with the same weight. The mirror is fixed.
     tracks    list of {strt,trkDir}, as in emissionPointError
     chrAngle, emisLen, rMirr   as above
     norm      normal to the present screen
     pntCen    centre of the present screen
     axis      the screen turns around this axis, that passes through its centre; None: no tilt, the screen only moves
     plate     the quartz window in front of the present screen, as in windowShift; it can be left out: no window. It moves and turns with
               the screen
   The screen moves along its present normal norm. With norm towards the mirror, a negative move is away from the mirror.
   It returns the move (mm), the tilt (rad, positive as in RotationMatrix[tilt,axis]), the errors of the tracks and their quadratic
   mean (mrad), now and with the best screen, and the best screen: its normal and hPlane, to be used in hitAfterMirror.
   A few seconds for 5 tracks. Not checked here: the size of the mirror and of the screen; the light can reach the tilted screen
   at a large angle. *)
Clear[bestScreen];
bestScreen[tracks_,chrAngle_,emisLen_,rMirr_,norm_,pntCen_,axis_,plate_:None]:=Module[
{unitNorm,turned,screen,errors,quadMean,toMinimize,mv,tl,sol,mvBest,tlBest,errNow,errBest},
unitNorm=N[norm/Sqrt[norm . norm]];
(* the screen moved by m and turned by t: {normal, hPlane, window} *)
turned[vec_,t_]:=If[axis===None,vec,RotationMatrix[t,axis] . vec];
screen[m_,t_]:=Module[{n=turned[unitNorm,t]},
{n,n . (pntCen+m*unitNorm),If[plate===None,None,{turned[plate[[1]],t],plate[[2]],plate[[3]]}]}];
errors[m_,t_]:=Module[{scr=screen[m,t]},Map[emissionPointError[#[[1]],#[[2]],chrAngle,emisLen,rMirr,scr[[1]],scr[[2]],scr[[3]]]&,N[tracks]]];
quadMean[list_]:=Sqrt[Mean[list^2]];
(* ?NumericQ: FindMinimum must give only numbers to the tracing *)
toMinimize[m_?NumericQ,t_?NumericQ]:=quadMean[errors[m,t]];
(* two starting values for each variable: a search without derivatives *)
sol=If[axis===None,
FindMinimum[toMinimize[mv,0.],{mv,0.,-20.},AccuracyGoal->4,PrecisionGoal->4],
FindMinimum[toMinimize[mv,tl],{mv,0.,-20.},{tl,0.,0.05},AccuracyGoal->4,PrecisionGoal->4]];
mvBest=mv/.sol[[2]];
tlBest=If[axis===None,0.,tl/.sol[[2]]];
errNow=errors[0.,0.];
errBest=errors[mvBest,tlBest];
Return[<|"move"->mvBest,"tilt"->tlBest,"errorsNow"->errNow,"errorsBest"->errBest,"meanNow"->quadMean[errNow],"meanBest"->quadMean[errBest],
"norm"->screen[mvBest,tlBest][[1]],"hPlane"->screen[mvBest,tlBest][[2]]|>]
];


(* 2026-12-26: the geometry of a RICH, read from the reference runs of optics.nb (owner's request): the table "Geometry" of the files
   tests/reference/optics/LHCb-<rich>_<optics>_Ale.wxf (the same numbers are in the --run-summary.txt files, to be read by eye).
     rich      "RICH1" or "RICH2"
     optics    "LHCb22Upg1", "LHCb35Upg2FTDR" or "LHCb35Upg2Split"
     side      only for the split optics, that have two spherical mirrors, flat mirrors and screens: "L" or "H"
   It returns, in the frame used by the functions above (origin in the centre of curvature of the spherical mirror, turned so that the
   focal plane is z=hPlane; x is across the plane of the two mirrors, y in this plane):
     "rMirr"          radius of curvature of the spherical mirror (mm)
     "hPlane"         focal plane: the image of the screen in the flat mirror, z=hPlane (mm)
     "screenCentre"   centre of the screen on it, {x,y,hPlane}
     "trkStart"       interaction point, where the tracks start
     "turn"           the rotation from the LHCb axes {x,y,z}, y in the plane of the two mirrors: vertical in RICH1, horizontal in RICH2
     "zEntrance"      z of the entrance of the track in the gas: zFrstEmission of optics.nb (LHCb frame, from the interaction point)
   The test environment does not have the folder tests: there the files are read from the project folder next to it.
   A geometry is read once and kept: run SETUP again after a change of the files. *)
geometricalOptics`Private`runsFolder=FileNameJoin[{StringReplace[ParentDirectory[DirectoryName[$InputFileName]],"-test-environment"~~EndOfString->""],"tests","reference","optics"}];
Clear[geometryFromRun];
geometryFromRun[rich_,optics_]:=geometryFromRun[rich,optics,""];
geometryFromRun[rich_,optics_,side_]:=Module[{runFile,runGeo,val,ry,mirrCen,flatCen,flatNorm,imageCen,imageNorm,turn},
runFile=FileNameJoin[{geometricalOptics`Private`runsFolder,"LHCb-"<>rich<>"_"<>optics<>"_Ale.wxf"}];
If[!FileExistsQ[runFile],Print[" ERROR in geometryFromRun: there is no file ",runFile];Return[$Failed]];
runGeo=Import[runFile]["Geometry"];
(* the value of a variable of optics.nb; the split optics have two of each, with L or H at the end of the name *)
val[name_]:=runGeo[name<>side];
If[!NumericQ[val["radiusPriMir"]],Print[" ERROR in geometryFromRun: ",optics,": the side must be \"L\" or \"H\" for the split optics, nothing for the others"];Return[$Failed]];
(* the files have {z,y} of the points and the angle of the normals from the z axis *)
ry[zy_]:={0.,zy[[2]],zy[[1]]};
mirrCen=ry[val["centerPriMir"]];
flatCen=ry[{val["zSecMir"],val["xSecMir"]}];
flatNorm=ry[{Cos[val["tiltSecMir"]],Sin[val["tiltSecMir"]]}];
(* the image of the screen in the flat mirror: its centre from the centre of curvature, and its normal, pointing away from there *)
imageCen=mirrorImage[ry[{val["zScreen"],val["xScreen"]}],flatCen,flatNorm]-mirrCen;
imageNorm=mirrorImage[ry[{Cos[val["tiltScreen"]],Sin[val["tiltScreen"]]}],{0,0,0},flatNorm];
If[imageNorm . imageCen<0,imageNorm=-imageNorm];
turn={{1.,0.,0.},{0.,imageNorm[[3]],-imageNorm[[2]]},{0.,imageNorm[[2]],imageNorm[[3]]}};
Return[geometryFromRun[rich,optics,side]=<|"rMirr"->N[val["radiusPriMir"]],"hPlane"->imageNorm . imageCen,"screenCentre"->turn . imageCen,
"trkStart"->turn . (-mirrCen),"turn"->turn,"zEntrance"->N[runGeo["zFrstEmission"]]|>]
];


(* 2026-12-26: a track in the gas, in the frame of geometryFromRun: the common part of the functions below. track, geometry: as in hitsExactParaxialGeometricalOptics.
   It returns {entrance of the track in the gas, its direction, length of its path from there to the spherical mirror} *)
Clear[trackInGas];
trackInGas[track_,geometry_]:=Module[{geo,vert,horiz,trkDir,entrance},
geo=geometryFromRun@@geometry;
{vert,horiz}=track;
trkDir={Cos[vert]*Sin[horiz],Sin[vert],Cos[vert]*Cos[horiz]};
If[geometry[[1]]=="RICH2",trkDir=trkDir[[{2,1,3}]]];
entrance=geo["trkStart"]+geo["zEntrance"]/trkDir[[3]]*geo["turn"] . trkDir;
trkDir=geo["turn"] . trkDir;
Return[{entrance,trkDir,-entrance . trkDir+Sqrt[(entrance . trkDir)^2-entrance . entrance+geo["rMirr"]^2]}]
];


(* 2026-12-26: one Cherenkov photon in a RICH: where it arrives on the focal plane, exact and with the paraxial matrix (owner's request).
   ALL THE ANGLES ARE IN rad, NOT IN mrad: 50 mrad is written 0.050. The lengths are in mm.
     thetaCher         Cherenkov angle (rad)
     phiCher           azimuth of the photon around the track (rad): eta of toChrRule, 0 on the side of the z axis of the frame below
     fracOfTrackPath   emission point, as in optics.nb: 0 where the track enters the gas, 1 on the spherical mirror. Split optics: on the mirror
                       of the side chosen (optics.nb: on the mirror L or H where the track arrives, that can be the other one)
     track             {vertical, horizontal} angle of the track (rad), from the interaction point; it can be left out: {0.124,0}
     geometry          {rich, optics} or, for the split optics, {rich, optics, side}: see geometryFromRun. It can be left out: RICH1 2022
   It returns the arrival points "exact" and "paraxial", {x,y} in mm on the focal plane, and the paraxial matrices
   (A and D have no unit, B is in mm/rad, C in rad/mm):
     "A", "B", "C", "D"   around the track: the same for all the photons emitted there, whatever thetaCher and phiCher. "paraxial" uses these
     "Aphoton", "Bphoton", "Cphoton", "Dphoton"   around the photon: they change with thetaCher and phiCher. They are for small changes of
                          the photon itself, for example another emission point or a small error of its direction
   Frame: see geometryFromRun, that gives also the centre of the screen. In RICH1 x is horizontal; in RICH2 x is vertical, and there phiCher
   turns in the opposite sense. No quartz window: in the 2022 optics it moves the photons by up to 0.3 mm in RICH1 and 0.6 mm in RICH2. For
   the optics without window the exact point is that of Optica (tests/GeometricalOpticsTests.wlt).
   Not checked: if the photon is inside the edges of the mirrors and of the screen, and, for the split optics, if it goes to the mirror L or H.
   exact: hitAfterMirror. paraxial, first order: the central ray is the track, from the emission point, so the photon has no sideways
   displacement (A is not needed) and its position is B . ang, with ang the tangents of its angles with the track.
   Along the track A and C do not change; B and D do. The two directions of the matrices: see matrixAfterMirror; direction 1 is in the plane
   of incidence of the ray in the centre, so it is not the same for the track and for the photon.
   Examples, a ring in RICH1 2022 and one in RICH2, split optics:
     Table[hitsExactParaxialGeometricalOptics[0.05,phi,0.5]["exact"],{phi,0.,2*Pi,Pi/36}]
     Table[hitsExactParaxialGeometricalOptics[0.03,phi,0.5,{0.,0.06},{"RICH2","LHCb35Upg2Split","H"}]["exact"],{phi,0.,2*Pi,Pi/36}] *)
(* 2026-12-27: renamed (owner's request), was hitExactParaxial. With the real optics, in optics.nb: hitsExactParaxialFromOPTICA *)
Clear[hitsExactParaxialGeometricalOptics];
hitsExactParaxialGeometricalOptics[thetaCher_,phiCher_,fracOfTrackPath_,track_:{0.124,0.},geometry_:{"RICH1","LHCb22Upg1"}]:=Module[
{geo,rMirr,hPlane,norm={0,0,1},trkDir,entrance,pathLen,emisPnt,eX,eY,phoDir,exact,mat,ang,pos,paraxial,matPho},
geo=geometryFromRun@@geometry;
If[geo===$Failed,Return[$Failed]];
rMirr=geo["rMirr"];
hPlane=geo["hPlane"];
(* the track: the entrance in the gas, its direction, the path from there to the mirror; the emission point *)
{entrance,trkDir,pathLen}=trackInGas[track,geometry];
emisPnt=entrance+fracOfTrackPath*pathLen*trkDir;
(* the direction of the photon around the track; for a track along the z axis any two directions are good *)
eX=Cross[{0,0,1},trkDir];
eX=If[Norm[eX]<10^-9,{1,0,0},Normalize[eX]];
eY=Cross[trkDir,eX];
phoDir=Cos[thetaCher]*trkDir+Sin[thetaCher]*(Cos[phiCher]*eY+Sin[phiCher]*eX);
(* exact *)
exact=hitAfterMirror[emisPnt,phoDir,rMirr,norm,hPlane];
(* paraxial: the position is perpendicular to the central ray; then along this ray to the focal plane *)
mat=matrixAfterMirror[emisPnt,trkDir,rMirr,norm,hPlane];
ang=mat["frameIn"] . phoDir/(trkDir . phoDir);
pos=(mat["B"] . ang) . mat["frameOut"];
paraxial=mat["hit"]+pos-(norm . pos)/(norm . mat["direction"])*mat["direction"];
(* the matrices with the photon as central ray *)
matPho=matrixAfterMirror[emisPnt,phoDir,rMirr,norm,hPlane];
Return[<|"exact"->Take[exact,2],"paraxial"->Take[paraxial,2],"A"->mat["A"],"B"->mat["B"],"C"->mat["C"],"D"->mat["D"],
"Aphoton"->matPho["A"],"Bphoton"->matPho["B"],"Cphoton"->matPho["C"],"Dphoton"->matPho["D"]|>]
];


(* 2026-12-26: how the matrices around the track change with the track and with the emission point, and a parameterization of them (owner's request).
   ALL THE ANGLES ARE IN rad, NOT IN mrad. The lengths are in mm. fracOfTrackPath, track, geometry: as in hitsExactParaxialGeometricalOptics.
   All the elements of A, B, C, D come from three quantities of the track, whatever the optics (see matrixAfterMirror):
     cosIncidence   cosine of the angle of incidence of the track on the spherical mirror
     pathGas        path of the track from its entrance in the gas to the mirror
     pathScreen     path of the reflected track from the mirror to the focal plane
   With the powers p = 2/(rMirr*cosIncidence) for the direction 1 (plane of incidence) and p = 2*cosIncidence/rMirr for the direction 2, and with
   the path from the emission point to the mirror ll = (1-fracOfTrackPath)*pathGas:
     A = 1-pathScreen*p,  B = pathScreen+ll*A,  C = -p,  D = 1-ll*p
   So the emission point does not change A and C, and it changes B and D linearly: this is exact, there is nothing to fit.
   The track changes only the three quantities, that are smooth: for each of them a polynomial in the two angles of the track is enough.

   trackMatrices[fracOfTrackPath,track,geometry]: the matrices of one track, as in hitsExactParaxialGeometricalOptics, and the three quantities
   matrixSequence[fracs,tracks,geometry]: the same for a sequence, a list of associations with the names
     "frac", "vert", "horiz", "A1", "A2", "B1", "B2", "C1", "C2", "D1", "D2", "cosIncidence", "pathGas", "pathScreen"
     (A1 is A[[1,1]], A2 is A[[2,2]]; the other elements are 0). fracs: one number or a list; tracks: one track {vertical,horizontal} or a list
   matrixParameterization[tracks,geometry,order]: fits the three quantities on these tracks with polynomials up to this order. It returns the
     three functions of the angles, f[vertical,horizontal], and the largest error of A, B, C, D on the tracks of the fit. tracks: a grid that covers
     the angles of interest, with at least order+2 different values of each angle. order: 2 if it is left out
   matrixFromFit[par,fracOfTrackPath,track]: the same result as trackMatrices, from the parameterization par
   Not included, as in hitsExactParaxialGeometricalOptics: the quartz window, and if the track meets the mirror and, for the split optics, which one.
   The direction 1 is in the plane of the track and of the centre of curvature of the mirror, so it is not the same for all the tracks.
   Examples, RICH1 2022, tracks up to 250 mrad vertical and 300 mrad horizontal:
     tracks=Tuples[{Subdivide[0.,0.25,9],Subdivide[0.,0.30,9]}];
     seq=matrixSequence[{0.,0.5,1.},tracks,{"RICH1","LHCb22Upg1"}];  MinMax[Map[#["B1"]&,seq]]
     par=matrixParameterization[tracks,{"RICH1","LHCb22Upg1"},2];  par["pathScreen"][vert,horiz]
     matrixFromFit[par,0.5,{0.124,0.1}] *)
Clear[trackMatrices];
trackMatrices[fracOfTrackPath_,track_:{0.124,0.},geometry_:{"RICH1","LHCb22Upg1"}]:=Module[{geo,entrance,trkDir,pathLen,mat},
geo=geometryFromRun@@geometry;
If[geo===$Failed,Return[$Failed]];
{entrance,trkDir,pathLen}=trackInGas[track,geometry];
mat=matrixAfterMirror[entrance+fracOfTrackPath*pathLen*trkDir,trkDir,geo["rMirr"],{0,0,1},geo["hPlane"]];
Return[<|"A"->mat["A"],"B"->mat["B"],"C"->mat["C"],"D"->mat["D"],"cosIncidence"->Cos[mat["incidence"]],"pathGas"->pathLen,
"pathScreen"->mat["pathToScreen"]|>]
];
Clear[matrixSequence];
matrixSequence[fracs_,tracks_,geometry_:{"RICH1","LHCb22Upg1"}]:=Module[{oneRow},
If[(geometryFromRun@@geometry)===$Failed,Return[$Failed]];
oneRow[frac_,track_]:=Module[{mat=trackMatrices[frac,track,geometry]},
<|"frac"->frac,"vert"->track[[1]],"horiz"->track[[2]],"A1"->mat["A"][[1,1]],"A2"->mat["A"][[2,2]],"B1"->mat["B"][[1,1]],"B2"->mat["B"][[2,2]],
"C1"->mat["C"][[1,1]],"C2"->mat["C"][[2,2]],"D1"->mat["D"][[1,1]],"D2"->mat["D"][[2,2]],
"cosIncidence"->mat["cosIncidence"],"pathGas"->mat["pathGas"],"pathScreen"->mat["pathScreen"]|>];
(* Flatten and Partition: one number or one track are good too, not only lists of them *)
Return[Flatten[Table[oneRow[frac,track],{track,Partition[Flatten[{tracks}],2]},{frac,Flatten[{fracs}]}]]]
];
(* the matrices from the three quantities: the formulas written above *)
Clear[matrixFromPaths];
matrixFromPaths[cosInc_,pathGas_,pathScreen_,fracOfTrackPath_,rMirr_]:=Module[{pow,toMirr},
pow={2/(rMirr*cosInc),2*cosInc/rMirr};
toMirr=(1-fracOfTrackPath)*pathGas;
Return[<|"A"->DiagonalMatrix[1-pathScreen*pow],"B"->DiagonalMatrix[pathScreen+toMirr*(1-pathScreen*pow)],"C"->DiagonalMatrix[-pow],
"D"->DiagonalMatrix[1-toMirr*pow],"cosIncidence"->cosInc,"pathGas"->pathGas,"pathScreen"->pathScreen|>]
];
Clear[matrixParameterization];
matrixParameterization[tracks_,geometry_:{"RICH1","LHCb22Upg1"},order_:2]:=Module[{geo,across,powers,exact,fitOne,par,diff},
geo=geometryFromRun@@geometry;
If[geo===$Failed,Return[$Failed]];
(* across: which angle is across the plane where the mirrors are tilted, 2 (horizontal) in RICH1, 1 (vertical) in RICH2. The optics are
   symmetric for this angle, so only its even powers are used, and the fit is good also for the opposite sign *)
across=If[geometry[[1]]=="RICH2",1,2];
powers=Select[Tuples[Range[0,order],2],Total[#]<=order&&EvenQ[#[[across]]]&];
exact=Map[trackMatrices[0.,#,geometry]&,tracks];
(* least squares; the result is written as a function of #1 (vertical angle) and #2 (horizontal angle) *)
fitOne[name_]:=Module[{ver,hor,poly},
poly=Fit[MapThread[Append[#1,#2[name]]&,{tracks,exact}],Map[ver^#[[1]]*hor^#[[2]]&,powers],{ver,hor}];
Function[Evaluate[poly/.{ver->#1,hor->#2}]]];
par=<|"geometry"->geometry,"rMirr"->geo["rMirr"],"order"->order,"vertRange"->MinMax[tracks[[All,1]]],"horizRange"->MinMax[tracks[[All,2]]],
"cosIncidence"->fitOne["cosIncidence"],"pathGas"->fitOne["pathGas"],"pathScreen"->fitOne["pathScreen"]|>;
(* the largest errors: B and D are linear in the emission point, so they are at the entrance or at the mirror *)
diff[name_]:=Max[Table[Abs[matrixFromFit[par,frac,track][name]-trackMatrices[frac,track,geometry][name]],{track,tracks},{frac,{0.,1.}}]];
par["largestErrors"]=<|"A"->diff["A"],"B"->diff["B"],"C"->diff["C"],"D"->diff["D"]|>;
Return[par]
];
Clear[matrixFromFit];
matrixFromFit::range="The track `1` is outside the angles of the fit, vertical `2` and horizontal `3`: the result is an extrapolation.";
matrixFromFit[par_,fracOfTrackPath_,track_]:=Module[{inside},
(* the sign of the angle across the plane of the mirrors does not matter: see matrixParameterization *)
inside[ang_,range_,even_]:=IntervalMemberQ[If[even,Interval[{-Max[Abs[range]],Max[Abs[range]]}],Interval[range]],ang];
If[!(inside[track[[1]],par["vertRange"],par["geometry"][[1]]=="RICH2"]&&inside[track[[2]],par["horizRange"],par["geometry"][[1]]!="RICH2"]),
Message[matrixFromFit::range,track,par["vertRange"],par["horizRange"]]];
Return[matrixFromPaths[par["cosIncidence"]@@track,par["pathGas"]@@track,par["pathScreen"]@@track,fracOfTrackPath,par["rMirr"]]]
];


(* ::Text::Initialization:: *)
(*Move[PRI-MIR-NOW,{{zSpheMirrVar,2104.5326523},{xSpheMirrVar,317.91087325}},{tiltSpheMirrVar,170.3}];Move[SEC-MIR-NOW,{{zPlanMirrVar,1211.2746805},{xPlanMirrVar,764.94493772}},{tiltPlanMirrVar,14.699805192}];Move[QUA-WIN-NOW,{{zScreenVar,1534.841748},{xScreenVar,1238.4773647}},{tiltScreenVar,57.800001097}];Move[THE-PDA-NOW,{{zScreenVar,1641.417},{xScreenVar,1407.716}},{tiltScreenVar,57.800001097}];*)
(**LEGENDA=========================================================================================================transverseCoordinate==perpendicular to beam-line,towards the PD-PLANE,that is:y,for vertical RICH*)
(*x,for horizontal RICH*)
(*thirdDim==perpendicular to beam-line and perpendicular to transverseCoordinate,that is:x,for vertical RICH*)
(*y,for horizontal RICH*)
(*SPHERICAL MIRROR=============================================================================================================Spherical mirror ROC:3650*)
(*P1***{z} Spherical mirror min:+2035.48290-----{transverseCoordinate} Spherical mirror min:+0.00000*)
(*{z} Spherical mirror Vrtx:+2104.53265-----{transverseCoordinate} Spherical mirror Vrtx:+317.91087*)
(*P2***{z} Spherical mirror max:+2145.00100-----{transverseCoordinate} Spherical mirror max:+640.70725*)
(*Tilt Spherical mirror (with respect to the beam-line:=:negative z-axis) DEGREES:+9.70000 RADIANS:+0.16930*)
(*Tilt Spherical mirror (LHCb convention) DEGREES:+14.80844 RADIANS:+0.25846*)
(*COC Spherical mirror {z,transverseCoordinate}:{-1493.28501,+932.89711}*)
(*Vrtx Spherical mirror {z,transverseCoordinate}:{+2104.53265,+317.91087}*)
(*Center of the Sagitta Spherical mirror {z,transverseCoordinate}:{+2090.24195,+320.35363}*)
(*Spherical mirror width:+650.00000------ Spherical mirror ThirdDim:+1500.00000*)
(*PLANE MIRROR=============================================================================================================Plane mirror ROC:0.*)
(*P4***{z} Plane mirror min:+1099.24200-----{transverseCoordinate} Plane mirror min:+1191.99403*)
(*{z} Plane mirror center:+1211.27468-----{transverseCoordinate} Plane mirror center:+764.94494*)
(*P3***{z} Plane mirror max:+1323.30736-----{transverseCoordinate} Plane mirror max:+337.89584*)
(*thetaMinPlanMirr (imposed):0.25 thetaMinPlanMirr (calculated) DEGREES:14.323944878 RADIANS:0.25*)
(*Tilt Plane mirror (with respect to the beam-line:=:positive z-axis) DEGREES:+14.69981 RADIANS:+0.25656*)
(*Plane mirror width:+883.00000-----Plane mirror ThirdDim:+1489.00000*)
(*CHToIPToCcAngle+0.55840---betaVrtx+0.38911*)
(*PD-PLANE=============================================================================================================P8***{z} PD-PLANE center:+1641.41700-----{transverseCoordinate} PD-PLANE center:+1407.71600*)
(*Tilt PD-PLANE (with respect to the beam-line:=:negative z-axis) DEGREES:+57.80000 RADIANS:+1.00880*)
(*PD-PLANE width:+621.50000-----PD-PLANE ThirdDim:+1230.40000*)
(*RICH=1*)
(**==================================================================================================**)
(**)


(* ::Input::Initialization::"Tags"-><|"UnexpectedLetterlikeCharacter" -> <|Enabled -> False|>, "PrefixPlus" -> <||>|>:: *)
(**************************************************************************************************)
(* LHCb RICH1-2022 optics data *)
(**************************************************************************************************)
(**************************************************************************************************)
(* 2026-12-26: only data for reference: no function of the package uses them. Lengths in mm, {z, transverse} in the LHCb frame.
   tiltPlanMirr: tilt of the plane mirror; zPlanMirr, xPlanMirr: its centre; centerSpheMirr: centre of curvature of the spherical mirror.
   2026-12-29: tiltScreen and tiltScreenDegree deleted (owner's request): nothing used them, and in a kernel shared with optics.nb they
   hid its variables of the same names. The tilt of this screen (57.8 degrees) is in optics-def-LHCb22Upg1-rich1.wl *)
tiltPlanMirr=14.699805192 Degree;
zPlanMirr=+1211.27468;
xPlanMirr=+764.94494;
(* 2026-12-24: the next line was centerSpheMirr={zPlanMirr,xPlanMirr}={...}: it replaced the centre of the plane mirror, set just above,
   with the centre of curvature of the spherical mirror *)
centerSpheMirr={\!\(\*
TagBox[
InterpretationBox[
StyleBox["\<\"-1493.28501\"\>",
ShowStringCharacters->False],
-1493.2850098353492`,
AutoDelete->True],
NumberForm[#, {12, 5}, NumberSigns -> {"-", "+"}]& ]\),\!\(\*
TagBox[
InterpretationBox[
StyleBox["\<\"+932.89711\"\>",
ShowStringCharacters->False],
932.8971086610493,
AutoDelete->True],
NumberForm[#, {12, 5}, NumberSigns -> {"-", "+"}]& ]\)};
center=Flatten@{centerSpheMirr,0};
(**)


(* ::Input::Initialization:: *)
(* !@#$% HERE big problems with def/redef variables sca/vec .... u, v, w....*)
(*
plt=Show[Graphics3D[Line[{{0,3,0},{1,1,0}}]]];
rt=ReflectionTransform[{1,0,0}];
rt[{x,y,z}];
rtPlt=MapAt[GeometricTransformation[#,rt]&,plt,{1}];
Show[plt,rtPlt,AspectRatio->Automatic,Axes\[Rule]True];
rt=ReflectionTransform[{u,v,w}]//Simplify[#,{Element[{u,v,w},Reals],u^2+v^2+w^2\[Equal]1}]&;
plt=Show[Graphics3D[Line[{{0,0,0},{0,1000,0}}]]];
rt=ReflectionTransform[{Cos[tiltPlanMirr],Sin[tiltPlanMirr],0},{zPlanMirr,xPlanMirr,0}];
rt[{x,y,z}];
rtPlt=MapAt[GeometricTransformation[#,rt]&,plt,{1}];
Show[Graphics3D[Point[{zPlanMirr,xPlanMirr,0}]],plt,rtPlt,AspectRatio->Automatic,Axes\[Rule]True]
*)


(* ::Input::Initialization:: *)
theRotation[angle_,axis_?VectorQ,vector_?VectorQ]:=Module[{result,unitVector},
unitVector=Normalize[axis];
result=vector+Sin[angle]Cross[unitVector,vector]+(1-Cos[angle])Cross[unitVector,Cross[unitVector,vector]];
Return[result]
];
Series[theRotation[#,{0,0,1},{vx,vy,vz}],{a,0,1}]&


(* ::Input::Initialization:: *)
First@{b*{Cos[\[Beta]],Sin[\[Beta]]}+t*{Sin[\[Beta]],-Cos[\[Beta]]}}/.\[Beta]->(\[Pi]/2+\[Alpha])
Coefficient[%,t,1]
Coefficient[%%,t,0]


(* ::Input::Initialization:: *)
dirTheRay:={0,+Sin[\[Alpha]],+Cos[\[Alpha]]};
rot=RotationTransform[\[Theta],{-1,0,0}]
dirTheRay
rot[dirTheRay]
Simplify@rot[dirTheRay]/.\[Theta]->-\[Alpha]


(* ::Section::Initialization::Closed:: *)
(*Change of coordinate systems formulas*)


(* ::Input::Initialization:: *)
toHA[\[CapitalTheta]_,\[CapitalPhi]_]:=Module[{hei,azi},
(* 2026-12-25: from -pi/2 to pi/2. Before, 0<=hei was assumed: for phi<0 (track below the horizontal plane) the height was 0 *)
hei=ArcSin[Sin[Rationalize[\[CapitalTheta]]]Sin[Rationalize[\[CapitalPhi]]]];
hei=Assuming[ -\[Pi]/2<= hei<=\[Pi]/2  ,Simplify[hei]];
(* two quadrants: ArcCos is not ok!!! *)
(*
azi=ArcCos[Cos[Rationalize[\[CapitalTheta]]]/Sqrt[1-(Sin[hei])^2]];
azi=Assuming[ -\[Pi]/2<= azi<=+\[Pi]/2  ,Simplify[azi]];
*)
azi=ArcSin[Sin[Rationalize[\[CapitalTheta]]]Cos[Rationalize[\[CapitalPhi]]]/Sqrt[1-(Sin[hei])^2]];
azi=Assuming[ -\[Pi]/2<= azi<=+\[Pi]/2  ,Simplify[azi]];
Return[N@{hei,azi}]
];
toTP[\[ScriptCapitalH]_,\[ScriptCapitalA]_]:=Module[{the,phi},
(* just one quadrant, no problem *)
the=ArcCos[Cos[Rationalize[\[ScriptCapitalH]]]Cos[Rationalize[\[ScriptCapitalA]]]];
the=Assuming[ 0<= the<=\[Pi]/2  ,Simplify[the]];
(* two quadrants: ArcSin is not ok!!! *)
(*
phi=ArcSin[Sin[Rationalize[\[ScriptCapitalH]]]/Sqrt[1-(Cos[the])^2]];
phi=Assuming[ 0<= phi<=\[Pi]  ,Simplify[phi]];
*)
(* 2026-12-25: ArcTan[x,y], from -pi to pi. Before, phi was the ArcCos of x/Sqrt[x^2+y^2], that is never negative: for a height<0
   the sign of phi was lost. For a height>=0 nothing changes. For the=0 phi is not defined *)
phi=ArcTan[Cos[Rationalize[\[ScriptCapitalH]]]Sin[Rationalize[\[ScriptCapitalA]]],Sin[Rationalize[\[ScriptCapitalH]]]];
phi=Assuming[ -\[Pi]<= phi<=\[Pi]  ,Simplify[phi]];
Return[N@{the,phi}]
];
checkUnityTP[\[CapitalTheta]_,\[CapitalPhi]_]:=Module[{res,dg=5},
Print[">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>."];
res=toTP[toHA[\[CapitalTheta],\[CapitalPhi]][[1]],toHA[\[CapitalTheta],\[CapitalPhi]][[2]]];
If[
(* 2026-12-24: equal within 10^-dg. Before, N[res,dg]==N[...,dg], that does not round machine numbers to dg digits: it printed
   NOT OK for differences of 10^-15 *)
Max[Abs[res-N[{\[CapitalTheta],\[CapitalPhi]}]]]<10^-dg
,
Print["OK"]
,
Print["NOT...................OK"];
Print[" input  ",N[{\[CapitalTheta],\[CapitalPhi]},dg]];
Print[" output ",N[res,dg]];
Print[" delta  ",res-N[{\[CapitalTheta],\[CapitalPhi]},dg]];
]
]
checkUnityAA[\[ScriptCapitalH]_,\[ScriptCapitalA]_]:=Module[{res,dg=5},
Print[">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>."];
res=toHA[toTP[\[ScriptCapitalH],\[ScriptCapitalA]][[1]],toTP[\[ScriptCapitalH],\[ScriptCapitalA]][[2]]];
If[
(* 2026-12-24: equal within 10^-dg, as in checkUnityTP *)
Max[Abs[res-N[{\[ScriptCapitalH],\[ScriptCapitalA]}]]]<10^-dg
,
Print["OK"]
,
Print["NOT...................OK"];
Print[" input  ",N[{\[ScriptCapitalH],\[ScriptCapitalA]},dg]];
Print[" output ",N[res,dg]];
Print[" delta  ",res-N[{\[ScriptCapitalH],\[ScriptCapitalA]},dg]];
]
]
(* 2026-12-26: at every load these two checks were run 28 times, some with random angles, and printed OK. They are now only in
   tests/GeometricalOpticsTests.wlt (test angle-checks, 201 pairs of angles). Here, to try one: checkUnityTP[Pi/180,Pi/8] *)


(* ::Subsubtitle::Initialization::Closed:: *)
(*GENERAL OPTIONS FOR THIS NOTEBOOK*)


(* ::Section::Initialization:: *)
(*MISCELLANEA OPTIONS*)


(* ::Subtitle::Initialization::Closed:: *)
(*<<< END PACKAGE*)


(* ::Input::Initialization:: *)
(**)
(* 2026-12-26: the variables of the examples above are cleared, and the assumptions of before the load are put back *)
Clear[ap,bp,cp,assumptions,ser,rule,eq,tra,rot,rotMat,x,sol,thePoint,theTime,dirTheRay];
$Assumptions=geometricalOptics`Private`assumptionsBefore;
(**)
Begin["`Private`"] (* Begin Private Context *)

End[]; (* End Private Context *)
$Context
$ContextPath


(* ::Input::Initialization:: *)
(**)
(*NotebookDelete[Cells[nb,CellStyle\[Rule]{"Output"}]];*)
(**)
If[!TrueQ[Global`$RICHProjectManagedLoad],NotebookDelete[Cells[nb,GeneratedCell->True]]];
(**)
(*FrontEndExecute[FrontEndToken["DeleteGeneratedCells"]]*)
(**)
If[!TrueQ[Global`$RICHProjectManagedLoad],FrontEndExecute[FrontEndToken[nb,"SelectAll"]]];
If[!TrueQ[Global`$RICHProjectManagedLoad],FrontEndTokenExecute["SelectionCloseAllGroups"]];
(*FrontEndTokenExecute["SelectionOpenAllGroups"]*)
(**)


(* ::Input::Initialization:: *)
EndPackage[];

myNotebookInit`endEvalPrintOut[];

myNotebookInit`packageBanner["END geometricalOptics"];
