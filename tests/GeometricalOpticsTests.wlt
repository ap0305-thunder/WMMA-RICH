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

(* 2026-12-26: after the load only the reference data of the 2022 mirrors and screen have a value. Before, 14 variables of the examples of
   the package had one too (rule, sol, eq, rot, ...) *)
VerificationTest[
  Select[Names["geometricalOptics`*"], ToExpression[#, InputForm, OwnValues] =!= {} &],
  {"center", "centerSpheMirr", "tiltPlanMirr", "tiltScreen", "tiltScreenDegree", "xPlanMirr", "zPlanMirr"},
  SameTest -> (Map[Last[StringSplit[#, "`"]] &, #1] === #2 &),
  TestID -> "geometricalOptics-leaves-no-values"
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

(* 2026-12-26: one photon in RICH1 2022, exact and paraxial. The exact point against the trace goTrace, with the geometry written again here
   from the numbers in the LHCb frame; the fraction 1 is on the mirror; the paraxial point: its difference from the exact one is of second
   order (4 times smaller for half of the Cherenkov angle); the matrices: B changes along the track by -(path)*A, A and C do not change *)
goEmission[frac_, {v_, h_}] := Module[{entrance = 1099.*{Tan[h], Tan[v]/Cos[h], 1.}, dir = {Cos[v]*Sin[h], Sin[v], Cos[v]*Cos[h]}, w, path},
  w = entrance - {0., 932.897, -1493.285};
  path = -w . dir + Sqrt[(w . dir)^2 - w . w + goR^2];
  {goRotate . (w + frac*path*dir), goRotate . dir, path}];
VerificationTest[
  Module[{tracks = {{0.124, 0.}, {0.25, 0.3}, {0.05, -0.2}}, new = geometricalOptics`hitExactParaxial, exact, half, whole, first, last},
    exact = Table[Module[{pnt, d, len, zPart, dir},
        {pnt, d, len} = goEmission[frac, track];
        (* phi = 0: the part of the z axis perpendicular to the track; then turned around the track *)
        zPart = Normalize[{0., 0., 1.} - d[[3]]*d];
        dir = RotationMatrix[-phi, d] . (RotationMatrix[0.05, Cross[d, zPart]] . d);
        Norm[new[0.05, phi, frac, track]["exact"] - Most[goTrace[pnt, dir, goR, {0, 0, 1}, {0., 0., 1685.823}]]]],
      {track, tracks}, {frac, {0., 0.5, 1.}}, {phi, {0., 1., 4.}}];
    whole = Table[Norm[Subtract @@ Lookup[new[0.02, phi, 0.5], {"exact", "paraxial"}]], {phi, {0., 1., 4.}}];
    half = Table[Norm[Subtract @@ Lookup[new[0.01, phi, 0.5], {"exact", "paraxial"}]], {phi, {0., 1., 4.}}];
    first = new[0.05, 0., 0.]; last = new[0.05, 0., 1.];
    {Max[exact] < 0.002, Max[Abs[whole/half - 4]] < 0.2, Norm[goEmission[1., tracks[[2]]][[1]]] - goR < 1.*^-9,
      Max[Abs[last["B"] - (first["B"] - goEmission[0., tracks[[1]]][[3]]*first["A"])]] < 0.001,
      Max[Abs[{last["A"] - first["A"], last["C"] - first["C"]}]] < 1.*^-9,
      new[0.05, 1., 0.5] === new[0.05, 1., 0.5, {0.124, 0.}]}],
  {True, True, True, True, True, True},
  TestID -> "hitExactParaxial-2022"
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
