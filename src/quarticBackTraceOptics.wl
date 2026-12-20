(* ::Package:: *)
(* quarticBackTraceOptics.wl -- the quartic back-tracing of the photons of an optics.nb run (docs/BACKTRACING.md,
   step 4). Created 2026-12-20.

   optics.nb calls backTraceOpticsRun (section SINGLE HIGH-MOMENTUM TRACK PERFORMANCE > QUARTIC BACK-TRACING), after the
   ray trace and doEvalOpticsPerformance. It reads the run, and the functions of the package quarticBackTrace`
   (src/quarticBackTrace.wl) do the back-tracing:
   - the tracks: trackAngles and allREnd, kept by CherenkovPhotonsXYTrack (src/optics.wl) for the gun and chr sources,
     and zFrstEmission: the entrance rEnt and the end rEnd on the primary mirror of each track;
   - the photons, from the rays of the ray trace (ReadRays of analyzedSystem), one per hit on a focal surface. The
     segments of one photon are joined by {SourceID, RaySourceNumber, WaveLength} (SourceID: the track; RaySourceNumber:
     the ray in its cone; WaveLength: the wavelength plus k nm for the k-th emission point of the track). The segment
     that ends on a primary mirror is the first one, from the emission point E to the mirror point V: the truth of the
     photon (its angles, its emission point, its primary mirror). The hit: its 3D point and its 2D coordinates on the
     surface (for the pixels). Whether it crossed the quartz window: a segment that ends on the window;
   - the geometry, as a reconstruction would take it, from the definition file: the spherical primary mirrors (centre
     and radius, as checked in step 3), the flat mirrors (SphericalMirror with radius 0: the plane through the point
     where Move puts it, normal at its angle), the window (normal, thickness, relative index at the wavelength of the
     photon). Check: the reflection points of the run lie on these spheres and planes (printed in the summary). If the
     placement of a flat mirror is not defined, the plane through the reflection points of the run is used.
   Runs in Global`, as optics.wl, and is read after it: the Optica symbols (ReadRays, RayStart, ...) come from the
   Needs of optics.wl. Globals of the run are only read. Written directly as .wl (no native copy). *)

ClearAll[backTraceRead, backTraceComponent, backTraceFlatSelectors, backTraceDefinitionPlane, backTraceConfiguration, backTraceTracks,
  backTraceReadPhotons, backTraceExistingErrors, backTraceOpticsRun, backTraceMrad, backTraceTrackRows,
  backTraceTrackHeader, backTracePrint, backTraceSummaryLines, backTraceSci, backTraceValues, backTraceByMirror];

(* ReadRays of the segments that end on the components of the selector sel; only full rows are kept (a list of one row
   per segment, each with one value per key) *)
