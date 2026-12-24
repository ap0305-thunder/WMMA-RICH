(* ::Package:: *)

(* GeometricalOpticsTests.wlt -- tests of src/geometricalOptics.wl (docs/GEOMETRICAL_OPTICS_REVIEW.md).
   Created 2026-12-24. Fast, no Optica.
   hitAfterMirror (the hit of a photon on a plane after a spherical mirror) against:
     - an exact ray trace written here, step by step: mirror point, reflected direction, crossing of the plane;
     - the formulas of geometrical optics for a photon parallel to the axis, and for a photon in a plane with the axis.
   matrixAfterMirror (the paraxial matrix as formulas) against numerical derivatives of hitAfterMirror, and against the matrix
   from displaced rays of src/paraxialMatrixOptics.wl.
   The other tests are on the points corrected on 2026-12-24 (step 3 of the review): the point of a line nearest to a given point,
   the geometry of the 2022 mirrors, the normal to a surface, the check of the angles.
   Lengths in mm. The origin is the centre of curvature of the mirror. *)

Get[FileNameJoin[{DirectoryName[$InputFileName], "RegressionHelpers.wl"}]];

(* the package needs rich`, base` and statDataAnal`. It has many public short names (a, b, f, r, ...) and it changes
   $Assumptions: the Block keeps both away from the other tests, so its functions are called here with the full name.
   Its short names give shadowing messages (::shdw) here: only these are silenced, any other message makes the test fail *)
VerificationTest[
  RICHRegression`LoadProjectForTests[];
  Block[{Global`$RICHProjectManagedLoad = True, Print = (Null &), $ContextPath = $ContextPath, $Assumptions = $Assumptions},
    Quiet[Get[FileNameJoin[{RICHRegression`$ProjectRoot, "src", "geometricalOptics.wl"}]], General::shdw]];
  Length[DownValues[geometricalOptics`hitAfterMirror]],
  1,
  TestID -> "geometricalOptics-loads"
]

(* the exact trace. The mirror point: |goStart + goPath*u| = goR, the solution after the start *)
goTrace[start_, dir_, rMirr_, normal_, pointOfPlane_] := Module[{u, path, mirr, mirrNormal, refl},
  u = Normalize[dir];
  path = -start . u + Sqrt[(start . u)^2 - start . start + rMirr^2];
  mirr = start + path*u;
  mirrNormal = Normalize[mirr];
  refl = u - 2*(u . mirrNormal)*mirrNormal;
  mirr + refl*((pointOfPlane - mirr) . normal)/(refl . normal)];

{goR, goF} = {3650., 1700.};

(* 200 random photons and tilted planes: starts up to 500 mm from the axis, photons and planes tilted by up to about 25 degrees.
   The directions and the normals are not unit vectors: the function takes any length *)
goPhotons = BlockRandom[SeedRandom[20261224];
  Table[{RandomReal[{-300, 300}, 3] + {0, 0, 1500}, {RandomReal[{-0.3, 0.3}], RandomReal[{-0.3, 0.3}], 1},
    {RandomReal[{-0.3, 0.3}], RandomReal[{-0.3, 0.3}], 1}, RandomReal[{-100, 100}, 3] + {0, 0, goF}}, {200}]];
VerificationTest[
  Max[Map[Norm[geometricalOptics`hitAfterMirror[#[[1]], #[[2]], goR, #[[3]], #[[3]] . #[[4]]] -
      goTrace[#[[1]], #[[2]], goR, #[[3]], #[[4]]]] &, goPhotons]] < 1.*^-9,
  True,
  TestID -> "hitAfterMirror-exact-trace"
]

(* photon parallel to the axis, at the distance d from it: i is the angle of incidence, Sin[i] = d/R. The reflected photon makes
   the angle 2 i with the axis and crosses it at R/(2 Cos[i]) from the centre *)
VerificationTest[
  Module[{hit, expected},
    hit = Map[geometricalOptics`hitAfterMirror[{#, 0., 1500.}, {0., 0., 1.}, goR, {0, 0, 1}, goF] &, {0., 1., 200., 800.}];
    expected = Map[Function[d, With[{i = ArcSin[d/goR]}, {(goF - goR/(2*Cos[i]))*Tan[2*i], 0., goF}]], {0., 1., 200., 800.}];
    Max[Abs[hit - expected]] < 1.*^-9],
  True,
  TestID -> "hitAfterMirror-parallel-to-the-axis"
]

(* photon in a plane that contains the axis: the formula of geometricalOptics.nb, section Prequel (meridRaySol). The photon starts
   at z = 0, at the distance h from the axis, with the angle alpha; screen at z = R/2 *)
VerificationTest[
  Module[{meridional, angles, heights, hit, expected},
    meridional[alpha_, h_] := With[{i = ArcSin[h*Cos[alpha]/goR]},
      h*goR/(2*h*Cos[i]*Sin[alpha] - goR*Cos[2*i]) + goR/2*Tan[alpha + 2*i]];
    angles = {0.3, 0.7, 0.1}; heights = {-500., -1700., 250.};
    hit = Table[geometricalOptics`hitAfterMirror[{0., heights[[k]], 0.}, {0., Sin[angles[[k]]], Cos[angles[[k]]]}, goR, {0, 0, 1}, goR/2], {k, 3}];
    expected = Table[{0., meridional[angles[[k]], heights[[k]]], goR/2}, {k, 3}];
    Max[Abs[hit - expected]] < 1.*^-9],
  True,
  TestID -> "hitAfterMirror-meridional"
]

(* photon parallel to the plane before the mirror: the short form of the notebook divides by 0, the function does not *)
VerificationTest[
  Module[{start = {100., -50., 1500.}, dir = {0.2, 0.1, 1.}, normal, pointOfPlane = {300., 0., 0.}},
    normal = Cross[dir, {0., 1., 0.}];
    Norm[geometricalOptics`hitAfterMirror[start, dir, goR, normal, normal . pointOfPlane] -
      goTrace[start, dir, goR, normal, pointOfPlane]] < 1.*^-9],
  True,
  TestID -> "hitAfterMirror-parallel-to-the-plane"
]

(* the point of a line nearest to pole, seen from pole, and its distance: the same for any length of the direction *)
VerificationTest[
  Module[{pole = {10., -20., 30.}, start = {300., 200., 1500.}, dir = {0.1, -0.2, 1.}, u, expected, perp, dist},
    u = Normalize[dir];
    expected = (start - pole) - ((start - pole) . u)*u;
    perp = Map[geometricalOptics`calcPeriCentPnt[pole, start, #*dir] &, {1, 2, 1/3, -5}];
    dist = Map[geometricalOptics`distancePointToLine[pole, start, #*dir] &, {1, 2, 1/3, -5}];
    {Max[Map[Norm[# - expected] &, perp]] < 1.*^-9, Max[Abs[dist - Norm[expected]]] < 1.*^-9}],
  {True, True},
  TestID -> "calcPeriCentPnt-any-length-of-the-direction"
]

(* RICH1 2022: the plane mirror and the centre of curvature of the spherical mirror are two different points {z, x} *)
VerificationTest[
  {{geometricalOptics`zPlanMirr, geometricalOptics`xPlanMirr} == {1211.27468, 764.94494},
    Max[Abs[geometricalOptics`centerSpheMirr - {-1493.28501, 932.89711}]] < 1.*^-5,
    geometricalOptics`center === Append[geometricalOptics`centerSpheMirr, 0]},
  {True, True, True},
  TestID -> "geometry-2022-mirrors"
]

(* the normal to a sphere is along the radius; the normal to the plane goNormal . {x, y, z} == 100 is goNormal, with length 1 *)
VerificationTest[
  Module[{sphere, plane, point = goR*Normalize[{0.2, -0.1, 1.}], goNormal = {0.3, 0.1, -2.}},
    sphere[x_, y_, z_] := x^2 + y^2 + z^2 - goR^2;
    plane[x_, y_, z_] := goNormal . {x, y, z} - 100;
    {Norm[geometricalOptics`normalVector[sphere, point[[1]], point[[2]], point[[3]]] - point/goR] < 1.*^-12,
      Norm[geometricalOptics`normalVector[plane, 1., 2., 3.] - Normalize[goNormal]] < 1.*^-12}],
  {True, True},
  TestID -> "normalVector-sphere-and-plane"
]

(* the check of the angles prints OK for the round trip, also for the angles that gave NOT OK in a run of 2026-12-24, and still
   finds a real difference: 0.001 rad added on purpose *)
goPrinted[check_, a_, b_] := Block[{goLines = {}, Print = ((goLines = Append[goLines, {##}]) &)}, check[a, b]; goLines[[2, 1]]];
VerificationTest[
  BlockRandom[SeedRandom[20261224];
    {Union[{goPrinted[geometricalOptics`checkUnityTP, 0.032918054834060184, 1.4934857937725532]},
        Table[goPrinted[geometricalOptics`checkUnityTP, RandomReal[{0.01, Pi/2 - 0.01}], RandomReal[{0.01, Pi - 0.01}]], {100}]],
      Union[Table[goPrinted[geometricalOptics`checkUnityAA, RandomReal[{0.01, Pi/2 - 0.01}], RandomReal[{0.01 - Pi/2, Pi/2 - 0.01}]], {100}]],
      Block[{geometricalOptics`toTP = ({0.501, 1.} &)}, goPrinted[geometricalOptics`checkUnityTP, 0.5, 1.]]}],
  {{"OK"}, {"OK"}, "NOT...................OK"},
  TestID -> "angle-checks"
]

(* the paraxial matrix as formulas: against the numerical derivatives of hitAfterMirror, with 40 digits so that small steps are good.
   goDerivatives returns the largest differences {first order, dA, dB}. The start and direction of the ray, the normal and the
   position of the screen are exact numbers, made of 40 digits by N *)
goDerivatives[start_, dir_, normal_, h_] := Module[{m, u, hit, pos, eps = 10^-8, e = IdentityMatrix[4], first, second},
  m = geometricalOptics`matrixAfterMirror @@ N[{start, dir, 3650, normal, h}, 40];
  u = m["dirIn"];
  hit = geometricalOptics`hitAfterMirror[N[start, 40], u, 3650, normal, h];
  (* the position on the screen for w = {displacement 1, 2, direction 1, 2} *)
  pos[w_] := m["frameOut"] . (geometricalOptics`hitAfterMirror[start + w[[1 ;; 2]] . m["frameIn"], u + w[[3 ;; 4]] . m["frameIn"],
      3650, normal, h] - hit);
  first = Table[(pos[eps*e[[j]]] - pos[-eps*e[[j]]])/(2*eps), {j, 4}];
  second = Table[(pos[eps*(e[[j]] + e[[l]])] - pos[eps*(e[[j]] - e[[l]])] - pos[eps*(e[[l]] - e[[j]])] + pos[-eps*(e[[j]] + e[[l]])])/(4*eps^2),
    {j, 4}, {l, 3, 4}];
  (* first and second are indexed by the displacement or direction first; the position k goes first *)
  {Max[Abs[Transpose[first] - Join[m["A"], m["B"], 2]]],
    Max[Abs[Transpose[second[[1 ;; 2]], {2, 3, 1}] - m["dA"]]], Max[Abs[Transpose[second[[3 ;; 4]], {2, 3, 1}] - m["dB"]]]}];

(* three rays with a tilted screen, one of them in the plane x-z, and a ray at normal incidence (it passes through the centre) *)
VerificationTest[
  Map[Max[goDerivatives @@ #] < 1.*^-6 &, {
    {{100, -300, 500}, {1/10, 1/5, 1}, {1/5, -1/10, 1}, 1800},
    {{-700, 200, -100}, {-1/5, 3/10, 1}, {-3/10, 1/5, 1}, 1900},
    {{500, 0, 0}, {1/10, 0, 1}, {0, 0, 1}, 1825},
    {{0, 0, 0}, {1/10, 1/5, 1}, {1/5, 0, 1}, 1825}}],
  {True, True, True, True},
  TestID -> "matrixAfterMirror-derivatives-of-hitAfterMirror"
]

(* the same foci, focal lengths and best move as the matrix from displaced rays; and determinant 1 *)
VerificationTest[
  Module[{start = {100., -300., 500.}, dir = {0.1, 0.2, 1.}, normal = {0.2, -0.1, 1.}, h = 1800., trace, fromRays, m},
    Get[FileNameJoin[{RICHRegression`$ProjectRoot, "src", "paraxialMatrixOptics.wl"}]];
    trace[rays_] := Map[Function[ray, Module[{u = Normalize[ray[[2]]], mirr},
        mirr = ray[[1]] + u*(-ray[[1]] . u + Sqrt[(ray[[1]] . u)^2 - ray[[1]] . ray[[1]] + goR^2]);
        {{ray[[1]], mirr, 1}, {mirr, geometricalOptics`hitAfterMirror[ray[[1]], u, goR, normal, h], 2}}]], rays];
    fromRays = Global`paraxialFocus[Global`paraxialMatrix[trace, start, dir]];
    m = geometricalOptics`matrixAfterMirror[start, dir, goR, normal, h];
    {Max[Abs[Sort[fromRays["foci"]] - Sort[Global`paraxialFocus[m]["foci"]]]] < 0.01,
      Max[Abs[Sort[fromRays["focalLengths"]] - Sort[Global`paraxialFocus[m]["focalLengths"]]]] < 0.01,
      Abs[fromRays["bestAlongNormal"] - Global`paraxialFocus[m]["bestAlongNormal"]] < 0.01,
      Abs[Det[ArrayFlatten[{{m["A"], m["B"]}, {m["C"], m["D"]}}]] - 1] < 1.*^-10}],
  {True, True, True, True},
  TestID -> "matrixAfterMirror-against-displaced-rays"
]
