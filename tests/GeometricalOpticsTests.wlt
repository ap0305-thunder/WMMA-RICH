(* ::Package:: *)

(* GeometricalOpticsTests.wlt -- tests of src/geometricalOptics.wl (docs/optics/optics.pdf, sections 2 to 6).
   Created 2026-12-24. Fast, no Optica.
   hitAfterMirror (the hit of a photon on a plane after a spherical mirror) against:
     - an exact ray trace written here, step by step: mirror point, reflected direction, crossing of the plane;
     - the formulas of geometrical optics for a photon parallel to the axis, and for a photon in a plane with the axis.
   matrixAfterMirror (the paraxial matrix as formulas) against numerical derivatives of hitAfterMirror, and against the matrix
   from displaced rays of src/paraxialMatrixOptics.wl.
   emissionPointError against a slower calculation written here (FindRoot, more points); bestScreen: the 2022 screen.
   The flat mirror and the quartz window (mirrorImage, hitAfterMirrorWindow, matrixAfterMirrorWindow): the 2022 geometry in the real
   positions against a trace written here; the matrix against numerical derivatives; the errors with a window.
   The other tests are on the points corrected on 2026-12-24 (step 3 of the review): the point of a line nearest to a given point,
   the geometry of the 2022 mirrors, the normal to a surface, the check of the angles.
   geometryFromRun and hitsExactParaxialGeometricalOptics (the geometry read from the reference runs of optics.nb; one photon, exact and paraxial): RICH1 2022
   against the trace in the real positions, the optics without window of RICH1 and RICH2 against the hits of Optica.
   trackMatrices, matrixSequence, matrixParameterization, matrixFromFit (the matrices of many tracks and their fit): against matrixAfterMirror.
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

(* 2026-12-26: after the load only the reference data of the 2022 mirrors have a value (2026-12-29: no longer the tilt of the screen). Before, 14 variables of the examples of
   the package had one too (rule, sol, eq, rot, ...) *)
VerificationTest[
  Select[Names["geometricalOptics`*"], ToExpression[#, InputForm, OwnValues] =!= {} &],
  {"center", "centerSpheMirr", "tiltPlanMirr", "xPlanMirr", "zPlanMirr"},
  SameTest -> (Map[Last[StringSplit[#, "`"]] &, #1] === #2 &),
  TestID -> "geometricalOptics-leaves-no-values"
]

(* 2026-12-29: reflect, one function for the whole project, in base.wl: no other source file defines it, and its two forms are right.
   goReflectOld is the definition that optics.wl had: the point where the perpendicular from {x0,y0} meets the line, by Solve *)
VerificationTest[
  FileNameTake /@ Select[FileNames["*.wl", FileNameJoin[{RICHRegression`$ProjectRoot, "src"}]],
    StringContainsQ[Import[#, "Text"], RegularExpression["(?m)^reflect\\[[^\\n]*:?="]] &],
  {"base.wl"},
  TestID -> "reflect-defined-once"
]
goReflectOld[x0_, y0_, dir_, xa_, ya_] := Module[{s, t, sol},
  sol = Solve[{x0 - t*dir[[2]] == xa + s*dir[[1]], y0 + t*dir[[1]] == ya + s*dir[[2]]}, {s, t}];
  2*({x0 - t*dir[[2]], y0 + t*dir[[1]]} /. sol[[1]]) - {x0, y0}];
VerificationTest[
  BlockRandom[SeedRandom[20261229];
    Max[Table[Module[{x0, y0, dir, xa, ya},
      {x0, y0, xa, ya} = RandomReal[{-3000, 3000}, 4]; dir = RandomReal[{0.1, 1}]*{Cos[#], Sin[#]} &[RandomReal[{0, 2*Pi}]];
      Norm[base`reflect[x0, y0, dir, xa, ya] - goReflectOld[x0, y0, dir, xa, ya]]], {200}]] < 10.^-8],
  True,
  TestID -> "reflect-point-in-a-line"
]
(* a vector on a plane: the component along the normal changes sign, the other ones do not; the sign of the normal does not matter *)
VerificationTest[
  BlockRandom[SeedRandom[20261230];
    Max[Table[Module[{vec, normal, refl},
      vec = RandomReal[{-1, 1}, 3]; normal = Normalize[RandomReal[{-1, 1}, 3]]; refl = base`reflect[vec, normal];
      Max[Abs[refl . normal + vec . normal], Norm[Cross[refl - vec, normal]], Norm[refl - base`reflect[vec, -normal]]]], {200}]] < 10.^-12],
  True,
  TestID -> "reflect-vector-on-a-plane"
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

(* 2026-12-25: the two changes of angles, also for tracks below the horizontal plane (height < 0, phi < 0): against the direction
   {x, y, z} of the track, and back. Before, toTP lost the sign of phi and toHA returned the height 0 *)
VerificationTest[
  Max[Table[
      Module[{dir = {Cos[hei]*Sin[azi], Sin[hei], Cos[hei]*Cos[azi]}, tp},
        tp = geometricalOptics`toTP[hei, azi];
        {Max[Abs[{Sin[tp[[1]]]*Cos[tp[[2]]], Sin[tp[[1]]]*Sin[tp[[2]]], Cos[tp[[1]]]} - dir]],
          Max[Abs[geometricalOptics`toHA[tp[[1]], tp[[2]]] - {hei, azi}]]}],
      {hei, {-0.25, -0.05, 0.05, 0.25}}, {azi, {-0.3, 0., 0.3}}]] < 1.*^-12,
  True,
  TestID -> "toTP-toHA-negative-height"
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

(* the 2022 screen of geometricalOptics.nb, in the frame with the origin in the centre of curvature and the screen perpendicular to z:
   centre of the screen, and tracks {middle emission point, direction} for the angles {V, H} (rad) *)
goRotate = RotationMatrix[28.4*Degree, {-1, 0, 0}];
goScreen = goRotate . ({0., 1113.78218, 520.99240} - {0., 932.89711, -1493.28501});
goTrack[v_, h_] := Module[{d = goRotate . {Cos[v]*Sin[h], Sin[v], Cos[v]*Cos[h]}},
  {goRotate . {0., -932.89711, 1493.28501} + 1600.*d, d}];

(* the emission-point error on thetaC (mrad): 7 points of Gauss on the track, 36 azimuths, the direction found by FindRoot *)
goSlowError[{start_, d_}, normal_, h_] := Module[{points, weights, e1, e2, dir, target, x, y, errors},
  {points, weights} = {{-0.9491079123, -0.7415311856, -0.4058451514, 0., 0.4058451514, 0.7415311856, 0.9491079123},
    {0.1294849662, 0.2797053915, 0.3818300505, 0.4179591837, 0.3818300505, 0.2797053915, 0.1294849662}/2};
  e1 = Normalize[Cross[d, {0, 1, 0}]]; e2 = Cross[d, e1];
  1000*Mean[Table[
    dir = Tan[0.05]*{Cos[a], Sin[a]};
    errors = Table[
      target = geometricalOptics`hitAfterMirror[start + 500.*p*d, d + dir . {e1, e2}, goR, normal, h];
      ArcTan[Norm[{x, y} /. FindRoot[Most[geometricalOptics`hitAfterMirror[start, d + {x, y} . {e1, e2}, goR, normal, h] - target] == {0, 0},
          {{x, dir[[1]]}, {y, dir[[2]]}}]]] - 0.05, {p, points}];
    Sqrt[weights . errors^2], {a, N[2*Pi*Range[0, 35]/36]}]]];
