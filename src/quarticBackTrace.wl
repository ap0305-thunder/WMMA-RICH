(* ::Package:: *)
(* quarticBackTrace.wl -- back-tracing of a photon hit on the focal surface to an assumed emission point on the track
   (docs/optics/optics.pdf, section 8). Created 2026-12-20, step 4 of the back-tracing plan.

   The reflection point on the spherical mirror is the root of a quartic; flat mirrors are replaced by the mirror images
   of the hit; the quartz window in front of the photodetectors is corrected in a few rounds. These functions were
   developed and checked in notebooks/quarticBackTrace.nb (steps 1 to 3: exact to rounding on all the LHCb optics) and
   are moved here unchanged, so that optics.nb, and later the simulation, can call them. New here: the analysis of the
   photons of a run (qbtAnalysePhotons, qbtTrackTable, qbtRunSummary) and the pixelized hits (qbtSurfaceMap,
   qbtPixelCentre).

   - Every function depends only on its arguments: no global variables, no Optica, no Print. optics.nb reads its run
     (rays, tracks, geometry of the definition file) with src/quarticBackTraceOptics.wl, which calls these functions.
   - Points are 3D vectors in the frame of the Optica system of optics.nb: along the beam, transverse (in the tilt plane), third
     dimension (2026-12-30: table at the top of optics.wl); lengths in mm, angles in rad.
   - A spherical mirror is {centre, radius}; a flat mirror is {a point of its plane, its normal}; a window is
     {normal, thickness, relative index n(quartz)/n(radiator gas)}.
   - 2027-01-02: the back-trace is compiled (option "Compiled" -> True, the default); "Compiled" -> False runs the previous code,
     kept. The two differ only in rounding.
   - Written directly as .wl (no native copy). Loaded with the optics case (src/LoadProject.wl). No Print at load.
     Tests: tests/BackTraceTests.wlt (no Optica: exact forward traces written in the test). *)

BeginPackage["quarticBackTrace`"];

qbtEmissionPoint::usage = "qbtEmissionPoint[rEnt, rEnd, f] is the emission point at the fraction f of the track path: rEnt + f (rEnd - rEnt); f = 0 at the track entrance rEnt, f = 1 at the track end rEnd on the primary mirror.";
qbtTrackFraction::usage = "qbtTrackFraction[rEnt, rEnd, e] is the fraction f of the track path at the point e of the track (the inverse of qbtEmissionPoint).";
qbtMirrorImage::usage = "qbtMirrorImage[r, {p0, n}] is the mirror image of the point r through the plane of a flat mirror (a point p0 of the plane, its normal n).";
qbtTrackAxes::usage = "qbtTrackAxes[trackDir] gives {t, ePerp, eThird}: the track direction, t x {0,0,1} and ePerp x t (unit vectors), the axes of the photon generators of optics.nb.";
qbtPhotonAngles::usage = "qbtPhotonAngles[e, v, trackDir] gives {thetaC, phiC} of the photon from e to v, around the track: the angles of the photon generators of optics.nb.";
qbtReflectionPoint::usage = "qbtReflectionPoint[e, d, c, radius] is the reflection point on the spherical mirror {c, radius} of the photon from e to d: {V, alpha, Theta, number of roots in [0, Theta]}, or Missing[\"NoSolution\"].";
quarticBackTrace::usage = "quarticBackTrace[e, d, {c, radius}, flats, trackDir] back-traces the hit d to the emission point e through the spherical mirror {c, radius} and the flat mirrors flats (in the order the photon hits them): {thetaC, phiC, V, number of roots}, or Missing[\"NoSolution\"]. Option \"Compiled\" -> True (default): the compiled version; False: the previous code.";
quarticBackTraceSplit::usage = "quarticBackTraceSplit[e, d, mirrorL, flatsL, mirrorH, flatsH, trackDir] back-traces the hit with both mirror hypotheses of the split optics: {result L, result H}. Option \"Compiled\" -> True (default): the compiled version; False: the previous code.";
qbtRefract::usage = "qbtRefract[u, nn, nRel] is the direction inside a plate of a ray along u (nn: the plate normal oriented along the ray; nRel: the relative index).";
qbtWindowShift::usage = "qbtWindowShift[u, {n, t, nRel}] is the sideways shift of a ray along u through a flat plate (normal n, thickness t, relative index nRel).";
qbtDirectionAfterFlats::usage = "qbtDirectionAfterFlats[w, flats] is the direction of the photon after the flat mirrors, from its direction w in the unfolded picture.";
quarticBackTraceWindow::usage = "quarticBackTraceWindow[e, d, mirror, flats, window, trackDir, nIter] back-traces a hit d behind the window {n, t, nRel}, with nIter rounds of the window correction (default 4): the result of quarticBackTrace. Option \"Compiled\" -> True (default): the compiled version; False: the previous code.";
qbtFitPlanePoints::usage = "qbtFitPlanePoints[points] is the plane through the points (least squares): <|\"P\" -> a point, \"n\" -> the normal, \"Flatness\" -> the largest distance of a point from the plane|>, or Missing[\"TooFewPoints\"].";
qbtSurfaceMap::usage = "qbtSurfaceMap[uv, xyz] is the map from the 2D coordinates uv on a flat surface to the 3D points xyz, fitted from pairs: <|\"O\" -> origin, \"A\" -> 3x2 matrix, \"Residual\" -> largest misfit (mm), \"N\" -> pairs|>, or Missing[\"TooFewPoints\"].";
qbtSurfacePoint::usage = "qbtSurfacePoint[map, {u, v}] is the 3D point of the 2D surface coordinates {u, v}, with a map of qbtSurfaceMap.";
qbtPixelCentre::usage = "qbtPixelCentre[{u, v}, pitch] is the centre of the square pixel of side pitch that holds the 2D point {u, v}: pitch Floor[{u, v}/pitch] + pitch/2 (the rule of digitize in src/optics.wl).";
qbtBackTraceHit::usage = "qbtBackTraceHit[e, d, hypothesis, window, trackDir, nIter] back-traces the hit d from e with one mirror hypothesis <|\"mirror\" -> {c, radius}, \"flats\" -> {...}|>, through the window if it is not Missing. Option \"Compiled\" -> True (default): the compiled version; False: the previous code.";
qbtAnalysePhotons::usage = "qbtAnalysePhotons[photons, tracks, hypotheses, surfaceMaps, f, pitch, nIter] back-traces each photon of a run: with its true emission point (exact expected), with the emission point at the fraction f (emission-point error), with its pixelized hit (pixel error), both, and with the other mirror hypotheses. One Association per photon (with its hit in the 2D coordinates of the focal surface, \"uv\"). qbtAnalysePhotons[..., nIter, fAssumed] also back-traces each photon from the emission points at the fractions of the list fAssumed (\"dThetaFAssumed\": one error per fraction). Option \"Compiled\" -> True (default): the compiled version; False: the previous code.";
qbtTrueFractions::usage = "qbtTrueFractions[photons, tracks] gives, track by track, the true emission fractions f of its photons (sorted, rounded to 10^-6): the emission points of the source along the track.";
qbtAssumedFractions::usage = "qbtAssumedFractions[fFirst, fLast, nPoints] gives nPoints assumed emission fractions, evenly from fFirst to fLast: Subdivide[fFirst, fLast, nPoints - 1].";
qbtEmissionMatrices::usage = "qbtEmissionMatrices[rows, trueFractions, fAssumed] gives, for each track, primary mirror and azimuth, the matrix of the thetaC error (back-traced - true; rad): rows the true emission fractions of the track, columns the assumed fractions fAssumed (the rows of qbtAnalysePhotons with fAssumed).";
qbtEmissionMatrixRMS::usage = "qbtEmissionMatrixRMS[matrices] gives, for each track and primary mirror, the RMS and the mean over the azimuths of each cell of the matrices of qbtEmissionMatrices.";
qbtTrackTable::usage = "qbtTrackTable[rows, tracks] gives the statistics of the rows of qbtAnalysePhotons, track by track: one Association per track.";
qbtEmissionUniform::usage = "qbtEmissionUniform[rows] gives the emission-point error for an emission uniform along the useful path of the track, as doEvalOpticsPerformance gives its focusing error: the mean over the azimuths (and primary mirrors) of usefulPart |d dThetaF / d fTrue| / Sqrt[12] (rad). usefulPart (of the rows; 1 if it is not there): useful path / path in the gas.";
qbtAzimuthTable::usage = "qbtAzimuthTable[rows] gives the rows of qbtAnalysePhotons azimuth by azimuth: one Association per track, primary mirror and azimuth (true phiC), with the photons in the order of fTrue, the slope of dThetaF against fTrue and the error of an emission uniform along the track |slope|/Sqrt[12] (the groups of qbtEmissionUniform).";
qbtRunSummary::usage = "qbtRunSummary[rows, trackTable] gives the statistics of the rows of qbtAnalysePhotons over the whole run.";

