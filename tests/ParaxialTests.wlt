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

(* 2026-12-27: the matrices from the photons of a run (paraxialRaysMatrix). The photons are made here: a ring of prHalfAngle around a
   track that starts at the distance ptL from the mirror and ends on it, 5 emission points and 12 azimuths, on the same mirror *)
prRays[track_, half_] := Module[{u = Normalize[track], entrance, len, frame},
  entrance = -ptL*u;
  len = Norm[ptTrace[{{entrance, u}}][[1, 1, 2]] - entrance];
  frame = paraxialFrame[u];
  {entrance, u, len, Flatten[Table[Module[{e = entrance + f*len*u, v = Cos[half]*u + Sin[half]*{Cos[a], Sin[a]} . frame, tr},
      tr = First[ptTrace[{{e, v}}]];
      {e, v, Normalize[tr[[2, 2]] - tr[[2, 1]]], tr[[2, 2]]}], {f, {0.001, 0.25, 0.5, 0.75, 0.999}}, {a, 0., 2*Pi - 0.1, Pi/6}], 1]}];

(* against the exact formulas, at three emission points (f = 1: on the mirror, L = 0); absolute values as in the test above. The
   ring of 5 mrad is nearly paraxial; the one of 51 mrad (C4F10) is not: all within 0.006 *)
VerificationTest[
  Table[Module[{half = ring[[1]], tol = ring[[2]], r, m, row, exact},
      r = prRays[ptU, half];
      m = paraxialRaysMatrix[r[[4]], r[[2]], r[[1]]];
      row = <|"matrix" -> m, "pathGas" -> r[[3]], "hit" -> Missing["NoHit"]|>;
      exact[p_, f_] := {1 - ptD*p, (1 - f)*ptL + ptD - (1 - f)*ptL*ptD*p, -p, 1 - (1 - f)*ptL*p};
      Max[Table[With[{at = paraxialRaysAt[row, f], e1 = exact[2/(ptR*Cos[ptInc]), f], e2 = exact[2*Cos[ptInc]/ptR, f]},
          (* A, D: absolute differences; B, C: relative *)
          {Abs[Abs[at["A"][[1, 1]]] - Abs[e1[[1]]]], Abs[Abs[at["A"][[2, 2]]] - Abs[e2[[1]]]],
            Abs[Abs[at["B"][[1, 1]]/e1[[2]]] - 1], Abs[Abs[at["B"][[2, 2]]/e2[[2]]] - 1],
            Abs[Abs[at["C"][[1, 1]]/e1[[3]]] - 1], Abs[Abs[at["C"][[2, 2]]/e2[[3]]] - 1],
            Abs[Abs[at["D"][[1, 1]]] - Abs[e1[[4]]]], Abs[Abs[at["D"][[2, 2]]] - Abs[e2[[4]]]]}], {f, {0., 0.5, 1.}}]] < tol],
    {ring, {{0.005, 5.*^-5}, {0.051, 0.006}}}],
  {True, True},
  TestID -> "paraxial-rays-tilted-spherical-mirror"
]

(* the same matrix as the displaced rays (paraxialMatrix), signs and elements 12 and 21 included, for a track out of the tilt plane;
   too few photons, or one emission point only: no matrix *)
VerificationTest[
  Module[{r = prRays[{1., 0.15, 0.2}, 0.005], m, d},
    m = paraxialRaysMatrix[r[[4]], r[[2]], r[[1]]];
    d = paraxialMatrix[ptTrace, r[[1]], r[[2]]];
    {Max[Abs[m["A"] - d["A"]]] < 1.*^-4, Max[Abs[m["B0"] - d["B"]]] < 0.1, Max[Abs[m["C"] - d["C"]]] < 1.*^-7, Max[Abs[m["D0"] - d["D"]]] < 1.*^-4,
      Abs[m["A"][[1, 2]]] > 0.001, Norm[m["fitHit"] - d["hit"]] < 0.1, Abs[m["normal"] . d["normal"] - 1] < 1.*^-6,
      paraxialRaysMatrix[Take[r[[4]], 10], r[[2]], r[[1]]], paraxialRaysMatrix[Join[Take[r[[4]], 12], Take[r[[4]], 12]], r[[2]], r[[1]]]}],
  {True, True, True, True, True, True, True, Missing["FewPhotons"], Missing["TooFewDifferentPhotons"]},
  TestID -> "paraxial-rays-against-displaced-rays"
]

