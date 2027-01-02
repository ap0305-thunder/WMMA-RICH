(* ::Package:: *)

(* BackTraceTests.wlt -- tests of the quartic back-tracing package src/quarticBackTrace.wl (docs/optics/optics.pdf, section 8).
   Created 2026-12-20. Fast (a few seconds), no Optica, no project load: the package depends on nothing. Run with the
   other tests:
     wolframscript -file tests/RunTests.wls   (or -quick)

   Photons are traced forward exactly here (a spherical mirror like RICH1, a flat mirror, an optional quartz plate,
   a flat screen), from known emission points on a track at known thetaC and phiC, then back-traced from their hits:
   - with the true emission point the angles and the mirror point must come back to rounding (1e-9), behind the plate
     too with the window correction (and not with the quartic alone: the correction is needed);
   - qbtAnalysePhotons on these photons, as optics.nb uses it: exact residuals, the true fraction f of each photon,
     the pixelized hits through the 2D -> 3D map of the screen, the second mirror hypothesis far from the truth;
   - the table by track and the summary of the run.
   The optics.nb side (src/quarticBackTraceOptics.wl: reading the rays of a run) needs Optica: it is checked by the
   headless optics.nb runs (validation/RunOpticsCheck.ps1). 2026-12-21: one function of it that needs no Optica,
   backTraceMatrixSums, is tested here on a matrix written in the test. *)

Get[FileNameJoin[{DirectoryName[$InputFileName], "RegressionHelpers.wl"}]];