Begin["`Private`"];

(* ------------------------------------------------------------------------------------------------------------
   Emission point at the fraction f of the track path (owner, 2026-12-19): f = 0 at the track entrance rEnt,
   f = 1 at the track end rEnd on the surface of the primary mirror. In optics.nb these are the rEnt and rEnd of
   CherenkovPhotonsXYTrack (rEnd from getTrackGeometry).
   2026-12-21: called fracOfTrackPath in optics.nb (backTraceFracOfTrackPath), in the printout and in the docs (owner's
   request); here it stays f, the argument of the functions, and fTrue, fAssumed, dThetaF, ... in the results.
   ------------------------------------------------------------------------------------------------------------ *)
qbtEmissionPoint[rEnt_, rEnd_, f_] := rEnt + f*(rEnd - rEnt);
(* the inverse: the fraction f of a point e of the track (its projection on the track, if e is a little off it) *)
qbtTrackFraction[rEnt_, rEnd_, e_] := ((e - rEnt) . (rEnd - rEnt))/((rEnd - rEnt) . (rEnd - rEnt));

(* ------------------------------------------------------------------------------------------------------------
   Mirror image of the point r through the plane of a flat mirror, given as {a point of the plane, its normal}.
   A photon that reflects on the flat mirror and reaches r travels, before the flat mirror, along the straight line
   that would reach this image point: so the flat mirror can be removed and r replaced by its image.
   ------------------------------------------------------------------------------------------------------------ *)
qbtMirrorImage[r_, {p0_, n_}] := Module[{u},
  u = Normalize[n];
  r - 2*((r - p0) . u)*u
];

(* ------------------------------------------------------------------------------------------------------------
   Local axes of the track, the same as localTrackUnitVectors of optics.wl and the photon generators:
   t = track direction, ePerp = t x {0,0,1} (normalized), eThird = ePerp x t.
   A photon at (thetaC, phiC) has the direction Cos[thetaC] t + Sin[thetaC] (Cos[phiC] ePerp + Sin[phiC] eThird).
   For a track along the beam ePerp = {0,-1,0} and eThird = {0,0,1}: phiC = 0 is towards smaller thetaTrnsvrs, phiC = 90 degrees
   towards larger thetaThrdDim.
   ------------------------------------------------------------------------------------------------------------ *)
qbtTrackAxes[trackDir_] := Module[{t, ePerp, eThird},
  t = Normalize[trackDir];
  ePerp = Normalize[Cross[t, {0, 0, 1}]];
  eThird = Normalize[Cross[ePerp, t]];
  {t, ePerp, eThird}
];
(* the angles of the photon from e to v around the track: the inverse of the direction formula above *)
qbtPhotonAngles[e_, v_, trackDir_] := Module[{u, t, ePerp, eThird},
  u = Normalize[v - e];
  {t, ePerp, eThird} = qbtTrackAxes[trackDir];
  {ArcCos[Clip[u . t, {-1, 1}]], ArcTan[u . ePerp, u . eThird]}
];

(* ------------------------------------------------------------------------------------------------------------
   The reflection point on one spherical mirror, in the plane through C, E and D (the normal of the sphere at V
   passes through C, so C, E, D and V are in one plane).
   q = |E - C|, p = |D - C|, Theta = angle ECD. alpha = angle ECV, beta = angle DCV, alpha + beta = Theta.
   Law of reflection (angle of incidence = angle of reflection):
       Sin[alpha] (R/p - Cos[beta]) = Sin[beta] (R/q - Cos[alpha])
   With beta = Theta - alpha this becomes
       g(alpha) = a Sin[alpha] - b Cos[alpha] + Sin[Theta - 2 alpha] = 0,   a = R (1/p + Cos[Theta]/q),  b = (R/q) Sin[Theta]
   and with t = Tan[alpha/2] a quartic in t:
       (b + Sin[Theta]) t^4 + (2 a + 4 Cos[Theta]) t^3 - 6 Sin[Theta] t^2 + (2 a - 4 Cos[Theta]) t + (Sin[Theta] - b) = 0
   (the "quartic" of the old execBackTracing, written out). For a concave mirror with E and D inside the sphere,
   the physical V lies between the directions of E and D seen from C: 0 <= alpha <= Theta. Each root is polished
   with two Newton steps on g(alpha).
   Returns {V, alpha, Theta, number of roots in [0, Theta]}, or Missing["NoSolution"].
   ------------------------------------------------------------------------------------------------------------ *)