(* the fit over the tracks: rows built from known polynomials of order 2 must come back, also for a track not in the fit and for
   the opposite thetaThrdDim (the elements 12, 21 and x of the hit change sign). One row is a track that arrives on the other mirror half (no
   hit, another path): it must not change the path of the fit. Too few tracks: no fit *)
VerificationTest[
  Module[{rowOf, rows, fit, few, at, exact},
    rowOf[ty_, tx_] := <|"track" -> 1, "half" -> "H", "thetaTrnsvrs" -> ty, "thetaThrdDim" -> tx, "photons" -> 60,
      "pathGas" -> 900. + 50*ty - 30*tx^2, "hit" -> {1500. + 100*ty, 1300. - 200*tx^2, 1700.*tx + 90*tx*ty},
      "matrix" -> <|"A" -> {{0.1 + ty, 0.2*tx}, {0.3*tx, 0.2 - tx^2}}, "B0" -> {{1700. + 300*ty^2, 50*tx*ty}, {40*tx, 1800. - 200*ty}},
        "C" -> {{-0.0005, 0.0001*tx}, {0., -0.0006 + 0.0001*ty}}, "D0" -> {{0.7, tx}, {-tx, 0.8 + ty^2}},
        "direction" -> Normalize[{0.6 + 0.1*ty, 0.8, 0.5*tx}], "normal" -> {0.6, 0.8, 0.}|>|>;
    rows = Map[rowOf @@ # &, Tuples[{{0.13, 0.18, 0.23}, {0., 0.1, 0.2}}]];
    rows[[1, "hit"]] = Missing["NoHit"]; rows[[1, "pathGas"]] = 890.;
    Block[{Print = Null &}, fit = paraxialRaysFit[<|"rows" -> rows|>, 2]; few = paraxialRaysFit[<|"rows" -> rows|>, 3]];
    at = paraxialRaysFromFit[fit, "H", 0.4, {0.2, -0.15}];
    exact = rowOf[0.2, -0.15];
    {Max[Abs[at["A"] - paraxialRaysAt[exact, 0.4]["A"]]] < 1.*^-9, Max[Abs[at["B"] - paraxialRaysAt[exact, 0.4]["B"]]] < 1.*^-6,
      Max[Abs[at["C"] - exact["matrix"]["C"]]] < 1.*^-12, Max[Abs[at["D"] - paraxialRaysAt[exact, 0.4]["D"]]] < 1.*^-9,
      Max[Abs[at["hit"] - exact["hit"]]] < 1.*^-6, Abs[at["pathGas"] - exact["pathGas"]] < 1.*^-6,
      Max[Values[fit["H"]["largestErrors"]]] < 1.*^-6, few["H"], paraxialRaysFromFit[fit, "L", 0.4, {0.2, 0.}]}],
  {True, True, True, True, True, True, True, Missing["FewTracks"], Missing["NoFit"]},
  TestID -> "paraxial-rays-fit-over-the-tracks"
]

(* one Cherenkov angle only: photons of 3 angles, around 2 tracks; the wavelength, another one at each emission point (the label that
   the source adds), must not matter *)
VerificationTest[
  Module[{tracks = Map[<|"trackDir" -> Normalize[#]|> &, {{1., 0.1, 0.}, {1., 0.2, 0.1}}], photons, kept, one},
    photons = Flatten[Table[Module[{u = tracks[[i, "trackDir"]], e},
        e = (1000. + 100*k)*u;
        <|"track" -> i, "E" -> e, "V" -> e + 800*(Cos[angle]*u + Sin[angle]*{Cos[a], Sin[a]} . paraxialFrame[u]), "angle" -> angle, "wavelength" -> 0.3 + k/1000|>],
      {i, 2}, {k, 5}, {angle, {0.0505, 0.0512, 0.0523}}, {a, 0., 6., 0.5}]];
    Block[{Print = Null &}, kept = paraxialRaysOneAngle[photons, tracks]];
    one = Select[photons, #["angle"] == 0.0512 &];
    {kept === one, Length[Union[one[[All, "wavelength"]]]], paraxialRaysOneAngle[one, tracks] === one}],
  {True, 5, True},
  TestID -> "paraxial-rays-one-cherenkov-angle"
]

(* 2026-12-27: the paraxial hit of a photon (paraxialRaysHit, used by hitsExactParaxialFromOPTICA), with the matrix of the displaced rays, against the
   exact hit, for a track out of the tilt plane: no difference on the track; on a ring it is of second order, 4 times larger for a double angle *)
VerificationTest[
  Module[{u = Normalize[{1., 0.15, 0.2}], start, m, largest},
    start = -ptL*u;
    m = paraxialMatrix[ptTrace, start, u];
    largest[half_] := Max[Table[With[{v = Cos[half]*u + Sin[half]*{Cos[a], Sin[a]} . paraxialFrame[u]},
        Norm[paraxialRaysHit[m, u, v] - ptTrace[{{start, v}}][[1, -1, 2]]]], {a, 0., 6., 0.5}]];
    {largest[0.] < 1.*^-6, largest[0.005] < 0.05, 3.5 < largest[0.02]/largest[0.01] < 4.5}],
  {True, True, True},
  TestID -> "paraxial-hit-of-a-photon"
]

(* 2026-12-28: from the hit back to {thetaC, phiC} (thetaPhiFromHitParaxial). 1: the paraxial hit gives back the angles of the photon,
   exactly, with the axes of the quartic written out here (trackDir x z, and its cross product with the track). 2: the exact hit gives
   thetaC with an error of second order, 4 times larger for a double angle, small at 5 mrad *)
VerificationTest[
  Module[{u = Normalize[{1., 0.15, 0.2}], start, m, ePerp, eThird, photon, back, largest},
    start = -ptL*u;
    m = paraxialMatrix[ptTrace, start, u];
    ePerp = Normalize[Cross[u, {0, 0, 1}]]; eThird = Normalize[Cross[ePerp, u]];
    photon[theta_, phi_] := Cos[theta]*u + Sin[theta]*(Cos[phi]*ePerp + Sin[phi]*eThird);
    back = Table[paraxialRaysAngles[m, paraxialRaysHit[m, u, photon[0.05, phi]]] - {0.05, phi}, {phi, -3., 3., 0.5}];
    largest[theta_] := Max[Table[Abs[First[paraxialRaysAngles[m, ptTrace[{{start, photon[theta, phi]}}][[1, -1, 2]]]] - theta], {phi, -3., 3., 0.5}]];
    {Max[Abs[back]] < 1.*^-9, largest[0.005] < 0.00001, 3.5 < largest[0.02]/largest[0.01] < 4.5}],
  {True, True, True},
  TestID -> "paraxial-angles-from-the-hit"
]

(* the same through the matrices of a run (row of the track) at an emission point along the track, a list of hits, and what is missing;
   then the comparison with made-up results of the quartic: the paraxial hits have no paraxial error, and the azimuth near Pi is
   compared without a jump of 2 Pi *)
VerificationTest[
  Module[{ty = 0.15, tx = 0.2, u, r, row, results, at, phis, hits, angles, backTrace, compared, sign},
    u = Normalize[{1., Tan[ty], Tan[tx]}];
    r = prRays[u, 0.05];
    row = <|"track" -> 1, "half" -> "M", "thetaTrnsvrs" -> ty, "thetaThrdDim" -> tx, "pathGas" -> r[[3]], "hit" -> ptTrace[{{r[[1]], u}}][[1, -1, 2]],
      "matrix" -> paraxialRaysMatrix[r[[4]], u, r[[1]]]|>;
    results = <|"rows" -> {row}|>;
    at = paraxialRaysAt[row, 0.3];
    phis = {0.4, 2., Pi - 1.*^-12, -1.};
    (* paraxialFrame: its first axis is opposite to the one of the quartic *)
    hits = Map[paraxialRaysHit[at, u, Cos[0.05]*u + Sin[0.05]*{-Cos[#], Sin[#]} . paraxialFrame[u]] &, phis];
    angles = thetaPhiFromHitParaxial[hits, {ty, tx}, results, "M", 0.3, 1];
    backTrace = <|"f" -> 0.3, "tracks" -> {<|"thetaTrnsvrs" -> ty, "thetaThrdDim" -> tx|>},
      "rows" -> MapThread[<|"track" -> 1, "pri" -> "M", "fTrue" -> 0.3, "phiCTrue" -> #2, "thetaCTrue" -> 0.05, "window" -> False, "hit" -> #1,
          "dThetaF" -> 0.001, "dPhiF" -> 0.|> &, {hits, phis}]|>;
    compared = thetaPhiParaxialQuartic[backTrace, results];
    {Max[Abs[angles[[All, 1]] - 0.05]] < 1.*^-9, Max[Abs[Sin[angles[[All, 2]] - phis]]] < 1.*^-9,
      thetaPhiFromHitParaxial[hits[[1]], {ty, tx}, results, "M", 0.3, 1] === angles[[1]],
      thetaPhiFromHitParaxial[{hits[[1]], Missing["NoHit"]}, {ty, tx}, results, "M", 0.3, 1][[2]],
      thetaPhiFromHitParaxial[hits[[1]], {ty, tx}, results, "H", 0.3, 1], thetaPhiFromHitParaxial[hits[[1]], {ty, tx}, Missing["FewTracks"], "M", 0.3, 1],
      Max[Abs[compared["photons"][[All, "dThetaParaxial"]]]] < 1.*^-9, Max[Abs[compared["photons"][[All, "dPhiParaxial"]]]] < 1.*^-9}],
  {True, True, True, Missing["NoHit"], Missing["NoMatrix"], Missing["NoMatrix"], True, True},
  TestID -> "paraxial-angles-of-a-run"
]

(* 2026-12-28: the second order (paraxialRaysSecondAt, and thetaPhiFromHitParaxial with order 2), from the photon traces of 12 tracks on the
   tilted mirror, with the screen turned by 0.3 rad. The true emission point is assumed, so each error is an error of the expansion.
   ptLargest: the largest error on thetaC (rad), first and second order, for a track with photons at the angle half *)
ptRow[ty_, tx_] := Module[{r = prRays[{1., Tan[ty], Tan[tx]}, 0.051]},
  <|"track" -> 1, "half" -> "M", "thetaTrnsvrs" -> ty, "thetaThrdDim" -> tx, "photons" -> 60, "pathGas" -> r[[3]],
    "hit" -> ptTrace[{{r[[1]], r[[2]]}}][[1, -1, 2]], "matrix" -> paraxialRaysMatrix[r[[4]], r[[2]], r[[1]]]|>];
ptLargest[ty_, tx_, half_, matrices_] := Module[{u = Normalize[{1., Tan[ty], Tan[tx]}], r, ePerp, eThird, errors},
  r = prRays[{1., Tan[ty], Tan[tx]}, half];
  ePerp = Normalize[Cross[u, {0, 0, 1}]]; eThird = Normalize[Cross[ePerp, u]];
  (* {thetaC, phiC, times thetaC to have the size of an angle} against the true ones, for the 60 photons *)
  errors[order_] := Max /@ Transpose[Map[Module[{f = Norm[#[[1]] - r[[1]]]/r[[3]], back},
      back = thetaPhiFromHitParaxial[#[[4]], {ty, tx}, matrices, "M", f, order];
      {Abs[back[[1]] - half], half*Abs[Sin[back[[2]] - ArcTan[#[[2]] . ePerp, #[[2]] . eThird]]]}] &, r[[4]]]];
  {errors[1], errors[2]}];

VerificationTest[
  Module[{rows, results, fit, one, other, inFit, noHit},
    rows = Map[ptRow @@ # &, Tuples[{{0.12, 0.17, 0.22, 0.27}, {0., 0.1, 0.2}}]];
    results = <|"rows" -> rows|>;
    Block[{Print = Null &}, fit = paraxialRaysFit[results, 3]];
    one = ptLargest[0.17, 0.1, 0.051, results];        (* the terms of the track itself, the Cherenkov angle of the fit *)
    other = ptLargest[0.17, 0.1, 0.030, results];      (* another Cherenkov angle *)
    inFit = ptLargest[0.2, -0.15, 0.051, fit];         (* a track that is not in the fit, on the other side of the tilt plane *)
    noHit = <|"rows" -> {Append[rows[[1]], "hit" -> Missing["NoHit"]]}|>;
    {Max[one[[1]]] > 3.*^-4, Max[one[[2]]] < 0.08*Max[one[[1]]], Max[other[[2]]] < 0.12*Max[other[[1]]], Max[inFit[[2]]] < 0.12*Max[inFit[[1]]],
      paraxialRaysAt[First[noHit["rows"]], 0.5]["second"],
      (* order 2 is what is used without the last argument *)
      thetaPhiFromHitParaxial[rows[[5, "hit"]] + {1., 60., 30.}, {0.17, 0.1}, results, "M", 0.5] ===
        thetaPhiFromHitParaxial[rows[[5, "hit"]] + {1., 60., 30.}, {0.17, 0.1}, results, "M", 0.5, 2]}],
  {True, True, True, True, Missing["NoSecondOrder"], True},
  TestID -> "paraxial-angles-second-order"
]

(* 2026-12-29: the order of the fit over the tracks. 20 tracks as those of a split mirror (4 thetaTrnsvrs, 5 thetaThrdDim). With order 3 the element 22 of A
   has no term thetaThrdDim^4, and each thetaThrdDim is off by the same amount at all thetaTrnsvrs; order 4 has it.
   Then the order that Automatic takes: 4 for the 20 tracks; 3 with only 2 thetaThrdDim (not 0); 2 with 3 thetaTrnsvrs; 2 if only 6 of the 20 tracks have
   a hit on the screen (without the hit there is no second order) *)
VerificationTest[
  Module[{rows, few, fit3, fit4, a22, off, order, middle = ptRow[0.19, 0.17], error},
    rows = Map[ptRow @@ # &, Tuples[{{0.12, 0.17, 0.22, 0.27}, {0., 0.07, 0.14, 0.21, 0.28}}]];
    (* only 6 tracks, with 3 thetaTrnsvrs and 2 thetaThrdDim, keep their hit *)
    few = MapIndexed[If[MemberQ[{1, 5, 6, 10, 11, 15}, First[#2]], #1, Append[#1, "hit" -> Missing["NoHit"]]] &, rows];
    Block[{Print = Null &},
      {fit3, fit4} = {paraxialRaysFit[<|"rows" -> rows|>, 3], paraxialRaysFit[<|"rows" -> rows|>, 4]};
      order[some_] := paraxialRaysFit[<|"rows" -> some|>, Automatic]["M"]["order"];
      (* fit - rays for A22: a line for each thetaTrnsvrs, a column for each thetaThrdDim *)
      off[fit_] := Partition[Map[paraxialRaysFromFit[fit, "M", 0.5, {#["thetaTrnsvrs"], #["thetaThrdDim"]}]["A"][[2, 2]] - #["matrix"]["A"][[2, 2]] &, rows], 5];
      (* a track that is not in the fit: the error on the element 22 of B (mm/rad) *)
      error[fit_] := Abs[paraxialRaysFromFit[fit, "M", 0.5, {0.19, 0.17}]["B"][[2, 2]] - paraxialRaysAt[middle, 0.5]["B"][[2, 2]]];
      {Length[fit3["M"]["evenPowers"]], Length[fit4["M"]["evenPowers"]], Length[fit4["M"]["oddPowers"]], Max[fit4["M"]["evenPowers"][[All, 1]]],
        Max[Abs[off[fit4]]] < 0.2*Max[Abs[off[fit3]]], error[fit4] < 0.2*error[fit3],
        fit4["M"]["largestErrors"]["hit"] < 0.3*fit3["M"]["largestErrors"]["hit"],
        {order[rows], order[Select[rows, MemberQ[{0.07, 0.14}, #["thetaThrdDim"]] &]], order[Take[rows, 15]], order[few]},
        paraxialRaysFit[<|"rows" -> rows|>, Automatic] === fit4}]],
  {6, 8, 6, 3, True, True, True, {4, 3, 2, 2}, True},
  TestID -> "paraxial-fit-order"
]

(* 2026-12-28: photons of tracks outside the angles of the fit: counted in "extrapolated", one line in the table and no message for each
   track. Three tracks, two outside; paraxialRaysFromFit called alone still prints its message *)
VerificationTest[
  Module[{fit, tracks, backTrace, compared, lines = {}, record},
    record = Function[Null, AppendTo[lines, StringJoin[ToString /@ {##}]]];
    Block[{Print = Null &}, fit = paraxialRaysFit[<|"rows" -> Map[ptRow @@ # &, Tuples[{{0.12, 0.17, 0.22}, {0., 0.1, 0.2}}]]|>, 2]];
    tracks = {<|"thetaTrnsvrs" -> 0.2, "thetaThrdDim" -> 0.1|>, <|"thetaTrnsvrs" -> 0.23, "thetaThrdDim" -> 0.1|>, <|"thetaTrnsvrs" -> 0.2, "thetaThrdDim" -> 0.21|>};
    backTrace = <|"f" -> 0.5, "tracks" -> tracks,
      "rows" -> Map[<|"track" -> #, "pri" -> "M", "fTrue" -> 0.5, "phiCTrue" -> 0.4, "thetaCTrue" -> 0.05, "window" -> False,
          "hit" -> ptRow[tracks[[#]]["thetaTrnsvrs"], tracks[[#]]["thetaThrdDim"]]["hit"] + {0., 60., 30.}, "dThetaF" -> 0.001, "dPhiF" -> 0.|> &, {1, 2, 2, 3}]|>;
    Block[{Print = record},
      compared = thetaPhiParaxialQuartic[backTrace, fit];
      thetaPhiParaxialQuarticPrint[compared];
      paraxialRaysFromFit[fit, "M", 0.5, {0.23, 0.1}]];
    {compared["extrapolated"], AllTrue[compared["photons"], NumericQ[#["dThetaSecond"]] &],
      Count[lines, l_ /; StringContainsQ[l, "3 photons of 2 tracks are outside"]], Count[lines, l_ /; StringContainsQ[l, "paraxialRaysFromFit: the track"]]}],
  {{{2, "M", 2}, {3, "M", 1}}, True, 1, 1},
  TestID -> "paraxial-angles-extrapolated-photons"
]

(* 2026-12-31: the numbers of the printed tables: always decimal and on one line, also the very small ones (they were written with a power
   of 10, on more lines). The line of the fit has no line breaks *)
VerificationTest[
  Module[{lines = {}},
    Block[{Print = Function[Null, AppendTo[lines, StringJoin[ToString /@ {##}]]]},
      paraxialRaysFit[<|"rows" -> Map[ptRow @@ # &, Tuples[{{0.12, 0.17, 0.22}, {0., 0.1, 0.2}}]]|>, 2]];
    {paraxialNumber[4.89514*^-7, 7], paraxialNumber[-1.3*^-6, 3], paraxialNumber[-0.0005693, 7], paraxialNumber[1817.04, 1], paraxialNumber[Missing[], 2],
      Map[paraxialDigits[#, 2] &, {4.89514*^-7, 0.204, 0.0761, -1234.5, 0., Missing[]}],
      Length[lines] > 0, AllTrue[lines, StringFreeQ[#, "\n"] &]}],
  {"0.0000005", "0.000", "-0.0005693", "1817.0", "-", {"0.00000049", "0.20", "0.076", "-1235", "0", "-"}, True, True},
  TestID -> "paraxial-numbers-on-one-line"
]