backTraceRead[system_, keys_List, sel_] := With[{r = Quiet[ReadRays[system, keys, sel]]},
  If[ListQ[r], Select[r, ListQ[#] && Length[#] == Length[keys] &], {}]];

(* the component number of a selector {ComponentNumber -> c, SurfaceNumber -> s} (trackGeometryComponentNumbers of
   optics.wl); Missing if the selector is not set or its component is 0 (not used by this optics) *)
backTraceComponent[sel_] := If[ListQ[sel],
  With[{c = trackGeometryComponentNumbers[{sel}]}, If[c =!= {} && First[c] > 0, First[c], Missing["NoComponent"]]],
  Missing["NoComponent"]];
(* the flat mirrors of a half that this optics has, in the order the photon hits them: {selector, placement names} *)
backTraceFlatSelectors[half_Association] := Select[half["flats"], ! MissingQ[backTraceComponent[#[[1]]]] &];
(* 2026-12-20: the plane of a flat mirror from its placement in the definition file, {z, x, tilt, radius} given by
   name: the mirror is SphericalMirror[{..., radius}, ...] with radius 0, moved to {z, x} at the angle tilt/Degree, so
   its plane goes through {z, x, 0} with the normal {Cos[tilt], Sin[tilt], 0} (as the primary: its centre is the
   vertex minus R (Cos[tilt], Sin[tilt], 0)). Missing if a name has no numeric value or the mirror is not flat. *)
backTraceDefinitionPlane[names_List] := Module[{v = Quiet[ToExpression /@ names]},
  Which[
    ! VectorQ[v, NumericQ], Missing["NotDefined", names],
    v[[4]] != 0, Missing["NotFlat", names],
    True, {N[{v[[1]], v[[2]], 0}], N[{Cos[v[[3]]], Sin[v[[3]]], 0}]}]];

(* The optics of the run: one half (mirror hypothesis) "M" for the non-split optics, "L" and "H" for the split optics.
   Each half: the selectors of its primary mirror, of its flat mirrors (secondary, then tertiary, each with the names of
   its placement variables; those with component 0 or not set are dropped) and of its focal surface, and its spherical
   mirror {centre, radius} from the definition file.
   The centre of the non-split primary: the vertex minus R (Cos[tilt], Sin[tilt], 0) (SphericalMirror[-R] moved to the
   angle tilt; checked in step 3). The window: non-split optics with useQuartzPlate only. *)
backTraceConfiguration[] := Module[{split = (whichOptics == "LHCb35Upg2Split"), halves, win},
  halves = If[split,
    <|"L" -> <|"pri" -> onThePriMirrorL, "fs" -> onTheFSL,
              "flats" -> {{onTheSecMirrorL, {"zSecMirL", "xSecMirL", "tiltSecMirL", "radiusSecMirL"}},
                          {onTheTerMirrorL, {"zTerMir", "xTerMir", "tiltTerMir", "radiusTerMir"}}},
              "mirror" -> {N[Append[centerPriMirL, 0]], N[radiusPriMirL]}|>,
      "H" -> <|"pri" -> onThePriMirrorH, "fs" -> onTheFSH,
              "flats" -> {{onTheSecMirrorH, {"zSecMirH", "xSecMirH", "tiltSecMirH", "radiusSecMirH"}},
                          {onTheTerMirrorH, {"zTerMir", "xTerMir", "tiltTerMir", "radiusTerMir"}}},
              "mirror" -> {N[Append[centerPriMirH, 0]], N[radiusPriMirH]}|>|>,
    <|"M" -> <|"pri" -> onThePriMirror, "fs" -> onTheFS,
              "flats" -> {{onTheSecMirror, {"zSecMir", "xSecMir", "tiltSecMir", "radiusSecMir"}},
                          {onTheTerMirror, {"zTerMir", "xTerMir", "tiltTerMir", "radiusTerMir"}}},
              "mirror" -> {N[{zVrtxPriMir - radiusPriMir*Cos[tiltPriMir], xVrtxPriMir - radiusPriMir*Sin[tiltPriMir], 0}], N[radiusPriMir]}|>|>];
  win = If[! split && TrueQ[useQuartzPlate] && NumericQ[quartzPlateThick] && IntegerQ[quartzPlateNumber] && quartzPlateNumber > 0,
    (* the plate is moved to the tilt of the screen plus tiltScreenAddToQuartzPlateDegrees (definition file) *)
    With[{a = (tiltScreenAddToQuartzPlateDegrees + tiltScreen/Degree)*Degree},
      <|"component" -> quartzPlateNumber, "normal" -> N[{Cos[a], Sin[a], 0}], "thickness" -> N[quartzPlateThick]|>],
    Missing["NoWindow"]];
  <|"split" -> split, "halves" -> halves, "window" -> win|>
];

(* the tracks of the run, once each (the chr source calls CherenkovPhotonsXYTrack once per wavelength for one track):
   angles (rad), entrance rEnt at z = zFrstEmission, end rEnd on the primary mirror, direction *)
backTraceTracks[] := Map[Function[tr, Module[{thY = tr[[1, 1]], thX = tr[[1, 2]]},
    <|"thetaY" -> thY, "thetaX" -> thX,
      "rEnt" -> N[{zFrstEmission, zFrstEmission*Tan[thY], zFrstEmission*Tan[thX]}],
      "rEnd" -> N[tr[[2]]], "trackDir" -> Normalize[N[{1, Tan[thY], Tan[thX]}]]|>]],
  DeleteDuplicatesBy[Transpose[{trackAngles, allREnd}], First]];

(* the photons of the run that reach a focal surface by a primary mirror; see the header for what is read *)
backTraceReadPhotons[system_, conf_Association, tracks_List] := Module[
  {key, priRows, priKeys, ambiguous, prim, fsRows, fsAmbiguous, win = conf["window"], winKeys, winEdge, dirs, trackOf,
   noPri = 0, noTrack = 0, photons},
  key[r_] := Take[r, -3];   (* {SourceID, RaySourceNumber, WaveLength} *)
  (* the segments that end on a primary mirror, with the half they belong to *)
  priRows = Join @@ KeyValueMap[Function[{h, half},
      Append[#, h] & /@ backTraceRead[system, {RayStart, RayEnd, SourceID, RaySourceNumber, WaveLength}, half["pri"]]],
    conf["halves"]];
  (* a key met twice (a photon that hits a primary mirror twice, or two photons with one key) is not used *)
  priKeys = Take[#, {3, 5}] & /@ priRows;
  ambiguous = Association[Map[# -> True &, Select[Tally[priKeys], #[[2]] > 1 &][[All, 1]]]];
  prim = Association[MapThread[#1 -> #2 &, {priKeys, priRows}]];
  (* the hits on the focal surfaces *)
  fsRows = Join @@ Map[backTraceRead[system, {RayEnd, SurfaceCoordinates, ComponentNumber, SourceID, RaySourceNumber, WaveLength}, #] &,
    DeleteDuplicates[Values[conf["halves"]][[All, "fs"]]]];
  fsAmbiguous = Association[Map[# -> True &, Select[Tally[key /@ fsRows], #[[2]] > 1 &][[All, 1]]]];
  (* the photons that crossed the window: the surface numbers of their segments that end on it. 2026-12-20: through
     the plate, a photon has one segment that ends on the front face (surface 1) and one on the back face (2). A photon
     that enters the plate through its side (near its edge; Optica: no refraction there) has only the back face: the
     plate correction (two parallel faces, a sideways shift) does not apply to it. Seen in LHCb22Upg1 RICH2, where the
     window is 200 mm in front of the photodetector plane: a few photons of the large-angle tracks, about 1.5 mrad off
     with the true emission point (docs/BACKTRACING.md, steps 3 and 4). *)
  winKeys = If[AssociationQ[win],
    Map[Sort[Round[#]] &, GroupBy[backTraceRead[system, {SurfaceNumber, SourceID, RaySourceNumber, WaveLength}, {ComponentNumber -> win["component"]}],
      key -> First]],
    <||>];
  winEdge[k_] := KeyExistsQ[winKeys, k] && winKeys[k] =!= {1, 2};
  (* the track of a photon: its emission point lies on the track line, which starts at the origin *)
  dirs = tracks[[All, "trackDir"]];
  trackOf[e_] := Module[{u = Normalize[e], dist},
    dist = Norm[u - #] & /@ dirs;
    If[Min[dist] < 1.*^-6, First[Ordering[dist, 1]], Missing["NoTrack"]]];
  photons = Reap[Scan[Function[r, Module[{k = key[r], p, i, wl},
      p = Lookup[prim, Key[k], Missing["NoPrimary"]];
      Which[
        KeyExistsQ[ambiguous, k] || KeyExistsQ[fsAmbiguous, k], Null,
        MissingQ[p], noPri++,
        MissingQ[i = trackOf[p[[1]]]], noTrack++,
        True,
        wl = k[[3]];
        Sow[<|"track" -> i, "E" -> p[[1]], "V" -> p[[2]], "pri" -> p[[6]], "D" -> r[[1]], "uv" -> r[[2]], "fs" -> Round[r[[3]]],
          "window" -> If[KeyExistsQ[winKeys, k],
            {win["normal"], win["thickness"], nRefrFQrtz[1000.*wl]/radiatorGasOpticaIndex[1000.*wl]}, Missing["NoWindow"]],
          "windowEdge" -> winEdge[k], "wavelength" -> wl|>]]]],
    fsRows]][[2]];
  photons = If[photons === {}, {}, First[photons]];
  <|"photons" -> photons, "fsRows" -> fsRows,
    "counts" -> <|"hits on the focal surfaces" -> Length[fsRows], "photons back-traced" -> Length[photons],
      "hits without a primary-mirror segment" -> noPri, "hits not on a track" -> noTrack,
      "hits with an ambiguous key" -> Count[key /@ fsRows, k_ /; KeyExistsQ[ambiguous, k] || KeyExistsQ[fsAmbiguous, k]],
      "photons through the window" -> Count[photons, p_ /; ListQ[p["window"]]],
      "photons through the side of the window" -> Count[photons, p_ /; TrueQ[p["windowEdge"]]]|>|>
];

(* the focusing error of doEvalOpticsPerformance for the track (meanFocusingErrorAngleRing, mrad) and its effective
   focal length (mm), by half: the rows of allResults with the angles of the track (mrad). 2026-12-20: split optics:
   one row per half, H then L (doEvalOpticsPerformance appends trackResultsH, then trackResultsL); non-split: one row,
   "M". A value -1, "n/a" or not numeric: Missing. Missing["NoRows"] if the rows are not one per half. *)
backTraceExistingErrors[tr_Association, halves_List] := Module[{rows},
  If[! (ValueQ[allResults] && ListQ[allResults] && Length[allResults] > 1), Return[Missing["NoRows"]]];
  rows = Select[Rest[allResults], ListQ[#] && Length[#] >= 20 && NumericQ[#[[3]]] && NumericQ[#[[4]]] &&
      Abs[#[[3]] - 1000*tr["thetaY"]] < 0.5 && Abs[#[[4]] - 1000*tr["thetaX"]] < 0.5 &];
  If[Length[rows] != Length[halves], Return[Missing["NoRows"]]];
  AssociationThread[halves, Map[{If[NumericQ[#[[20]]] && #[[20]] != -1, #[[20]], Missing[]],
      If[NumericQ[#[[7]]] && #[[7]] > 0, #[[7]], Missing[]]} &, rows]]
];

(* The back-tracing of the run: the photons of analyzedSystem, the emission point assumed at the fraction f of the
   track, the hits pixelized with the pitch (mm; no pixels if it is not a positive number), nIter rounds of the window
   correction. Returns an Association with the configuration, the geometry, one row per photon ("rows"), one per track
   ("trackTable") and the statistics of the run ("summary"); "runStamp" is thisTimeStamp, for exportRunSummary[]. *)
backTraceOpticsRun[system_, f_?NumericQ, pitch_, nIter_Integer] := Module[
  {t0 = AbsoluteTime[], conf, tracks, read, flatSels, flatPlanes, hyps, maps, rows, table, summary, sphere},
  If[! (ListQ[trackAngles] && ListQ[allREnd] && trackAngles =!= {} && Length[trackAngles] == Length[allREnd]),
    Print[" QUARTIC BACK-TRACING: no tracks in this run (trackAngles, allREnd: gun and chr sources only): skipped"];
    Return[Missing["NoTracks"]]];
  conf = backTraceConfiguration[];
  tracks = backTraceTracks[];
  read = backTraceReadPhotons[system, conf, tracks];
  (* the flat mirrors: the plane of the definition file (if not defined: the plane through the reflection points of
     the run), and how far the reflection points of the run are from it *)
  flatSels = DeleteDuplicates[Join @@ (backTraceFlatSelectors /@ Values[conf["halves"]])];
  flatPlanes = Association[Map[Function[fl, fl[[1]] -> Module[{pts = backTraceRead[system, {RayEnd}, fl[[1]]][[All, 1]], def, fit, used},
      def = backTraceDefinitionPlane[fl[[2]]];
      fit = qbtFitPlanePoints[pts];
      used = Which[ListQ[def], def, AssociationQ[fit], {fit["P"], fit["n"]}, True, Missing["NoFlatPlane"]];
      <|"names" -> fl[[2]], "plane" -> used, "from" -> Which[ListQ[def], "definition", ListQ[used], "rays", True, "-"],
        "points" -> Length[pts],
        "offPlane" -> If[ListQ[used] && pts =!= {}, Max[Abs[(# - used[[1]]) . Normalize[used[[2]]] & /@ pts]], Missing["NoPoints"]]|>]],
    flatSels]];
  hyps = Association[KeyValueMap[Function[{h, half}, h -> Module[{pl = Lookup[flatPlanes, Key[#[[1]]]]["plane"] & /@ backTraceFlatSelectors[half]},
      If[AnyTrue[pl, MissingQ], Missing["NoFlatPlane"], <|"mirror" -> half["mirror"], "flats" -> pl|>]]],
    conf["halves"]]];
  (* the 2D coordinates of each focal surface mapped to 3D, for the pixels *)
  maps = Association[Map[Function[c, c -> With[{rs = Select[read["fsRows"], Round[#[[3]]] == c &]},
      qbtSurfaceMap[rs[[All, 2]], rs[[All, 1]]]]], Union[Round[read["fsRows"][[All, 3]]]]]];
  rows = qbtAnalysePhotons[read["photons"], tracks, hyps, maps, f, pitch, nIter];
  table = MapThread[Join[#1, <|"existing" -> backTraceExistingErrors[#2, If[conf["split"], {"H", "L"}, {"M"}]]|>] &,
    {qbtTrackTable[rows, tracks], tracks}];
  summary = qbtRunSummary[rows, table];
  (* 2026-12-20: the exact check without the photons through the side of the window (rows and photons in the same order) *)
  summary["exactMaxAbsNoEdge"] = With[{v = Select[Pick[rows, TrueQ[#["windowEdge"]] & /@ read["photons"], False][[All, "dThetaExact"]], NumericQ]},
    If[v === {}, Missing["NoValues"], Max[Abs[v]]]];
  (* check: the true mirror points V of the run on the sphere of the definition file (mm) *)
  sphere = Association[KeyValueMap[Function[{h, half}, h -> With[{vs = Select[read["photons"], #["pri"] == h &][[All, "V"]]},
      If[vs === {}, Missing["NoPhotons"], Max[Abs[(Norm[# - half["mirror"][[1]]] - half["mirror"][[2]]) & /@ vs]]]]],
    conf["halves"]]];
  <|"runStamp" -> thisTimeStamp, "tagString" -> tagString, "optics" -> {whichDetector, whichOptics, opticsVersion},
    "f" -> f, "pixelSize" -> pitch, "windowRounds" -> nIter, "configuration" -> conf, "tracks" -> tracks,
    "hypotheses" -> hyps, "flatPlanes" -> flatPlanes, "surfaceMaps" -> maps, "sphereCheck" -> sphere,
    "counts" -> read["counts"], "rows" -> rows, "trackTable" -> table, "summary" -> summary,
    "seconds" -> N[Round[10*(AbsoluteTime[] - t0)]/10]|>
];

(* rad -> mrad, to 0.001 mrad; "-" for a missing value *)
backTraceMrad[x_] := If[NumericQ[x], N[Round[1000000*x]/1000], "-"];
(* a small number on one line, 3 digits: 5.2e-13 (ToString of a machine number in scientific notation takes two lines) *)
backTraceSci[x_] := If[NumericQ[x], ToString[ScientificForm[N[x], 3, NumberFormat -> (If[#3 === "", #1, #1 <> "e" <> #3] &)]], "-"];
(* a value of doEvalOpticsPerformance for a track, to 0.001, from an Association half -> value: "0.276" (non-split), or
   "H 0.31, L 0.28" (split; "-" for a missing value) *)
backTraceValues[v_] := Which[
  ! AssociationQ[v], "-",
  Keys[v] === {"M"}, If[NumericQ[v["M"]], ToString[N[Round[1000*v["M"]]/1000]], "-"],
  True, StringRiffle[KeyValueMap[#1 <> " " <> If[NumericQ[#2], ToString[N[Round[1000*#2]/1000]], "-"] &, v], ", "]];
(* photons by mirror: "72" (non-split), "L 45, H 20" (split) *)
backTraceByMirror[c_Association] := If[Keys[c] === {"M"}, ToString[c["M"]], StringRiffle[KeyValueMap[#1 <> " " <> ToString[#2] &, c], ", "]];

(* one line per track: angles (mrad), photons by mirror, true thetaC (mrad) and its spread, the largest exact residual,
   the emission-point error (mean, sd of the photons of the run, and for an emission uniform along the track as
   doEvalOpticsPerformance gives it: qbtEmissionUniform), the pixel error (sd), both (sd), the other hypothesis, and the
   focusing error of doEvalOpticsPerformance with its pixel error for the same pitch (pitch 1000/Sqrt[12]/focalLengthEffective) *)
backTraceTrackHeader = {"thetaY", "thetaX", "photons", "by mirror", "thetaC true", "sd chromatic", "max |exact|",
  "emission mean", "emission sd", "emission uniform", "pixel sd", "emission+pixel sd", "other: min |.|", "other closer",
  "focusing error (doEval)", "pixel error (doEval, same pitch)"};
backTraceTrackRows[res_Association] := Map[Function[t, {
    Round[1000*t["thetaY"]], Round[1000*t["thetaX"]], t["photons"], backTraceByMirror[t["byMirror"]],
    backTraceMrad[t["thetaCTrueMean"]], backTraceMrad[t["thetaCTrueSD"]], backTraceMrad[t["exactMaxAbs"]],
    backTraceMrad[t["emissionMean"]], backTraceMrad[t["emissionSD"]],
    Which[! TrueQ[res["configuration"]["split"]], backTraceMrad[t["emissionUniform"]],
      AssociationQ[t["emissionUniformByMirror"]], backTraceValues[KeyTake[t["emissionUniformByMirror"], {"H", "L"}] /. x_?NumericQ :> 1000 x],
      True, "-"],   (* 2026-12-20: "-" for a result saved before emissionUniformByMirror existed *)
    backTraceMrad[t["pixelSD"]], backTraceMrad[t["totalSD"]],
    backTraceMrad[t["otherMinAbs"]], t["otherCloser"],
    backTraceValues[If[AssociationQ[t["existing"]], First /@ t["existing"], t["existing"]]],
    If[! NumericQ[res["pixelSize"]] || ! AssociationQ[t["existing"]], "-",
      backTraceValues[Map[If[NumericQ[#[[2]]], res["pixelSize"]*1000/Sqrt[12]/#[[2]], Missing[]] &, t["existing"]]]]}],
  Select[res["trackTable"], #["photons"] > 0 &]];

(* the lines of the run summary (also printed by backTracePrint) *)
backTraceSummaryLines[res_Association] := Module[{s = res["summary"], line, stat},
  line[label_, value_] := StringPadRight[label, 52] <> " " <> If[StringQ[value], value, ToString[value, InputForm]];
  (* None: the value is not shown *)
  stat[mean_, sd_, med_] := StringRiffle[{
      If[mean =!= None, "mean " <> ToString[backTraceMrad[mean]], Nothing], If[sd =!= None, "sd " <> ToString[backTraceMrad[sd]], Nothing],
      If[med =!= None, "median of the sd by track " <> ToString[backTraceMrad[med]], Nothing]}, ",  "] <> " mrad";
  Join[{
    line["optics", StringRiffle[ToString /@ res["optics"], " "]],
    line["assumed emission point (fraction of the track path)", res["f"]],
    line["pixel size (mm), window correction rounds", {res["pixelSize"], res["windowRounds"]}],
    line["tracks, photons back-traced", {s["tracks"], s["photons"]}],
    line["photons by primary mirror", backTraceByMirror[s["byMirror"]]],
    line["counts", StringRiffle[KeyValueMap[#1 <> " " <> ToString[#2] &, res["counts"]], ", "]],
    line["true mirror points on the definition sphere (mm)", StringRiffle[KeyValueMap[#1 <> ": " <> backTraceSci[#2] &, res["sphereCheck"]], ",  "]],
    line["flat mirrors: reflection points off the plane (mm)", StringRiffle[Map[#["names"][[1]] <> " (" <> #["from"] <> ", " <>
      ToString[#["points"]] <> " points): " <> backTraceSci[#["offPlane"]] &, Values[res["flatPlanes"]]], ",  "]],
    line["focal surfaces, 2D -> 3D map residual (mm)", StringRiffle[KeyValueMap[ToString[#1] <> ": " <> If[AssociationQ[#2], backTraceSci[#2["Residual"]], ToString[#2]] &, res["surfaceMaps"]], ",  "]],
    line["roots in [0, Theta] {number, photons}", s["roots"]],
    line["true emission point: max |thetaC rec - true|", backTraceSci[s["exactMaxAbs"]] <> " rad (max |phiC| " <>
      backTraceSci[s["exactPhiMaxAbs"]] <> " rad, max |V| " <> backTraceSci[s["exactVMax"]] <> " mm)"]},
   With[{nEdge = Lookup[res["counts"], "photons through the side of the window", 0]},
     If[nEdge > 0, {line["  without the photons through the side of the window", backTraceSci[s["exactMaxAbsNoEdge"]] <>
       " rad (" <> ToString[nEdge] <> " photons: one refraction, at the back face; the plate correction does not apply)"]}, {}]],
   {
    line["emission-point error (thetaC rec - true, f assumed)", stat[s["emissionMean"], s["emissionSD"], s["emissionSDTrackMedian"]]],
    line["  the same, emission uniform along the track", "median by track " <> ToString[backTraceMrad[s["emissionUniformTrackMedian"]]] <>
      " mrad (as the focusing error of doEvalOpticsPerformance)"],
    line["pixel error (true emission point, pixel centre)", stat[None, s["pixelSD"], s["pixelSDTrackMedian"]]],
    line["emission-point and pixel error", stat[None, s["totalSD"], s["totalSDTrackMedian"]]],
    line["chromatic spread of the true thetaC (by track)", stat[None, None, s["thetaCTrueSDTrackMedian"]]]},
   If[res["configuration"]["split"], {
    line["other primary mirror (f assumed): |thetaC - true|", "min " <> ToString[backTraceMrad[s["otherMinAbs"]]] <>
      ",  median " <> ToString[backTraceMrad[s["otherMedianAbs"]]] <> " mrad"],
    line["other primary mirror closer than the true one", ToString[s["otherCloser"]] <> " of " <> ToString[s["photons"]] <> " photons"]}, {}],
   {line["time (s)", res["seconds"]], "",
    "by track (angles in mrad, residuals in mrad; emission sd: the photons of the run, emission uniform: as doEval;",
    "  doEval = doEvalOpticsPerformance, its pixel error scaled to the same pitch; split optics: H and L rows of doEval):",
    StringRiffle[backTraceTrackHeader, "\t"]},
   StringRiffle[If[StringQ[#], #, ToString[#, InputForm]] & /@ #, "\t"] & /@ backTraceTrackRows[res]]
];

(* 2026-12-20: the track table is printed transposed (owner's request): one row per quantity, one column per track;
   the run summary file keeps one line per track (tab-separated) *)
backTracePrint[res_] := If[! AssociationQ[res], Print[" QUARTIC BACK-TRACING: no results (", res, ")"],
  Print[Column[Take[backTraceSummaryLines[res], LengthWhile[backTraceSummaryLines[res], # =!= "" &]]]];
  With[{rows = backTraceTrackRows[res]},
    If[rows === {}, Print[" QUARTIC BACK-TRACING: no track with photons"],
      Print[TableForm[Transpose[rows], TableHeadings -> {backTraceTrackHeader, None}, TableAlignments -> Right]]]]];