qbtReflectionPoint[e_, d_, c_, radius_] := Module[
  {q, p, eCE, w, theta, sT, cT, a, b, tVar, tRoots, alphas, g, dg, e3, alpha, v, tol = 1.*^-9},
  q = Norm[e - c];
  p = Norm[d - c];
  eCE = (e - c)/q;
  (* w: the part of D - C perpendicular to C -> E; it gives the second axis of the plane *)
  w = (d - c) - ((d - c) . eCE)*eCE;
  theta = ArcTan[(d - c) . eCE, Norm[w]];
  If[theta < 1.*^-12,
    (* E and D on one line from C: V on that line *)
    Return[{c + radius*eCE, 0., theta, 1}]
  ];
  e3 = w/Norm[w];
  sT = Sin[theta]; cT = Cos[theta];
  a = radius*(1/p + cT/q);
  b = (radius/q)*sT;
  (* real roots of the quartic in t *)
  tRoots = tVar /. NSolve[(b + sT)*tVar^4 + (2*a + 4*cT)*tVar^3 - 6*sT*tVar^2 + (2*a - 4*cT)*tVar + (sT - b) == 0, tVar];
  tRoots = Re /@ Select[tRoots, Abs[Im[#]] < tol*(1 + Abs[#]) &];
  (* polish with two Newton steps on g(alpha) *)
  g[x_] := a*Sin[x] - b*Cos[x] + Sin[theta - 2*x];
  dg[x_] := a*Cos[x] + b*Sin[x] - 2*Cos[theta - 2*x];
  alphas = Map[Nest[# - g[#]/dg[#] &, 2*ArcTan[#], 2] &, tRoots];
  alphas = Select[alphas, -tol <= # <= theta + tol &];
  If[alphas === {}, Return[Missing["NoSolution"]]];
  alpha = First[alphas];
  v = c + radius*(Cos[alpha]*eCE + Sin[alpha]*e3);
  {v, alpha, theta, Length[alphas]}
];

(* ------------------------------------------------------------------------------------------------------------
   Back-trace one hit.
     e          the assumed emission point (for example qbtEmissionPoint[rEnt, rEnd, f])
     d          the hit on the focal surface (3D)
     {c, R}     centre and radius of the spherical mirror
     flats      the flat mirrors the photon hits after the spherical mirror, in the order it hits them, each as
                {a point of the plane, its normal}; {} if none. Their images are taken from the last one back.
     trackDir   the track direction
   Returns {thetaC, phiC, V, nRoots}: the photon from e to V, its angles around the track, the point on the
   spherical mirror, and how many roots were in [0, Theta] (1 expected). Missing["NoSolution"] if none.
   ------------------------------------------------------------------------------------------------------------ *)
(* 2027-01-02 (owner): option "Compiled": True (default), the compiled version below; False, the previous code. The same option,
   handed on, in quarticBackTraceWindow, quarticBackTraceSplit, qbtBackTraceHit, qbtAnalysePhotons, backTraceOpticsRun
   (quarticBackTraceOptics.wl) and thetaPhiFromHit. tests/BackTraceTests.wlt compares the two versions. *)
Options[quarticBackTrace] = {"Compiled" -> True};
quarticBackTrace[e_, d_, {c_, radius_}, flats_List, trackDir_, OptionsPattern[]] := If[TrueQ[OptionValue["Compiled"]],
  qbtBackTraceCompiled[e, d, {c, radius}, flats, qbtNoWindow, trackDir, 0],
  qbtBackTraceNotCompiled[e, d, {c, radius}, flats, trackDir]
];
(* the window argument of the compiled version when there is no window; its numbers are not used *)
qbtNoWindow = {{1., 0., 0.}, 0., 1.};

(* the previous code of quarticBackTrace, unchanged ("Compiled" -> False) *)
qbtBackTraceNotCompiled[e_, d_, {c_, radius_}, flats_List, trackDir_] := Module[
  {dImage, refl, v, u, t, ePerp, eThird, thetaC, phiC},
  (* unfold the flat mirrors: the image through the last one first *)
  dImage = Fold[qbtMirrorImage, d, Reverse[flats]];
  refl = qbtReflectionPoint[e, dImage, c, radius];
  If[MissingQ[refl], Return[refl]];
  v = refl[[1]];
  u = Normalize[v - e];
  {t, ePerp, eThird} = qbtTrackAxes[trackDir];
  thetaC = ArcCos[Clip[u . t, {-1, 1}]];
  phiC = ArcTan[u . ePerp, u . eThird];
  {thetaC, phiC, v, refl[[4]]}
];

(* ------------------------------------------------------------------------------------------------------------
   Split optics (owner, 2026-12-19): back-trace the hit with both mirror hypotheses, L and H, and keep both.
   mirrorL = {cL, RL}, flatsL = the flat mirrors after the primary L; the same for H.
   Returns {resultL, resultH}, each as quarticBackTrace.
   ------------------------------------------------------------------------------------------------------------ *)
Options[quarticBackTraceSplit] = {"Compiled" -> True}; (* 2027-01-02: see quarticBackTrace *)
quarticBackTraceSplit[e_, d_, mirrorL_, flatsL_List, mirrorH_, flatsH_List, trackDir_, OptionsPattern[]] := {
  quarticBackTrace[e, d, mirrorL, flatsL, trackDir, "Compiled" -> OptionValue["Compiled"]],
  quarticBackTrace[e, d, mirrorH, flatsH, trackDir, "Compiled" -> OptionValue["Compiled"]]
};

(* ------------------------------------------------------------------------------------------------------------
   2026-12-19: the quartz window in front of the photodetectors (owner: "the window makes the quartic an approx solution").
   The window is a flat plate, thickness t, relative index nRel = n(quartz)/n(radiator gas), with the gas on both sides.
   A ray leaves it parallel to the incoming ray, only shifted sideways; the shift depends on the direction u of the
   incoming ray, not on where the ray crosses the plate. So the hit D measured behind the window lies on the incoming
   ray shifted by s(u): the incoming ray, extended without the window, passes through D - s(u), and the quartic
   solved with D - s(u) is exact. u is not known before the solution: solve with D, take u from the solution, solve
   again with D - s(u), and so on. A change of u by about 1 mrad changes s by about 1e-3 mm, so each round gains about
   a factor t/L (L, the path from the mirror to the window: about 100 per round); a fixed number of rounds, no FindRoot.
   A window is given as {normal, thickness, nRel}: its position is not needed.
   ------------------------------------------------------------------------------------------------------------ *)
(* Snell's law: the direction inside the plate of a ray along u (unit vector); nn is the plate normal oriented along
   the ray (u . nn > 0). Tangential part divided by nRel, normal part to keep a unit vector. *)
qbtRefract[u_, nn_, nRel_] := Module[{cosI, sin2T},
  cosI = u . nn;
  sin2T = (1 - cosI^2)/nRel^2;
  u/nRel + (Sqrt[1 - sin2T] - cosI/nRel)*nn
];
(* the sideways shift of a ray along u through the plate {normal, t, nRel}: inside, the ray runs along r over the
   length t/(r . nn); without the plate it would run along u over t/(u . nn); the difference of the two end points *)
qbtWindowShift[u_, {n_, t_, nRel_}] := Module[{nn, r},
  nn = If[u . n < 0, -Normalize[n], Normalize[n]];
  r = qbtRefract[u, nn, nRel];
  t*(r/(r . nn) - u/(u . nn))
];
(* the real direction of the photon after the flat mirrors, from its direction w in the unfolded picture (from V to
   the image of the hit): each flat mirror reflects it, in the order the photon hits them *)
qbtDirectionAfterFlats[w_, flats_List] := Fold[Function[{dir, flat}, Module[{nn = Normalize[flat[[2]]]}, dir - 2*(dir . nn)*nn]], w, flats];
(* the back-trace of a hit d behind the window: nIter rounds of the correction (0 rounds: as without the window).
   Returns what quarticBackTrace returns: {thetaC, phiC, V, number of roots}. *)
Options[quarticBackTraceWindow] = {"Compiled" -> True}; (* 2027-01-02: see quarticBackTrace *)
quarticBackTraceWindow[e_, d_, mirror_, flats_List, window_, trackDir_, nIter_Integer : 4, OptionsPattern[]] := If[TrueQ[OptionValue["Compiled"]],
  qbtBackTraceCompiled[e, d, mirror, flats, window, trackDir, nIter],
  qbtBackTraceWindowNotCompiled[e, d, mirror, flats, window, trackDir, nIter]
];
(* the previous code of quarticBackTraceWindow, unchanged ("Compiled" -> False) *)
qbtBackTraceWindowNotCompiled[e_, d_, mirror_, flats_List, window_, trackDir_, nIter_Integer] := Module[{res, dCorr = d, u, dImage},
  res = qbtBackTraceNotCompiled[e, d, mirror, flats, trackDir];
  Do[
    If[MissingQ[res], Break[]];
    dImage = Fold[qbtMirrorImage, dCorr, Reverse[flats]];
    u = qbtDirectionAfterFlats[Normalize[dImage - res[[3]]], flats];
    dCorr = d - qbtWindowShift[u, window];
    res = qbtBackTraceNotCompiled[e, dCorr, mirror, flats, trackDir],
    {nIter}];
  res
];

(* ------------------------------------------------------------------------------------------------------------
   2027-01-02: THE COMPILED VERSION (owner: option "Compiled" -> True, the default; "Compiled" -> False runs the previous
   code, kept unchanged above in qbtReflectionPoint, qbtBackTraceNotCompiled and qbtBackTraceWindowNotCompiled).
   The same calculation, with two differences:
   - the zero of g(alpha) is searched with a loop, because NSolve cannot be compiled;
   - only numbers and lists of numbers: no Missing (no solution: 0 zeros), the flat mirrors are the rows of a matrix.
   Each function below is a Compile: the arguments with their type, then the code. {a, _Real, 1} is a list of real numbers,
   {m, _Real, 2} a matrix of real numbers, {x, _Real} a real number, {n, _Integer} an integer.
   CompilationOptions, "Inline...": the code of a compiled function is copied into the one that calls it. Without them each
   call goes back to the normal evaluation, and the time gained is lost. They must be written in each Compile (a variable with
   the options is not accepted).
   ------------------------------------------------------------------------------------------------------------ *)

(* scalar product of two vectors of 3 numbers. Example: qbtcDot[{1., 0., 0.}, {2., 5., 0.}] gives 2. *)
qbtcDot = Compile[{{a, _Real, 1}, {b, _Real, 1}},
  a[[1]]*b[[1]] + a[[2]]*b[[2]] + a[[3]]*b[[3]]
];

(* a vector of 3 numbers divided by its length. Example: qbtcUnit[{0., 3., 4.}] gives {0., 0.6, 0.8} *)
qbtcUnit = Compile[{{a, _Real, 1}},
  a/Sqrt[a[[1]]*a[[1]] + a[[2]]*a[[2]] + a[[3]]*a[[3]]]
];

(* g(alpha) of qbtReflectionPoint: zero at the reflection point *)
qbtcG = Compile[{{a, _Real}, {b, _Real}, {theta, _Real}, {alpha, _Real}},
  a*Sin[alpha] - b*Cos[alpha] + Sin[theta - 2.*alpha]
];

(* the angle alpha of the reflection point, between 0 and theta: {alpha, number of zeros}; {0., 0.} if there is none.
   1. The range 0..theta is cut in 20 steps: g changes sign in a step that holds a zero. The first one is taken, all are counted.
   2. 8 Newton steps from the middle of that step; if one leaves the interval, the middle of the interval is taken instead.
   Two zeros inside the same step are not seen, because g has the same sign at its two ends. This needs points far from a RICH
   geometry (2027-01-02: none in 5000 random photons like RICH1 and RICH2; 4 in 8000 with the points anywhere).
   Example: qbtcAlpha[3., 0.1, 0.05] gives {0.0499, 1.} *)
qbtcAlpha = Compile[{{a, _Real}, {b, _Real}, {theta, _Real}},
  Module[{nSteps, step, low, high, gLow, gOld, gNew, x, xNew, gx, slope, nZeros},
    nSteps = 20;
    step = theta/nSteps;
    nZeros = 0;
    low = 0.;
    high = 0.;
    gLow = 0.;
    gOld = qbtcG[a, b, theta, 0.];
    Do[
      gNew = qbtcG[a, b, theta, k*step];
      If[(gOld < 0. && gNew >= 0.) || (gOld > 0. && gNew <= 0.),
        nZeros = nZeros + 1;
        If[nZeros == 1,
          low = (k - 1)*step;
          high = k*step;
          gLow = gOld
        ]
      ];
      gOld = gNew,
      {k, 1, nSteps}
    ];
    x = 0.;
    If[nZeros > 0,
      x = (low + high)/2.;
      Do[
        gx = qbtcG[a, b, theta, x];
        (* the zero is between low and high: move the end where g has the same sign as at x *)
        If[gx*gLow > 0.,
          low = x,
          high = x
        ];
        slope = a*Cos[x] + b*Sin[x] - 2.*Cos[theta - 2.*x];
        xNew = (low + high)/2.;
        If[slope != 0.,
          xNew = x - gx/slope
        ];
        If[xNew < low || xNew > high,
          xNew = (low + high)/2.
        ];
        x = xNew,
        {8}
      ]
    ];
    (* as in qbtReflectionPoint: E and D on one line from C, V on that line *)
    If[theta < 1.*^-12,
      x = 0.;
      nZeros = 1
    ];
    {x, 1.*nZeros}
  ],
  CompilationOptions -> {"InlineExternalDefinitions" -> True, "InlineCompiledFunctions" -> True}
];

(* the image of the hit d through the flat mirrors, the last mirror first.
     flats    one row for each flat mirror, in the order the photon hits them: {point x, y, z, normal x, y, z}
     nFlats   how many rows are used (0: no flat mirror) *)
qbtcImage = Compile[{{d, _Real, 1}, {flats, _Real, 2}, {nFlats, _Integer}},
  Module[{dImage, p0, n},
    dImage = d;
    Do[
      p0 = {flats[[k, 1]], flats[[k, 2]], flats[[k, 3]]};
      n = qbtcUnit[{flats[[k, 4]], flats[[k, 5]], flats[[k, 6]]}];
      dImage = dImage - 2.*qbtcDot[dImage - p0, n]*n,
      {k, nFlats, 1, -1}
    ];
    dImage
  ],
  CompilationOptions -> {"InlineExternalDefinitions" -> True, "InlineCompiledFunctions" -> True}
];

(* back-trace one hit, without window: the arguments of quarticBackTrace, with flats and nFlats as in qbtcImage.
   Result: {thetaC, phiC, V x, V y, V z, number of zeros}; the last one is 0. if there is no solution *)
qbtcBackTrace = Compile[
  {{e, _Real, 1}, {d, _Real, 1}, {c, _Real, 1}, {radius, _Real}, {flats, _Real, 2}, {nFlats, _Integer}, {trackDir, _Real, 1}},
  Module[{dImage, q, p, axis1, axis2, w, lengthW, cosPart, theta, a, b, alphaAndZeros, alpha, v, u, t, ePerp, eThird, cosTheta,
      thetaC, phiC},
    dImage = qbtcImage[d, flats, nFlats];
    (* the plane through the centre c, the emission point and the image: axis1 towards e, axis2 perpendicular to it *)
    q = Sqrt[qbtcDot[e - c, e - c]];
    p = Sqrt[qbtcDot[dImage - c, dImage - c]];
    axis1 = (e - c)/q;
    cosPart = qbtcDot[dImage - c, axis1];
    w = (dImage - c) - cosPart*axis1;
    lengthW = Sqrt[qbtcDot[w, w]];
    theta = ArcTan[cosPart, lengthW];
    axis2 = 0.*w;
    If[lengthW > 0.,
      axis2 = w/lengthW
    ];
    a = radius*(1./p + Cos[theta]/q);
    b = (radius/q)*Sin[theta];
    alphaAndZeros = qbtcAlpha[a, b, theta];
    alpha = alphaAndZeros[[1]];
    (* the reflection point and the direction of the photon from e *)
    v = c + radius*(Cos[alpha]*axis1 + Sin[alpha]*axis2);
    u = qbtcUnit[v - e];
    (* the axes of the track, as in qbtTrackAxes *)
    t = qbtcUnit[trackDir];
    ePerp = qbtcUnit[{t[[2]], -t[[1]], 0.}];
    eThird = qbtcUnit[{
      ePerp[[2]]*t[[3]] - ePerp[[3]]*t[[2]],
      ePerp[[3]]*t[[1]] - ePerp[[1]]*t[[3]],
      ePerp[[1]]*t[[2]] - ePerp[[2]]*t[[1]]
    }];
    cosTheta = qbtcDot[u, t];
    If[cosTheta > 1.,
      cosTheta = 1.
    ];
    If[cosTheta < -1.,
      cosTheta = -1.
    ];
    thetaC = ArcCos[cosTheta];
    phiC = ArcTan[qbtcDot[u, ePerp], qbtcDot[u, eThird]];
    {thetaC, phiC, v[[1]], v[[2]], v[[3]], alphaAndZeros[[2]]}
  ],
  CompilationOptions -> {"InlineExternalDefinitions" -> True, "InlineCompiledFunctions" -> True}
];

(* the sideways shift of a photon of direction u in the window {normal x, y, z, thickness, nRel}: as qbtWindowShift *)
qbtcShift = Compile[{{u, _Real, 1}, {window, _Real, 1}},
  Module[{normal, cosIn, sin2In, inside},
    normal = qbtcUnit[{window[[1]], window[[2]], window[[3]]}];
    If[qbtcDot[u, normal] < 0.,
      normal = -1.*normal
    ];
    cosIn = qbtcDot[u, normal];
    (* Snell's law: the square of the sine inside the plate, then the direction inside *)
    sin2In = (1. - cosIn*cosIn)/(window[[5]]*window[[5]]);
    inside = u/window[[5]] + (Sqrt[1. - sin2In] - cosIn/window[[5]])*normal;
    window[[4]]*(inside/qbtcDot[inside, normal] - u/cosIn)
  ],
  CompilationOptions -> {"InlineExternalDefinitions" -> True, "InlineCompiledFunctions" -> True}
];

(* back-trace one hit behind the window, with nRounds rounds of the correction: as qbtBackTraceWindowNotCompiled.
   window as in qbtcShift; nRounds = 0: no window, its numbers are not used. Result as qbtcBackTrace *)
qbtcBackTraceWindow = Compile[
  {{e, _Real, 1}, {d, _Real, 1}, {c, _Real, 1}, {radius, _Real}, {flats, _Real, 2}, {nFlats, _Integer}, {window, _Real, 1},
   {trackDir, _Real, 1}, {nRounds, _Integer}},
  Module[{result, dCorrected, dImage, n, u},
    result = qbtcBackTrace[e, d, c, radius, flats, nFlats, trackDir];
    dCorrected = d;
    Do[
      If[result[[6]] > 0.,
        (* the direction of the photon from the mirror to the image of the hit ... *)
        dImage = qbtcImage[dCorrected, flats, nFlats];
        u = qbtcUnit[dImage - {result[[3]], result[[4]], result[[5]]}];
        (* ... and after the flat mirrors *)
        Do[
          n = qbtcUnit[{flats[[k, 4]], flats[[k, 5]], flats[[k, 6]]}];
          u = u - 2.*qbtcDot[u, n]*n,
          {k, 1, nFlats}
        ];
        dCorrected = d - qbtcShift[u, window];
        result = qbtcBackTrace[e, dCorrected, c, radius, flats, nFlats, trackDir]
      ],
      {nRounds}
    ];
    result
  ],
  CompilationOptions -> {"InlineExternalDefinitions" -> True, "InlineCompiledFunctions" -> True}
];

(* the compiled back-trace with the arguments and the result of quarticBackTrace: {thetaC, phiC, V, number of roots}, or
   Missing["NoSolution"]. window: {normal, thickness, nRel}; nRounds = 0: no window *)
qbtBackTraceCompiled[e_, d_, mirror_, flats_List, window_, trackDir_, nRounds_Integer] := Module[
  {nFlats, flatRows, r, result},
  nFlats = Length[flats];
  (* a matrix with no rows is not accepted by a compiled function: without flat mirrors, one row that is not used *)
  flatRows = {{0., 0., 0., 1., 0., 0.}};
  If[nFlats > 0,
    flatRows = Table[
      N[Join[flats[[k, 1]], flats[[k, 2]]]],
      {k, 1, nFlats}
    ]
  ];
  r = qbtcBackTraceWindow[N[e], N[d], N[mirror[[1]]], N[mirror[[2]]], flatRows, nFlats, N[Flatten[window]], N[trackDir], nRounds];
  result = Missing["NoSolution"];
  If[r[[6]] > 0.,
    result = {r[[1]], r[[2]], {r[[3]], r[[4]], r[[5]]}, Round[r[[6]]]}
  ];
  result
];

(* ------------------------------------------------------------------------------------------------------------
   2026-12-20 (step 4): the geometry taken from the rays of a run.
   ------------------------------------------------------------------------------------------------------------ *)
(* a plane through points: the normal is the direction of least spread (the last singular vector). The sign of the
   normal does not matter for a mirror image. Three points at least, not on one line. *)
qbtFitPlanePoints[pts_List] := Module[{p0, sv, nrm},
  If[Length[pts] < 3, Return[Missing["TooFewPoints"]]];
  p0 = Mean[pts];
  sv = SingularValueDecomposition[(# - p0) & /@ pts];
  If[sv[[2, 2, 2]] < 1.*^-9*Max[1., sv[[2, 1, 1]]], Return[Missing["TooFewPoints"]]];   (* all the points on one line *)
  nrm = Last[Transpose[sv[[3]]]];
  <|"P" -> p0, "n" -> nrm, "Flatness" -> Max[Abs[(# - p0) . nrm] & /@ pts]|>
];
(* The pixels of a flat focal surface: Optica gives for each hit its 2D coordinates on the surface (SurfaceCoordinates)
   and its 3D point. On a plane the 3D point is O + u A1 + v A2: O, A1, A2 are fitted from the pairs of the run
   (least squares; exact for a plane, the residual says so). Then a pixel centre in 2D gives its 3D point. *)
qbtSurfaceMap[uv_List, xyz_List] := Module[{m, coef},
  If[Length[uv] < 3 || Length[uv] != Length[xyz], Return[Missing["TooFewPoints"]]];
  m = Map[{1., #[[1]], #[[2]]} &, uv];
  If[MatrixRank[m, Tolerance -> 1.*^-9] < 3, Return[Missing["TooFewPoints"]]];   (* the 2D points on one line *)
  coef = LeastSquares[m, xyz];                                                     (* rows: O, A1, A2 *)
  <|"O" -> coef[[1]], "A" -> Transpose[coef[[2 ;; 3]]], "Residual" -> Max[Norm /@ (m . coef - xyz)], "N" -> Length[uv]|>
];
qbtSurfacePoint[map_Association, {u_, v_}] := map["O"] + map["A"] . {u, v};   (* 2026-12-30: {u, v}, as everywhere (was {a, b}) *)
(* the centre of the pixel: the rule of digitize in src/optics.wl (offset 0): the pixel grid starts at the origin of
   Optica's surface coordinates *)
qbtPixelCentre[{u_, v_}, pitch_] := pitch*Floor[{u, v}/pitch] + pitch/2;

(* ------------------------------------------------------------------------------------------------------------
   2026-12-20 (step 4): the analysis of the photons of a run.
   A mirror hypothesis is <|"mirror" -> {centre, radius}, "flats" -> {{point, normal}, ...}|> (the flat mirrors in the
   order the photon hits them). The window, if the photon crossed it, is {normal, thickness, nRel}; otherwise Missing.
   ------------------------------------------------------------------------------------------------------------ *)
Options[qbtBackTraceHit] = {"Compiled" -> True}; (* 2027-01-02: see quarticBackTrace *)
qbtBackTraceHit[e_, d_, hyp_Association, window_, trackDir_, nIter_Integer, OptionsPattern[]] := If[MissingQ[window],
  quarticBackTrace[e, d, hyp["mirror"], hyp["flats"], trackDir, "Compiled" -> OptionValue["Compiled"]],
  quarticBackTraceWindow[e, d, hyp["mirror"], hyp["flats"], window, trackDir, nIter, "Compiled" -> OptionValue["Compiled"]]
];

(* One photon of the run:
     ph = <|"track" -> index in tracks, "E" -> true emission point, "V" -> true point on the primary mirror,
            "pri" -> the hypothesis of its primary mirror (a key of hypotheses), "D" -> hit on the focal surface (3D),
            "uv" -> the hit in the 2D coordinates of the surface, "fs" -> the focal surface (a key of surfaceMaps),
            "window" -> {normal, thickness, nRel} or Missing, "wavelength" -> microns|>
     tracks = {<|"thetaTrnsvrs", "thetaThrdDim", "rEnt", "rEnd", "trackDir"|>, ...}
   The truth: thetaC and phiC of the photon from E to V (its first segment).
   The back-traces, each compared with the truth:
     Exact  true E, hit D                         (exact to rounding expected: it checks the geometry)
     F      E at the fraction f of the track, D   (the emission-point error, as in a reconstruction)
     Pix    true E, centre of the pixel of D      (the pixel error)
     FPix   E at f, centre of the pixel of D      (both)
     Other  E at f, D, with each other hypothesis (split optics: how far the wrong mirror is)
   A back-trace without solution gives Missing. *)
(* 2026-12-21: fAssumed (owner's request): a list of assumed fractions; each photon is also back-traced from the emission
   point at each of them, with its own primary mirror and its true hit D (the emission-point error alone, no pixel):
     dThetaFAssumed   {thetaC back-traced - thetaC true, for each fraction of fAssumed} ({} when fAssumed is {})
   qbtEmissionMatrices puts them, azimuth by azimuth, into the matrix true fraction x assumed fraction. *)
qbtAnalyseOne[ph_Association, tracks_List, hyps_Association, maps_Association, f_, pitch_, nIter_Integer, fAssumed_List,
  compiled_] := Module[   (* 2027-01-02: compiled: True or False, the option "Compiled" of quarticBackTrace *)
  {tr, tdir, truth, eF, own, win, map, dPix, bt, dTh, dPh, exact, atF},
  tr = tracks[[ph["track"]]];
  tdir = tr["trackDir"];
  truth = qbtPhotonAngles[ph["E"], ph["V"], tdir];
  eF = qbtEmissionPoint[tr["rEnt"], tr["rEnd"], f];
  own = hyps[ph["pri"]];
  win = ph["window"];
  map = Lookup[maps, ph["fs"], Missing["NoSurfaceMap"]];
  dPix = If[NumericQ[pitch] && pitch > 0 && AssociationQ[map] && VectorQ[ph["uv"], NumericQ],
    qbtSurfacePoint[map, qbtPixelCentre[ph["uv"], pitch]], Missing["NoPixel"]];
  bt[e_, d_, h_] := If[MissingQ[d] || ! AssociationQ[h], Missing["NoSolution"], qbtBackTraceHit[e, d, h, win, tdir, nIter, "Compiled" -> compiled]];
  dTh[r_] := If[MissingQ[r], Missing["NoSolution"], r[[1]] - truth[[1]]];
  dPh[r_] := If[MissingQ[r], Missing["NoSolution"], Mod[r[[2]] - truth[[2]] + Pi, 2*Pi] - Pi];
  exact = bt[ph["E"], ph["D"], own];
  atF = bt[eF, ph["D"], own];
  (* 2026-12-20: "uv", the hit in the 2D coordinates of the focal surface: for the azimuth and photon printout of
     optics.nb (it matches the azimuths of doEvalOpticsPerformance by their mean hit) *)
  (* 2026-12-29: "usefulPart", from the track: the part of its path in the gas whose light can be detected; 1 if it is not given *)
  <|"track" -> ph["track"], "usefulPart" -> Lookup[tr, "usefulPart", 1.], "pri" -> ph["pri"], "fs" -> ph["fs"], "uv" -> ph["uv"], "window" -> ! MissingQ[win], "wavelength" -> ph["wavelength"],
    "fTrue" -> qbtTrackFraction[tr["rEnt"], tr["rEnd"], ph["E"]],
    "thetaCTrue" -> truth[[1]], "phiCTrue" -> truth[[2]],
    "dThetaExact" -> dTh[exact],
    "dPhiExact" -> dPh[exact],
    "dVExact" -> If[MissingQ[exact], Missing["NoSolution"], Norm[exact[[3]] - ph["V"]]],
    "roots" -> If[MissingQ[exact], 0, exact[[4]]],
    "dThetaF" -> dTh[atF],
    (* 2026-12-28: "dPhiF", the azimuth error with the assumed emission point, and "hit", the 3D hit: for the comparison with the
       paraxial matrix (thetaPhiParaxialQuartic in paraxialMatrixOptics.wl) *)
    "dPhiF" -> dPh[atF], "hit" -> ph["D"],
    "dThetaPix" -> dTh[bt[ph["E"], dPix, own]],
    "dThetaFPix" -> dTh[bt[eF, dPix, own]],
    "dThetaOther" -> Association[KeyValueMap[Function[{k, h}, k -> dTh[bt[eF, ph["D"], h]]], KeyDrop[hyps, {ph["pri"]}]]],
    "dThetaFAssumed" -> Map[dTh[bt[qbtEmissionPoint[tr["rEnt"], tr["rEnd"], #], ph["D"], own]] &, fAssumed]|>
];
Options[qbtAnalysePhotons] = {"Compiled" -> True}; (* 2027-01-02: see quarticBackTrace *)
qbtAnalysePhotons[photons_List, tracks_List, hyps_Association, maps_Association, f_?NumericQ, pitch_, nIter_Integer, fAssumed_List : {},
  OptionsPattern[]] := Module[{compiled},
  compiled = OptionValue["Compiled"];
  Table[
    qbtAnalyseOne[photon, tracks, hyps, maps, f, pitch, nIter, fAssumed, compiled],
    {photon, photons}
  ]
];

(* ------------------------------------------------------------------------------------------------------------
   2026-12-21: the emission-point matrix (owner's request). At a fixed azimuth, the photons emitted at the true
   fractions f_i of the track (the emission points of the source) are back-traced from each assumed fraction g_j:
     M[i, j] = thetaC back-traced (emission point at g_j) - thetaC true      (rad; true hit D, own primary mirror)
   One matrix per track, primary mirror and azimuth (the photons with the same true phiC: the groups of
   qbtAzimuthTable). Rows: the true fractions of the track (all azimuths together, so that the matrices of a track
   have the same rows); columns: the assumed fractions, nTrue + n1 of them evenly from the first to the last true
   fraction. With the chr source a cell holds the mean over the wavelengths of that emission point. A row without
   photons (lost, or on the other primary mirror of the split optics) is Missing.
   Why not up to f = 1: there the assumed point is on the primary mirror (q = R), the constant term of the quartic
   vanishes and t = 0 is a root: V = E, no photon direction. The gun source of optics.nb (CherenkovPhotonsXYTrack)
   keeps a small margin from the mirror, for the same reason, and (2026-12-21, owner) one from the track entrance; its
   points are evenly spaced in between. So the grid runs from the first to the last true point, not from 0 to 1.
   With n1 = nTrue - 1 the true points are every second column, and there the error is 0 to rounding (a check).
   ------------------------------------------------------------------------------------------------------------ *)
qbtTrueFractions[photons_List, tracks_List] := Map[Function[i,
    Union[Map[Round[qbtTrackFraction[tracks[[i, "rEnt"]], tracks[[i, "rEnd"]], #["E"]], 10.^-6] &, Select[photons, #["track"] == i &]]]],
  Range[Length[tracks]]];
qbtAssumedFractions[fFirst_?NumericQ, fLast_?NumericQ, nPoints_Integer] /; nPoints >= 2 := Subdivide[N[fFirst], N[fLast], nPoints - 1];
(* one Association per track, primary mirror and azimuth, sorted as qbtAzimuthTable:
     track, pri, phiCTrue, fTrue (the rows: trueFractions of the track), fAssumed (the columns),
     photons (photons of the azimuth), matrix (Length[fTrue] x Length[fAssumed], rad; Missing where no photon) *)
qbtEmissionMatrices[rows_List, trueFractions_List, fAssumed_List] := SortBy[
  KeyValueMap[Function[{key, g}, Module[{fRows = trueFractions[[key[[1]]]], cell},
      (* the photons of the group at the true fraction fi: the mean of their errors for the j-th assumed fraction *)
      cell[fi_, j_] := qbtMean[Map[#["dThetaFAssumed"][[j]] &, Select[g, Abs[#["fTrue"] - fi] < 10.^-6 &]]];
      <|"track" -> key[[1]], "pri" -> key[[2]], "phiCTrue" -> g[[1, "phiCTrue"]], "fTrue" -> fRows, "fAssumed" -> fAssumed,
        "photons" -> Length[g], "matrix" -> Table[cell[fi, j], {fi, fRows}, {j, Length[fAssumed]}]|>]],
    GroupBy[Select[rows, ListQ[#["dThetaFAssumed"]] && Length[#["dThetaFAssumed"]] == Length[fAssumed] &], Prepend[qbtAzimuthKey[#], #["track"]] &]],
  {#["track"], #["pri"], #["phiCTrue"]} &];
(* the matrices of one track and one primary mirror together: in each cell the RMS (Sqrt[Mean[x^2]]) and the mean of
   the azimuths with a value; Missing where no azimuth has one:
     track, pri, fTrue, fAssumed, azimuths (matrices of the track and mirror), rms, mean (rad) *)
qbtEmissionMatrixRMS[matrices_List] := KeyValueMap[Function[{key, ms}, Module[{cells},
    cells[i_, j_] := Select[ms[[All, "matrix"]][[All, i, j]], NumericQ];
    <|"track" -> key[[1]], "pri" -> key[[2]], "fTrue" -> ms[[1, "fTrue"]], "fAssumed" -> ms[[1, "fAssumed"]], "azimuths" -> Length[ms],
      "rms" -> Table[With[{v = cells[i, j]}, If[v === {}, Missing["NoValues"], Sqrt[Mean[v^2]]]], {i, Length[ms[[1, "fTrue"]]]}, {j, Length[ms[[1, "fAssumed"]]]}],
      "mean" -> Table[qbtMean[cells[i, j]], {i, Length[ms[[1, "fTrue"]]]}, {j, Length[ms[[1, "fAssumed"]]]}]|>]],
  GroupBy[matrices, {#["track"], #["pri"]} &]];

(* statistics of a list, missing values dropped: Missing if too few values *)
qbtMean[x_List] := With[{v = Select[x, NumericQ]}, If[v === {}, Missing["NoValues"], Mean[v]]];
qbtSD[x_List] := With[{v = Select[x, NumericQ]}, If[Length[v] < 2, Missing["NoValues"], StandardDeviation[v]]];
qbtMaxAbs[x_List] := With[{v = Select[x, NumericQ]}, If[v === {}, Missing["NoValues"], Max[Abs[v]]]];
qbtMinOther[row_] := With[{v = Select[Values[row["dThetaOther"]], NumericQ]}, If[v === {}, Missing["NoOther"], Min[Abs[v]]]];
qbtOtherCloser[rows_List] := Count[rows, r_ /; NumericQ[r["dThetaF"]] && NumericQ[qbtMinOther[r]] && qbtMinOther[r] < Abs[r["dThetaF"]]];

(* 2026-12-20: the emission-point error for an emission spread uniformly along the track, as doEvalOpticsPerformance
   gives its focusing error (range of the ring radius along the track / Sqrt[12], mean over the azimuths). The photons
   of a run come from a few points along the track (numPhoAlongTrack: 3 gives the two ends and the middle), so the sd
   of their errors (emissionSD) is larger than this: 1.4 to 1.7 times for 3 points. Here: the photons of one azimuth
   and one primary mirror (same true phiC; with the chr source, all wavelengths together), the slope s of their error
   against the fraction of the track at emission (fTrue; least squares); the error of a uniform emission is then
   s (fTrue - f): its sd |s|/Sqrt[12]. The mean over the azimuths with 2 or more emission points. Missing if there is
   none.
   2026-12-29 (owner): the light emitted before a flat mirror is lost, so the uniform emission is along the useful path only,
   a part p ("usefulPart") of the path in the gas: fTrue spans p instead of 1, and the error is p |s|/Sqrt[12]. *)
(* 2026-12-20: the azimuth of a photon (its primary mirror and its true phiC: the key of a group) and the slope of the
   errors d against the fractions f of one group, shared by qbtEmissionUniform and qbtAzimuthTable *)
qbtAzimuthKey[r_] := {r["pri"], Round[{Cos[r["phiCTrue"]], Sin[r["phiCTrue"]]}, 10^-6]};
qbtSlope[f_List, d_List] := If[Length[f] < 2 || Max[f] - Min[f] < 10^-6, Missing["NoSlope"], Covariance[f, d]/Variance[f]];
qbtUsefulPart[r_] := Lookup[r, "usefulPart", 1.];
qbtEmissionUniform[sel_List] := Module[{groups, slopes},
  groups = Values[GroupBy[Select[sel, NumericQ[#["dThetaF"]] && NumericQ[#["fTrue"]] &], qbtAzimuthKey]];
  slopes = Select[Map[qbtUsefulPart[First[#]]*qbtSlope[#[[All, "fTrue"]], #[[All, "dThetaF"]]] &, groups], NumericQ];
  If[slopes === {}, Missing["NoValues"], Mean[Abs[slopes]]/Sqrt[12.]]];

(* 2026-12-20: the rows of qbtAnalysePhotons azimuth by azimuth, for the fuller printout of optics.nb (backTracePrint
   with "Level" -> "Azimuth" or "Photon"). One Association per track, primary mirror and azimuth: the groups of
   qbtEmissionUniform (the photons with the same true phiC; with the chr source, all wavelengths together), sorted by
   track, primary mirror and phiC. In each group the photons are in the order of fTrue. Angles and errors in rad:
     track, pri, phiCTrue, photons, fs (the focal surfaces of the hits), window (photons through the window),
     uvMean        the mean hit on the focal surface (2D, mm; Missing without 2D hits),
     fTrue, dThetaF, dThetaPix, dThetaFPix    one value per photon,
     emissionMean  Mean[dThetaF],
     emissionSlope s = Covariance[fTrue, dThetaF] / Variance[fTrue], the least-squares slope of dThetaF against fTrue
                   (the photons with both numeric; Missing with fewer than 2 emission points),
     emissionUniform  p |s|/Sqrt[12]: the error of an emission uniform along the useful path of the track, the part p
                   ("usefulPart") of its path in the gas. Its mean over the azimuths of a track is qbtEmissionUniform,
     otherMinAbs   split optics: Min |dTheta| with the other primary mirror (E at f, hit D) *)
qbtAzimuthTable[rows_List] := SortBy[
  KeyValueMap[Function[{key, g0}, Module[{g = SortBy[g0, #["fTrue"] &], ok, uv},
      ok = Select[g, NumericQ[#["dThetaF"]] && NumericQ[#["fTrue"]] &];
      uv = Select[g[[All, "uv"]], VectorQ[#, NumericQ] &];
      <|"track" -> key[[1]], "pri" -> key[[2]], "phiCTrue" -> g[[1, "phiCTrue"]], "photons" -> Length[g],
        "fs" -> Union[g[[All, "fs"]]], "window" -> Count[g, r_ /; TrueQ[r["window"]]],
        "uvMean" -> If[uv === {}, Missing["NoHits"], Mean[uv]],
        "fTrue" -> g[[All, "fTrue"]], "dThetaF" -> g[[All, "dThetaF"]], "dThetaPix" -> g[[All, "dThetaPix"]],
        "dThetaFPix" -> g[[All, "dThetaFPix"]], "emissionMean" -> qbtMean[g[[All, "dThetaF"]]],
        "emissionSlope" -> qbtSlope[ok[[All, "fTrue"]], ok[[All, "dThetaF"]]],
        "emissionUniform" -> With[{s = qbtSlope[ok[[All, "fTrue"]], ok[[All, "dThetaF"]]]}, If[NumericQ[s], qbtUsefulPart[First[g]]*Abs[s]/Sqrt[12.], s]],
        "otherMinAbs" -> With[{v = Select[qbtMinOther /@ g, NumericQ]}, If[v === {}, Missing["NoOther"], Min[v]]]|>]],
    GroupBy[rows, Prepend[qbtAzimuthKey[#], #["track"]] &]],
  {#["track"], #["pri"], #["phiCTrue"]} &];

(* Track by track (angles in rad, residuals in rad):
     photons, byMirror (photons by primary mirror), window (photons through the window),
     thetaCTrueMean, thetaCTrueSD (the spread of the true angle: the chromatic spread, 0 with one wavelength),
     exactMaxAbs, emissionMean, emissionSD, emissionUniform (qbtEmissionUniform), emissionUniformByMirror (the same
     by primary mirror), pixelSD, totalSD, otherMinAbs, otherCloser *)
qbtTrackTable[rows_List, tracks_List] := Map[Function[i, Module[{sel = Select[rows, #["track"] == i &]},
    <|"track" -> i, "thetaTrnsvrs" -> tracks[[i, "thetaTrnsvrs"]], "thetaThrdDim" -> tracks[[i, "thetaThrdDim"]],
      "photons" -> Length[sel], "byMirror" -> Counts[sel[[All, "pri"]]], "window" -> Count[sel, r_ /; r["window"]],
      "thetaCTrueMean" -> qbtMean[sel[[All, "thetaCTrue"]]], "thetaCTrueSD" -> qbtSD[sel[[All, "thetaCTrue"]]],
      "exactMaxAbs" -> qbtMaxAbs[sel[[All, "dThetaExact"]]],
      "emissionMean" -> qbtMean[sel[[All, "dThetaF"]]], "emissionSD" -> qbtSD[sel[[All, "dThetaF"]]],
      "emissionUniform" -> qbtEmissionUniform[sel],
      "emissionUniformByMirror" -> Map[qbtEmissionUniform, GroupBy[sel, #["pri"] &]],
      "pixelSD" -> qbtSD[sel[[All, "dThetaPix"]]], "totalSD" -> qbtSD[sel[[All, "dThetaFPix"]]],
      "otherMinAbs" -> With[{v = Select[qbtMinOther /@ sel, NumericQ]}, If[v === {}, Missing["NoOther"], Min[v]]],
      "otherCloser" -> qbtOtherCloser[sel]|>]],
  Range[Length[tracks]]];

(* The whole run: the same quantities over all the photons, and the median over the tracks of the spreads by track *)
qbtRunSummary[rows_List, trackTable_List] := Module[{med},
  med[k_] := With[{v = Select[trackTable[[All, k]], NumericQ]}, If[v === {}, Missing["NoValues"], Median[v]]];
  <|"photons" -> Length[rows], "tracks" -> Count[trackTable, t_ /; t["photons"] > 0],
    "byMirror" -> Counts[rows[[All, "pri"]]], "window" -> Count[rows, r_ /; r["window"]],
    "roots" -> Tally[rows[[All, "roots"]]],
    "exactMaxAbs" -> qbtMaxAbs[rows[[All, "dThetaExact"]]], "exactPhiMaxAbs" -> qbtMaxAbs[rows[[All, "dPhiExact"]]],
    "exactVMax" -> qbtMaxAbs[rows[[All, "dVExact"]]],
    "emissionMean" -> qbtMean[rows[[All, "dThetaF"]]], "emissionSD" -> qbtSD[rows[[All, "dThetaF"]]],
    "emissionSDTrackMedian" -> med["emissionSD"], "emissionUniformTrackMedian" -> med["emissionUniform"],
    "pixelSD" -> qbtSD[rows[[All, "dThetaPix"]]], "pixelSDTrackMedian" -> med["pixelSD"],
    "totalSD" -> qbtSD[rows[[All, "dThetaFPix"]]], "totalSDTrackMedian" -> med["totalSD"],
    "thetaCTrueSDTrackMedian" -> med["thetaCTrueSD"],
    "otherMinAbs" -> With[{v = Select[qbtMinOther /@ rows, NumericQ]}, If[v === {}, Missing["NoOther"], Min[v]]],
    "otherMedianAbs" -> With[{v = Select[qbtMinOther /@ rows, NumericQ]}, If[v === {}, Missing["NoOther"], Median[v]]],
    "otherCloser" -> qbtOtherCloser[rows],
    "noSolution" -> Count[rows, r_ /; ! NumericQ[r["dThetaExact"]]]|>
];

End[];
EndPackage[];
