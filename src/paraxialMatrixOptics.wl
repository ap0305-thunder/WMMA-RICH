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
     with A, B, C, D 2x2 matrices: direction 1 is in the plane where the mirrors are tilted (X-Y of Optica), direction 2
     across it. Positions are measured in the plane perpendicular to the central ray, at its hit on the screen.
   Optica has a function for this, FindABCDMatrix: it agrees for a ray exactly in the tilt plane, but for the rays of real
   tracks, a little out of it, its result is not usable (checked 2026-12-23): hence the displaced rays.

   2026-12-30: the axes and the angles of a track, thetaTrnsvrs and thetaThrdDim, are explained at the top of optics.wl. In this file
   the z, y, x of a point are its X, Y, Z of Optica: along the beam, transverse (in the tilt plane), third dimension (across it).

   From the matrix:
   - focus: parallel light (same direction, different positions) meets where A = 0. At a distance s beyond the screen, along
     the ray, A becomes A + s C: the two foci are the two s with Det[A + s C] = 0 (s < 0: before the screen). Their
     distance is the astigmatism, that no screen position can remove. The best s makes the sum of the squares of the
     elements of A + s C smallest;
   - focal lengths: 1/(singular values of C);
   - emission-point error on thetaC (mrad), with the definition of the focusing error of doEvalOpticsPerformance: a photon
     emitted 1 mm farther along the track, with the same direction, is displaced sideways by q (length Sin[thetaC], in the
     plane of track and photon). Its angle changes by Inverse[B] . A . q; the part along q is the change of thetaC, the other
     part (azimuth) does not count. For emission uniform over the length L (the useful path of the track, 2026-12-29): L/Sqrt[12] |change of thetaC|, averaged over the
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
  paraxialPrint, paraxialNumber, paraxialDigits,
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
paraxialSystem[half_String] := Switch[half, "L", myOpticsL, "H", myOpticsH, _, opticsWithoutMirrorBack[myOptics]]; (* 2026-12-28: helper rays, not photons: they cross the flat *)