VerificationTest[
  Get[FileNameJoin[{RICHRegression`$ProjectRoot, "src", "quarticBackTrace.wl"}]];
  MemberQ[$Packages, "quarticBackTrace`"],
  True,
  TestID -> "backtrace-package-loads"
]

(* the tests below run only if the package loaded: with its functions undefined, the forward trace would grow
   symbolic expressions without end *)
btTestReady[] := MemberQ[$Packages, "quarticBackTrace`"];

(* the exact forward trace of the test *)
btTestSphereHit[r_, u_, c_, radius_] := Module[{w = r - c, bq, cq}, bq = u . w; cq = w . w - radius^2; r + (-bq + Sqrt[bq^2 - cq])*u];
btTestPlaneHit[r_, u_, {p0_, n_}] := With[{s = ((p0 - r) . n)/(u . n)}, If[s > 0, r + s*u, $Failed]];
btTestReflect[u_, n_] := u - 2*(u . n)*n;
(* through a flat plate {front point, normal, thickness, nRel}, the radiator gas on both sides: Snell's law at the front
   face, straight inside, out through the back face along the direction it came in *)
btTestPlate[r_, u_, {q_, m_, t_, nRel_}] := Module[{f, nn, cosI, cosT, w},
  f = btTestPlaneHit[r, u, {q, m}];
  If[f === $Failed, Return[$Failed]];
  nn = If[u . m < 0, -Normalize[m], Normalize[m]];
  cosI = u . nn; cosT = Sqrt[1 - (1 - cosI^2)/nRel^2];
  w = u/nRel + (cosT - cosI/nRel)*nn;
  f + (t/(w . nn))*w
];

btTestGeometry := btTestGeometry = Module[{radius = 3650., c = {-1650., -600., 0.}, trackDir, rEnt, rEnd, axes, centralDir, v0, u1, flat, p1, u2, screen, plate},
  trackDir = Normalize[{1, Tan[0.10], Tan[0.05]}];
  axes = qbtTrackAxes[trackDir];
  rEnt = 1000.*trackDir/trackDir[[1]];
  rEnd = btTestSphereHit[{0., 0., 0.}, trackDir, c, radius];
  (* a central photon places the flat mirror, the plate and the screen *)
  centralDir = Cos[0.03]*axes[[1]] + Sin[0.03]*axes[[2]];
  v0 = btTestSphereHit[rEnt + 0.5*(rEnd - rEnt), centralDir, c, radius];
  u1 = btTestReflect[centralDir, (v0 - c)/radius];
  flat = {v0 + 900.*u1, Normalize[-u1 + {0., 0.6, 0.15}]};
  p1 = btTestPlaneHit[v0, u1, flat];
  u2 = btTestReflect[u1, flat[[2]]];
  screen = {p1 + 600.*u2, Normalize[u2 + {0.05, 0., 0.1}]};
  plate = {p1 + 450.*u2, Normalize[u2 + {0.1, -0.2, 0.}], 8., 1.47};   (* 8 mm, tilted, nRel 1.47 *)
  <|"mirror" -> {c, radius}, "flats" -> {flat}, "trackDir" -> trackDir, "axes" -> axes, "rEnt" -> rEnt, "rEnd" -> rEnd,
    "screen" -> screen, "plate" -> plate|>
];

(* nPho photons at random f, thetaC in [25, 35] mrad, any phiC: {E, V, D, thetaC, phiC, f}; with or without the plate *)
btTestPhotons[g_, nPho_, withPlate_] := Module[{res},
  SeedRandom[20261220];
  res = Table[Module[{f = RandomReal[{0.02, 0.98}], th = RandomReal[{0.025, 0.035}], ph = RandomReal[{-Pi, Pi}], e, u, v, uu, r, d},
      e = qbtEmissionPoint[g["rEnt"], g["rEnd"], f];
      u = Cos[th]*g["axes"][[1]] + Sin[th]*(Cos[ph]*g["axes"][[2]] + Sin[ph]*g["axes"][[3]]);
      v = btTestSphereHit[e, u, g["mirror"][[1]], g["mirror"][[2]]];
      uu = btTestReflect[u, (v - g["mirror"][[1]])/g["mirror"][[2]]];
      r = btTestPlaneHit[v, uu, g["flats"][[1]]];
      If[r =!= $Failed, uu = btTestReflect[uu, Normalize[g["flats"][[1, 2]]]]];
      If[withPlate && r =!= $Failed, r = btTestPlate[r, uu, g["plate"]]];
      d = If[r === $Failed, $Failed, btTestPlaneHit[r, uu, g["screen"]]];
      {e, v, d, th, ph, f}],
    {nPho}];
  Select[res, FreeQ[#, $Failed] &]
];
btTestWindow[g_] := {g["plate"][[2]], g["plate"][[3]], g["plate"][[4]]};

(* without the plate: thetaC, phiC and V back to rounding, one root each *)
VerificationTest[
  If[! btTestReady[], "package not loaded",
  Module[{g = btTestGeometry, ph, bt},
    ph = btTestPhotons[g, 150, False];
    bt = quarticBackTrace[#[[1]], #[[3]], g["mirror"], g["flats"], g["trackDir"]] & /@ ph;
    {Length[ph] > 120, Max[Abs[bt[[All, 1]] - ph[[All, 4]]]] < 1.*^-9, Max[Abs[Mod[bt[[All, 2]] - ph[[All, 5]] + Pi, 2 Pi] - Pi]] < 1.*^-9,
     Max[MapThread[Norm[#1 - #2] &, {bt[[All, 3]], ph[[All, 2]]}]] < 1.*^-6, Union[bt[[All, 4]]]}]],
  {True, True, True, True, {1}},
  TestID -> "backtrace-exact-flat-mirror"
]

(* behind the plate: the quartic alone is off (more than 1e-5 rad for some photon), the window correction is exact *)
VerificationTest[
  If[! btTestReady[], "package not loaded",
  Module[{g = btTestGeometry, ph, alone, corr},
    ph = btTestPhotons[g, 150, True];
    alone = quarticBackTrace[#[[1]], #[[3]], g["mirror"], g["flats"], g["trackDir"]][[1]] & /@ ph;
    corr = quarticBackTraceWindow[#[[1]], #[[3]], g["mirror"], g["flats"], btTestWindow[g], g["trackDir"]][[1]] & /@ ph;
    {Length[ph] > 120, Max[Abs[alone - ph[[All, 4]]]] > 1.*^-5, Max[Abs[corr - ph[[All, 4]]]] < 1.*^-9}]],
  {True, True, True},
  TestID -> "backtrace-exact-window"
]

(* 2027-01-02: the option "Compiled": the compiled version (default) and the previous code give the same result: with and without
   the plate, without solution, and with E and D on one line from C. The compiled functions must not go back to the
   normal evaluation (MainEvaluate): the result would be right, but the time gained would be lost without a message. *)
VerificationTest[
  If[! btTestReady[], "package not loaded",
  Module[{g = btTestGeometry, phNo, phYes, previous, compiled, sphere, none, line, difference, names},
    phNo = btTestPhotons[g, 60, False];
    phYes = btTestPhotons[g, 60, True];
    previous = Join[
      Table[quarticBackTrace[p[[1]], p[[3]], g["mirror"], g["flats"], g["trackDir"], "Compiled" -> False], {p, phNo}],
      Table[quarticBackTraceWindow[p[[1]], p[[3]], g["mirror"], g["flats"], btTestWindow[g], g["trackDir"], 3, "Compiled" -> False], {p, phYes}]
    ];
    compiled = Join[
      Table[quarticBackTrace[p[[1]], p[[3]], g["mirror"], g["flats"], g["trackDir"]], {p, phNo}],
      Table[quarticBackTraceWindow[p[[1]], p[[3]], g["mirror"], g["flats"], btTestWindow[g], g["trackDir"], 3, "Compiled" -> True], {p, phYes}]
    ];
    difference = Max[Abs[Flatten[previous] - Flatten[compiled]]];
    sphere = {{0., 0., 0.}, 1000.};
    none = Table[quarticBackTrace[{1500., 0., 0.}, {0., 500., 0.}, sphere, {}, {1., 0.1, 0.}, "Compiled" -> x], {x, {False, True}}];
    line = Table[quarticBackTrace[{300., 0., 0.}, {500., 0., 0.}, sphere, {}, {1., 0.1, 0.}, "Compiled" -> x], {x, {False, True}}];
    Needs["CompiledFunctionTools`"];
    names = Names["quarticBackTrace`Private`qbtc*"];
    {difference < 1.*^-9, none, Max[Abs[Flatten[line[[1]]] - Flatten[line[[2]]]]] < 1.*^-9, Length[names],
     Count[Map[StringContainsQ[CompiledFunctionTools`CompilePrint[ToExpression[#]], "MainEvaluate"] &, names], True]}]],
  {True, {Missing["NoSolution"], Missing["NoSolution"]}, True, 8, 0},
  TestID -> "backtrace-compiled-equals-previous"
]

(* the plane through points, the 2D -> 3D map of a flat surface, the pixel centre (the rule of digitize in optics.wl) *)
VerificationTest[
  If[! btTestReady[], "package not loaded",
  Module[{p0 = {100., -50., 30.}, a1, a2, uv, xyz, plane, map},
    a1 = Normalize[{0.3, 1., 0.2}]; a2 = Normalize[Cross[a1, {0.1, 0.2, 1.}]];
    SeedRandom[1]; uv = RandomReal[{-200, 200}, {50, 2}];
    xyz = (p0 + #[[1]]*a1 + #[[2]]*a2) & /@ uv;
    plane = qbtFitPlanePoints[xyz]; map = qbtSurfaceMap[uv, xyz];
    {plane["Flatness"] < 1.*^-9, Abs[Abs[plane["n"] . Normalize[Cross[a1, a2]]] - 1] < 1.*^-12, map["Residual"] < 1.*^-9,
     Norm[qbtSurfacePoint[map, {12.5, -7.}] - (p0 + 12.5*a1 - 7.*a2)] < 1.*^-9,
     qbtPixelCentre[{4.2, -0.1}, 3.], qbtFitPlanePoints[Take[xyz, 2]], qbtSurfaceMap[{{0., 0.}, {1., 1.}, {2., 2.}}, Take[xyz, 3]]}]],
  {True, True, True, True, {4.5, -1.5}, Missing["TooFewPoints"], Missing["TooFewPoints"]},
  TestID -> "backtrace-plane-map-pixel"
]

(* qbtAnalysePhotons as optics.nb uses it: two tracks' worth of photons (one through the plate), hypothesis "L" true,
   "H" a different mirror (never closer to the truth than "L"; median distance over 1 mrad); screen coordinates from axes in the screen plane *)
VerificationTest[
  If[! btTestReady[], "package not loaded",
  Module[{g = btTestGeometry, ph1, ph2, s0, a1, a2, uvOf, tracks, photons, hyps, maps, rows, table, summary, all},
    ph1 = btTestPhotons[g, 80, False]; ph2 = btTestPhotons[g, 80, True];
    s0 = g["screen"][[1]]; a1 = Normalize[Cross[g["screen"][[2]], {0., 0., 1.}]]; a2 = Cross[g["screen"][[2]], a1];
    uvOf[d_] := {(d - s0) . a1, (d - s0) . a2};
    tracks = {<|"thetaTrnsvrs" -> 0.10, "thetaThrdDim" -> 0.05, "rEnt" -> g["rEnt"], "rEnd" -> g["rEnd"], "trackDir" -> g["trackDir"]|>};
    tracks = {tracks[[1]], tracks[[1]]};   (* the same track twice: photons without and with the plate *)
    photons = Join[
      Map[<|"track" -> 1, "E" -> #[[1]], "V" -> #[[2]], "pri" -> "L", "D" -> #[[3]], "uv" -> uvOf[#[[3]]], "fs" -> 5,
        "window" -> Missing["NoWindow"], "wavelength" -> 0.4|> &, ph1],
      Map[<|"track" -> 2, "E" -> #[[1]], "V" -> #[[2]], "pri" -> "L", "D" -> #[[3]], "uv" -> uvOf[#[[3]]], "fs" -> 5,
        "window" -> btTestWindow[g], "wavelength" -> 0.4|> &, ph2]];
    hyps = <|"L" -> <|"mirror" -> g["mirror"], "flats" -> {g["flats"][[1]]}|>,
      "H" -> <|"mirror" -> {g["mirror"][[1]] + {40., 150., 0.}, g["mirror"][[2]]}, "flats" -> {g["flats"][[1]]}|>|>;
    maps = <|5 -> qbtSurfaceMap[photons[[All, "uv"]], photons[[All, "D"]]]|>;
    rows = qbtAnalysePhotons[photons, tracks, hyps, maps, 0.5, 3., 4];
    table = qbtTrackTable[rows, tracks];
    summary = qbtRunSummary[rows, table];
    all = Join[ph1, ph2];
    {Length[rows] == Length[photons], Max[Abs[rows[[All, "dThetaExact"]]]] < 1.*^-9,
     Max[Abs[rows[[All, "thetaCTrue"]] - all[[All, 4]]]] < 1.*^-12, Max[Abs[rows[[All, "fTrue"]] - all[[All, 6]]]] < 1.*^-9,
     1.*^-5 < summary["emissionSD"] < 0.01, 1.*^-5 < summary["pixelSD"] < 0.01, summary["totalSD"] > summary["pixelSD"],
     summary["otherCloser"], summary["otherMedianAbs"] > 0.001, table[[All, "photons"]] == {Length[ph1], Length[ph2]},
     table[[2, "window"]] == Length[ph2], summary["roots"] == {{1, Length[photons]}}, summary["noSolution"]}]],
  {True, True, True, True, True, True, True, 0, True, True, True, True, 0},
  TestID -> "backtrace-analyse-photons"
]

(* 2026-12-20: the emission-point error for an emission uniform along the track (qbtEmissionUniform), on rows made up
   here: 4 azimuths (2 on mirror "H", 2 on "L"), 3 points along the track (fTrue 0, 0.5, 1), error linear in fTrue with
   slope s per azimuth: the result is the mean of |s| over the azimuths / Sqrt[12]; by mirror, the mean of its own
   azimuths. A group with a single emission point is left out. *)
VerificationTest[
  If[! btTestReady[], "package not loaded",
  Module[{slopes = {0.002, -0.001, 0.0005, 0.003}, phis = {0.3, 1.2, -2.0, 2.9}, pri = {"H", "H", "L", "L"}, rows, extra, table},
    rows = Flatten[Table[<|"track" -> 1, "pri" -> pri[[i]], "phiCTrue" -> phis[[i]], "fTrue" -> f,
        "dThetaF" -> slopes[[i]] (f - 0.5), "thetaCTrue" -> 0.05, "dThetaExact" -> 0., "dThetaPix" -> 0., "dThetaFPix" -> 0.,
        "dThetaOther" -> <||>, "window" -> False|>, {i, 4}, {f, {0., 0.5, 1.}}]];
    extra = <|"track" -> 1, "pri" -> "L", "phiCTrue" -> -0.7, "fTrue" -> 0.5, "dThetaF" -> 0.01, "thetaCTrue" -> 0.05,
      "dThetaExact" -> 0., "dThetaPix" -> 0., "dThetaFPix" -> 0., "dThetaOther" -> <||>, "window" -> False|>;
    table = qbtTrackTable[Append[rows, extra], {<|"thetaTrnsvrs" -> 0.1, "thetaThrdDim" -> 0.|>}];
    {Abs[qbtEmissionUniform[rows] - Mean[Abs[slopes]]/Sqrt[12.]] < 1.*^-15,
     Abs[table[[1, "emissionUniform"]] - Mean[Abs[slopes]]/Sqrt[12.]] < 1.*^-15,
     Abs[table[[1, "emissionUniformByMirror"]]["H"] - Mean[Abs[slopes[[{1, 2}]]]]/Sqrt[12.]] < 1.*^-15,
     Abs[table[[1, "emissionUniformByMirror"]]["L"] - Mean[Abs[slopes[[{3, 4}]]]]/Sqrt[12.]] < 1.*^-15,
     MissingQ[qbtEmissionUniform[{extra}]],
     (* 2026-12-29: a useful path of 0.6 of the path in the gas: the same error times 0.6, in both tables *)
     With[{part = Map[Append[#, "usefulPart" -> 0.6] &, rows]},
       Abs[qbtEmissionUniform[part] - 0.6*Mean[Abs[slopes]]/Sqrt[12.]] < 1.*^-15 &&
       Max[Abs[qbtAzimuthTable[part][[All, "emissionUniform"]] - 0.6*qbtAzimuthTable[rows][[All, "emissionUniform"]]]] < 1.*^-15]}]],
  {True, True, True, True, True, True},
  TestID -> "backtrace-emission-uniform"
]

(* 2026-12-20: the azimuth table (qbtAzimuthTable), on the rows of the test above, given in reverse order: one group per
   track, primary mirror and azimuth, sorted by mirror and phiC; the photons of a group in the order of fTrue; the slope
   of each azimuth and |slope|/Sqrt[12]; the group with a single emission point has no slope; the mean of the azimuths
   is qbtEmissionUniform; the mean hit uv of a group. *)
VerificationTest[
  If[! btTestReady[], "package not loaded",
  Module[{slopes = {0.002, -0.001, 0.0005, 0.003}, phis = {0.3, 1.2, -2.0, 2.9}, pri = {"H", "H", "L", "L"}, rows, extra, az},
    rows = Flatten[Table[<|"track" -> 1, "pri" -> pri[[i]], "phiCTrue" -> phis[[i]], "fTrue" -> f, "uv" -> {10. i, f},
        "dThetaF" -> slopes[[i]] (f - 0.5), "thetaCTrue" -> 0.05, "dThetaExact" -> 0., "dThetaPix" -> 0., "dThetaFPix" -> 0.,
        "dThetaOther" -> <||>, "fs" -> 5, "window" -> False|>, {i, 4}, {f, {0., 0.5, 1.}}]];
    extra = <|"track" -> 1, "pri" -> "L", "phiCTrue" -> -0.7, "fTrue" -> 0.5, "dThetaF" -> 0.01, "thetaCTrue" -> 0.05,
      "dThetaExact" -> 0., "dThetaPix" -> 0., "dThetaFPix" -> 0., "dThetaOther" -> <||>, "fs" -> 5, "window" -> False|>;
    az = qbtAzimuthTable[Reverse[Append[rows, extra]]];
    {Length[az], az[[All, "pri"]], az[[All, "phiCTrue"]], az[[All, "photons"]],
     AllTrue[az[[All, "fTrue"]], OrderedQ], Max[Abs[az[[{1, 2, 3, 5}, "emissionSlope"]] - slopes[[{1, 2, 3, 4}]]]] < 1.*^-15,
     Max[Abs[az[[{1, 2, 3, 5}, "emissionUniform"]] - Abs[slopes]/Sqrt[12.]]] < 1.*^-15,
     MissingQ[az[[4, "emissionSlope"]]] && MissingQ[az[[4, "emissionUniform"]]] && MissingQ[az[[4, "uvMean"]]],
     Abs[Mean[Select[az[[All, "emissionUniform"]], NumericQ]] - qbtEmissionUniform[Append[rows, extra]]] < 1.*^-15,
     az[[1, "uvMean"]] == {10., 0.5}}]],
  {5, {"H", "H", "L", "L", "L"}, {0.3, 1.2, -2.0, -0.7, 2.9}, {3, 3, 3, 1, 3}, True, True, True, True, True, True},
  TestID -> "backtrace-azimuth-table"
]

(* 2026-12-21: the emission-point matrix (qbtTrueFractions, qbtAssumedFractions, qbtEmissionMatrices,
   qbtEmissionMatrixRMS). Photons traced forward at 4 true fractions, evenly spaced with a small margin from both ends of
   the track (as the gun source of optics.nb), and 3 azimuths, on track 1 without the plate and on track 2 through it;
   one photon left out (track 1, second azimuth, third fraction). Assumed: 4 + 3 fractions from the first to the last
   true one, so the true ones are every second column. (2026-12-21: the margin at the start too, as the source.) Checked: the true fractions, the assumed ones, the shape and order of the matrices,
   each cell against the photon back-traced here from the assumed point (quarticBackTrace, or quarticBackTraceWindow
   behind the plate), 0 at the true fractions, the row of the missing photon, the RMS and the mean over the azimuths. *)
btTestForward[g_, f_, th_, ph_, withPlate_] := Module[{e, u, v, uu, r},
  e = qbtEmissionPoint[g["rEnt"], g["rEnd"], f];
  u = Cos[th]*g["axes"][[1]] + Sin[th]*(Cos[ph]*g["axes"][[2]] + Sin[ph]*g["axes"][[3]]);
  v = btTestSphereHit[e, u, g["mirror"][[1]], g["mirror"][[2]]];
  uu = btTestReflect[u, (v - g["mirror"][[1]])/g["mirror"][[2]]];
  r = btTestPlaneHit[v, uu, g["flats"][[1]]];
  If[r =!= $Failed, uu = btTestReflect[uu, Normalize[g["flats"][[1, 2]]]]];
  If[withPlate && r =!= $Failed, r = btTestPlate[r, uu, g["plate"]]];
  {e, v, If[r === $Failed, $Failed, btTestPlaneHit[r, uu, g["screen"]]]}
];
VerificationTest[
  If[! btTestReady[], "package not loaded",
  Module[{g = btTestGeometry, margin = 0.01, fs, phis = {-1.8, 0.4, 2.1}, th = 0.03, lost = {1, 2, 3}, s0, a1, a2, uvOf,
      tracks, ph, photons, hyps, maps, trueF, fA, rows, ms, byTrack, expected, numeric},
    fs = margin + (1 - 2*margin)*Range[0, 3]/3;
    s0 = g["screen"][[1]]; a1 = Normalize[Cross[g["screen"][[2]], {0., 0., 1.}]]; a2 = Cross[g["screen"][[2]], a1];
    uvOf[d_] := {(d - s0) . a1, (d - s0) . a2};
    tracks = ConstantArray[<|"thetaTrnsvrs" -> 0.10, "thetaThrdDim" -> 0.05, "rEnt" -> g["rEnt"], "rEnd" -> g["rEnd"], "trackDir" -> g["trackDir"]|>, 2];
    (* ph[[k, m, i]] = {E, V, D}: track k (2: through the plate), azimuth m, true fraction i *)
    ph = Table[btTestForward[g, fs[[i]], th, phis[[m]], k == 2], {k, 2}, {m, 3}, {i, 4}];
    photons = Flatten[Table[If[{k, m, i} === lost, Nothing,
        <|"track" -> k, "E" -> ph[[k, m, i, 1]], "V" -> ph[[k, m, i, 2]], "pri" -> "L", "D" -> ph[[k, m, i, 3]],
          "uv" -> uvOf[ph[[k, m, i, 3]]], "fs" -> 5, "window" -> If[k == 2, btTestWindow[g], Missing["NoWindow"]], "wavelength" -> 0.4|>],
      {k, 2}, {m, 3}, {i, 4}]];
    hyps = <|"L" -> <|"mirror" -> g["mirror"], "flats" -> {g["flats"][[1]]}|>|>;
    maps = <|5 -> qbtSurfaceMap[photons[[All, "uv"]], photons[[All, "D"]]]|>;
    trueF = qbtTrueFractions[photons, tracks];
    fA = qbtAssumedFractions[Min[Flatten[trueF]], Max[Flatten[trueF]], Max[Length /@ trueF] + 3];
    rows = qbtAnalysePhotons[photons, tracks, hyps, maps, 0.5, 3., 4, fA];
    ms = qbtEmissionMatrices[rows, trueF, fA];
    byTrack = qbtEmissionMatrixRMS[ms];
    (* the cell expected: the photon back-traced here from the assumed point, minus its true thetaC *)
    expected = Table[If[{k, m, i} === lost, Missing["NoPhoton"], With[{e = qbtEmissionPoint[g["rEnt"], g["rEnd"], fA[[j]]]},
        If[k == 1, quarticBackTrace[e, ph[[k, m, i, 3]], g["mirror"], g["flats"], g["trackDir"]],
          quarticBackTraceWindow[e, ph[[k, m, i, 3]], g["mirror"], g["flats"], btTestWindow[g], g["trackDir"], 4]][[1]] - th]],
      {k, 2}, {m, 3}, {i, 4}, {j, Length[fA]}];
    numeric[x_] := Select[Flatten[x], NumericQ];
    {Max[Abs[Flatten[trueF] - Join[fs, fs]]] < 1.*^-6, Max[Abs[fA - Subdivide[margin, 1 - margin, 6]]] < 1.*^-6,
     ms[[All, "track"]], Union[Dimensions[#["matrix"]] & /@ ms], Max[Abs[ms[[All, "phiCTrue"]] - Join[phis, phis]]] < 1.*^-9,
     ms[[All, "photons"]],
     Max[Abs[numeric[ms[[All, "matrix"]]] - numeric[Flatten[expected, 1]]]] < 1.*^-9,
     Max[Abs[numeric[Table[ms[[n, "matrix", i, 2 i - 1]], {n, 6}, {i, 4}]]]] < 1.*^-9,
     Max[Abs[numeric[ms[[All, "matrix"]]]]] > 1.*^-4,
     AllTrue[ms[[2, "matrix", 3]], MissingQ], Count[Flatten[ms[[All, "matrix"]]], _Missing],
     byTrack[[All, "azimuths"]],
     Max[Table[Abs[byTrack[[k, "rms", i, j]] - Sqrt[Mean[numeric[expected[[k, All, i, j]]]^2]]], {k, 2}, {i, 4}, {j, 7}]] < 1.*^-9,
     Max[Table[Abs[byTrack[[k, "mean", i, j]] - Mean[numeric[expected[[k, All, i, j]]]]], {k, 2}, {i, 4}, {j, 7}]] < 1.*^-9,
     Union[Length /@ rows[[All, "dThetaFAssumed"]]], qbtAnalysePhotons[Take[photons, 1], tracks, hyps, maps, 0.5, 3., 4][[1, "dThetaFAssumed"]]}]],
  {True, True, {1, 1, 1, 2, 2, 2}, {{4, 7}}, True, {4, 3, 4, 4, 4, 4}, True, True, True, True, 7, {3, 3}, True, True, {7}, {}},
  TestID -> "backtrace-emission-matrix"
]

(* 2026-12-21: backTraceMatrixSums (src/quarticBackTraceOptics.wl: Global`, no Optica needed for this function) on
   results written here: one track, 2 true x 3 assumed points, one empty cell. RMS over the azimuths (rad) with #^2 &:
   cells in mrad {0, 1, 2}, {3, -, 0}: squares {0, 1, 4}, {9, -, 0}, row sums {5, 9}, column sums {9, 1, 4}, total 14.
   One azimuth (phiC typed as printed, -2.619 for -2.6188) with Abs: {0, 1, 2}, {1, -, 0}: rows {3, 1}, columns
   {1, 1, 2}, total 4. A track that is not there, and results without the matrix: Missing, with a printed message.
   The primary mirror Automatic: the first of the track ("M" here); "H": not there. *)
VerificationTest[
  Get[FileNameJoin[{RICHRegression`$ProjectRoot, "src", "quarticBackTraceOptics.wl"}]];
  Module[{res, a, b, near},
    res = <|"emissionMatrix" -> <|
      "byTrack" -> {<|"track" -> 1, "pri" -> "M", "fTrue" -> {0.1, 0.9}, "fAssumed" -> {0.1, 0.5, 0.9}, "azimuths" -> 2,
        "rms" -> {{0., 0.001, 0.002}, {0.003, Missing["NoPhoton"], 0.}}, "mean" -> {{0., 0., 0.}, {0., Missing["NoPhoton"], 0.}}|>},
      "byAzimuth" -> {<|"track" -> 1, "pri" -> "M", "phiCTrue" -> -2.6188, "fTrue" -> {0.1, 0.9}, "fAssumed" -> {0.1, 0.5, 0.9},
        "photons" -> 5, "matrix" -> {{0., -0.001, 0.002}, {0.001, Missing["NoPhoton"], 0.}}|>}|>|>;
    near[u_, v_] := Max[Abs[Flatten[{u}] - Flatten[{v}]]] < 1.*^-9;
    Block[{Print = Null &},
      a = backTraceMatrixSums[res, 1, "M", #^2 &];
      b = backTraceMatrixSums[res, 1, "M", Abs, -2.619];
      {near[a["rowSums"], {5, 9}], near[a["columnSums"], {9, 1, 4}], near[a["total"], 14], MissingQ[a["cells"][[2, 2]]],
        near[b["rowSums"], {3, 1}], near[b["columnSums"], {1, 1, 2}], near[b["total"], 4], b["phiC"],
        backTraceMatrixSums[res, 2, "M", #^2 &], backTraceMatrixSums[<||>, 1, "M", #^2 &],
        backTraceMatrixSums[res, 1, Automatic, #^2 &]["total"] == a["total"], backTraceMatrixSums[res, 1, "H", #^2 &],
        (* 2026-12-23: a list of tracks, and All *)
        backTraceMatrixSums[res, {1, 2}, "M", #^2 &] === {a, Missing["NotFound"]}, backTraceMatrixSums[res, All, Automatic, #^2 &] === {a},
        backTraceMatrixSums[<||>, All, "M", #^2 &]}]],
  {True, True, True, True, True, True, True, -2.6188, Missing["NotFound"], Missing["NotComputed"], True, Missing["NotFound"], True, True, {Missing["NotComputed"]}},
  TestID -> "backtrace-matrix-sums"
]

(* 2026-12-23: backTraceCurvedMirrors (src/quarticBackTraceOptics.wl): the flat secondaries are accepted, a curved one is
   found, and the radius of a mirror that is not in the optics (component 0) does not count *)
VerificationTest[
  Get[FileNameJoin[{RICHRegression`$ProjectRoot, "src", "quarticBackTraceOptics.wl"}]];
  Block[{Global`trackGeometryComponentNumbers = Function[sel, Cases[sel, (_ -> c_Integer) :> c, 2]], rA = 0., rB = -4000., rC = 500.},
    Map[Function[used, Global`backTraceCurvedMirrors[<|"halves" -> <|
        "L" -> <|"flats" -> {{{ComponentNumber -> 3}, {"z", "x", "t", used}}, {{ComponentNumber -> 0}, {"z", "x", "t", Context[rC] <> "rC"}}}|>|>|>][[All, 2]]],
      {Context[rA] <> "rA", Context[rB] <> "rB"}]],
  {{}, {-4000.}},
  TestID -> "BackTrace-curved-secondary-found"
]
