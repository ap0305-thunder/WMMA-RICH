(* ::Package:: *)

(* ThetaPhiFromHitTests.wlt -- tests of thetaPhiFromHit (src/thetaPhiFromHit.wl), 2026-12-30. Fast, no Optica: the optics are made here
   (a spherical mirror, a flat mirror, a quartz window, a photodetector plane) and the photons are traced here, so the true thetaC and
   phiC of each hit are known. The same with real optics: headless runs of optics.nb. *)

Get[FileNameJoin[{DirectoryName[$InputFileName], "RegressionHelpers.wl"}]];

VerificationTest[
  Scan[Get[FileNameJoin[{RICHRegression`$ProjectRoot, "src", #}]] &,
    {"quarticBackTrace.wl", "quarticBackTraceOptics.wl", "paraxialMatrixOptics.wl", "thetaPhiFromHit.wl"}];
  {Options[thetaPhiFromHit], StringQ[thetaPhiFromHit::usage]},
  {{"Method" -> "SecondOrder", "Matrices" -> "Fit", "Mirror" -> Automatic, "Compiled" -> True}, True},
  TestID -> "thetaPhiFromHit-loads"
]

(* THE OPTICS OF THE TEST, with the names of the definition files. A point is {z, y, x}: along the beam, tilt plane, across.
   tpM: one primary mirror and the window; tpSplit: two halves, the photons with y > 430 on the primary go to H. Each half has another radius
   and another plane. tpM[body] and tpSplit[body] evaluate body with these variables, and with tpTrace in the place of Optica *)
SetAttributes[{tpM, tpSplit}, HoldFirst];
tpM[body_] := Block[{detectorFamily = "LHCb", whichOptics = "test", zFrstEmission = 1000., defaultWavLen = 0.3, raysFit,
    zVrtxPriMir = 2200., xVrtxPriMir = 400., radiusPriMir = 3650., tiltPriMir = -0.25,
    zSecMir = 1422., xSecMir = 1024., tiltSecMir = 0.184, radiusSecMir = 0.,
    zScreen = 1747., xScreen = 1587., tiltScreen = 1.0, useQuartzPlate = True, quartzPlateNumber = 3, quartzPlateThick = 8.,
    tiltScreenAddToQuartzPlateDegrees = 0., onThePriMirror = tpAt[1], onTheSecMirror = tpAt[2], onTheTerMirror = tpAt[0], onTheFS = tpAt[4],
    tpComponents = <|"M" -> {1, 2, 3, 4}|>, hitsFromOPTICATrace = tpTrace, opticsWithoutMirrorBack = Identity, RICHCheckGasIndex = (True &),
    radiatorGasOpticaIndex = (1.0013 &), nRefrFQrtz = (1.48 &), trackGeometryComponentNumbers = tpNumbers}, body];
tpSplit[body_] := Block[{detectorFamily = "LHCb", whichOptics = "LHCb35Upg2Split", zFrstEmission = 1000., defaultWavLen = 0.3, raysFit, useQuartzPlate = False,
    centerPriMirL = {2200. - 3650.*Cos[0.25], 400. + 3650.*Sin[0.25]}, radiusPriMirL = 3650.,
    centerPriMirH = {2200. - 3000.*Cos[0.30], 400. + 3000.*Sin[0.30]}, radiusPriMirH = 3000.,
    zSecMirL = 1422., xSecMirL = 1024., tiltSecMirL = 0.184, radiusSecMirL = 0., zSecMirH = 1500., xSecMirH = 1100., tiltSecMirH = 0.184, radiusSecMirH = 0.,
    zScreenL = 1747., xScreenL = 1587., tiltScreenL = 1.0, zScreenH = 1650., xScreenH = 1500., tiltScreenH = 1.1,
    onThePriMirrorL = tpAt[1], onThePriMirrorH = tpAt[2], onTheSecMirrorL = tpAt[3], onTheSecMirrorH = tpAt[4], onTheTerMirrorL = tpAt[0], onTheTerMirrorH = tpAt[0],
    onTheFSL = tpAt[5], onTheFSH = tpAt[6], tpComponents = <|"L" -> {1, 3, 0, 5}, "H" -> {2, 4, 0, 6}|>,
    hitsFromOPTICATrace = tpTrace, opticsWithoutMirrorBack = Identity, RICHCheckGasIndex = (True &), radiatorGasOpticaIndex = (1.0013 &),
    trackGeometryComponentNumbers = tpNumbers}, body];
tpAt[c_] := {ComponentNumber -> c, SurfaceNumber -> 1};
tpNumbers[selectors_] := Cases[selectors, (ComponentNumber -> c_) :> c, {2}];

(* one ray {start, direction}: its segments {start, end, component}, as hitsFromOPTICATrace gives them *)
tpSphere[p_, u_, {c_, r_}] := p + u*(-(p - c) . u + Sqrt[((p - c) . u)^2 - (p - c) . (p - c) + r^2]);
tpPlane[p_, u_, {p0_, n_}] := p + u*((p0 - p) . n)/(u . n);
tpTrace[rays_, ___] := Map[tpOne[#[[1]], Normalize[#[[2]]]] &, rays];
tpOne[p0_, u0_] := Module[{halves = backTraceConfiguration[]["halves"], half, h, p, u, n, flat, screen, numbers, points = {p0}, plate, inside, sn},
  half = If[Length[halves] == 1, "M", If[tpSphere[p0, u0, halves["L"]["mirror"]][[2]] > 430., "H", "L"]];
  h = halves[half]; numbers = tpComponents[half];
  p = tpSphere[p0, u0, h["mirror"]]; AppendTo[points, p];
  n = Normalize[p - h["mirror"][[1]]]; u = u0 - 2*(u0 . n)*n;
  flat = backTraceDefinitionPlane[h["flats"][[1, 2]]];
  p = tpPlane[p, u, flat]; AppendTo[points, p]; u = u - 2*(u . flat[[2]])*flat[[2]];
  screen = With[{s = thetaPhiScreen[half]}, {{s[[1]], s[[2]], 0.}, {Cos[s[[3]]], Sin[s[[3]]], 0.}}];
  If[numbers[[3]] > 0,
    (* the window, 200 mm before the plane: Snell's law, sines of the angles from its normal *)
    n = screen[[2]]; plate = screen[[1]] - 200.*n;
    p = tpPlane[p, u, {plate, n}]; AppendTo[points, p];
    sn = (u - (u . n)*n)/(1.48/1.0013); inside = sn + Sqrt[1 - sn . sn]*n;
    p = tpPlane[p, inside, {plate + 8.*n, n}]; AppendTo[points, p]];
  AppendTo[points, tpPlane[p, u, screen]];
  Transpose[{Most[points], Rest[points], If[numbers[[3]] > 0, numbers[[{1, 2, 3, 3, 4}]], numbers[[{1, 2, 4}]]]}]];

(* the hit {z, y, x} of a photon with known angles, and the mirror it took. phiC as in the source: axes t x {0, 0, 1} and its normal *)
tpHit[thetaC_, phiC_, f_, {ty_, tx_}] := Module[{line = {1., Tan[ty], Tan[tx]}, t, a1, a2, start, end, ray},
  t = Normalize[line]; a1 = Normalize[Cross[t, {0, 0, 1}]]; a2 = Cross[a1, t];
  start = 1000.*line; end = tpOne[start, t][[1, 2]];
  ray = tpOne[start + f*(end - start), Cos[thetaC]*t + Sin[thetaC]*(Cos[phiC]*a1 + Sin[phiC]*a2)];
  {ray[[-1, 2]], If[Length[backTraceConfiguration[]["halves"]] == 1, "M", If[ray[[1, 3]] == 2, "H", "L"]]}];

(* a row of paraxialRaysRun for one track and mirror, then the fit over 20 tracks *)
tpRow[half_, {ty_, tx_}] := Module[{line = {1., Tan[ty], Tan[tx]}, t, frame, track, path, rays},
  t = Normalize[line]; frame = paraxialFrame[t]; track = tpOne[1000.*line, t]; path = Norm[track[[1, 2]] - 1000.*line];
  rays = Flatten[Table[tpOne[1000.*line + f*path*t, Normalize[t + 0.051*(Cos[a]*frame[[1]] + Sin[a]*frame[[2]])]], {f, {0.001, 0.25, 0.5, 0.75, 0.999}}, {a, 2.*Pi*Range[0, 11]/12}], 1];
  <|"track" -> 1, "half" -> half, "thetaTrnsvrs" -> ty, "thetaThrdDim" -> tx, "pathGas" -> path, "hit" -> track[[-1, 2]],
    "matrix" -> paraxialRaysMatrix[Map[{#[[1, 1]], Normalize[#[[1, 2]] - #[[1, 1]]], Normalize[#[[-1, 2]] - #[[-1, 1]]], #[[-1, 2]]} &, rays], t, 1000.*line]|>];
tpFit[] := Block[{Print = Null &}, paraxialRaysFit[<|"rows" -> Map[tpRow["M", #] &, Tuples[{{0.10, 0.15, 0.20, 0.25}, {0., 0.07, 0.14, 0.21, 0.28}}]]|>, 4]];
(* {largest error on thetaC, largest error on phiC times thetaC} in mrad *)
tpErrors[found_, true_] := 1000.*{Max[Abs[found[[All, 1]] - true[[All, 1]]]], Max[Abs[true[[All, 1]]*Sin[found[[All, 2]] - true[[All, 2]]]]]};

(* one primary mirror, with the window. 24 photons of a track that is not one of the fit, two Cherenkov angles, emitted at 0.3: the exact method
   gives the true angles to rounding; the matrices to 0.1 mrad, from the fit or from the track; the first order is worse *)
VerificationTest[
  tpM[Module[{track = {0.18, 0.11}, true, hits, plane, second, first, ofTrack, exact},
    true = Tuples[{{0.051, 0.040}, 2.*Pi*(Range[0, 11] + 0.3)/12 - Pi}];
    hits = Map[First[tpHit[#[[1]], #[[2]], 0.3, track]] &, true];
    raysFit = tpFit[];
    second = thetaPhiFromHit[hits, 0.3, track];
    first = thetaPhiFromHit[hits, 0.3, track, "Method" -> "FirstOrder"];
    ofTrack = thetaPhiFromHit[hits, 0.3, track, "Matrices" -> "Track"];
    exact = thetaPhiFromHit[hits, 0.3, track, "Method" -> "Exact"];
    (* the same hits as {u, v} on the plane *)
    plane = Map[{(# - {zScreen, xScreen, 0.}) . {-Sin[tiltScreen], Cos[tiltScreen], 0.}, #[[3]]} &, hits];
    {Max[tpErrors[exact, true]] < 1.*^-6, Max[tpErrors[second, true]] < 0.1, Max[tpErrors[ofTrack, true]] < 0.1,
      Max[tpErrors[first, true]] > 3*Max[tpErrors[second, true]],
      Max[Abs[thetaPhiFromHit[plane, 0.3, track] - second]] < 1.*^-9,
      Max[Abs[thetaPhiFromHit[plane, 0.3, track, "Method" -> "Exact"] - exact]] < 1.*^-9,
      (* one hit: one pair of angles *)
      thetaPhiFromHit[hits[[5]], 0.3, track] === second[[5]],
      thetaPhiFromHit[{}, 0.3, track]}]],
  {True, True, True, True, True, True, True, {}},
  TestID -> "thetaPhiFromHit-one-primary-mirror"
]

(* the emission point: the photon emitted at 0.8 and assumed at 0.2 gives the same wrong angle with the matrices and with the quartic *)
VerificationTest[
  tpM[Module[{track = {0.18, 0.11}, true = Table[{0.051, a}, {a, 0.3, 6., 0.7}], hits, exact, second},
    hits = Map[First[tpHit[#[[1]], #[[2]], 0.8, track]] &, true];
    exact = thetaPhiFromHit[hits, 0.2, track, "Method" -> "Exact"];
    second = thetaPhiFromHit[hits, 0.2, track, "Matrices" -> "Track"];
    {Max[tpErrors[exact, true]] > 0.3, Max[tpErrors[second, exact]] < 0.1}]],
  {True, True},
  TestID -> "thetaPhiFromHit-assumed-emission-point"
]

(* split optics: the mirror from the plane of the hit; a hit {u, v} needs "Mirror"; a photon on the other half than its track has no matrices of
   the track, but the exact method works *)
VerificationTest[
  tpSplit[Module[{lines = {}, track = {0.19, 0.05}, true = Tuples[{{0.051}, 2.*Pi*(Range[0, 11] + 0.3)/12 - Pi}], photons, hits, mirrors, exact, ofTrack, here, plane, k},
    photons = Map[tpHit[#[[1]], #[[2]], 0.6, track] &, true]; hits = photons[[All, 1]]; mirrors = photons[[All, 2]];
    Block[{Print = Function[Null, AppendTo[lines, StringJoin[ToString /@ {##}]]]},
      exact = thetaPhiFromHit[hits, 0.6, track, "Method" -> "Exact"];
      ofTrack = thetaPhiFromHit[hits, 0.6, track, "Matrices" -> "Track"];
      here = Position[mirrors, thetaPhiTrack[track]["mirror"]][[All, 1]];
      k = First[here];
      plane = With[{s = thetaPhiScreen[mirrors[[k]]]}, {(hits[[k]] - {s[[1]], s[[2]], 0.}) . {-Sin[s[[3]]], Cos[s[[3]]], 0.}, hits[[k, 3]]}];
      {Union[mirrors], Map[thetaPhiMirrorOfHit, hits] === mirrors, Max[tpErrors[exact, true]] < 1.*^-6,
        Max[tpErrors[ofTrack[[here]], true[[here]]]] < 0.2, Union[Delete[ofTrack, List /@ here]],
        thetaPhiFromHit[plane, 0.6, track, "Method" -> "Exact"],
        Max[Abs[thetaPhiFromHit[plane, 0.6, track, "Method" -> "Exact", "Mirror" -> mirrors[[k]]] - exact[[k]]]] < 1.*^-9,
        Count[lines, l_ /; StringContainsQ[l, "TrackNotOnThisPlane"]], Count[lines, l_ /; StringContainsQ[l, "WhichMirror"]]}]]],
  {{"H", "L"}, True, True, True, {Missing["TrackNotOnThisPlane"]}, Missing["WhichMirror"], True, 1, 1},
  TestID -> "thetaPhiFromHit-split-optics"
]

(* what cannot be answered: the reason is returned and printed, and there is no message of Wolfram *)
VerificationTest[
  tpM[Module[{track = {0.18, 0.11}, hit, lines = {}, results},
    hit = First[tpHit[0.051, 1., 0.5, track]];
    Block[{Print = Function[Null, AppendTo[lines, StringJoin[ToString /@ {##}]]]},
      results = {
        thetaPhiFromHit[hit, 0.5, track],                                              (* raysFit does not exist *)
        raysFit = tpFit[]; Block[{zScreen = 1760.}, thetaPhiFromHit[{10., 20.}, 0.5, track]],   (* the plane was moved after the fit *)
        thetaPhiFromHit[Reverse[hit], 0.5, track],                                     (* {x, y, z} *)
        thetaPhiFromHit[Missing["NoHit"], 0.5, track],
        Block[{radiusSecMir = -4000.}, thetaPhiFromHit[hit, 0.5, track, "Method" -> "Exact"]],  (* a curved secondary mirror *)
        thetaPhiFromHit[hit, 1, track, "Method" -> "Exact"],
        thetaPhiFromHit[hit, 0.5, {180, 110}],                                         (* mrad *)
        thetaPhiFromHit[hit, 50, track],
        thetaPhiFromHit[hit, 0.5, track, "Method" -> "exact"],
        thetaPhiFromHit[hit, 0.5, track, "Mirror" -> "H"],
        thetaPhiFromHit[hit, 0.5],
        Block[{detectorFamily = "ARC"}, thetaPhiFromHit[hit, 0.5, track]]}];
    {results[[All, 1]], Length[lines]}]],
  {{"NoFit", "FitOfAnotherOptics", "NotOnThePlane", "NoHit", "NotOnlyOneCurvedMirror", "EmissionOnTheMirror", "WrongInput", "WrongInput", "WrongInput",
    "WrongInput", "WrongInput", "WrongInput"}, 12},
  TestID -> "thetaPhiFromHit-says-why-not"
]