(* the matrices of the run: one Association per track and half *)
paraxialOpticsRun[system_] := Module[{t0 = AbsoluteTime[], tracks, photons, groups, rows},
  If[! (ListQ[trackAngles] && ListQ[allREnd] && trackAngles =!= {} && Length[trackAngles] == Length[allREnd]),
    Print[" PARAXIAL MATRIX: no tracks in this run (trackAngles, allREnd: gun and chr sources only): skipped"];
    Return[Missing["NoTracks"]]];
  RICHCheckGasIndex[]; (* 2026-12-29: stops here if another notebook changed the gas index in this kernel (detectors.wl) *)
  tracks = radiatorPathTracks[]; (* 2026-12-29: backTraceTracks[], with the useful part of the path (pathLengthsOptics.wl) *)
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
      (* the length of track with emission (mm): the useful path of the track, also when this mirror gets only a part of it (split
         optics), as doEvalOpticsPerformance. 2026-12-29 (owner): before, the distance of the first and last emission points of the
         photons on the screen, while doEvalOpticsPerformance scaled to the whole path in the gas *)
      range = track["usefulPart"]*Norm[track["rEnd"] - track["rEnt"]];
      <|"track" -> key[[1]], "thetaTrnsvrs" -> 1000*track["thetaTrnsvrs"], "thetaThrdDim" -> 1000*track["thetaThrdDim"], "half" -> key[[2]],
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

(* a number with d decimals, or "-".
   2026-12-31: DecimalForm, it was NumberForm: a number below about 10^-5 was written with a power of 10, whose exponent went on a line of its own
   (seen in the line "FIT OF THE MATRICES"). A number too small for d decimals is written as 0, without a minus sign *)
paraxialNumber[x_, d_Integer] := If[NumericQ[x], ToString[DecimalForm[If[Abs[x] < 0.5*10.^-d, 0., N[x]], {12, d}, NumberPadding -> {"", "0"}]], "-"];

(* 2026-12-31: a number with n significant digits, or "-": 4.89*10^-7 with 2 digits is 0.00000049. For small numbers whose size is not known before *)
paraxialDigits[x_, n_Integer] := Which[
  ! NumericQ[x], "-",
  x == 0, "0",
  True, paraxialNumber[x, Max[0, n - 1 - Floor[Log10[Abs[x]]]]]];

(* the table of the run: one column per track and half *)
paraxialPrint[results_] := Module[{rows, cell, lines, get},
  If[! AssociationQ[results], Print[" PARAXIAL MATRIX: no results (", results, ")"]; Return[Null]];
  rows = results["rows"];
  get[r_, k1_, k2_] := If[AssociationQ[r[k1]], r[k1][k2], Missing[]];
  cell[f_, d_] := Map[paraxialNumber[f[#], d] &, rows];
  lines = {
    Join[{"track number"}, Map[ToString[#["track"]] &, rows]],
    Join[{"track thetaTrnsvrs, thetaThrdDim (mrad)"}, Map[ToString[Round[#["thetaTrnsvrs"]]] <> ", " <> ToString[Round[#["thetaThrdDim"]]] &, rows]],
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

(* ==================================================================================================================
   2026-12-27: THE MATRICES FROM THE PHOTONS OF THE RUN, AND HOW THEY CHANGE WITH THE TRACK (owner's request; the method was
   tried in the geometricalOptics conversation). Nothing is traced here: only the rays that AnalyzeSystem or TurboTrace
   already traced are read. The functions above (paraxialOpticsRun) are not changed.

   Differences from paraxialOpticsRun:
   - the central ray is the TRACK, not the mean photon, so the matrices do not depend on which photons are detected;
   - the matrices are known at every emission point. fracOfTrackPath: 0 where the track enters the gas, 1 on the primary mirror.

   How. A photon is emitted at the distance s from the entrance of the track, with the direction ang = {ang1, ang2}: its two
   tangents from the track, in the frame paraxialFrame[track direction]. It is the same ray as one that starts beside the
   entrance, displaced by -s ang. So, on the plane through the hit and perpendicular to the ray that arrives there:
        position  = (B0 - s A) . ang + terms of second order
        direction = (D0 - s C) . ang + terms of second order
   with A, B0, C, D0 the matrices at the entrance. They come from one least-squares fit on all the photons of a track and mirror.
   At the emission point s:  A and C are the same,  B = B0 - s A,  D = D0 - s C.
   The second-order terms are in the fit, but ang1^2 + ang2^2 is not: with one Cherenkov angle it is the same for all the photons
   and cannot be told from the constant. Consequences:
   - only one Cherenkov angle is used (if there are more, as in gun-chromatic, the middle one). Not one wavelength: the source adds
     k nm to the wavelength of the k-th emission point, as a label. The chr source is not accepted until it is reviewed;
   - the constant of the fit ("fitHit") is not the hit of the track: up to 0.8 mm from it (six optics, 2026-12-27). The hit of the track is "hit": the
     one of trackImprintOnTheFS. In the split optics a track arrives on one screen only, L or H: for the other one "hit" is Missing.
   The matrices are those of a ring with that Cherenkov angle: in RICH1 B is about 0.15 % from the one of rays very near the track.

   Use, after AnalyzeSystem or TurboTrace (optics.nb: section MATRICES FROM THE RAYS, after PARAXIAL MATRIX). For the fit, the gun type
   manyTracks: the other types have too few tracks for some optics.
     raysResults = paraxialRaysRun[analyzedSystem];                       one row per track and mirror half
     paraxialRaysPrint[raysResults, 0.5]                                  the table, at the emission point 0.5
     m = paraxialRaysAt[First[raysResults["rows"]], 0.5];  m["B"]         the matrices of one row; paraxialFocus[m] works too
     paraxialRaysPlot[raysResults, {"B", 1, 1}, 0.5]                      an element against the angles of the track
     raysFit = paraxialRaysFit[raysResults, Automatic];                   polynomials in the two angles of the track, order 4, 3 or 2
     paraxialRaysFromFit[raysFit, "M", 0.5, {0.124, 0.1}]                 the matrices of any track {thetaTrnsvrs, thetaThrdDim}, in rad ("M", "L", "H")
     paraxialRaysPlot[raysResults, {"B", 1, 1}, 0.5, raysFit]             points and fit
   ================================================================================================================== *)

ClearAll[paraxialRaysPhotons, paraxialRaysOneAngle, paraxialRaysMatrix, paraxialRaysTrackHits, paraxialRaysRun, paraxialRaysSecondAt, paraxialRaysConstant, paraxialRaysAt, paraxialRaysPrint,
  paraxialRaysPower, paraxialRaysPowers, paraxialRaysTerms, paraxialRaysEnoughTracks, paraxialRaysFit, paraxialRaysFromFit, paraxialRaysPlot];

paraxialRaysMinPhotons = 15;   (* the fit has 10 coefficients: fewer photons than this are not used *)

(* The photons with one Cherenkov angle: the angles between photon and track, sorted, are divided where two of them differ by more than
   0.002 mrad; the middle group is taken. photons: as from backTraceReadPhotons ("track", "E", "V") *)
paraxialRaysOneAngle[photons_List, tracks_List] := Module[{angles, groups, middle},
  angles = Map[1000*VectorAngle[#["V"] - #["E"], tracks[[#["track"], "trackDir"]]] &, photons];
  groups = Split[Sort[angles], #2 - #1 < 0.002 &];
  If[Length[groups] == 1, Return[photons]];
  middle = MinMax[groups[[Ceiling[Length[groups]/2]]]];
  Print[" MATRICES FROM THE RAYS: ", Length[groups], " Cherenkov angles in this run: only the photons at ", paraxialNumber[middle[[1]], 2], " mrad are used"];
  Pick[photons, Map[Between[#, middle] &, angles]]
];

(* The photons of the run. backTraceReadPhotons gives the emission point, the point on the primary mirror and the hit; the
   direction of arrival is missing there: it is read again from the last segment, that is recognised by its end point.
   Returns a list of <|"track", "half", "ray" -> {emission point, direction there, direction at the screen, hit}|> *)
paraxialRaysPhotons[system_, conf_Association, tracks_List] := Module[{photons, arrival, screens},
  photons = backTraceReadPhotons[system, conf, tracks]["photons"];
  If[photons === {}, Return[{}]];
  photons = paraxialRaysOneAngle[photons, tracks];
  (* the component number of the screen of each half: a photon from the mirror H on the screen L is not used *)
  screens = Map[backTraceComponent[#["fs"]] &, conf["halves"]];
  (* with a window: the photons that pass beside it, or through its side, are not used, unless all pass beside it. Seen in RICH2 2022:
     one of them, displaced by some 0.1 mm from the others, changes B by 0.2 mm/rad *)
  If[AssociationQ[conf["window"]] && AnyTrue[photons, ListQ[#["window"]] &], photons = Select[photons, ListQ[#["window"]] &]];
  photons = Select[photons, ! TrueQ[#["windowEdge"]] && #["fs"] == screens[#["pri"]] &];
  arrival = Association[Map[#[[2]] -> #[[1]] &,
    Join @@ Map[backTraceRead[system, {RayStart, RayEnd}, #] &, DeleteDuplicates[Values[conf["halves"]][[All, "fs"]]]]]];
  photons = Select[photons, KeyExistsQ[arrival, #["D"]] &];
  Map[<|"track" -> #["track"], "half" -> #["pri"],
    "ray" -> {#["E"], Normalize[#["V"] - #["E"]], Normalize[#["D"] - arrival[#["D"]]], #["D"]}|> &, photons]
];

(* The fit for one track and mirror half. rays: a list of {emission point, direction there, direction at the screen, hit};
   trackDir: the direction of the track; entrance: where it enters the gas. No Optica: the tests give rays made by hand *)
paraxialRaysMatrix[rays_List, trackDir_List, entrance_List] := Module[
  {in, out, s, ang, terms, fitHit, dirOut, positions, directions, fitPos, fitDir, fitScreen, normal},
  If[Length[rays] < paraxialRaysMinPhotons, Return[Missing["FewPhotons"]]];
  in = paraxialFrame[trackDir];
  s = Map[(#[[1]] - entrance) . trackDir &, rays]/1000.;             (* in m, so that all the terms have similar sizes *)
  ang = Map[(in . #[[2]])/(trackDir . #[[2]]) &, rays];
  (* the 10 terms: constant, ang, -s ang, and those of second order *)
  terms = MapThread[Function[{s1, a}, {1., a[[1]], a[[2]], -s1*a[[1]], -s1*a[[2]],
      s1, a[[1]]^2 - a[[2]]^2, a[[1]]*a[[2]], s1*(a[[1]]^2 - a[[2]]^2), s1*a[[1]]*a[[2]]}], {s, ang}];
  (* not all the terms can be told apart, e.g. with one emission point only *)
  If[MatrixRank[terms] < 10, Return[Missing["TooFewDifferentPhotons"]]];
  (* the constant of the fit of hits and directions: the point and the direction from which the others are measured *)
  fitHit = First[LeastSquares[terms, rays[[All, 4]]]];
  dirOut = Normalize[First[LeastSquares[terms, rays[[All, 3]]]]];
  out = paraxialFrame[dirOut];
  (* where each photon crosses the plane perpendicular to dirOut at fitHit, and its direction *)
  positions = Map[out . (#[[4]] + #[[3]]*((fitHit - #[[4]]) . dirOut)/(#[[3]] . dirOut) - fitHit) &, rays];
  directions = Map[(out . #[[3]])/(dirOut . #[[3]]) &, rays];
  fitPos = LeastSquares[terms, positions];
  fitDir = LeastSquares[terms, directions];
  (* 2026-12-28: the same terms for the hits on the screen, only projected on the directions 1 and 2 (not moved along the photon to
     the perpendicular plane): with the second order this makes a difference, the tilt of the screen. Used by paraxialRaysSecondAt *)
  fitScreen = LeastSquares[terms, Map[out . (#[[4]] - fitHit) &, rays]];
  (* the normal of the screen: the direction in which the hits are least spread. For paraxialFocus *)
  normal = Last[Transpose[SingularValueDecomposition[Map[# - Mean[rays[[All, 4]]] &, rays[[All, 4]]], 3][[3]]]];
  If[normal . dirOut < 0, normal = -normal];
  (* s was in m: A and C are divided by 1000 *)
  <|"A" -> Transpose[fitPos[[4 ;; 5]]]/1000., "B0" -> Transpose[fitPos[[2 ;; 3]]],
    "C" -> Transpose[fitDir[[4 ;; 5]]]/1000., "D0" -> Transpose[fitDir[[2 ;; 3]]],
    "fitHit" -> fitHit, "direction" -> dirOut, "normal" -> normal,
    (* 2026-12-28, second order: the constant is put by paraxialRaysRun, that knows the hit of the track; "tan2": tan^2 of the Cherenkov angle *)
    "screenTerms" -> Rest[fitScreen], "tan2" -> Mean[Map[# . # &, ang]],
    (* what the fit leaves out, on the screen (mm, rms) *)
    "residual" -> Sqrt[Mean[Map[# . # &, positions - terms . fitPos]]]|>
];

(* the hit of each track on the screen, {} or Missing where there is none. CherenkovPhotonsXYTrack fills trackAngles and
   trackImprintOnTheFS together, but optics.nb then removes the duplicates of the second only *)
paraxialRaysTrackHits[tracks_List] := Module[{hits = trackImprintOnTheFS},
  Which[
    ! ListQ[hits], ConstantArray[Missing["NoHit"], Length[tracks]],
    Length[hits] == Length[trackAngles], DeleteDuplicatesBy[Transpose[{trackAngles, hits}], First][[All, 2]],
    Length[hits] == Length[tracks], hits,
    True, ConstantArray[Missing["NoHit"], Length[tracks]]]
];

(* the matrices of the run: one row per track and mirror half *)
paraxialRaysRun[system_] := Module[{t0 = AbsoluteTime[], conf, tracks, hits, groups, rows},
  If[MissingQ[system] || detectorFamily =!= "LHCb", Print[" MATRICES FROM THE RAYS: only for the LHCb optics, after AnalyzeSystem or TurboTrace: skipped"];
    Return[Missing["NoSystem"]]];
  If[whichSource === "chr", Print[" MATRICES FROM THE RAYS: not for the chr source: skipped"]; Return[Missing["ChrSource"]]];
  If[! (ListQ[trackAngles] && ListQ[allREnd] && trackAngles =!= {} && Length[trackAngles] == Length[allREnd]),
    Print[" MATRICES FROM THE RAYS: no tracks in this run (trackAngles, allREnd): skipped"]; Return[Missing["NoTracks"]]];
  conf = backTraceConfiguration[];
  tracks = backTraceTracks[];
  hits = paraxialRaysTrackHits[tracks];
  groups = KeySort[GroupBy[paraxialRaysPhotons[system, conf, tracks], {#["track"], #["half"]} &, #[[All, "ray"]] &]];
  If[groups === <||>, Print[" MATRICES FROM THE RAYS: no photon on a focal surface: skipped"]; Return[Missing["NoPhotons"]]];
  rows = KeyValueMap[Function[{key, rays}, Module[{track = tracks[[key[[1]]]], m, hit = hits[[key[[1]]]]},
      m = paraxialRaysMatrix[rays, track["trackDir"], track["rEnt"]];
      (* the hit of the track belongs to this half if it is near the ring centre of the fit: the other screen is far away *)
      If[! (AssociationQ[m] && VectorQ[hit, NumericQ] && Length[hit] == 3 && Norm[hit - m["fitHit"]] < 20.), hit = Missing["NoHit"]];
      <|"track" -> key[[1]], "half" -> key[[2]], "thetaTrnsvrs" -> track["thetaTrnsvrs"], "thetaThrdDim" -> track["thetaThrdDim"],
        "photons" -> Length[rays], "pathGas" -> Norm[track["rEnd"] - track["rEnt"]], "hit" -> hit, "matrix" -> m|>]],
    groups];
  <|"rows" -> rows, "seconds" -> AbsoluteTime[] - t0|>
];

(* 2026-12-28, SECOND ORDER (owner's request). The hit on the screen, from the hit of the track, projected on the directions 1 and 2:
        r = B . a + Q0 (a1^2 + a2^2) + Q1 (a1^2 - a2^2) + Q2 a1 a2           B, Q0, Q1, Q2 at the emission point
   Q0, Q1, Q2 are lists of two numbers (mm). They come from the 10 terms of the fit in paraxialRaysMatrix. With one Cherenkov angle
   a1^2 + a2^2 is the same for all the photons (tan2) and goes in the constant of the fit; but the hit of the track is known, and a photon
   along the track arrives there: so the constant, measured from the hit of the track, is Q0 tan2. In the same way for the term in s.
   constant: {r1, r2}, the constant of the fit from the hit of the track (mm); screenTerms: the other 9 terms; sInM: the emission point (m) *)
paraxialRaysSecondAt[constant_List, screenTerms_List, tan2_?NumericQ, sInM_?NumericQ] :=
  <|"B" -> Transpose[screenTerms[[1 ;; 2]]] - sInM*Transpose[screenTerms[[3 ;; 4]]],
    "Q0" -> (constant + sInM*screenTerms[[5]])/tan2,
    "Q1" -> screenTerms[[6]] + sInM*screenTerms[[8]],
    "Q2" -> screenTerms[[7]] + sInM*screenTerms[[9]]|>;
paraxialRaysSecondAt[___] := Missing["NoSecondOrder"];   (* without the hit of the track, or without the terms *)

(* the constant of the fit from the hit of the track, for a row of the run *)
paraxialRaysConstant[row_Association] := Module[{m = row["matrix"]},
  If[ListQ[row["hit"]] && KeyExistsQ[m, "screenTerms"], paraxialFrame[m["direction"]] . (m["fitHit"] - row["hit"]), Missing["NoHit"]]];

(* the matrices of one row at the emission point fracOfTrackPath, with the names of paraxialMatrix; "second": the second order *)
paraxialRaysAt[row_Association, fracOfTrackPath_?NumericQ] := Module[{m = row["matrix"], s = fracOfTrackPath*row["pathGas"]},
  If[! AssociationQ[m], Return[m]];
  <|"A" -> m["A"], "B" -> m["B0"] - s*m["A"], "C" -> m["C"], "D" -> m["D0"] - s*m["C"],
    "hit" -> row["hit"], "direction" -> m["direction"], "normal" -> m["normal"],
    "second" -> paraxialRaysSecondAt[paraxialRaysConstant[row], m["screenTerms"], m["tan2"], s/1000.]|>
];

(* no row (run skipped, another source): no matrices, without error messages; the same for the foci *)
paraxialRaysAt[Except[_Association], _] := Missing["NoResults"];
paraxialFocus[Except[_Association]] := Missing["NoMatrix"];

(* the table of the run at the emission point fracOfTrackPath: one row per track and half, because the tracks can be many *)
paraxialRaysPrint[results_, fracOfTrackPath_ : 0.5] := Module[{heading, lines, n = paraxialNumber},
  If[! AssociationQ[results], Print[" MATRICES FROM THE RAYS: no results (", results, ")"]; Return[Null]];
  heading = {"track", "thetaTrnsvrs\n(mrad)", "thetaThrdDim\n(mrad)", "mirror", "photons", "A\ntilt plane", "A\nacross", "B (mm/rad)\ntilt plane",
    "B (mm/rad)\nacross", "C (1/mm)\ntilt plane", "C (1/mm)\nacross", "D\ntilt plane", "D\nacross", "hit of the track\nz, y, x (mm)", "residual\n(mm)"};
  lines = Map[Function[row, Module[{m = paraxialRaysAt[row, fracOfTrackPath], el},
      el[name_, i_] := If[AssociationQ[m], m[name][[i, i]], m];
      {row["track"], n[1000*row["thetaTrnsvrs"], 1], n[1000*row["thetaThrdDim"], 1], row["half"], row["photons"],
        n[el["A", 1], 5], n[el["A", 2], 5], n[el["B", 1], 1], n[el["B", 2], 1], n[el["C", 1], 7], n[el["C", 2], 7], n[el["D", 1], 4], n[el["D", 2], 4],
        If[ListQ[row["hit"]], StringRiffle[Map[n[#, 1] &, row["hit"]], ", "], "-"],
        If[AssociationQ[row["matrix"]], n[row["matrix"]["residual"], 3], "-"]}]], results["rows"]];
  Print[" MATRICES FROM THE RAYS OF THE RUN, around each track, at the emission point fracOfTrackPath = ", fracOfTrackPath];
  (* ItemSize: the width of each column; without it the columns shrink to the page and the numbers are broken over many lines *)
  Print[Grid[Prepend[lines, heading], Alignment -> Right, Frame -> All, ItemSize -> {{5, 7, 7, 6, 7, 9, 9, 10, 10, 11, 11, 9, 9, 20, 8}}]];
  If[! AllTrue[results["rows"], AssociationQ[#["matrix"]] &],
    Print[" -  in the place of the matrix: fewer than ", paraxialRaysMinPhotons, " photons, or photons not different enough"]];
];

(* x^n, with x^0 = 1 also for x = 0 *)
paraxialRaysPower[x_, n_] := If[n == 0, 1., x^n];

(* 2026-12-29, order 4 (owner's request). With order 3 the elements 11 and 22 had no term thetaThrdDim^4: in the plots of paraxialRaysPlot each
   colour (thetaThrdDim) was shifted from its points by the same amount at all thetaTrnsvrs.
   The powers {of thetaTrnsvrs, of thetaThrdDim} of the polynomials: their sum is at most "order", and the one of thetaTrnsvrs is at most 3. A split mirror
   sees only 4 different thetaTrnsvrs of the manyTracks source, so thetaTrnsvrs^4 cannot be found there; the other optics do not need it *)
paraxialRaysPowers[order_Integer] := Select[Tuples[Range[0, order], 2], Total[#] <= order && #[[1]] <= 3 &];

(* the terms of the polynomials: a line for each track, a column for each pair of powers. angles: {{thetaTrnsvrs, thetaThrdDim}, ...}; they are divided
   by scale, the largest ones: numbers of similar size in the fit *)
paraxialRaysTerms[angles_List, powers_List, scale_List] := Map[Function[t,
  Map[paraxialRaysPower[t[[1]]/scale[[1]], #[[1]]]*paraxialRaysPower[t[[2]]/scale[[2]], #[[2]]] &, powers]], angles];

(* True if the tracks are enough for the order: at least 2 more than the coefficients of the elements 11 and 22, and different enough
   (angles closer than 1 mrad count as the same) to find each coefficient *)
paraxialRaysEnoughTracks[rows_List, order_Integer] := Module[{powers = paraxialRaysPowers[order], even, odd, angles, scale},
  even = Select[powers, EvenQ[#[[2]]] &]; odd = Select[powers, OddQ[#[[2]]] &];
  If[Length[rows] < Length[even] + 2, Return[False]];
  angles = Map[Round[1000.*{#["thetaTrnsvrs"], #["thetaThrdDim"]}, 1.] &, rows];
  scale = Map[Max[Abs[#], 1.] &, Transpose[angles]];
  MatrixRank[paraxialRaysTerms[angles, even, scale]] == Length[even] && MatrixRank[paraxialRaysTerms[angles, odd, scale]] == Length[odd]
];

(* How the matrices change with the track: for each half, a least-squares polynomial in thetaTrnsvrs and thetaThrdDim, up to "order" (2, 3 or 4), for each
   element of A, B0, C, D0, for the path in the gas and for the hit. The optics are the same on the two sides of the tilt plane
   (thetaThrdDim -> -thetaThrdDim): the elements 11 and 22, the path and z, y of the hit have only even powers of thetaThrdDim; the elements 12 and
   21 and x of the hit only odd ones. So order 2 needs 4 tracks per half, order 3 needs 6, order 4 needs 8, with at least 3, 4, 4 different
   thetaTrnsvrs (order 4 also 3 different thetaThrdDim, without sign); with more tracks the errors mean something. The path in the gas ends on the mirror where the track itself arrives: in the split
   optics, near the edge, it can be the other one, so the path and the hit are fitted only on the tracks with a hit on this half.
   "largestErrors": the largest difference fit - rays, on the tracks of the fit, at the entrance and at the end of the track *)
paraxialRaysFit[results_, order_Integer : 2] := Module[{fitHalf},
  If[! AssociationQ[results], Print[" FIT OF THE MATRICES: no results (", results, ")"]; Return[Missing["NoResults"]]];
  fitHalf[half_, rows_] := Module[{scale, terms, solve, powers, even, odd, withHit, pathRows, fit, errors, diff, secondQ, element},
    If[rows === {}, Print[" FIT OF THE MATRICES, mirror ", half, ": no matrices"]; Return[Missing["NoMatrices"]]];
    powers = paraxialRaysPowers[order];
    even = Select[powers, EvenQ[#[[2]]] &]; odd = Select[powers, OddQ[#[[2]]] &];
    (* the angles are divided by the largest ones: numbers of similar size in the fit *)
    scale = Map[Max[Abs[#], 0.001] &, {rows[[All, "thetaTrnsvrs"]], rows[[All, "thetaThrdDim"]]}];
    terms[some_, which_] := paraxialRaysTerms[Map[{#["thetaTrnsvrs"], #["thetaThrdDim"]} &, some], which, scale];
    If[MatrixRank[terms[rows, even]] < Length[even] || (odd =!= {} && MatrixRank[terms[rows, odd]] < Length[odd]),
      Print[" FIT OF THE MATRICES, mirror ", half, ": ", Length[rows], " tracks are not enough, or not different enough, for order ", order,
        " (at least ", Length[even], " tracks, with ", Min[order, 3] + 1, " different thetaTrnsvrs)"]; Return[Missing["FewTracks"]]];
    solve[some_, which_, values_] := If[which === {}, {}, LeastSquares[terms[some, which], values]];
    withHit = Select[rows, ListQ[#["hit"]] &];
    If[withHit === {} || MatrixRank[terms[withHit, even]] < Length[even] || (odd =!= {} && MatrixRank[terms[withHit, odd]] < Length[odd]), withHit = {}];
    (* no hits, or too few: the path from all the tracks *)
    pathRows = If[withHit === {}, rows, withHit];
    (* 2026-12-28, second order: on the two sides of the tilt plane a2 and r2 have opposite signs. So, of the 9 terms, those with a2 to an
       even power have r1 even and r2 odd in thetaThrdDim, the others (2, 4, 7, 9) the opposite; the constant is as the first ones *)
    secondQ = withHit =!= {} && AllTrue[rows, KeyExistsQ[#["matrix"], "screenTerms"] &];
    element[row_, evenQ_] := Table[row["matrix"]["screenTerms"][[k, If[MemberQ[{2, 4, 7, 9}, k] === evenQ, 2, 1]]], {k, 9}];
    fit = <|"half" -> half, "order" -> order, "tracks" -> Length[rows], "tracksWithHit" -> Length[withHit], "scale" -> scale,
      "rangeTrnsvrs" -> MinMax[rows[[All, "thetaTrnsvrs"]]], "rangeThrdDim" -> MinMax[Abs[rows[[All, "thetaThrdDim"]]]],
      "evenPowers" -> even, "oddPowers" -> odd,
      (* even: 11 and 22 of A, B0, C, D0; odd: 12 and 21 of the same *)
      "even" -> solve[rows, even, Map[Flatten[Map[Function[name, {#["matrix"][name][[1, 1]], #["matrix"][name][[2, 2]]}], {"A", "B0", "C", "D0"}]] &, rows]],
      "path" -> solve[pathRows, even, Map[{#["pathGas"]} &, pathRows]],
      "odd" -> solve[rows, odd, Map[Flatten[Map[Function[name, {#["matrix"][name][[1, 2]], #["matrix"][name][[2, 1]]}], {"A", "B0", "C", "D0"}]] &, rows]],
      (* the direction at the screen, {z, y} even and x odd, and the normal of the screen: for hitsExactParaxialFromOPTICA *)
      "directionEven" -> solve[rows, even, Map[#["matrix"]["direction"][[1 ;; 2]] &, rows]],
      "directionOdd" -> solve[rows, odd, Map[#["matrix"]["direction"][[{3}]] &, rows]],
      "normal" -> Normalize[Mean[Map[#["matrix"]["normal"] &, rows]]],
      "hitEven" -> If[withHit === {}, Missing["NoHits"], solve[withHit, even, Map[#["hit"][[1 ;; 2]] &, withHit]]],
      "hitOdd" -> If[withHit === {}, Missing["NoHits"], solve[withHit, odd, Map[#["hit"][[{3}]] &, withHit]]],
      "secondEven" -> If[secondQ, solve[rows, even, Map[element[#, True] &, rows]], Missing["NoSecondOrder"]],
      "secondOdd" -> If[secondQ, solve[rows, odd, Map[element[#, False] &, rows]], Missing["NoSecondOrder"]],
      "constantEven" -> If[secondQ, solve[withHit, even, Map[paraxialRaysConstant[#][[{1}]] &, withHit]], Missing["NoSecondOrder"]],
      "constantOdd" -> If[secondQ, solve[withHit, odd, Map[paraxialRaysConstant[#][[{2}]] &, withHit]], Missing["NoSecondOrder"]],
      "tan2" -> If[secondQ, Mean[Map[#["matrix"]["tan2"] &, rows]], Missing["NoSecondOrder"]]|>;
    (* at the same distance from the entrance: the path of the row, not the one of the fit *)
    diff[name_, some_, fracs_] := Max[Table[Module[{tr = {row["thetaTrnsvrs"], row["thetaThrdDim"]}, path},
        path = paraxialRaysFromFit[<|half -> fit|>, half, 0., tr]["pathGas"];
        Abs[paraxialRaysFromFit[<|half -> fit|>, half, frac*row["pathGas"]/path, tr][name] - paraxialRaysAt[row, frac][name]]],
        {row, some}, {frac, fracs}]];
    errors = Association[Map[# -> diff[#, rows, {0., 1.}] &, {"A", "B", "C", "D"}]];
    errors["path"] = Max[Map[Abs[paraxialRaysFromFit[<|half -> fit|>, half, 0., {#["thetaTrnsvrs"], #["thetaThrdDim"]}]["pathGas"] - #["pathGas"]] &, pathRows]];
    errors["hit"] = If[withHit === {}, Missing["NoHits"], diff["hit", withHit, {0.}]];
    fit["largestErrors"] = errors;
    (* 2026-12-31 (owner): printed results are rounded: the elements to 2 significant digits, the lengths in mm to 0.1 (0.0: smaller than 0.05 mm).
       largestErrors has all the digits *)
    Print[" FIT OF THE MATRICES, mirror ", half, ": order ", order, ", ", Length[rows], " tracks, ", Length[even],
      " coefficients for the elements 11 and 22. Largest errors: A ", paraxialDigits[errors["A"], 2], ", B ", paraxialDigits[errors["B"], 2], " mm/rad, C ",
      paraxialDigits[10^6*errors["C"], 2], " 10^-6/mm, D ", paraxialDigits[errors["D"], 2], ", path in the gas ", paraxialNumber[errors["path"], 1], " mm, hit ", paraxialNumber[errors["hit"], 1], " mm (",
      Length[withHit], " tracks)"];
    If[Length[rows] < Length[even] + 2, Print["   few tracks for this order: the errors above are too small to be a check"]];
    fit];
  Association[KeyValueMap[#1 -> fitHalf[#1, #2] &,
    KeySort[GroupBy[results["rows"], #["half"] &, Function[rows, Select[rows, AssociationQ[#["matrix"]] &]]]]]]
];

(* order Automatic: for each mirror, the largest of 4, 3 and 2 for which its tracks are enough and different enough (2026-12-28; order 4:
   2026-12-29). The tracks with a hit on the mirror's screen decide, if they are enough for order 2: without the hit there is no second order.
   Largest error on the hit of the track: order 2 up to 2.6 mm (0.5 mrad on thetaC), order 3 0.17 mm, order 4 0.03 mm *)
paraxialRaysFit[results_, Automatic] := Module[{groups, orderOf},
  If[! AssociationQ[results], Return[paraxialRaysFit[results, 2]]];   (* the message *)
  orderOf[rows_] := Module[{withHit = Select[rows, ListQ[#["hit"]] &], some},
    some = If[paraxialRaysEnoughTracks[withHit, 2], withHit, rows];
    SelectFirst[{4, 3}, paraxialRaysEnoughTracks[some, #] &, 2]];
  groups = KeySort[GroupBy[results["rows"], #["half"] &, Function[rows, Select[rows, AssociationQ[#["matrix"]] &]]]];
  Join @@ Values[KeyValueMap[Function[{half, rows}, half -> If[rows === {}, <|half -> Missing["NoMatrices"]|>, paraxialRaysFit[<|"rows" -> rows|>, orderOf[rows]]]], groups]]
];

(* True for a track inside the angles of the fit of its mirror *)
paraxialRaysInsideFit[fit_Association, {thetaTrnsvrs_, thetaThrdDim_}] := Between[thetaTrnsvrs, fit["rangeTrnsvrs"] + {-1.*^-9, 1.*^-9}] && Abs[thetaThrdDim] <= fit["rangeThrdDim"][[2]] + 1.*^-9;

(* 2026-12-28: the message on the extrapolation. thetaPhiParaxialQuartic switches it off (Block) and counts the photons instead *)
paraxialRaysPrintOutside = True;

(* The matrices from the fit, for any track {thetaTrnsvrs, thetaThrdDim} (rad), mirror half ("M", "L" or "H") and emission point; the same names as
   paraxialRaysAt. Outside the angles of the fit: a warning is printed, the result is an extrapolation *)
paraxialRaysFromFit[fits_Association, half_String, fracOfTrackPath_?NumericQ, {thetaTrnsvrs_?NumericQ, thetaThrdDim_?NumericQ}] := Module[
  {fit = Lookup[fits, half, Missing["NoFit"]], values, even, odd, path, a, b0, c, d0, second},
  If[! AssociationQ[fit], Return[fit]];
  If[paraxialRaysPrintOutside && ! paraxialRaysInsideFit[fit, {thetaTrnsvrs, thetaThrdDim}],
    Print[" paraxialRaysFromFit: the track ", {thetaTrnsvrs, thetaThrdDim}, " is outside the angles of the fit of the mirror ", half, ", thetaTrnsvrs ", fit["rangeTrnsvrs"], ", thetaThrdDim up to ",
      fit["rangeThrdDim"][[2]], ": extrapolation"]];
  values[which_, coefficients_, n_] := If[which === {}, ConstantArray[0., n],
    Map[paraxialRaysPower[thetaTrnsvrs/fit["scale"][[1]], #[[1]]]*paraxialRaysPower[thetaThrdDim/fit["scale"][[2]], #[[2]]] &, which] . coefficients];
  even = values[fit["evenPowers"], fit["even"], 8];
  path = First[values[fit["evenPowers"], fit["path"], 1]];
  odd = values[fit["oddPowers"], fit["odd"], 8];
  {a, b0, c, d0} = Table[{{even[[2*i - 1]], odd[[2*i - 1]]}, {odd[[2*i]], even[[2*i]]}}, {i, 4}];
  (* the second order: each term is {r1, r2}, one from the even and one from the odd polynomials *)
  second = If[MissingQ[fit["secondEven"]], fit["secondEven"], Module[{e = values[fit["evenPowers"], fit["secondEven"], 9], o = values[fit["oddPowers"], fit["secondOdd"], 9]},
    paraxialRaysSecondAt[Join[values[fit["evenPowers"], fit["constantEven"], 1], values[fit["oddPowers"], fit["constantOdd"], 1]],
      Table[If[MemberQ[{2, 4, 7, 9}, k], {o[[k]], e[[k]]}, {e[[k]], o[[k]]}], {k, 9}], fit["tan2"], fracOfTrackPath*path/1000.]]];
  <|"A" -> a, "B" -> b0 - fracOfTrackPath*path*a, "second" -> second, "C" -> c, "D" -> d0 - fracOfTrackPath*path*c, "pathGas" -> path, "normal" -> fit["normal"],
    "direction" -> Normalize[Join[values[fit["evenPowers"], fit["directionEven"], 2], values[fit["oddPowers"], fit["directionOdd"], 1]]],
    "hit" -> If[MissingQ[fit["hitEven"]], fit["hitEven"], Join[values[fit["evenPowers"], fit["hitEven"], 2], values[fit["oddPowers"], fit["hitOdd"], 1]]]|>
];

(* no fit (too few tracks, another source): no matrices, without error messages *)
paraxialRaysFromFit[Except[_Association], ___] := Missing["NoFit"];

(* One element against thetaTrnsvrs, a colour for each thetaThrdDim, one plot per mirror half: {plot, ...}. element: {"A", 1, 1}, {"B", 2, 2}, ...
   (1: tilt plane, 2: across). With the result of paraxialRaysFit as the last argument, also the fit, as lines *)
paraxialRaysPlot[results_, element : {_String, _Integer, _Integer}, fracOfTrackPath_ : 0.5, fits_ : None] := Module[{onePlot, units},
  If[! AssociationQ[results], Print[" MATRICES FROM THE RAYS: no results (", results, ")"]; Return[Missing["NoResults"]]];
  units = Switch[element[[1]], "B", " (mm/rad)", "C", " (1/mm)", _, ""];
  onePlot[half_, rows_] := Module[{groups, colors, points, lines, fit},
    (* the tracks with the same thetaThrdDim, to 0.1 mrad *)
    groups = KeySort[GroupBy[rows, Round[1000.*#["thetaThrdDim"], 0.1] &]];
    colors = Table[ColorData["DarkRainbow"][If[Length[groups] == 1, 0., (i - 1)/(Length[groups] - 1)]], {i, Length[groups]}];
    points = Map[Function[group, SortBy[Map[{1000.*#["thetaTrnsvrs"], paraxialRaysAt[#, fracOfTrackPath][element[[1]]][[element[[2]], element[[3]]]]} &, group], First]], Values[groups]];
    fit = If[AssociationQ[fits], Lookup[fits, half, None], None];
    (* the lines of the fit go only between the angles thetaTrnsvrs of the tracks with that thetaThrdDim *)
    lines = If[! AssociationQ[fit], {}, MapThread[Function[{group, pts}, Table[
        {y, paraxialRaysFromFit[fits, half, fracOfTrackPath, {y/1000., Mean[group[[All, "thetaThrdDim"]]]}][element[[1]]][[element[[2]], element[[3]]]]},
        {y, Subdivide[pts[[1, 1]], Max[pts[[-1, 1]], pts[[1, 1]] + 1.*^-6], 40]}]], {Values[groups], points}]];
    Show[
      ListPlot[points, PlotStyle -> colors, PlotMarkers -> {Automatic, 8}, PlotLegends -> Map[ToString[NumberForm[#, {5, 1}]] <> " mrad" &, Keys[groups]]],
      If[lines === {}, Graphics[{}], ListLinePlot[lines, PlotStyle -> colors]],
      PlotRange -> All, Frame -> True, Axes -> False, ImageSize -> 600, ImagePadding -> All,
      (* without the "N/A" box that the project's default options (RICH.wl) put in every ListPlot *)
      Epilog -> {},
      FrameLabel -> {"thetaTrnsvrs of the track (mrad)", element[[1]] <> ToString[element[[2]]] <> ToString[element[[3]]] <> units},
      PlotLabel -> "mirror " <> half <> ", fracOfTrackPath " <> ToString[fracOfTrackPath] <> "\ncolours: thetaThrdDim" <> If[lines === {}, "", "; lines: fit of order " <> ToString[fit["order"]]]]];
  KeyValueMap[onePlot, KeySort[GroupBy[Select[results["rows"], AssociationQ[#["matrix"]] &], #["half"] &]]]
];

(* ==================================================================================================================
   2026-12-27: THE HITS OF A TRACK, EXACT AND PARAXIAL (owner's request): as hitsExactParaxialGeometricalOptics of geometricalOptics.wl, but with the
   real optics. The geometry is the one loaded in optics.nb (myOptics): the edges of the mirrors and of the screens, and the quartz window.
     hitsExactParaxialFromOPTICA[thetaCher, phiCher, fracOfTrackPath, {thetaTrnsvrs, thetaThrdDim}, raysFit]
       thetaCher         Cherenkov angle (rad)
       phiCher           azimuth of the photon around the track (rad), a number or a list: 0 in the tilt plane of the mirrors, on the side of
                         larger thetaTrnsvrs; Pi/2 on the side of larger thetaThrdDim. This is not the zero of hitsExactParaxialGeometricalOptics, if thetaThrdDim is not 0
       fracOfTrackPath   emission point, a number or a list: 0 where the track enters the gas, 1 on the primary mirror where the track arrives
       track             {thetaTrnsvrs, thetaThrdDim} of the track (rad), as in the source of optics.nb
       raysFit           result of paraxialRaysFit: the paraxial matrices of the run (AnalyzeSystem or TurboTrace). Left out, or without this
                         mirror: they come from a ring of 60 photons with the same thetaCher, traced here by Optica for this track
   exact: the photons are traced by Optica. paraxial: hit of the track + B . (tangents of the angles photon-track), first order.
   It returns an Association:
     "photons"   one Association for each photon, the emission points in the outer order:
                 "fracOfTrackPath", "phiCher", "mirror" ("M", or "L", "H" in the split optics),
                 "exact", "paraxial"                   {z, y, x} of the hit in the frame of Optica (mm)
                 "exactOnScreen", "paraxialOnScreen"   {in the tilt plane, along x} on the screen, from the hit of the track (mm)
                 Missing[...] if the photon does not reach a mirror, or the screen of its mirror
     "mirrorOfTrack", "pathGas", "matrices" (for each mirror, at the entrance: B at the distance s is B - s A), "matricesFrom"
   In the split optics a photon can go to the other mirror than the track: its paraxial hit starts from where the track would arrive.
     hits = hitsExactParaxialFromOPTICA[0.05, Range[0, 11]*2 Pi/12, {0.1, 0.5, 0.9}, {0.18, 0.1}, raysFit];
     hits["photons"][[All, "exact"]]
     hitsExactParaxialFromOPTICAPlot[hits]
   ================================================================================================================== *)

ClearAll[paraxialRaysHit, hitsFromOPTICATrace, hitsExactParaxialFromOPTICA, hitsExactParaxialFromOPTICAPlot];

(* The paraxial hit of one photon. m: "B" at the emission point, "hit" of the track, "direction" there, "normal" of the screen;
   trackDir, photonDir: directions at the emission point. The position is perpendicular to the central ray: from there, along the ray
   to the screen *)
paraxialRaysHit[m_Association, trackDir_List, photonDir_List] := Module[{ang, pos},
  ang = (paraxialFrame[trackDir] . photonDir)/(trackDir . photonDir);
  pos = (m["B"] . ang) . paraxialFrame[m["direction"]];
  m["hit"] + pos - (m["normal"] . pos)/(m["normal"] . m["direction"])*m["direction"]
];

(* rays {start, direction} through the whole optics of the run, with the wavelength and the gas of the source. For each ray, its segments
   {start, end, component where it ends}, in order *)
(* 2026-12-28: optics = opticsWithoutMirrorBack[myOptics] for the track and for the ring of the matrices: they cross the flat mirror *)
hitsFromOPTICATrace[rays_List, optics_ : Automatic] := Module[{segments},
  segments = ReadRays[
    PropagateSystem[{Map[Move[SingleRay[WaveLength -> defaultWavLen, OpticalMedium -> radiatorGasOptica, IntrinsicMedium -> radiatorGasOptica],
        #[[1]], Normalize[#[[2]]]] &, rays], If[optics === Automatic, myOptics, optics], myBoundary}, SequentialTrace -> False],
    {SourceID, RayStart, RayEnd, ComponentNumber}];
  If[MatchQ[segments, {{_, _List, _List, _} ..}], Values[KeySort[GroupBy[segments, First -> Rest]]], {}]];

hitsExactParaxialFromOPTICA[thetaCher_?NumericQ, phiCher_, fracOfTrackPath_, {thetaTrnsvrs_?NumericQ, thetaThrdDim_?NumericQ}, fits_ : None] := Module[
  {phis = Flatten[{phiCher}], fracs = Flatten[{fracOfTrackPath}], halves, pri, fs, halfOf, onScreen, entrance, trackDir, frame, photonDir, traced,
   track, trackHalf, path, photons, ring, ringPhotons, reached, matrices, fromFit, one},
  If[detectorFamily =!= "LHCb", Print[" hitsExactParaxialFromOPTICA: only for the LHCb optics"]; Return[Missing["NotLHCb"]]];
  RICHCheckGasIndex[]; (* 2026-12-29: the rays traced here use the gas index in the kernel: it must be the one of this run (detectors.wl) *)
  (* the component numbers of the primary mirror and of the screen of each half *)
  halves = backTraceConfiguration[]["halves"];
  pri = Map[backTraceComponent[#["pri"]] &, halves];
  fs = Map[backTraceComponent[#["fs"]] &, halves];
  (* the primary mirror where the ray goes first, and if it ends on the screen of that mirror *)
  halfOf[ray_] := First[Select[Keys[pri], pri[#] == Round[ray[[1, 3]]] &], Missing["NoMirror"]];
  onScreen[ray_] := With[{h = halfOf[ray]}, ! MissingQ[h] && Round[ray[[-1, 3]]] == fs[h]];
  (* the track, as in backTraceTracks: from the origin; it is traced as a photon *)
  trackDir = Normalize[N[{1, Tan[thetaTrnsvrs], Tan[thetaThrdDim]}]];
  entrance = N[zFrstEmission*{1, Tan[thetaTrnsvrs], Tan[thetaThrdDim]}];
  frame = paraxialFrame[trackDir];
  photonDir[phi_] := Cos[thetaCher]*trackDir + Sin[thetaCher]*(Cos[phi]*frame[[1]] + Sin[phi]*frame[[2]]);
  traced = hitsFromOPTICATrace[{{entrance, trackDir}}, opticsWithoutMirrorBack[myOptics]];
  If[Length[traced] != 1 || MissingQ[halfOf[First[traced]]],
    Print[" hitsExactParaxialFromOPTICA: the track ", {thetaTrnsvrs, thetaThrdDim}, " does not reach a primary mirror"]; Return[Missing["TrackWithoutMirror"]]];
  track = First[traced];
  trackHalf = halfOf[track];
  path = Norm[track[[1, 2]] - entrance];
  (* the photons asked for; then, for the matrices not in raysFit, a ring at 5 emission points and 12 azimuths. All in one trace *)
  photons = Flatten[Table[{f, phi}, {f, N[fracs]}, {phi, N[phis]}], 1];
  fromFit = AssociationQ[fits] && AllTrue[Keys[pri], AssociationQ[Lookup[fits, #]] && ListQ[fits[#]["hitEven"]] &];
  ring = If[fromFit, {}, Flatten[Table[{f, phi}, {f, {0.001, 0.25, 0.5, 0.75, 0.999}}, {phi, 2.*Pi*Range[0, 11]/12}], 1]];
  traced = Join[hitsFromOPTICATrace[Map[{entrance + #[[1]]*path*trackDir, photonDir[#[[2]]]} &, photons]],
    If[ring === {}, {}, hitsFromOPTICATrace[Map[{entrance + #[[1]]*path*trackDir, photonDir[#[[2]]]} &, ring], opticsWithoutMirrorBack[myOptics]]]];
  If[Length[traced] != Length[photons] + Length[ring], Print[" hitsExactParaxialFromOPTICA: Optica did not trace all the photons"]; Return[Missing["NoRays"]]];
  (* 2026-12-28: only the mirrors reached by the track or by the photons asked for: for the other one paraxialRaysFromFit printed its
     message on the extrapolation, for matrices that are not used *)
  reached = Select[Keys[pri], MemberQ[Append[Map[halfOf, Take[traced, Length[photons]]], trackHalf], #] &];
  matrices = Association[Map[Function[half, half -> Module[{sel, commonest, m},
      If[fromFit,
        m = paraxialRaysFromFit[fits, half, 0., {thetaTrnsvrs, thetaThrdDim}],
        (* the photons of the ring on this mirror and its screen, that follow the commonest path (not beside the window) *)
        sel = Select[Drop[traced, Length[photons]], halfOf[#] === half && onScreen[#] &];
        If[sel =!= {}, commonest = First[Commonest[Map[Round[#[[All, 3]]] &, sel]]]; sel = Select[sel, Round[#[[All, 3]]] === commonest &]];
        m = paraxialRaysMatrix[Map[{#[[1, 1]], Normalize[#[[1, 2]] - #[[1, 1]]], Normalize[#[[-1, 2]] - #[[-1, 1]]], #[[-1, 2]]} &, sel], trackDir, entrance];
        If[AssociationQ[m], m = <|KeyTake[m, {"A", "C", "direction", "normal"}], "B" -> m["B0"], "D" -> m["D0"],
          "hit" -> If[half === trackHalf && onScreen[track], track[[-1, 2]], m["fitHit"]]|>]];
      m]], reached]];
  (* one photon: s is the distance from the entrance *)
  one[{f_, phi_}, ray_] := Module[{half = halfOf[ray], m, exact, paraxial, flat},
    exact = Which[MissingQ[half], half, ! onScreen[ray], Missing["NotOnTheScreen"], True, ray[[-1, 2]]];
    m = If[MissingQ[half], half, matrices[half]];
    paraxial = If[AssociationQ[m], paraxialRaysHit[Append[m, "B" -> m["B"] - f*path*m["A"]], trackDir, photonDir[phi]], m];
    (* on the screen: a direction in the tilt plane, and x *)
    flat[r_] := If[ListQ[r] && AssociationQ[m], {Normalize[{-m["normal"][[2]], m["normal"][[1]], 0.}] . (r - m["hit"]), (r - m["hit"])[[3]]}, Missing["NoHit"]];
    <|"fracOfTrackPath" -> f, "phiCher" -> phi, "mirror" -> half, "exact" -> exact, "paraxial" -> paraxial,
      "exactOnScreen" -> flat[exact], "paraxialOnScreen" -> flat[paraxial]|>];
  <|"photons" -> MapThread[one, {photons, Take[traced, Length[photons]]}], "track" -> {thetaTrnsvrs, thetaThrdDim}, "thetaCher" -> thetaCher,
    "mirrorOfTrack" -> trackHalf, "pathGas" -> path, "matrices" -> matrices, "matricesFrom" -> If[fromFit, "fit over the tracks of the run", "ring of this track"]|>
];

(* the hits on the screen, one plot for each mirror: exact, points; paraxial, circles. A circle without a point: a photon that does not
   reach the screen (the matrices do not know the edges). The hit of the track is in the centre; the same range for all the mirrors *)
hitsExactParaxialFromOPTICAPlot[hits_] := Module[{onePlot, largest},
  If[! AssociationQ[hits], Print[" hitsExactParaxialFromOPTICAPlot: no hits (", hits, ")"]; Return[Missing["NoHits"]]];
  largest = 1.1*Max[1., Abs[Cases[Flatten[Map[{#["exactOnScreen"], #["paraxialOnScreen"]} &, hits["photons"]]], _?NumericQ]]];
  onePlot[half_, photons_] := Module[{both = Select[photons, ListQ[#["exactOnScreen"]] && ListQ[#["paraxialOnScreen"]] &]},
    ListPlot[{photons[[All, "exactOnScreen"]] /. _Missing -> Nothing, photons[[All, "paraxialOnScreen"]] /. _Missing -> Nothing},
      PlotStyle -> {Blue, Red}, PlotMarkers -> {{"\[FilledCircle]", 7}, {"\[EmptyCircle]", 14}}, PlotLegends -> {"exact", "paraxial"},
      AspectRatio -> 1, PlotRange -> largest*{{-1, 1}, {-1, 1}}, Frame -> True, Axes -> False, ImageSize -> 500, ImagePadding -> All, Epilog -> {},
      FrameLabel -> {"in the tilt plane, from the hit of the track (mm)", "along x (mm)"},
      PlotLabel -> "mirror " <> half <> If[both === {}, "", "\nlargest distance exact-paraxial " <>
        paraxialNumber[Max[Map[Norm[#["exact"] - #["paraxial"]] &, both]], 2] <> " mm"]]];
  KeyValueMap[onePlot, KeySort[GroupBy[Select[hits["photons"], StringQ[#["mirror"]] &], #["mirror"] &]]]
];

(* ==================================================================================================================
   2026-12-28: FROM THE HIT BACK TO THE CHERENKOV ANGLES, WITH THE PARAXIAL MATRIX (owner's request). The inverse of
   hitsExactParaxialFromOPTICA: a hit on the screen and an assumed emission point give thetaC and phiC. No quartic, no ray trace.
   The photon starts on the track, so its hit, measured from the hit of the track on the plane perpendicular to the central ray, is
        r = B . a          a = {a1, a2}: the tangents of the angles photon-track, in the frame paraxialFrame[track direction]
   and so
        a = Inverse[B] . r        thetaC = ArcTan[|a|]        phiC from the direction of a
   B is the matrix at the assumed emission point: that is the only place where the emission point enters.
   First order: the aberrations of the mirror stay in the result as an error (see the comparison with the quartic, below).
   Second order (2026-12-28, owner's request; the default): r = B . a + the terms Q0, Q1, Q2 (see paraxialRaysSecondAt). They are small, so
   they are computed with the last a found, subtracted from r, and a is found again, 6 times: each time the error is some 20 times smaller.

     thetaPhiFromHitParaxial[hit, {thetaTrnsvrs, thetaThrdDim}, matrices, mirror, fracOfTrackPath, order]
       hit               {z, y, x} in the frame of Optica (mm), or a list of hits
       {thetaTrnsvrs, thetaThrdDim}  the track (rad)
       matrices          raysFit (any track inside the angles of the fit), or raysResults (only the tracks of the run)
       mirror            "M", or "L", "H" in the split optics: the primary mirror assumed for the photon
       fracOfTrackPath   the assumed emission point: 0 where the track enters the gas, 1 on the primary mirror
       order             2 (or left out), or 1: with the matrix B only
   It returns {thetaC, phiC} in rad, or a list of them; Missing[...] without a hit or without matrices.
   phiC has the convention of the quartic (qbtPhotonAngles), to compare the two. It is Pi - phiCher (modulo 2 Pi), with phiCher the
   azimuth of hitsExactParaxialFromOPTICA.
   ================================================================================================================== *)

ClearAll[paraxialRaysAngles, paraxialRaysMatricesOf, thetaPhiFromHitParaxial, thetaPhiParaxialQuartic, thetaPhiParaxialQuarticPrint,
  thetaPhiParaxialQuarticPlot];

(* one hit; m: the matrices at the assumed emission point, with "hit" of the track and "direction" there. The inverse of paraxialRaysHit *)
paraxialRaysAngles[m_Association, hit_, order_Integer : 1] := Module[{r, a, q = m["second"], inverse},
  If[! (VectorQ[hit, NumericQ] && Length[hit] == 3), Return[Missing["NoHit"]]];
  If[! VectorQ[m["hit"], NumericQ], Return[Missing["NoHitOfTheTrack"]]];
  r = paraxialFrame[m["direction"]] . (hit - m["hit"]);
  If[order == 1,
    a = Inverse[m["B"]] . r,
    If[! AssociationQ[q], Return[Missing["NoSecondOrder"]]];
    inverse = Inverse[q["B"]];
    a = inverse . r;
    Do[a = inverse . (r - q["Q0"]*(a[[1]]^2 + a[[2]]^2) - q["Q1"]*(a[[1]]^2 - a[[2]]^2) - q["Q2"]*a[[1]]*a[[2]]), {6}]];
  If[Norm[a] == 0., Return[{0., 0.}]];   (* on the track: phiC has no meaning *)
  (* the first axis of the quartic is opposite to the one of paraxialFrame, the second is the same *)
  {ArcTan[Norm[a]], ArcTan[-a[[1]], a[[2]]]}
];
paraxialRaysAngles[_, _, _ : 1] := Missing["NoMatrix"];

(* the matrices of a track: from the fit, or from the rows of the run (the row with the same angles and mirror) *)
paraxialRaysMatricesOf[matrices_, half_, fracOfTrackPath_, {thetaTrnsvrs_, thetaThrdDim_}] := Module[{rows},
  If[! AssociationQ[matrices], Return[Missing["NoMatrices"]]];
  If[! KeyExistsQ[matrices, "rows"], Return[paraxialRaysFromFit[matrices, half, fracOfTrackPath, {thetaTrnsvrs, thetaThrdDim}]]];
  rows = Select[matrices["rows"], #["half"] === half && Abs[#["thetaTrnsvrs"] - thetaTrnsvrs] < 1.*^-6 && Abs[#["thetaThrdDim"] - thetaThrdDim] < 1.*^-6 &];
  If[rows === {}, Missing["TrackNotInTheRun"], paraxialRaysAt[First[rows], fracOfTrackPath]]
];

thetaPhiFromHitParaxial[hit_, track : {thetaTrnsvrs_?NumericQ, thetaThrdDim_?NumericQ}, matrices_, half_String, fracOfTrackPath_?NumericQ, order : (1 | 2) : 2] := Module[
  {m = paraxialRaysMatricesOf[matrices, half, fracOfTrackPath, track]},
  If[MatchQ[hit, {(_List | _Missing) ..}], Map[paraxialRaysAngles[m, #, order] &, hit], paraxialRaysAngles[m, hit, order]]
];

(* The comparison with the quartic on all the photons of a run: the same hits and the same assumed emission point (the one of
   backTraceResults, "f"). Both are compared with the true angles of the source.
     compared = thetaPhiParaxialQuartic[backTraceResults, raysFit]      or raysResults in the place of raysFit
   One Association per photon, angles in rad: "track", "mirror", "fTrue", "phiCTrue", "window",
     "dThetaParaxial", "dThetaSecond", "dThetaQuartic"   reconstructed - true thetaC: paraxial of first and of second order, quartic;
     "dPhiParaxial", "dPhiSecond", "dPhiQuartic"         the same for phiC
   "extrapolated": {track, mirror, photons} for the tracks outside the angles of the fit of that mirror (photons at the boundary L/H) *)
thetaPhiParaxialQuartic[backTrace_, matrices_] := Module[{f, groups, one, wrap, angles, outside},
  If[! AssociationQ[backTrace] || ! AssociationQ[matrices],
    Print[" PARAXIAL AGAINST QUARTIC: the back-tracing or the matrices are missing: skipped"]; Return[Missing["NoResults"]]];
  f = backTrace["f"];
  wrap[x_] := Mod[x + Pi, 2*Pi] - Pi;    (* a difference of azimuths, between -Pi and Pi *)
  one[row_, angles_, angles2_] := <|"track" -> row["track"], "mirror" -> row["pri"], "fTrue" -> row["fTrue"], "phiCTrue" -> row["phiCTrue"], "window" -> row["window"],
    "dThetaParaxial" -> If[ListQ[angles], angles[[1]] - row["thetaCTrue"], angles],
    "dPhiParaxial" -> If[ListQ[angles], wrap[angles[[2]] - row["phiCTrue"]], angles],
    "dThetaSecond" -> If[ListQ[angles2], angles2[[1]] - row["thetaCTrue"], angles2],
    "dPhiSecond" -> If[ListQ[angles2], wrap[angles2[[2]] - row["phiCTrue"]], angles2],
    "dThetaQuartic" -> row["dThetaF"], "dPhiQuartic" -> row["dPhiF"]|>;
  (* the matrices once for each track and mirror, not for each photon *)
  groups = GroupBy[backTrace["rows"], {#["track"], #["pri"]} &];
  angles[number_] := With[{track = backTrace["tracks"][[number]]}, {track["thetaTrnsvrs"], track["thetaThrdDim"]}];
  (* 2026-12-28: these photons are counted, for one line in the table, in the place of one message for each track *)
  outside = If[KeyExistsQ[matrices, "rows"], {}, KeyValueMap[Function[{key, rows}, With[{fit = Lookup[matrices, key[[2]]]},
      If[AssociationQ[fit] && ! paraxialRaysInsideFit[fit, angles[key[[1]]]], {key[[1]], key[[2]], Length[rows]}, Nothing]]], KeySort[groups]]];
  <|"f" -> f, "tracks" -> backTrace["tracks"], "extrapolated" -> outside,
    "photons" -> Block[{paraxialRaysPrintOutside = False}, Join @@ KeyValueMap[Function[{key, rows}, Module[{m},
        m = paraxialRaysMatricesOf[matrices, key[[2]], f, angles[key[[1]]]];
        Map[one[#, paraxialRaysAngles[m, #["hit"], 1], paraxialRaysAngles[m, #["hit"], 2]] &, rows]]], KeySort[groups]]]|>
];

(* the table: one line for each track and mirror, then one for each mirror with all its tracks. All in mrad *)
thetaPhiParaxialQuarticPrint[compared_] := Module[{line, good, lost, n = paraxialNumber, rms, sd, heading, lines, all},
  If[! AssociationQ[compared], Print[" PARAXIAL AGAINST QUARTIC: no results (", compared, ")"]; Return[Null]];
  good = Select[compared["photons"], NumericQ[#["dThetaParaxial"]] && NumericQ[#["dThetaQuartic"]] &];
  lost = Length[compared["photons"]] - Length[good];
  Print[" PARAXIAL AGAINST QUARTIC: assumed emission point fracOfTrackPath = ", compared["f"], ", ", Length[good], " photons",
    If[lost > 0, " (" <> ToString[lost] <> " more without a paraxial or a quartic result)", ""], ". All in mrad"];
  If[compared["extrapolated"] =!= {}, Print["   ", Total[compared["extrapolated"][[All, 3]]], " photons of ", Length[Union[compared["extrapolated"][[All, 1]]]],
    " tracks are outside the angles of the fit of their mirror (", StringRiffle[Union[compared["extrapolated"][[All, 2]]], ", "], "): matrices extrapolated, larger errors"]];
  If[good === {}, Return[Null]];
  rms[x_] := Sqrt[Mean[x^2]];
  sd[x_] := If[Length[x] < 2, 0., StandardDeviation[x]];
  line[first_, ph_] := Module[{q = 1000.*ph[[All, "dThetaQuartic"]], p, order, phi},
    (* name: "Paraxial" (the first order) or "Second"; "-" if that order is missing for some of these photons *)
    p[name_] := 1000.*ph[[All, "dTheta" <> name]];
    phi[name_] := 1000.*Map[Mod[#["dPhi" <> name] - #["dPhiQuartic"] + Pi, 2*Pi] - Pi &, ph];
    order[name_, functions_] := If[VectorQ[p[name], NumericQ], functions[name], ConstantArray["-", Length[functions["Paraxial"]]]];
    Join[first, {ph[[1, "mirror"]], Length[ph], n[Mean[q], 3], n[sd[q], 3]},
      Join @@ Map[order[#, {n[Mean[p[#]], 3], n[sd[p[#]], 3]} &] &, {"Paraxial", "Second"}],
      Join @@ Map[order[#, {n[rms[p[#] - q], 3], n[Max[Abs[p[#] - q]], 3]} &] &, {"Paraxial", "Second"}],
      Join @@ Map[order[#, {n[rms[phi[#]], 2]} &] &, {"Paraxial", "Second"}]]];
  heading = {"track", "thetaTrnsvrs", "thetaThrdDim", "mirror", "photons", "quartic\n- true\nmean", "quartic\n- true\nsd",
    "1st order\n- true\nmean", "1st order\n- true\nsd", "2nd order\n- true\nmean", "2nd order\n- true\nsd",
    "1st order\n- quartic\nRMS", "1st order\n- quartic\nlargest", "2nd order\n- quartic\nRMS", "2nd order\n- quartic\nlargest",
    "phiC, 1st\n- quartic\nRMS", "phiC, 2nd\n- quartic\nRMS"};
  lines = KeyValueMap[Function[{key, ph}, With[{t = compared["tracks"][[key[[1]]]]}, line[{key[[1]], n[1000*t["thetaTrnsvrs"], 1], n[1000*t["thetaThrdDim"], 1]}, ph]]],
    KeySort[GroupBy[good, {#["track"], #["mirror"]} &]]];
  all = KeyValueMap[Function[{half, ph}, line[{"all", "", ""}, ph]], KeySort[GroupBy[good, #["mirror"] &]]];
  Print[Grid[Join[{heading}, lines, all], Alignment -> Right, Frame -> All, ItemSize -> {{5, 6, 6, 6, 7, 8, 8, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9}}]];
];

(* paraxial - quartic for thetaC against the azimuth, one plot for each mirror: a wave there is an aberration of the mirror *)
thetaPhiParaxialQuarticPlot[compared_] := Module[{onePlot, points, good},
  If[! AssociationQ[compared], Print[" PARAXIAL AGAINST QUARTIC: no results (", compared, ")"]; Return[Missing["NoResults"]]];
  good = Select[compared["photons"], NumericQ[#["dThetaParaxial"]] && NumericQ[#["dThetaQuartic"]] &];
  points[photons_, name_] := Map[{#["phiCTrue"]/Degree, 1000.*(#[name] - #["dThetaQuartic"])} &, Select[photons, NumericQ[#[name]] &]];
  onePlot[half_, photons_] := ListPlot[{points[photons, "dThetaParaxial"], points[photons, "dThetaSecond"]},
    PlotStyle -> {Blue, Red}, PlotMarkers -> {Automatic, 5}, PlotLegends -> {"first order", "second order"}, PlotRange -> All, Frame -> True, Axes -> {True, False}, ImageSize -> 600, ImagePadding -> All, Epilog -> {},
    FrameLabel -> {"phiC of the photon (degrees; axes of the quartic)", "thetaC, paraxial - quartic (mrad)"},
    PlotLabel -> "mirror " <> half <> ", assumed fracOfTrackPath " <> ToString[compared["f"]]];
  KeyValueMap[onePlot, KeySort[GroupBy[good, #["mirror"] &]]]
];
