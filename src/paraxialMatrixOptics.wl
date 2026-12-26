(* ::Package:: *)
(* paraxialMatrixOptics.wl -- the paraxial (ABCD) matrix of an optics.nb run: where the best focus is, for each track and
   mirror half. Created 2026-12-23 (owner's request; docs/optics/optics.pdf, sections 5 and 9).

   optics.nb calls paraxialOpticsRun (section SINGLE HIGH-MOMENTUM TRACK PERFORMANCE > PARAXIAL MATRIX), after the ray trace.
   For each track and half (L, H; M for the non-split optics):
   - the central ray: from the mean emission point of the photons of that track and half that reach the focal surface, in
     their mean direction;
   - the matrix: Optica traces the central ray and 8 rays a little displaced from it (sideways by paraxialStepMm, and in
     direction by paraxialStepRad, both signs, in two directions). Near the central ray
        position on the screen = A . (sideways displacement) + B . (change of direction)
        direction at the screen = C . (sideways displacement) + D . (change of direction)
     with A, B, C, D 2x2 matrices: direction 1 is in the plane where the mirrors are tilted (x-y of Optica), direction 2
     across it. Positions are measured in the plane perpendicular to the central ray, at its hit on the screen.
   Optica has a function for this, FindABCDMatrix: it agrees for a ray exactly in the tilt plane, but for the rays of real
   tracks, a little out of it, its result is not usable (checked 2026-12-23): hence the displaced rays.

   From the matrix:
   - focus: parallel light (same direction, different positions) meets where A = 0. At a distance s beyond the screen, along
     the ray, A becomes A + s C: the two foci are the two s with Det[A + s C] = 0 (s < 0: before the screen). Their
     distance is the astigmatism, that no screen position can remove. The best s makes the sum of the squares of the
     elements of A + s C smallest;
   - focal lengths: 1/(singular values of C);
   - emission-point error on thetaC (mrad), with the definition of the focusing error of doEvalOpticsPerformance: a photon
     emitted 1 mm farther along the track, with the same direction, is displaced sideways by q (length Sin[thetaC], in the
     plane of track and photon). Its angle changes by Inverse[B] . A . q; the part along q is the change of thetaC, the other
     part (azimuth) does not count. For emission uniform over the length L: L/Sqrt[12] |change of thetaC|, averaged over the
     photons (so over the azimuths). It is the first-order part of the focusing error: no aberrations.
   Second order (2026-12-23, owner's request: H has the shorter radius and the larger angle of incidence, about 12 degrees). The
   photons of a ring are up to about 50 mrad away from the central ray, and there A and B are not the same. To the next order they
   change linearly with alpha, the direction of the photon with respect to the central ray:
        A(photon) = A + dA . alpha,   B(photon) = B + dB . alpha
     dA, dB: the second derivatives of the position on the screen, position x direction and direction x direction, from 24 more
     rays, displaced in two ways at once. Still one central ray and one set of coefficients for each track and mirror. The
     second-order term position x position is not used: the displacements from the emission point are small (about 25 mm).
   Runs in Global`, as quarticBackTraceOptics.wl, and is read after it: it uses its functions that read the run
   (backTraceConfiguration, backTraceTracks, backTraceReadPhotons). Written directly as .wl (no native copy). *)

ClearAll[paraxialFrame, paraxialTrace, paraxialMatrix, paraxialFocus, paraxialErrorMrad, paraxialSystem, paraxialOpticsRun,
  paraxialPrint, paraxialNumber,
  paraxialSecondOrder, paraxialErrorSecondOrderMrad];

paraxialStepMm = 1.;       (* sideways displacement of the rays (mm) *)
paraxialStepRad = 0.0005;  (* change of direction of the rays (rad) *)
(* second order: larger steps, because the differences are smaller *)
paraxialStep2Mm = 5.;
paraxialStep2Rad = 0.005;

(* two directions perpendicular to the ray direction d: the first in the x-y plane of Optica, where the mirrors are tilted *)
paraxialFrame[d_List] := Module[{e1 = Normalize[{-d[[2]], d[[1]], 0.}]}, {e1, Cross[d, e1]}];

(* rays through the optics: rays is a list of {start, direction}; for each ray, its segments {start, end, component where it ends},
   in order. One ray trace for all the rays: much faster than one for each. SourceID: the number Optica gives to each source,
   in the order they are created *)
paraxialTrace[optics_, rays_List] := Module[{segments},
  segments = ReadRays[
    PropagateSystem[{Map[Move[SingleRay[], #[[1]], Normalize[#[[2]]]] &, rays], optics}, SequentialTrace -> True],
    {SourceID, RayStart, RayEnd, ComponentNumber}];
  If[MatchQ[segments, {{_, _List, _List, _} ..}], Values[KeySort[GroupBy[segments, First -> Rest]]], {}]];

(* The matrix around the ray that starts at startPoint in the direction "dir". trace: a function of a list of {start, direction}
   that returns the segments of each ray (paraxialTrace; the tests give another one). Returns {A, B, C, D}, the hit, the direction at the screen
   and the normal of the screen; Missing[...] if a ray does not follow the same components as the central one. *)
paraxialMatrix[trace_, startPoint_List, dir_List] := Module[
  {d = Normalize[N[dir]], in, out, traced, central, path, hit, dOut, rays, rays2, move, inPlane, columns, m, normal},
  in = paraxialFrame[d];
  (* the central ray, then the 8 displaced rays: + and - for each of: position along in1, in2, direction along in1, in2 *)
  (* then the 24 rays of the second order: 16 with position along e and direction along g, 4 with direction along in1 and in2,
     4 with direction along in1 or in2; in the order paraxialSecondOrder reads them *)
  move[position_, direction_] := {startPoint + position . in, Normalize[d + direction . in]};
  traced = trace[Join[
    {{startPoint, d}},
    Flatten[Table[move[sign*paraxialStepMm*e, {0., 0.}], {e, IdentityMatrix[2]}, {sign, {1, -1}}], 1],
    Flatten[Table[move[{0., 0.}, sign*paraxialStepRad*e], {e, IdentityMatrix[2]}, {sign, {1, -1}}], 1],
    Flatten[Table[move[s1*paraxialStep2Mm*e, s2*paraxialStep2Rad*g], {e, IdentityMatrix[2]}, {g, IdentityMatrix[2]}, {s1, {1, -1}}, {s2, {1, -1}}], 3],
    Flatten[Table[move[{0., 0.}, paraxialStep2Rad*{s1, s2}], {s1, {1, -1}}, {s2, {1, -1}}], 1],
    Flatten[Table[move[{0., 0.}, s1*paraxialStep2Rad*e], {e, IdentityMatrix[2]}, {s1, {1, -1}}], 1]]];
  If[! (ListQ[traced] && Length[traced] == 33), Return[Missing["NoRay"]]];
  central = First[traced]; rays = traced[[2 ;; 9]]; rays2 = traced[[10 ;; 33]];
  path = Round[central[[All, 3]]];
  If[! AllTrue[rays, Round[#[[All, 3]]] === path &], Return[Missing["AnotherPath"]]];
  hit = central[[-1, 2]];
  dOut = Normalize[hit - central[[-1, 1]]];
  out = paraxialFrame[dOut];
  (* where each ray crosses the plane perpendicular to the central ray at its hit, and its direction there *)
  inPlane[ray_] := Module[{p = ray[[-1, 1]], v = Normalize[ray[[-1, 2]] - ray[[-1, 1]]], x},
    x = p + v*((hit - p) . dOut)/(v . dOut);
    Join[out . (x - hit), (out . v)/(v . dOut)]];
  columns = Map[inPlane, rays];
  m = Transpose[{
    (columns[[1]] - columns[[2]])/(2*paraxialStepMm), (columns[[3]] - columns[[4]])/(2*paraxialStepMm),
    (columns[[5]] - columns[[6]])/(2*paraxialStepRad), (columns[[7]] - columns[[8]])/(2*paraxialStepRad)}];
  (* the normal of the screen, from the hits of the rays with another direction *)
  normal = Normalize[Cross[rays[[5, -1, 2]] - rays[[6, -1, 2]], rays[[7, -1, 2]] - rays[[8, -1, 2]]]];
  If[normal . dOut < 0, normal = -normal];
  <|"A" -> m[[1 ;; 2, 1 ;; 2]], "B" -> m[[1 ;; 2, 3 ;; 4]], "C" -> m[[3 ;; 4, 1 ;; 2]], "D" -> m[[3 ;; 4, 3 ;; 4]],
    "path" -> path, "hit" -> hit, "direction" -> dOut, "normal" -> normal,
    "dirIn" -> d, "frameIn" -> in, "frameOut" -> out,
    (* the last segments of the central ray and of the rays of the second order; Missing if one of them takes another path *)
    "rays2" -> If[AllTrue[rays2, Round[#[[All, 3]]] === path &], Map[Last[#][[{1, 2}]] &, Prepend[rays2, central]], Missing["AnotherPath"]]|>
];

(* the second-order coefficients, with the screen moved by s along the central ray: dA[[i, j, k]] = second derivative of the
   position i on the screen by the position j and the direction k; dB[[i, j, k]]: by the directions j and k. The position on the
   screen: the real hit on the (flat) screen, seen along the central ray *)
paraxialSecondOrder[m_Association, s_ : 0] := Module[{x, x0, mixed, both, single, dB12, dB11, dB22},
  If[MissingQ[m["rays2"]], Return[m["rays2"]]];
  x = Map[Function[seg, Module[{v = Normalize[seg[[2]] - seg[[1]]], p},
      p = seg[[1]] + v*((m["hit"] + s*m["direction"] - seg[[1]]) . m["normal"])/(v . m["normal"]);
      m["frameOut"] . (p - m["hit"])]], m["rays2"]];
  x0 = x[[1]];
  (* 16 rays: position j, direction k, signs (+,+), (+,-), (-,+), (-,-) *)
  mixed = Table[With[{g = x[[2 + 8*(j - 1) + 4*(k - 1) ;; 5 + 8*(j - 1) + 4*(k - 1)]]},
      (g[[1]] - g[[2]] - g[[3]] + g[[4]])/(4*paraxialStep2Mm*paraxialStep2Rad)], {j, 2}, {k, 2}];
  both = x[[18 ;; 21]]; single = x[[22 ;; 25]];
  dB12 = (both[[1]] - both[[2]] - both[[3]] + both[[4]])/(4*paraxialStep2Rad^2);
  dB11 = (single[[1]] + single[[2]] - 2*x0)/paraxialStep2Rad^2;
  dB22 = (single[[3]] + single[[4]] - 2*x0)/paraxialStep2Rad^2;
  (* mixed is indexed {j, k, i}: the position on the screen i goes first *)
  <|"dA" -> Transpose[mixed, {2, 3, 1}], "dB" -> Transpose[{{dB11, dB12}, {dB12, dB22}}, {2, 3, 1}]|>
];

(* the foci (distances from the screen along the ray, mm; positive: beyond the screen), the best position and the focal
   lengths, from the matrix *)
paraxialFocus[m_Association] := Module[{a = m["A"], c = m["C"], foci, best},
  If[Abs[Det[c]] < 1.*^-14, Return[Missing["NoFocus"]]];   (* no focusing: 1/f^2 below (1/10 km)^2 *)
  (* the foci are the eigenvalues of -Inverse[C] . A; the one that focuses mostly direction 1 is given first *)
  foci = Module[{sys = Eigensystem[-Inverse[c] . a]}, Re[If[Abs[sys[[2, 1, 1]]] >= Abs[sys[[2, 1, 2]]], sys[[1]], Reverse[sys[[1]]]]]];
  best = -Total[a*c, 2]/Total[c^2, 2];
  <|"foci" -> foci, "astigmatism" -> Abs[foci[[1]] - foci[[2]]], "best" -> best,
    (* the same move of the screen along its normal *)
    "bestAlongNormal" -> best*(m["direction"] . m["normal"]), "focalLengths" -> 1/SingularValueList[c]|>
];

(* the emission-point error on thetaC (mrad), see the header. displacements: for each photon its sideways displacement
   {along direction 1, along direction 2} for 1 mm of the track; range: the length of track with emission (mm); the screen is
   moved by s along the ray *)
paraxialErrorMrad[m_Association, displacements_List, range_, s_ : 0] := Module[{e},
  e = Inverse[m["B"] + s*m["D"]] . (m["A"] + s*m["C"]);
  1000*range/Sqrt[12.]*Mean[Map[Abs[Normalize[#] . (e . #)] &, displacements]]
];

(* the same error to the second order: each photon with its own A and B. directions: the directions of the photons; trackDir: the
   direction of the track; range, s: as above *)
paraxialErrorSecondOrderMrad[m_Association, directions_List, trackDir_List, range_, s_ : 0] := Module[
  {second = paraxialSecondOrder[m, s], a0 = m["A"] + s*m["C"], b0 = m["B"] + s*m["D"], d = m["dirIn"], in = m["frameIn"], change},
  If[MissingQ[second], Return[second]];
  change[v_] := Module[{alpha, q, dAlpha, w, u, du},
    alpha = (in . v)/(d . v);                              (* the direction of the photon from the central ray *)
    q = in . (trackDir - v*(trackDir . d)/(v . d));        (* 1 mm along the track, in the plane perpendicular to the central ray *)
    dAlpha = Inverse[b0 + second["dB"] . alpha] . (a0 + second["dA"] . alpha) . q;
    (* the change of the angle between the photon and the track *)
    w = d + alpha . in; u = Normalize[w];
    du = (dAlpha . in - u*(u . (dAlpha . in)))/Norm[w];
    (trackDir . du)/Sqrt[1 - (trackDir . u)^2]];
  1000*range/Sqrt[12.]*Mean[Map[Abs[change[#]] &, directions]]
];

(* the components of a half: the split optics have a list for each half in the definition file *)
paraxialSystem[half_String] := Switch[half, "L", myOpticsL, "H", myOpticsH, _, myOptics];

(* the matrices of the run: one Association per track and half *)
paraxialOpticsRun[system_] := Module[{t0 = AbsoluteTime[], tracks, photons, groups, rows},
  If[! (ListQ[trackAngles] && ListQ[allREnd] && trackAngles =!= {} && Length[trackAngles] == Length[allREnd]),
    Print[" PARAXIAL MATRIX: no tracks in this run (trackAngles, allREnd: gun and chr sources only): skipped"];
    Return[Missing["NoTracks"]]];
  tracks = backTraceTracks[];
  photons = backTraceReadPhotons[system, backTraceConfiguration[], tracks]["photons"];
  If[photons === {}, Print[" PARAXIAL MATRIX: no photon on a focal surface: skipped"]; Return[Missing["NoPhotons"]]];
  groups = KeySort[GroupBy[photons, {#["track"], #["pri"]} &]];
  rows = KeyValueMap[Function[{key, group}, Module[{track = tracks[[key[[1]]]], startPoint, dir, m, focus, shifts, range, directions},
      startPoint = Mean[group[[All, "E"]]];
      directions = Map[Normalize[#["V"] - #["E"]] &, group];
      dir = Normalize[Mean[directions]];
      m = paraxialMatrix[Function[rays, paraxialTrace[paraxialSystem[key[[2]]], rays]], startPoint, dir];
      (* the central ray must end on the focal surface: the last component of the half *)
      If[AssociationQ[m] && Last[m["path"]] != Length[paraxialSystem[key[[2]]]], m = Missing["NotOnTheScreen"]];
      focus = If[AssociationQ[m], paraxialFocus[m], m];
      (* 1 mm along the track, seen sideways from the direction of each photon *)
      shifts = Map[Function[v, paraxialFrame[v] . track["trackDir"]], directions];
      (* the length of track with emission: from all the photons of the track, not only those of this mirror (H gets only a part
         of the emission points), as doEvalOpticsPerformance, which scales up to all the emission points (focErrCoeff) *)
      range = Max[#] - Min[#] &[Select[photons, Function[ph, ph["track"] == key[[1]]]][[All, "E"]] . track["trackDir"]];
      <|"track" -> key[[1]], "thetaY" -> 1000*track["thetaY"], "thetaX" -> 1000*track["thetaX"], "half" -> key[[2]],
        "photons" -> Length[group], "start" -> startPoint, "dir" -> dir, "matrix" -> m, "focus" -> focus,
        "error" -> If[AssociationQ[focus], paraxialErrorMrad[m, shifts, range], Missing["NoMatrix"]],
        "errorAtBest" -> If[AssociationQ[focus], paraxialErrorMrad[m, shifts, range, focus["best"]], Missing["NoMatrix"]],
        "error2" -> If[AssociationQ[focus], paraxialErrorSecondOrderMrad[m, directions, track["trackDir"], range], Missing["NoMatrix"]],
        "error2AtBest" -> If[AssociationQ[focus], paraxialErrorSecondOrderMrad[m, directions, track["trackDir"], range, focus["best"]], Missing["NoMatrix"]],
        (* the rows of allResults of a track: H then L in the split optics (see backTraceExistingErrors) *)
        "existing" -> With[{ex = backTraceExistingErrors[track, If[whichOptics == "LHCb35Upg2Split", {"H", "L"}, {"M"}]]},
          If[AssociationQ[ex], Lookup[ex, key[[2]], Missing["NoValue"]], Missing["NoValue"]]]|>]],
    groups];
  <|"rows" -> rows, "seconds" -> AbsoluteTime[] - t0|>
];

(* a number with d decimals, or "-" *)
paraxialNumber[x_, d_Integer] := If[NumericQ[x], ToString[NumberForm[N[x], {12, d}, NumberPadding -> {"", "0"}]], "-"];

(* the table of the run: one column per track and half *)
paraxialPrint[results_] := Module[{rows, cell, lines, get},
  If[! AssociationQ[results], Print[" PARAXIAL MATRIX: no results (", results, ")"]; Return[Null]];
  rows = results["rows"];
  get[r_, k1_, k2_] := If[AssociationQ[r[k1]], r[k1][k2], Missing[]];
  cell[f_, d_] := Map[paraxialNumber[f[#], d] &, rows];
  lines = {
    Join[{"track number"}, Map[ToString[#["track"]] &, rows]],
    Join[{"track thetaY, thetaX (mrad)"}, Map[ToString[Round[#["thetaY"]]] <> ", " <> ToString[Round[#["thetaX"]]] &, rows]],
    Join[{"primary mirror"}, Map[#["half"] &, rows]],
    Join[{"photons"}, Map[ToString[#["photons"]] &, rows]],
    Join[{"A, tilt plane"}, cell[If[AssociationQ[#["matrix"]], #["matrix"]["A"][[1, 1]]] &, 5]],
    Join[{"A, across"}, cell[If[AssociationQ[#["matrix"]], #["matrix"]["A"][[2, 2]]] &, 5]],
    Join[{"B, tilt plane (mm/rad)"}, cell[If[AssociationQ[#["matrix"]], #["matrix"]["B"][[1, 1]]] &, 1]],
    Join[{"B, across (mm/rad)"}, cell[If[AssociationQ[#["matrix"]], #["matrix"]["B"][[2, 2]]] &, 1]],
    Join[{"C, tilt plane (1/mm)"}, cell[If[AssociationQ[#["matrix"]], #["matrix"]["C"][[1, 1]]] &, 7]],
    Join[{"C, across (1/mm)"}, cell[If[AssociationQ[#["matrix"]], #["matrix"]["C"][[2, 2]]] &, 7]],
    Join[{"D, tilt plane"}, cell[If[AssociationQ[#["matrix"]], #["matrix"]["D"][[1, 1]]] &, 4]],
    Join[{"D, across"}, cell[If[AssociationQ[#["matrix"]], #["matrix"]["D"][[2, 2]]] &, 4]],
    Join[{"focal length, shorter (mm)"}, cell[If[AssociationQ[#["focus"]], Min[#["focus"]["focalLengths"]]] &, 1]],
    Join[{"focal length, longer (mm)"}, cell[If[AssociationQ[#["focus"]], Max[#["focus"]["focalLengths"]]] &, 1]],
    Join[{"focal length, doEvalOpticsPerformance (mm)"}, cell[If[ListQ[#["existing"]], #["existing"][[2]]] &, 1]],
    Join[{"focus of the tilt plane, from the screen (mm)"}, cell[If[AssociationQ[#["focus"]], #["focus"]["foci"][[1]]] &, 1]],
    Join[{"focus across, from the screen (mm)"}, cell[If[AssociationQ[#["focus"]], #["focus"]["foci"][[2]]] &, 1]],
    Join[{"astigmatism (mm)"}, cell[get[#, "focus", "astigmatism"] &, 1]],
    Join[{"best screen move, along the ray (mm)"}, cell[get[#, "focus", "best"] &, 1]],
    Join[{"best screen move, along its normal (mm)"}, cell[get[#, "focus", "bestAlongNormal"] &, 1]],
    Join[{"emission-point error on thetaC, screen as it is, first order (mrad)"}, cell[#["error"] &, 3]],
    Join[{"emission-point error on thetaC, screen as it is, second order (mrad)"}, cell[#["error2"] &, 3]],
    Join[{"focusing error, doEvalOpticsPerformance (mrad)"}, cell[If[ListQ[#["existing"]], #["existing"][[1]]] &, 3]],
    Join[{"emission-point error on thetaC, screen at the best, first order (mrad)"}, cell[#["errorAtBest"] &, 3]],
    Join[{"emission-point error on thetaC, screen at the best, second order (mrad)"}, cell[#["error2AtBest"] &, 3]]};
  Print[" PARAXIAL MATRIX (around the central ray of each track and mirror; docs/optics/optics.pdf, section 5)"];
  Print[Grid[lines, Alignment -> {{Left, {Right}}}, Frame -> All, ItemSize -> {{26, {Automatic}}}]];
  Print[" moves and foci: positive = farther along the light than the screen, negative = before it. One move per track and half:",
    " a common one, or a tilt, is a compromise"];
  Scan[If[! AssociationQ[#["matrix"]], Print[" track ", #["track"], " ", #["half"], ": no matrix (", #["matrix"],
      "): the central ray, or one next to it, does not reach the screen by the same mirrors"]] &, rows];
];