VerificationTest[
  Map[Function[screen, Abs[geometricalOptics`emissionPointError[Sequence @@ goTrack[0.25, 0.3], 0.05, 1000., goR, screen, screen . goScreen]/
        goSlowError[goTrack[0.25, 0.3], screen, screen . goScreen] - 1] < 0.002],
    {{0., 0., 1.}, {0., Sin[0.33], Cos[0.33]}}],
  {True, True},
  TestID -> "emissionPointError-against-slow-calculation"
]

(* the best screen for two tracks: better than now; a screen a little moved or turned from it is worse; without tilt it is less good;
   the screen returned gives the errors returned *)
VerificationTest[
  Module[{tracks = {goTrack[0.05, 0.], goTrack[0.25, 0.]}, best, moveOnly, mean, around},
    best = geometricalOptics`bestScreen[tracks, 0.05, 1000., goR, {0, 0, 1}, goScreen, {-1, 0, 0}];
    moveOnly = geometricalOptics`bestScreen[tracks, 0.05, 1000., goR, {0, 0, 1}, goScreen, None];
    mean[m_, t_] := Module[{n = RotationMatrix[t, {-1, 0, 0}] . {0, 0, 1}},
      Sqrt[Mean[Map[geometricalOptics`emissionPointError[#[[1]], #[[2]], 0.05, 1000., goR, n, n . (goScreen + m*{0, 0, 1})]^2 &, tracks]]]];
    around = {mean[best["move"] + 15., best["tilt"]], mean[best["move"] - 15., best["tilt"]],
      mean[best["move"], best["tilt"] + 0.1], mean[best["move"], best["tilt"] - 0.1]};
    {best["meanBest"] < moveOnly["meanBest"] < best["meanNow"], Min[around] > best["meanBest"],
      moveOnly["tilt"] == 0, Abs[mean[best["move"], best["tilt"]] - best["meanBest"]] < 1.*^-8,
      Abs[geometricalOptics`emissionPointError[Sequence @@ tracks[[2]], 0.05, 1000., goR, best["norm"], best["hPlane"]] - best["errorsBest"][[2]]] < 1.*^-8}],
  {True, True, True, True, True},
  TestID -> "bestScreen-2022-two-tracks"
]

(* the 2022 geometry in the real positions, {x horizontal, y vertical, z}: centre of curvature, flat mirror and screen {centre, normal};
   the window: 8 mm, parallel to the screen, 200 mm before it, index 1.47 divided by the one of the gas *)
goCoc = {0., 932.8971087, -1493.2850098};
goFlat = {{0., 764.9449377, 1211.2746805}, {0., Sin[14.699805192*Degree], Cos[14.699805192*Degree]}};
goReal = {{0., 1407.716, 1641.417}, {0., Cos[0.561996], Sin[0.561996]}};
goIndex = 1.468;
(* spherical mirror, flat mirror, the two faces of the window with Snell's law on the angles, screen *)
goRealTrace[start_, dir_, withWindow_] := Module[{w, mirr, refl, onFlat, after, n, onFace, angle, inside, out},
  w = start - goCoc;
  mirr = start + Normalize[dir]*(-w . Normalize[dir] + Sqrt[(w . Normalize[dir])^2 - w . w + goR^2]);
  refl = Normalize[dir] - 2*(Normalize[dir] . (mirr - goCoc))*(mirr - goCoc)/goR^2;
  onFlat = mirr + refl*(goFlat[[2]] . (goFlat[[1]] - mirr))/(goFlat[[2]] . refl);
  after = refl - 2*(refl . goFlat[[2]])*goFlat[[2]];
  n = goReal[[2]]*Sign[goReal[[2]] . after];
  out = onFlat;
  If[withWindow,
    onFace = onFlat + after*(n . (goReal[[1]] - 200.*n - onFlat))/(n . after);
    angle = ArcSin[Sin[ArcCos[n . after]]/goIndex];
    inside = Cos[angle]*n + Sin[angle]*Normalize[after - (after . n)*n];
    out = onFace + inside*8./Cos[angle]];
  out + after*(n . (goReal[[1]] - out))/(n . after)];
(* the same with the functions of the package: virtual screen, origin in the centre of curvature, and back to the real screen *)
goVirtual[start_, dir_, plate_] := Module[{center, normal, hit},
  center = geometricalOptics`mirrorImage[goReal[[1]], goFlat[[1]], goFlat[[2]]] - goCoc;
  normal = geometricalOptics`mirrorImage[goReal[[2]], {0, 0, 0}, goFlat[[2]]];
  hit = geometricalOptics`hitAfterMirrorWindow[start - goCoc, dir, goR, normal, normal . center, If[plate, {normal, 8., goIndex}, None]];
  geometricalOptics`mirrorImage[hit + goCoc, goFlat[[1]], goFlat[[2]]]];
VerificationTest[
  BlockRandom[SeedRandom[20261225];
    Module[{rays = Table[Module[{d = Normalize[{RandomReal[{-0.3, 0.3}], RandomReal[{0.03, 0.3}], 1.}]},
          {RandomReal[{1100., 2100.}]*d, d + {RandomReal[{-0.05, 0.05}], RandomReal[{-0.05, 0.05}], 0.}}], {50}]},
      {Max[Map[Norm[goRealTrace[#[[1]], #[[2]], False] - goVirtual[#[[1]], #[[2]], False]] &, rays]] < 1.*^-9,
        Max[Map[Norm[goRealTrace[#[[1]], #[[2]], True] - goVirtual[#[[1]], #[[2]], True]] &, rays]] < 1.*^-9,
        (* the window does something: the hit moves by more than 0.001 mm *)
        Min[Map[Norm[goVirtual[#[[1]], #[[2]], True] - goVirtual[#[[1]], #[[2]], False]] &, rays]] > 0.001}]],
  {True, True, True},
  TestID -> "flat-mirror-and-window-2022-real-positions"
]

(* 2026-12-26: one photon in RICH1 2022, exact and paraxial, with the geometry read from the reference run (geometryFromRun). The exact point
   against goRealTrace, in the real positions typed above; {x, y} on the screen from its centre. The fraction 1 is on the mirror; the paraxial
   point: its difference from the exact one is of second order (4 times smaller for half of the Cherenkov angle); the matrices: B changes
   along the track by -(path)*A, A and C do not change *)
goAlong = {0., Sin[0.561996], -Cos[0.561996]};   (* y on the real screen *)
(* 2026-12-29: the track enters the gas at z = 985 mm, as in the reference run (it was 1099) *)
goEmission[frac_, {v_, h_}] := Module[{start = 985.*{Tan[h], Tan[v]/Cos[h], 1.}, dir = {Cos[v]*Sin[h], Sin[v], Cos[v]*Cos[h]}, w, path},
  w = start - goCoc;
  path = -w . dir + Sqrt[(w . dir)^2 - w . w + goR^2];
  {start + frac*path*dir, dir, path}];
VerificationTest[
  Module[{tracks = {{0.124, 0.}, {0.25, 0.3}, {0.05, -0.2}}, new = geometricalOptics`hitsExactParaxialGeometricalOptics, centre, zAxis, exact, half, whole, first, last},
    centre = Most[geometricalOptics`geometryFromRun["RICH1", "LHCb22Upg1"]["screenCentre"]];
    (* the normal to the image of the screen *)
    zAxis = goReal[[2]] - 2*(goReal[[2]] . goFlat[[2]])*goFlat[[2]];
    zAxis = zAxis*Sign[zAxis[[3]]];
    exact = Table[Module[{pnt, d, len, zPart, dir, hit},
        {pnt, d, len} = goEmission[frac, track];
        (* phi = 0: the part of zAxis perpendicular to the track; then turned around the track *)
        zPart = Normalize[zAxis - (zAxis . d)*d];
        dir = RotationMatrix[-phi, d] . (RotationMatrix[0.05, Cross[d, zPart]] . d);
        hit = goRealTrace[pnt, dir, False] - goReal[[1]];
        Norm[new[0.05, phi, frac, track]["exact"] - centre - {hit[[1]], hit . goAlong}]],
      {track, tracks}, {frac, {0., 0.5, 1.}}, {phi, {0., 1., 4.}}];
    whole = Table[Norm[Subtract @@ Lookup[new[0.02, phi, 0.5], {"exact", "paraxial"}]], {phi, {0., 1., 4.}}];
    half = Table[Norm[Subtract @@ Lookup[new[0.01, phi, 0.5], {"exact", "paraxial"}]], {phi, {0., 1., 4.}}];
    first = new[0.05, 0., 0.]; last = new[0.05, 0., 1.];
    {Max[exact] < 1.*^-5, Max[Abs[whole/half - 4]] < 0.2,
      Max[Abs[last["B"] - (first["B"] - goEmission[0., tracks[[1]]][[3]]*first["A"])]] < 1.*^-5,
      Max[Abs[{last["A"] - first["A"], last["C"] - first["C"]}]] < 1.*^-9,
      new[0.05, 1., 0.5] === new[0.05, 1., 0.5, {0.124, 0.}, {"RICH1", "LHCb22Upg1"}]}],
  {True, True, True, True, True},
  TestID -> "hitsExactParaxialGeometricalOptics-2022"
]

(* 2026-12-26: the matrices around the photon, against small displacements of an exact photon: the start and the direction moved by 10^-3 mm and
   10^-6 along two directions perpendicular to it; the change of the hit is taken perpendicular to the photon after the mirror. The two
   directions chosen here are not those of the matrices, so the singular values are compared. A1*D1-B1*C1 = 1 and A2*D2-B2*C2 = 1 check C and D *)
goPhotonMatrix[theta_, phi_, frac_, track_] := Module[{geo = geometricalOptics`geometryFromRun["RICH1", "LHCb22Upg1"], hit, pnt, d, len, dir, e1, e2, out,
    across, moved, turned},
  {pnt, d, len} = goEmission[frac, track];
  pnt = geo["turn"] . (pnt - goCoc);
  d = geo["turn"] . d;
  dir = RotationMatrix[-phi, d] . (RotationMatrix[theta, Cross[d, {0., 0., 1.} - d[[3]]*d]] . d);
  hit[p_, v_, h_] := geometricalOptics`hitAfterMirror[p, v, goR, {0, 0, 1}, h];
  e1 = Normalize[Cross[dir, {1., 0., 0.}]]; e2 = Cross[dir, e1];
  out = Normalize[hit[pnt, dir, geo["hPlane"] + 1.] - hit[pnt, dir, geo["hPlane"]]];
  across[v_] := v - (v . out)*out;
  moved = Map[across[(hit[pnt + 0.001*#, dir, geo["hPlane"]] - hit[pnt - 0.001*#, dir, geo["hPlane"]])/0.002] &, {e1, e2}];
  turned = Map[across[(hit[pnt, dir + 10.^-6*#, geo["hPlane"]] - hit[pnt, dir - 10.^-6*#, geo["hPlane"]])/(2.*10^-6)] &, {e1, e2}];
  {SingularValueList[moved, 2, Tolerance -> 0], SingularValueList[turned, 2]}];
VerificationTest[
  Module[{new = geometricalOptics`hitsExactParaxialGeometricalOptics, cases, photon, close},
    cases = {{0.05, 0.7, 0.5, {0.124, 0.}}, {0.05, 1.7, 0.5, {0.124, 0.}}, {0.03, 4., 0.9, {0.2, 0.1}}};
    photon = Map[new @@ # &, cases];
    close = new[10.^-7, 1., 0.5];
    {Max[Abs[MapThread[goPhotonMatrix[Sequence @@ #1][[1]] - Reverse[Sort[Abs[Diagonal[#2["Aphoton"]]]]] &, {cases, photon}]]] < 1.*^-5,
      Max[Abs[MapThread[goPhotonMatrix[Sequence @@ #1][[2]] - Reverse[Sort[Abs[Diagonal[#2["Bphoton"]]]]] &, {cases, photon}]]] < 0.01,
      Max[Abs[Map[Diagonal[#["Aphoton"] . #["Dphoton"] - #["Bphoton"] . #["Cphoton"]] - 1 &, photon]]] < 1.*^-9,
      (* a photon on the track: the matrices of the track *)
      Max[Abs[Map[close[#] - close[# <> "photon"] &, {"A", "B", "C", "D"}]]] < 0.001,
      (* the matrices of the track do not depend on the photon, those of the photon do *)
      photon[[1]]["B"] === photon[[2]]["B"], Abs[photon[[1]]["Bphoton"][[1, 1]] - photon[[2]]["Bphoton"][[1, 1]]] > 1.}],
  {True, True, True, True, True, True},
  TestID -> "hitsExactParaxialGeometricalOptics-around-the-photon"
]

(* 2026-12-26: the same function for the optics without window, in RICH1 and RICH2, against the hits calculated by Optica in the reference runs
   of optics.nb: 8 photons for each case. A hit has {x, y} from the centre of the screen, the track, and the wavelength, that gives its emission
   point (17 points from 0.001 to 0.999 of the track path, 0.001 micron apart). The azimuth of Optica is measured in another way: here it is
   found, starting from the nearest of 24 points of the ring, and the hit must be on the ring. In RICH1 split, side H, only the tracks at
   248 mrad: the tracks at 124 mrad end on the mirror L, so there the fraction is measured on another path.
   2026-12-28: the screen of the FTDR optics is component 4 (it was 3): the back of the flat mirror is component 1 *)
goOnRing[{geometry_, screen_, trackY_}] := Module[{run, table, centre, first, theta, hits},
  run = Import[FileNameJoin[{RICHRegression`$ProjectRoot, "tests", "reference", "optics", "LHCb-" <> geometry[[1]] <> "_" <> geometry[[2]] <> "_Ale.wxf"}]];
  (* 2026-12-30: thetaY and thetaX are now thetaTrnsvrs and thetaThrdDim; the stored runs written before have the old names *)
  table = Map[KeyMap[Replace[{"thetaY" -> "thetaTrnsvrs", "thetaX" -> "thetaThrdDim"}]], run["BackTrace"]["TrackTable"]];
  centre = Most[(geometricalOptics`geometryFromRun @@ geometry)["screenCentre"]];
  (* 2026-12-28: counted from the last of the 17 emission points (it was from the first): in the FTDR RICH1 no photon of the first 3 points
     arrives, they hit the back of the flat mirror *)
  first = Max[run["HitsOnTheFS2D"][[All, 4]]] - 0.016;
  theta = table[[1]]["thetaCTrueMean"];
  hits = Select[run["HitsOnTheFS2D"], #[[5]] == screen && (trackY === All || Mod[#[[2]], 1000] == trackY) &];
  Max[Map[Function[hit, Module[{row, d, track, away, phi, slope},
      row = First[Select[table, 10^9 + 1000*Round[1000*#["thetaThrdDim"] - 0.2] + Round[1000*#["thetaTrnsvrs"] - 0.2] == hit[[2]] &]];
      (* optics.nb: thetaTrnsvrs is the angle in the tilt plane of the mirrors: vertical in RICH1, horizontal in RICH2 *)
      d = Normalize[{Tan[row["thetaThrdDim"]], Tan[row["thetaTrnsvrs"]], 1.}];
      If[geometry[[1]] == "RICH2", d = d[[{2, 1, 3}]]];
      track = {ArcSin[d[[2]]], ArcTan[d[[3]], d[[1]]]};
      away[p_] := geometricalOptics`hitsExactParaxialGeometricalOptics[theta, p, 0.001 + 0.998*Round[1000*(hit[[4]] - first)]/16, track, geometry]["exact"] - centre - hit[[1]];
      phi = First[MinimalBy[N[2*Pi*Range[0, 23]/24], Norm[away[#]] &]];
      Do[slope = (away[phi + 10^-5] - away[phi - 10^-5])/(2*10^-5); phi = phi - (slope . away[phi])/(slope . slope), {4}];
      Norm[away[phi]]]], BlockRandom[SeedRandom[20261226]; RandomSample[hits, 8]]]]];
(* the second number is the component of the screen; 2026-12-29: 7 and 8 in the split optics (5 and 6 before the absorbing backs of the flats) *)
VerificationTest[
  Map[goOnRing[#] < 1.*^-8 &, {{{"RICH1", "LHCb35Upg2FTDR"}, 4, All}, {{"RICH1", "LHCb35Upg2Split", "L"}, 7, All},
    {{"RICH1", "LHCb35Upg2Split", "H"}, 8, 248}, {{"RICH2", "LHCb35Upg2FTDR"}, 4, All},
    {{"RICH2", "LHCb35Upg2Split", "L"}, 7, All}, {{"RICH2", "LHCb35Upg2Split", "H"}, 8, All}}],
  {True, True, True, True, True, True},
  TestID -> "hitsExactParaxialGeometricalOptics-against-Optica"
]

(* 2026-12-26: the eight geometries are complete, all numbers; the entrance of the track in the gas is read from the runs too *)
VerificationTest[
  Module[{all = Map[geometricalOptics`geometryFromRun @@ # &, Flatten[Table[{{rich, "LHCb22Upg1"}, {rich, "LHCb35Upg2FTDR"}, {rich, "LHCb35Upg2Split", "L"},
      {rich, "LHCb35Upg2Split", "H"}}, {rich, {"RICH1", "RICH2"}}], 1]]},
    {AllTrue[Flatten[Map[Values, all]], NumericQ], Map[#["zEntrance"] &, all]}],
  {True, {985., 985., 985., 985., 9450., 9450., 9450., 9450.}},
  TestID -> "geometryFromRun-complete"
]

(* 2026-12-26: a wrong name, and the split optics without the side: a printed ERROR and $Failed *)
VerificationTest[
  Block[{Print = (Null &)}, {geometricalOptics`geometryFromRun["RICH1", "noSuchOptics"], geometricalOptics`geometryFromRun["RICH1", "LHCb35Upg2Split"],
    geometricalOptics`hitsExactParaxialGeometricalOptics[0.05, 0., 0.5, {0.124, 0.}, {"RICH1", "LHCb35Upg2Split"}]}],
  {$Failed, $Failed, $Failed},
  TestID -> "geometryFromRun-errors"
]

(* 2026-12-26: the matrices of a track: those of hitsExactParaxialGeometricalOptics; the emission point does not change A and C and changes B and D linearly; the
   formulas of matrixFromPaths, from the three quantities, give the same matrices *)
VerificationTest[
  Module[{geometry = {"RICH2", "LHCb35Upg2Split", "H"}, track = {0.04, 0.09}, m0, m3, m1, close},
    close[a_, b_] := Max[Abs[a - b]/Max[Abs[b]]] < 1.*^-12;
    {m0, m3, m1} = Map[geometricalOptics`trackMatrices[#, track, geometry] &, {0., 0.3, 1.}];
    {close[geometricalOptics`hitsExactParaxialGeometricalOptics[0.03, 1., 0.3, track, geometry][#], m3[#]] & /@ {"A", "B", "C", "D"}, close[m0["A"], m1["A"]], close[m0["C"], m1["C"]],
      close[0.7*m0["B"] + 0.3*m1["B"], m3["B"]], close[0.7*m0["D"] + 0.3*m1["D"], m3["D"]],
      close[geometricalOptics`matrixFromPaths[m3["cosIncidence"], m3["pathGas"], m3["pathScreen"], 0.3,
          (geometricalOptics`geometryFromRun @@ geometry)["rMirr"]][#], m3[#]] & /@ {"A", "B", "C", "D"}}],
  {{True, True, True, True}, True, True, True, True, {True, True, True, True}},
  TestID -> "trackMatrices"
]

(* 2026-12-26: a sequence: one row for each track and emission point, in this order; one number and one track are accepted too *)
VerificationTest[
  Module[{rows = geometricalOptics`matrixSequence[{0., 1.}, {{0.1, 0.}, {0.2, 0.3}}], one = geometricalOptics`matrixSequence[0.5, {0.2, 0.3}],
     mat = geometricalOptics`trackMatrices[0.5, {0.2, 0.3}]},
    {Map[{#["frac"], #["vert"], #["horiz"]} &, rows], Length[one], {one[[1]]["B1"], one[[1]]["D2"]} === {mat["B"][[1, 1]], mat["D"][[2, 2]]}}],
  {{{0., 0.1, 0.}, {1., 0.1, 0.}, {0., 0.2, 0.3}, {1., 0.2, 0.3}}, 1, True},
  TestID -> "matrixSequence"
]

(* 2026-12-26: the parameterization, for the eight optics over the angles of their tracks: on 40 tracks that are not in the fit, of both signs of the
   angle across the plane of the mirrors, B is right within 3 mm/rad (0.15 mm for 50 mrad) with order 2 and 0.4 mm/rad with order 3.
   2027-01-02: in RICH2 split the border between L and H is at 40 mrad (it was 23) *)
VerificationTest[
  BlockRandom[
    Module[{cases = {{{"RICH1", "LHCb22Upg1"}, 0., 0.25}, {{"RICH1", "LHCb35Upg2FTDR"}, 0., 0.25}, {{"RICH1", "LHCb35Upg2Split", "L"}, 0., 0.13},
         {{"RICH1", "LHCb35Upg2Split", "H"}, 0.13, 0.25}, {{"RICH2", "LHCb22Upg1"}, 0., 0.12}, {{"RICH2", "LHCb35Upg2FTDR"}, 0., 0.12},
         {{"RICH2", "LHCb35Upg2Split", "L"}, 0., 0.04}, {{"RICH2", "LHCb35Upg2Split", "H"}, 0.04, 0.12}}, error},
      error[{geometry_, from_, to_}, order_] := Module[{first = geometry[[1]] === "RICH1", grid, some, fit},
        grid = Tuples[{Subdivide[from, to, 7], Subdivide[0., If[first, 0.3, 0.1], 7]}];
        some = Table[{RandomReal[{from, to}], RandomReal[If[first, {-0.3, 0.3}, {-0.1, 0.1}]]}, {40}];
        If[! first, {grid, some} = {Map[Reverse, grid], Map[Reverse, some]}];
        fit = geometricalOptics`matrixParameterization[grid, geometry, order];
        Max[Map[Abs[geometricalOptics`matrixFromFit[fit, 0.3, #]["B"] - geometricalOptics`trackMatrices[0.3, #, geometry]["B"]] &, some]]];
      {Max[Map[error[#, 2] &, cases]] < 3., Max[Map[error[#, 3] &, cases]] < 0.4}],
    RandomSeeding -> 20261226],
  {True, True},
  TestID -> "matrixParameterization-all-optics"
]

(* 2026-12-26: a track outside the angles of the fit gives a message, and a result *)
VerificationTest[
  Module[{fit = geometricalOptics`matrixParameterization[Tuples[{Subdivide[0., 0.2, 5], Subdivide[0., 0.2, 5]}]]},
    MatrixQ[geometricalOptics`matrixFromFit[fit, 0.5, {0.25, 0.}]["B"], NumericQ]],
  True,
  {geometricalOptics`matrixFromFit::range},
  TestID -> "matrixFromFit-range"
]

(* the matrix with the window, parallel to the screen and not: against the numerical derivatives of hitAfterMirrorWindow *)
VerificationTest[
  Map[Function[plateNormal, Module[{start = {100, -300, 500}, n = {1/10, 1/5, 1}, plate, m, pos, eps = 10^-8, e = IdentityMatrix[4]},
      plate = N[{plateNormal, 8, 147/100}, 40];
      m = geometricalOptics`matrixAfterMirrorWindow[N[start, 40], N[{1/10, 1/5, 1}, 40], 3650, n, 1800, plate];
      pos[w_] := m["frameOut"] . (geometricalOptics`hitAfterMirrorWindow[start + w[[1 ;; 2]] . m["frameIn"], m["dirIn"] + w[[3 ;; 4]] . m["frameIn"],
          3650, n, 1800, plate] - m["hit"]);
      Max[Abs[Transpose[Table[(pos[eps*e[[j]]] - pos[-eps*e[[j]]])/(2*eps), {j, 4}]] - Join[m["A"], m["B"], 2]]] < 1.*^-6]],
    {{1/10, 1/5, 1}, {3/10, -1/5, 1}}],
  {True, True},
  TestID -> "matrixAfterMirrorWindow-derivatives"
]

(* a window with the index of the gas changes nothing; the best screen for one track, only moved, is about 8*(1-1/1.468)=2.6 mm farther
   with the window (a little more, since the light is not perpendicular to it) *)
VerificationTest[
  Module[{track = goTrack[0.25, 0.], error, move},
    error[plate_] := geometricalOptics`emissionPointError[track[[1]], track[[2]], 0.05, 1000., goR, {0, 0, 1}, goScreen[[3]], plate];
    move[plate_] := geometricalOptics`bestScreen[{track}, 0.05, 1000., goR, {0, 0, 1}, goScreen, None, plate]["move"];
    {Abs[error[{{0, 0, 1}, 8., 1.}] - error[None]] < 1.*^-10, Abs[error[{{0, 0, 1}, 8., goIndex}] - error[None]] > 0.005,
      2.4 < move[None] - move[{{0, 0, 1}, 8., goIndex}] < 3.2}],
  {True, True, True},
  TestID -> "errors-and-best-screen-with-window"
]

(* 2026-12-29: swap, one function for the whole project, in base.wl: no other source file defines it; one pair (also as in calcFocusingError
   of geometricalOptics.nb: Map[swap[#]&, pairs]), and a list of pairs, also of two *)
VerificationTest[
  {FileNameTake /@ Select[FileNames["*.wl", FileNameJoin[{RICHRegression`$ProjectRoot, "src"}]],
     StringContainsQ[Import[#, "Text"], RegularExpression["(?m)^swap\\[[^\\n]*:?="]] &],
   base`swap[{1, 2}], Map[base`swap[#] &, {{1, 2}, {3, 4}, {5, 6}}], base`swap[{{1, 2}, {3, 4}, {5, 6}}], base`swap[{{1, 2}, {3, 4}}], base`swap[{}]},
  {{"base.wl"}, {2, 1}, {{2, 1}, {4, 3}, {6, 5}}, {{2, 1}, {4, 3}, {6, 5}}, {{2, 1}, {4, 3}}, {}},
  TestID -> "swap-defined-once"
]

(* 2026-12-29: taylorSeries does not use the public t: the same result with a value for t, and a t in the expression stays *)
VerificationTest[
  Block[{geometricalOptics`t, goA, goB, goX, goY},
    {Expand[geometricalOptics`taylorSeries[Sin[goX + goY], {goX, goY}, {0, 0}, 3] - (goX + goY - (goX + goY)^3/6)],
     Expand[geometricalOptics`taylorSeries[Exp[geometricalOptics`t*goX], {goX}, {0}, 2] - (1 + geometricalOptics`t*goX + geometricalOptics`t^2*goX^2/2)],
     Expand[geometricalOptics`taylorSeries[goX^2*goY, {goX, goY}, {goA, goB}, 1] - (goA^2*goB + 2*goA*goB*(goX - goA) + goA^2*(goY - goB))],
     geometricalOptics`t = 5; Expand[geometricalOptics`taylorSeries[Sin[goX + goY], {goX, goY}, {0, 0}, 3] - (goX + goY - (goX + goY)^3/6)]}],
  {0, 0, 0, 0},
  TestID -> "taylorSeries-local-variable"
]
