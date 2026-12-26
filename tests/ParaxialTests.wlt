(* ::Package:: *)

(* ParaxialTests.wlt -- tests of the paraxial matrix (src/paraxialMatrixOptics.wl, docs/optics/optics.pdf, section 5).
   Created 2026-12-23. Fast, no Optica: the rays are traced here (a spherical mirror hit at an angle, then a flat screen).
   Exact formulas for one spherical mirror of radius R hit at the angle i from its normal, at the distance L from the start,
   with the screen at the distance d after it: the power is 2/(R Cos[i]) in the plane of incidence and 2 Cos[i]/R across it;
   A = 1 - d p, B = L + d - L d p, C = -p, D = 1 - L p (p: the power).
   The part that reads an optics.nb run needs Optica: it is checked by the headless runs (validation/RunOpticsCheck.ps1). *)

Get[FileNameJoin[{DirectoryName[$InputFileName], "RegressionHelpers.wl"}]];

VerificationTest[
  Get[FileNameJoin[{RICHRegression`$ProjectRoot, "src", "paraxialMatrixOptics.wl"}]];
  {paraxialStepMm, paraxialStepRad},
  {1., 0.0005},
  TestID -> "paraxial-loads"
]

(* the mirror: vertex at the origin, axis along -x (centre at {-R, 0, 0}); the ray comes along the direction u, at the angle
   ptInc from the axis, from the distance ptL; the screen: at the distance ptD along the reflected ray, turned by 0.3 rad *)
{ptR, ptL, ptD, ptInc} = {3650., 1000., 1700., 15.*Degree};
ptU = {Cos[ptInc], Sin[ptInc], 0.};
ptOut = {-Cos[ptInc], Sin[ptInc], 0.};
ptScreen = {ptD*ptOut, {-Cos[ptInc + 0.3], Sin[ptInc + 0.3], 0.}};
ptTrace[rays_List] := Map[Function[ray, Module[{r = ray[[1]], u = Normalize[ray[[2]]], w, b, hit, n, v, end},
    w = r - {-ptR, 0., 0.}; b = u . w;
    hit = r + u*(-b + Sqrt[b^2 - w . w + ptR^2]);
    n = Normalize[hit - {-ptR, 0., 0.}];
    v = u - 2*(u . n)*n;
    end = hit + v*((ptScreen[[1]] - hit) . ptScreen[[2]])/(v . ptScreen[[2]]);
    {{r, hit, 1}, {hit, end, 2}}]], rays];
ptExact[p_] := {1 - ptD*p, ptL + ptD - ptL*ptD*p, -p, 1 - ptL*p};
ptNear[a_, b_, tol_] := Max[Abs[Flatten[{a}]/Flatten[{b}] - 1]] < tol;

(* direction 1 of the reflected ray is turned by the reflection: the signs of the first row and column pair are opposite, so the
   absolute values are compared, and the products that do not depend on the sign (A C, A D - B C = 1) *)
VerificationTest[
  Module[{m = paraxialMatrix[ptTrace, -ptL*ptU, ptU], p1 = 2/(ptR*Cos[ptInc]), p2 = 2*Cos[ptInc]/ptR, e1, e2, offDiagonal, f},
    e1 = Map[m[#][[1, 1]] &, {"A", "B", "C", "D"}]; e2 = Map[m[#][[2, 2]] &, {"A", "B", "C", "D"}];
    offDiagonal = Flatten[Map[{m[#][[1, 2]], m[#][[2, 1]]} &, {"A", "C", "D"}]];
    f = paraxialFocus[m];
    {ptNear[Abs[e1], Abs[ptExact[p1]], 1.*^-4], ptNear[Abs[e2], Abs[ptExact[p2]], 1.*^-4],
      Max[Abs[offDiagonal]] < 1.*^-8, Abs[e1[[1]]*e1[[4]] - e1[[2]]*e1[[3]] - 1] < 1.*^-5,
      (* the foci are at 1/p from the mirror (parallel light), so at 1/p - d from the screen *)
      Max[Abs[f["foci"] - {1/p1 - ptD, 1/p2 - ptD}]] < 0.05, Abs[f["astigmatism"] - (1/p2 - 1/p1)] < 0.05,
      ptNear[Sort[f["focalLengths"]], Sort[{1/p1, 1/p2}], 1.*^-5], Abs[m["direction"] . m["normal"] - Cos[0.3]] < 1.*^-6}],
  ConstantArray[True, 8],
  TestID -> "paraxial-tilted-spherical-mirror"
]

(* a ray out of the plane of incidence of the mirror axis and the x-y plane: the two directions mix (A and B not diagonal), but
   the matrix must still keep the volume of phase space: determinant 1; and the error is smallest at the best position *)
VerificationTest[
  Module[{m = paraxialMatrix[ptTrace, {-ptL, -200., -150.}, {1., 0.15, 0.2}], f, ring, e},
    f = paraxialFocus[m];
    ring = Table[0.05*{Cos[a], Sin[a]}, {a, 0., 2*Pi - 0.1, Pi/8}];
    e = Map[paraxialErrorMrad[m, ring, 900., f["best"] + #] &, {-30., 0., 30.}];
    {Abs[m["A"][[1, 2]]] > 0.001, Abs[Det[ArrayFlatten[{{m["A"], m["B"]}, {m["C"], m["D"]}}]] - 1] < 1.*^-4,
      e[[2]] < e[[1]] && e[[2]] < e[[3]]}],
  {True, True, True},
  TestID -> "paraxial-ray-out-of-the-tilt-plane"
]

(* the emission-point error on thetaC: for the tilted mirror, the angle changes by a = A/B of each plane times the displacement:
   along the displacement, at the azimuth phi, a1 Cos[phi]^2 + a2 Sin[phi]^2 *)
VerificationTest[
  Module[{m = paraxialMatrix[ptTrace, -ptL*ptU, ptU], a1, a2, phis = N[Range[0, 15]*Pi/8]},
    {a1, a2} = Map[#[[1]]/#[[2]] &, {ptExact[2/(ptR*Cos[ptInc])], ptExact[2*Cos[ptInc]/ptR]}];
    ptNear[paraxialErrorMrad[m, Map[0.05*{Cos[#], Sin[#]} &, phis], 900.],
      1000*900./Sqrt[12.]*0.05*Mean[Abs[a1*Cos[phis]^2 + a2*Sin[phis]^2]], 1.*^-4]],
  True,
  TestID -> "paraxial-emission-point-error"
]

(* rays that do not all follow the same components: no matrix, and no error *)
VerificationTest[
  paraxialMatrix[Function[rays, Module[{t = ptTrace[rays]}, t[[3]] = Most[t[[3]]]; t]], -ptL*ptU, ptU],
  Missing["AnotherPath"],
  TestID -> "paraxial-another-path"
]

(* second order: a ring of photons 50 mrad from the central ray on the tilted mirror. The reference: for each photon the matrix
   around the photon itself (exact to rounding for a small displacement). The error on thetaC to the first order, with one matrix
   for the ring, is off by e1, to the second order by e2: e2 must be much smaller *)
VerificationTest[
  Module[{start0 = -ptL*ptU, m, frame = paraxialFrame[ptU], directions, exact, first, second},
    m = paraxialMatrix[ptTrace, start0, ptU];
    directions = Table[Normalize[ptU + Tan[0.05]*{Cos[a], Sin[a]} . frame], {a, N[Range[0, 15]*Pi/8]}];
    exact = Map[paraxialErrorMrad[paraxialMatrix[ptTrace, start0, #], {paraxialFrame[#] . ptU}, 900.] &, directions];
    first = Map[paraxialErrorMrad[m, {paraxialFrame[#] . ptU}, 900.] &, directions];
    second = Map[paraxialErrorSecondOrderMrad[m, {#}, ptU, 900.] &, directions];
    {Max[Abs[first - exact]] > 0.01, Max[Abs[second - exact]] < 0.15*Max[Abs[first - exact]]}],
  {True, True},
  TestID -> "paraxial-second-order"
]
