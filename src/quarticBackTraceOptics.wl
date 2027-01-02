(* ::Package:: *)
(* quarticBackTraceOptics.wl -- the quartic back-tracing of the photons of an optics.nb run (docs/optics/optics.pdf,
   section 8). Created 2026-12-20.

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
   2026-12-30: the axes and the angles of a track, thetaTrnsvrs (tilt plane) and thetaThrdDim (across it), are explained at the top of
   optics.wl.
   Runs in Global`, as optics.wl, and is read after it: the Optica symbols (ReadRays, RayStart, ...) come from the
   Needs of optics.wl. Globals of the run are only read. Written directly as .wl (no native copy). *)

ClearAll[backTraceRead, backTraceComponent, backTraceFlatSelectors, backTraceDefinitionPlane, backTraceConfiguration, backTraceTracks,
  backTraceReadPhotons, backTraceExistingErrors, backTraceOpticsRun, backTraceMrad, backTraceTrackRows,
  backTraceTrackHeader, backTracePrint, backTraceSummaryLines, backTraceSci, backTraceValues, backTraceByMirror,
  backTraceAllResultsRows, backTraceExistingAzimuths, backTraceList, backTraceMatchTolerance, backTraceAzimuthHeader,
  backTraceAzimuthRows, backTracePhotonHeader, backTracePhotonRows, backTraceLegend, backTraceWrapHeading,
  backTracePrintTablesValues, backTraceMatrixForm, backTraceMatrixLines, backTraceMatrixTitle, backTraceFixed,
  backTraceMatrixSums, backTraceCurvedMirrors];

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

(* 2026-12-23: the secondary (and tertiary) mirrors of this optics that are not flat: a list of {radius name, radius (mm)},
   {} if they are all flat. The method replaces a flat mirror by the mirror image of the hit: not possible for a curved
   one, and the angles found would be wrong without any message (seen with LHCb35Upg2Split RICH1, version divergentL). *)
backTraceCurvedMirrors[conf_Association] := Select[
  Map[Function[fl, {fl[[2, 4]], Quiet[ToExpression[fl[[2, 4]]]]}],
    DeleteDuplicates[Join @@ (backTraceFlatSelectors /@ Values[conf["halves"]])]],
  NumericQ[#[[2]]] && #[[2]] != 0 &];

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
backTraceTracks[] := Map[Function[tr, Module[{thTrnsvrs = tr[[1, 1]], thThrdDim = tr[[1, 2]]},
    <|"thetaTrnsvrs" -> thTrnsvrs, "thetaThrdDim" -> thThrdDim,
      "rEnt" -> N[{zFrstEmission, zFrstEmission*Tan[thTrnsvrs], zFrstEmission*Tan[thThrdDim]}],
      "rEnd" -> N[tr[[2]]], "trackDir" -> Normalize[N[{1, Tan[thTrnsvrs], Tan[thThrdDim]}]]|>]],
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
     with the true emission point (docs/archive/BACKTRACING.md, steps 3 and 4). *)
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
(* 2026-12-20: the rows of allResults of the track (shared by backTraceExistingErrors and backTraceExistingAzimuths) *)
backTraceAllResultsRows[tr_Association, halves_List] := Module[{rows},
  If[! (ValueQ[allResults] && ListQ[allResults] && Length[allResults] > 1), Return[Missing["NoRows"]]];
  rows = Select[Rest[allResults], ListQ[#] && Length[#] >= 20 && NumericQ[#[[3]]] && NumericQ[#[[4]]] &&
      Abs[#[[3]] - 1000*tr["thetaTrnsvrs"]] < 0.5 && Abs[#[[4]] - 1000*tr["thetaThrdDim"]] < 0.5 &];
  If[Length[rows] != Length[halves], Missing["NoRows"], rows]
];
backTraceExistingErrors[tr_Association, halves_List] := With[{rows = backTraceAllResultsRows[tr, halves]},
  If[MissingQ[rows], rows,
    AssociationThread[halves, Map[{If[NumericQ[#[[20]]] && #[[20]] != -1, #[[20]], Missing[]],
      If[NumericQ[#[[7]]] && #[[7]] > 0, #[[7]], Missing[]]} &, rows]]]
];

(* 2026-12-20: the focusing error of doEvalOpticsPerformance azimuth by azimuth, for the azimuth printout of
   backTracePrint. By half (as backTraceExistingErrors), a list of {azimuth (rad), focusing error (mrad; Missing for
   "n/a"), mean hit {u, v} on the focal surface (mm)}, one per azimuth of doEvalOpticsPerformance, from the columns
   allAzimuthAngles, focusingErrorAngleRing and meanXY of allResults (found by their names in its first row). Missing if
   the rows are not one per half or a column is not there. Its azimuth is the angle of the image around the fitted ring
   centre, not the phiC of the photons: backTracePrint matches the two by their mean hit on the focal surface. *)
backTraceExistingAzimuths[tr_Association, halves_List] := Module[{rows, cols},
  rows = backTraceAllResultsRows[tr, halves];
  If[MissingQ[rows], Return[rows]];
  cols = Flatten[Position[allResults[[1]], #, {1}, 1] & /@ {"allAzimuthAngles", "focusingErrorAngleRing", "meanXY"}];
  If[Length[cols] != 3, Return[Missing["NoColumns"]]];
  AssociationThread[halves, Map[Function[r, With[{az = r[[cols[[1]]]], fe = r[[cols[[2]]]], xy = r[[cols[[3]]]]},
      If[ListQ[az] && ListQ[fe] && ListQ[xy] && Length[az] == Length[fe] == Length[xy],
        Transpose[{az, If[NumericQ[#], #, Missing[]] & /@ fe, xy}], Missing["NoAzimuths"]]]], rows]]
];

(* The back-tracing of the run: the photons of analyzedSystem, the emission point assumed at fracOfTrackPath = f (the
   fraction of the track path at the emission point), the hits pixelized with the pitch (mm; no pixels if it is not a positive number), nIter rounds of the window
   correction. Returns an Association with the configuration, the geometry, one row per photon ("rows"), one per track
   ("trackTable") and the statistics of the run ("summary"); "runStamp" is thisTimeStamp, for exportRunSummary[].
   2026-12-20: "existingAzimuths", by track: the azimuths of doEvalOpticsPerformance (backTraceExistingAzimuths), for the
   azimuth printout; kept apart from trackTable, so that the results of the headless runs keep their form. *)
(* 2026-12-21: n1 (optional; owner's request): the emission-point matrix. Each photon is also back-traced from
   nTrue + n1 assumed emission points, evenly from the first to the last emission point of the source along the track
   (nTrue of them; the gun source keeps a small margin from both ends of the track: not up to fracOfTrackPath = 1, on the
   mirror, where the back-tracing degenerates), and the errors are put azimuth by azimuth into matrices true
   fracOfTrackPath x assumed fracOfTrackPath (qbtEmissionMatrices), with their
   RMS over the azimuths by track and primary mirror (qbtEmissionMatrixRMS): "emissionMatrix" of the results. None
   (default): not computed. It costs nTrue + n1 more back-traces per photon (with 7 + 6: about 3 times the time). *)
(* 2026-12-21: fracOfTrackPath (owner's request) for the fraction of the track path at the emission point, in the printout,
   the run summary and the comments: it was "f". In the code it is still f (the argument of backTraceOpticsRun and of the
   functions of quarticBackTrace.wl) and fTrue, fAssumed, dThetaF, ... (the keys of the results). *)
(* 2027-01-02 (owner): option "Compiled": True (default), the compiled back-trace; False, the previous code (quarticBackTrace.wl).
   Time of this function, previous -> compiled: RICH1 2022 171 -> 6 s, RICH2 2022 460 -> 16 s, Split RICH1 54 -> 7 s. n1 is not an option rule, so that the option can follow nIter directly. *)
Options[backTraceOpticsRun] = {"Compiled" -> True};
backTraceOpticsRun[system_, f_?NumericQ, pitch_, nIter_Integer, n1 : Except[_Rule | _RuleDelayed] : None, OptionsPattern[]] := Module[
  {t0 = AbsoluteTime[], conf, tracks, read, flatSels, flatPlanes, hyps, maps, rows, table, summary, sphere, trueF, nTrue, fAssumed, matrix, curved},
  If[! (ListQ[trackAngles] && ListQ[allREnd] && trackAngles =!= {} && Length[trackAngles] == Length[allREnd]),
    Print[" QUARTIC BACK-TRACING: no tracks in this run (trackAngles, allREnd: gun and chr sources only): skipped"];
    Return[Missing["NoTracks"]]];
  RICHCheckGasIndex[]; (* 2026-12-29: stops here if another notebook changed the gas index in this kernel (detectors.wl) *)
  conf = backTraceConfiguration[];
  (* 2026-12-23: the method needs flat secondary mirrors: with a curved one, say it and stop here *)
  curved = backTraceCurvedMirrors[conf];
  If[curved =!= {},
    Print[" QUARTIC BACK-TRACING: NOT DONE, a mirror after the primary is curved: ",
      StringRiffle[Map[#[[1]] <> " = " <> ToString[#[[2]]] <> " mm" &, curved], ", "],
      ". The method is valid for flat ones only (radius 0; docs/optics/optics.pdf, section 8)"];
    Return[Missing["CurvedMirror"]]];
  tracks = radiatorPathTracks[]; (* 2026-12-29: backTraceTracks[], with the useful part of the path (pathLengthsOptics.wl) *)
  read = backTraceReadPhotons[system, conf, tracks];
  (* the flat mirrors: the plane of the definition file (if not defined: the plane through the reflection points of
     the run), and how far the reflection points of the run are from it *)
  flatSels = DeleteDuplicates[Join @@ (backTraceFlatSelectors /@ Values[conf["halves"]])];
  flatPlanes = Association[Map[Function[fl, fl[[1]] -> Module[{pts = backTraceRead[system, {RayEnd, ComponentNumber}, fl[[1]]][[All, 1]](* 2026-12-28: two keys: with one, the rays of TurboTrace come in another form and no point was found *), def, fit, used},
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
  trueF = qbtTrueFractions[read["photons"], tracks];
  nTrue = Max[Length /@ trueF, 0];
  If[n1 =!= None && ! (IntegerQ[n1] && n1 >= 0),
    Print[" QUARTIC BACK-TRACING: the extra assumed emission points n1 is None or an integer >= 0, not ", ToString[n1, InputForm],
      ": no emission-point matrix"]];
  fAssumed = If[IntegerQ[n1] && n1 >= 0 && nTrue + n1 >= 2, qbtAssumedFractions[Min[Flatten[trueF]], Max[Flatten[trueF]], nTrue + n1], {}];
  rows = qbtAnalysePhotons[read["photons"], tracks, hyps, maps, f, pitch, nIter, fAssumed, "Compiled" -> OptionValue["Compiled"]];
  matrix = If[fAssumed === {}, Missing["NotComputed"], With[{ms = qbtEmissionMatrices[rows, trueF, fAssumed]},
    <|"n1" -> n1, "nTrue" -> nTrue, "fAssumed" -> fAssumed, "byAzimuth" -> ms, "byTrack" -> qbtEmissionMatrixRMS[ms]|>]];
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
  <|"runStamp" -> thisTimeStamp, "tagString" -> tagString, "optics" -> {whichDetector, whichOptics, opticsType},
    "f" -> f, "pixelSize" -> pitch, "windowRounds" -> nIter, "compiled" -> TrueQ[OptionValue["Compiled"]], "configuration" -> conf, "tracks" -> tracks,
    "hypotheses" -> hyps, "flatPlanes" -> flatPlanes, "surfaceMaps" -> maps, "sphereCheck" -> sphere,
    "counts" -> read["counts"], "rows" -> rows, "trackTable" -> table, "summary" -> summary,
    "existingAzimuths" -> Map[backTraceExistingAzimuths[#, If[conf["split"], {"H", "L"}, {"M"}]] &, tracks],
    "emissionMatrix" -> matrix,
    "seconds" -> N[Round[10*(AbsoluteTime[] - t0)]/10]|>
];

(* 2026-12-21: the numbers of the tables and of the run summary as strings with a fixed number of decimals d, padded
   with zeros (owner's request: 0.5 -> "0.500", 0 -> "0.000", 1.1 -> "1.100"), so that the columns line up; never in
   scientific notation; "-" for a missing value. Rounded to 10^-d as before *)
backTraceFixed[x_, d_Integer] := If[NumericQ[x],
  ToString[NumberForm[N[Round[x, 10^-d]], {Infinity, d}, ExponentFunction -> (Null &)]], "-"];
(* rad -> mrad, to 0.001 mrad; "-" for a missing value. 2026-12-21: a string padded with zeros (backTraceFixed); it was
   a number *)
backTraceMrad[x_] := If[NumericQ[x], backTraceFixed[1000*x, 3], "-"];
(* a small number on one line, 3 digits: 5.2e-13 (ToString of a machine number in scientific notation takes two lines) *)
backTraceSci[x_] := If[NumericQ[x], ToString[ScientificForm[N[x], 3, NumberFormat -> (If[#3 === "", #1, #1 <> "e" <> #3] &)]], "-"];
(* a value of doEvalOpticsPerformance for a track, to 0.001, from an Association half -> value: "0.276" (non-split), or
   "H 0.31, L 0.28" (split; "-" for a missing value) *)
backTraceValues[v_] := Which[
  ! AssociationQ[v], "-",
  Keys[v] === {"M"}, backTraceFixed[v["M"], 3],   (* 2026-12-21: padded with zeros (backTraceFixed) *)
  True, StringRiffle[KeyValueMap[#1 <> " " <> backTraceFixed[#2, 3] &, v], ", "]];
(* photons by mirror: "72" (non-split), "L 45, H 20" (split) *)
backTraceByMirror[c_Association] := If[Keys[c] === {"M"}, ToString[c["M"]], StringRiffle[KeyValueMap[#1 <> " " <> ToString[#2] &, c], ", "]];

(* One line per track (one column of the printed table), angles and errors in mrad.
   2026-12-20: each error of the back-tracing next to its counterpart in doEvalOpticsPerformance, and the formulas of
   all of them here (owner's request).
   Per photon (qbtAnalyseOne, quarticBackTrace.wl): dTheta = thetaC back-traced - thetaC true. The true thetaC: the angle
   between the track and the first segment of the photon, from its true emission point E to its true point V on the
   primary mirror. The back-traces:
     dThetaExact   E true                                            hit D on the focal surface
     dThetaF       E at fracOfTrackPath: rEnt + fracOfTrackPath (rEnd - rEnt)     hit D
     dThetaPix     E true                                            the centre of the pixel of D (pitch backTracePixelSize)
     dThetaFPix    E at fracOfTrackPath                                            the centre of the pixel of D
   sd = StandardDeviation over the photons of the track (n - 1 in the denominator), missing values dropped.
   2026-12-21: the headings spelled out (owner's request: the short ones were hard to remember); "thetaC error" is dTheta.
   The columns, by heading:
     track number        the number of the track (the option "TrackNumbers" of backTracePrint)
     track thetaTrnsvrs, track thetaThrdDim (mrad)   the angles of the track
     photons back-traced, photons by primary mirror   (split optics: by primary mirror, H and L)
     true thetaC: mean   Mean of the true thetaC
     true thetaC: sd = chromatic spread   sd of the true thetaC (0 with one wavelength)
     check, true emission point and hit: max |thetaC error|
                         Max |dThetaExact|: a check of the geometry (rounding expected, about 1e-13 rad: 0. in mrad)
     emission-point error, fracOfTrackPath assumed: mean   Mean[dThetaF]: the bias of the assumed fracOfTrackPath
     emission-point error, fracOfTrackPath assumed: sd over the photons of the run
                         sd of dThetaF. The gun source emits numPhoAlongTrack photons per azimuth at fixed points of the
                         track (both ends and equal steps between them), not uniformly: with fracOfTrackPath = 0.5 the errors of one
                         azimuth are symmetric about 0, so this is larger than the error of a uniform emission: for one
                         azimuth Sqrt[3] = 1.73 times with 3 points, 1.25 times with 7; by track 1.2 to 1.6 with 7 points
                         (baselines of 2026-12-20). No counterpart in doEvalOpticsPerformance
     emission-point error, emission uniform along the useful path
                         qbtEmissionUniform. For each azimuth (the photons with the same true phiC and primary mirror),
                         the least-squares slope of dThetaF against fTrue, the true fraction of the track at emission:
                           s = Covariance[fTrue, dThetaF] / Variance[fTrue];
                         the error of a uniform emission is s (fTrue - fracOfTrackPath), uniform in fTrue over a range p: its sd is
                         p |s|/Sqrt[12]. p: the useful path of the track / its path in the gas (radiatorPathParts); 1 if the track
                         does not cross a flat mirror (2026-12-29; before, always 1). The mean of p |s|/Sqrt[12] over the azimuths with 2 or more emission points. It does
                         not depend on fracOfTrackPath. Split optics: by primary mirror, H and L
     focusing error of doEvalOpticsPerformance
                         the counterpart of the line above: meanFocusingErrorAngleRing of doEvalOpticsPerformance
                         (allResults column 20; split optics: its H and L rows). For each azimuth i:
                           focErrCoeff * p * (1000/fEff) * |rFirst - rLast| / Sqrt[12]
                         rFirst, rLast: the distance from the fitted ring centre (ringCenterFitUV) of the first and the
                         last hit of the azimuth on the focal surface (mm);
                         focErrCoeff = (numPhoAlongTrack - 1)/(nHits - 1): it scales the range up when hits are lost
                         (exact when the lost hits are at an end of the track);
                         p: as above, from the whole path in the gas to the useful one (2026-12-29);
                         fEff = ringRadiusFit / Tan[Median[thetaC sim]]: the effective focal length (mm, allResults
                         column 7), from the radius of the ring fitted on the focal surface;
                         the mean over the azimuths. The same range/Sqrt[12] as the line above, from the ring radius on
                         the focal surface through fEff instead of the thetaC back-traced
     pixel error, true emission point: sd   sd of dThetaPix
     pixel error by the formula of doEvalOpticsPerformance, same pitch
                         the counterpart of the line above: pitch * 1000/Sqrt[12]/fEff (pitch: backTracePixelSize, mm;
                         fEff as above): the sd of a position uniform within a pixel, pitch/Sqrt[12] (mm), turned into an
                         angle through fEff
     emission-point and pixel error, fracOfTrackPath assumed: sd over the photons of the run
                         sd of dThetaFPix: both errors (the emission part as in the "sd over the photons of the run"
                         above). No counterpart in doEvalOpticsPerformance
     split: other primary mirror, min |thetaC error|
                         split optics: Min over the photons of |dTheta| with the other primary mirror (E at fracOfTrackPath, hit D)
     split: photons closer with the other primary mirror
                         split optics: the photons for which that |dTheta| is smaller than |dThetaF| *)
backTraceTrackHeader = {"track number", "track thetaTrnsvrs (mrad)", "track thetaThrdDim (mrad)", "photons back-traced",
  "photons by primary mirror", "true thetaC: mean (mrad)", "true thetaC: sd = chromatic spread (mrad)",
  "check, true emission point and hit: max |thetaC error| (mrad)",
  "emission-point error, fracOfTrackPath assumed: mean (mrad)", "emission-point error, fracOfTrackPath assumed: sd over the photons of the run (mrad)",
  "emission-point error, emission uniform along the useful path (mrad)", "focusing error of doEvalOpticsPerformance (mrad)",
  "pixel error, true emission point: sd (mrad)", "pixel error by the formula of doEvalOpticsPerformance, same pitch (mrad)",
  "emission-point and pixel error, fracOfTrackPath assumed: sd over the photons of the run (mrad)",
  "split: other primary mirror, min |thetaC error| (mrad)", "split: photons closer with the other primary mirror"};
backTraceTrackRows[res_Association] := Map[Function[t, {
    t["track"], Round[1000*t["thetaTrnsvrs"]], Round[1000*t["thetaThrdDim"]], t["photons"], backTraceByMirror[t["byMirror"]],
    backTraceMrad[t["thetaCTrueMean"]], backTraceMrad[t["thetaCTrueSD"]], backTraceMrad[t["exactMaxAbs"]],
    backTraceMrad[t["emissionMean"]], backTraceMrad[t["emissionSD"]],
    (* emission uniform, then focusing error (doEval) *)
    Which[! TrueQ[res["configuration"]["split"]], backTraceMrad[t["emissionUniform"]],
      AssociationQ[t["emissionUniformByMirror"]], backTraceValues[KeyTake[t["emissionUniformByMirror"], {"H", "L"}] /. x_?NumericQ :> 1000 x],
      True, "-"],   (* 2026-12-20: "-" for a result saved before emissionUniformByMirror existed *)
    backTraceValues[If[AssociationQ[t["existing"]], First /@ t["existing"], t["existing"]]],
    (* pixel sd, then pixel error (doEval, same pitch) *)
    backTraceMrad[t["pixelSD"]],
    If[! NumericQ[res["pixelSize"]] || ! AssociationQ[t["existing"]], "-",
      backTraceValues[Map[If[NumericQ[#[[2]]], res["pixelSize"]*1000/Sqrt[12]/#[[2]], Missing[]] &, t["existing"]]]],
    backTraceMrad[t["totalSD"]],
    backTraceMrad[t["otherMinAbs"]], t["otherCloser"]}],
  Select[res["trackTable"], #["photons"] > 0 &]];

(* the lines of the run summary (also printed by backTracePrint) *)
backTraceSummaryLines[res_Association] := Module[{s = res["summary"], line, stat},
  (* 2026-12-21: labels padded to 66 characters (52 before fracOfTrackPath; StringPadRight cuts a longer label) *)
  line[label_, value_] := StringPadRight[label, 66] <> " " <> If[StringQ[value], value, ToString[value, InputForm]];
  (* None: the value is not shown *)
  stat[mean_, sd_, med_] := StringRiffle[{
      If[mean =!= None, "mean " <> ToString[backTraceMrad[mean]], Nothing], If[sd =!= None, "sd " <> ToString[backTraceMrad[sd]], Nothing],
      If[med =!= None, "median of the sd by track " <> ToString[backTraceMrad[med]], Nothing]}, ",  "] <> " mrad";
  Join[{
    line["optics", StringRiffle[ToString /@ res["optics"], " "]],
    (* 2026-12-21: numbers padded with zeros (backTraceFixed) *)
    line["assumed emission point: fracOfTrackPath", backTraceFixed[res["f"], 3]],
    line["pixel size (mm), window correction rounds", {res["pixelSize"], res["windowRounds"]}],
    (* 2026-12-21: the emission-point matrix *)
    line["emission-point matrix: true x assumed points", With[{em = Lookup[res, "emissionMatrix", Missing["NotComputed"]]},
      If[AssociationQ[em], ToString[em["nTrue"]] <> " x " <> ToString[Length[em["fAssumed"]]] <> " (n1 = " <> ToString[em["n1"]] <>
        "); assumed fracOfTrackPath " <> StringRiffle[backTraceFixed[#, 3] & /@ em["fAssumed"], " "], "not computed"]]],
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
    line["emission-point error (thetaC rec - true, fracOfTrackPath assumed)", stat[s["emissionMean"], s["emissionSD"], s["emissionSDTrackMedian"]]],
    line["  the same, emission uniform along the useful path", "median by track " <> ToString[backTraceMrad[s["emissionUniformTrackMedian"]]] <>
      " mrad (as the focusing error of doEvalOpticsPerformance)"],
    line["pixel error (true emission point, pixel centre)", stat[None, s["pixelSD"], s["pixelSDTrackMedian"]]],
    line["emission-point and pixel error", stat[None, s["totalSD"], s["totalSDTrackMedian"]]],
    line["chromatic spread of the true thetaC (by track)", stat[None, None, s["thetaCTrueSDTrackMedian"]]]},
   If[res["configuration"]["split"], {
    line["other primary mirror (fracOfTrackPath assumed): |thetaC - true|", "min " <> ToString[backTraceMrad[s["otherMinAbs"]]] <>
      ",  median " <> ToString[backTraceMrad[s["otherMedianAbs"]]] <> " mrad"],
    line["other primary mirror closer than the true one", ToString[s["otherCloser"]] <> " of " <> ToString[s["photons"]] <> " photons"]}, {}],
   {line["time (s)", backTraceFixed[res["seconds"], 1]], "",
    (* 2026-12-21: the explanation of the headings, as printed by backTracePrint *)
    "by track (each error next to its counterpart in doEvalOpticsPerformance; formulas in src/quarticBackTraceOptics.wl):",
    backTraceLegend,
    StringRiffle[backTraceTrackHeader, "\t"]},
   StringRiffle[If[StringQ[#], #, ToString[#, InputForm]] & /@ #, "\t"] & /@ backTraceTrackRows[res],
   (* 2026-12-21: the emission-point matrices, by track and primary mirror (RMS over the azimuths) *)
   With[{em = Lookup[res, "emissionMatrix", Missing["NotComputed"]]}, If[! AssociationQ[em], {},
     Join[{"", "emission-point matrix by track and primary mirror: RMS over the azimuths of the thetaC error (mrad); " <>
         "rows: true fracOfTrackPath (the emission points of the source), columns: assumed fracOfTrackPath (azimuth by azimuth: backTracePrint)"},
       Flatten[Map[Join[{backTraceMatrixTitle[#, "azimuths"]}, backTraceMatrixLines[#["fTrue"], #["fAssumed"], #["rms"]]] &, em["byTrack"]]]]]]]
];

(* 2026-12-21: the emission-point matrix (qbtEmissionMatrices, qbtEmissionMatrixRMS): rows the true fracOfTrackPath,
   columns the assumed fracOfTrackPath; values in mrad ("-": no photon). Printed as a table, written in the run
   summary as tab-separated lines. The title of one matrix: its track, primary mirror and azimuth (or azimuths) *)
(* 2026-12-21: numbers padded with zeros (backTraceFixed) *)
backTraceMatrixForm[fRows_List, fCols_List, m_List] := TableForm[Map[backTraceMrad, m, {2}],
  TableHeadings -> {("true fracOfTrackPath " <> backTraceFixed[#, 3]) & /@ fRows, backTraceFixed[#, 3] & /@ fCols}, TableAlignments -> Right];
backTraceMatrixLines[fRows_List, fCols_List, m_List] := Join[
  {StringRiffle[Prepend[backTraceFixed[#, 3] & /@ fCols, "true fracOfTrackPath \\ assumed fracOfTrackPath"], "\t"]},
  MapThread[StringRiffle[Prepend[backTraceMrad /@ #2, backTraceFixed[#1, 3]], "\t"] &, {fRows, m}]];
backTraceMatrixTitle[a_Association, what_String] := "track number " <> ToString[a["track"]] <> ", primary mirror " <> a["pri"] <>
  If[what === "azimuths", ", " <> ToString[a["azimuths"]] <> " azimuths",
    ", true phiC " <> backTraceFixed[a["phiCTrue"], 3] <> " rad, " <> ToString[a["photons"]] <> " photons"];

(* 2026-12-21: the emission-point matrix of one track and primary mirror, with a function g applied to each cell (the
   cell in mrad), and the sums of each row and of each column (owner's request).
     res     the results of backTraceOpticsRun (backTraceResults in optics.nb), with the matrix computed
             (backTraceEmissionMatrix = True)
     track   the track number, or (2026-12-23) a list of track numbers or All: see below; pri: the primary mirror, "M" (non-split) or "H", "L" (split); Automatic: the first
             primary mirror of the track with a matrix ("M" in the non-split optics)
     g       the function applied to each cell, for example #^2 & (squares), Abs, Identity
     phiC    All (default): the matrix of the RMS over the azimuths ("byTrack", "rms", as printed by backTracePrint
             after the track table); a number: the matrix of the azimuth with that true phiC (rad, as printed, to 0.001:
             "byAzimuth", "matrix")
   It prints the table of g of each cell, with a "sum" column (the sum of each row) and a "sum" row (the sum of each
   column; in the corner the total). An empty cell ("-": no photon) is left out of the sums; a row or a column with no
   photon has "-". It returns the numbers: <|"track", "pri", "phiC", "fTrue", "fAssumed", "cells", "rowSums",
   "columnSums", "total"|> (end the call with ; so that they are not shown). Examples:
     backTraceMatrixSums[backTraceResults, 1, "M", #^2 &];          the sums of the squares (mrad^2)
     Sqrt[backTraceMatrixSums[backTraceResults, 1, "M", #^2 &]["rowSums"]]   the sums in quadrature (mrad)
     backTraceMatrixSums[backTraceResults, 1, "M", Abs, -2.619];    one azimuth *)
backTraceMatrixSums[res_Association, track_Integer, pri : (_String | Automatic), g_, phiC_ : All] := Module[
  {em = Lookup[res, "emissionMatrix", Missing["NotComputed"]], candidates, m, x, sumOf, rowSums, colSums, total},
  If[! AssociationQ[em],
    Print["backTraceMatrixSums: these results have no emission-point matrix (backTraceEmissionMatrix = True computes it)"];
    Return[Missing["NotComputed"]]];
  candidates = If[phiC === All, em["byTrack"], Select[em["byAzimuth"], NumericQ[phiC] && Abs[#["phiCTrue"] - phiC] < 0.001 &]];
  m = SelectFirst[candidates, #["track"] == track && (pri === Automatic || #["pri"] == pri) &, Missing["NotFound"]];
  If[MissingQ[m],
    Print["backTraceMatrixSums: no matrix for track number ", track, If[pri === Automatic, "", ", primary mirror " <> pri],
      If[phiC === All, "", ", true phiC " <> ToString[phiC]], ". Tracks and primary mirrors with a matrix: ",
      StringRiffle[Map[ToString[#["track"]] <> " " <> #["pri"] &, em["byTrack"]], ", "]];
    Return[Missing["NotFound"]]];
  (* g of each cell, the cell in mrad; Missing for an empty cell *)
  x = Map[If[NumericQ[#], g[1000*#], Missing["NoPhoton"]] &, If[phiC === All, m["rms"], m["matrix"]], {2}];
  sumOf[v_List] := With[{n = Select[v, NumericQ]}, If[n === {}, Missing["NoPhoton"], Total[n]]];
  rowSums = sumOf /@ x;
  colSums = sumOf /@ Transpose[x];
  total = sumOf[Flatten[x]];
  Print[backTraceMatrixTitle[m, If[phiC === All, "azimuths", "azimuth"]], ": ", StringTrim[ToString[g, InputForm]],
    " of each cell (the cell in mrad), with the sum of each row and of each column"];
  Print[TableForm[
    Append[MapThread[Append, {Map[backTraceFixed[#, 3] &, x, {2}], backTraceFixed[#, 3] & /@ rowSums}],
      Append[backTraceFixed[#, 3] & /@ colSums, backTraceFixed[total, 3]]],
    TableHeadings -> {Append[("true fracOfTrackPath " <> backTraceFixed[#, 3]) & /@ m["fTrue"], "sum"],
      Append[backTraceFixed[#, 3] & /@ m["fAssumed"], "sum"]},
    TableAlignments -> Right]];
  <|"track" -> track, "pri" -> m["pri"], "phiC" -> If[phiC === All, All, m["phiCTrue"]], "fTrue" -> m["fTrue"],
    "fAssumed" -> m["fAssumed"], "cells" -> x, "rowSums" -> rowSums, "columnSums" -> colSums, "total" -> total|>];
(* 2026-12-23: a list of track numbers, or All (every track with a matrix), instead of one: one table for each track, and
   the list of the results of each (owner's request: with a list the call came back unevaluated). Example:
     backTraceMatrixSums[backTraceResults, {1, 3}, Automatic, #^2 &]; *)
backTraceMatrixSums[res_Association, tracks : (All | {___Integer}), pri : (_String | Automatic), g_, phiC_ : All] := Module[
  {em = Lookup[res, "emissionMatrix", Missing["NotComputed"]], numbers},
  numbers = Which[ListQ[tracks], tracks, AssociationQ[em], Union[#["track"] & /@ em["byTrack"]], True, {1}];
  Map[Function[number, backTraceMatrixSums[res, number, pri, g, phiC]], numbers]];

(* 2026-12-20: the azimuth and photon printout (owner's request), track by track; angles and errors as above.
   2026-12-21: the headings spelled out (owner's request); the names of the rows (dThetaF, ...) are those of the track
   table above. One line per azimuth (qbtAzimuthTable: the photons of the track with the same primary mirror and true
   phiC), by heading:
     primary mirror, true phiC (rad)   the primary mirror and the true azimuth of the photons around the track
     photons             the photons of the azimuth
     true fracOfTrackPath of each photon   fTrue of each photon (sorted)
     thetaC error, fracOfTrackPath assumed, of each photon   dThetaF of each photon, in the order of fTrue
     emission-point error, emission uniform along the useful path
                         p |s|/Sqrt[12], s = Covariance[fTrue, dThetaF] / Variance[fTrue] (least squares): the error of an
                         emission uniform along the useful path for this azimuth; its mean over the azimuths is the value of
                         the track table
     focusing error of doEvalOpticsPerformance, same azimuth
                         focusingErrorAngleRing of doEvalOpticsPerformance for the same azimuth:
                           focErrCoeff * p * (1000/fEff) * |rFirst - rLast| / Sqrt[12]
                         (as in the track table, before the mean over the azimuths). Its azimuths are the angles of the
                         images around the fitted ring centre: the azimuth taken is the one whose mean hit on the focal
                         surface (meanXY) is the closest to the mean hit of these photons ("uv" of the rows, with u and v
                         swapped, as doEvalOpticsPerformance takes them); "-" when it is farther than
                         backTraceMatchTolerance (mm)
     azimuth of doEvalOpticsPerformance (rad)   that azimuth
     distance of the mean hits, back-tracing to doEvalOpticsPerformance (mm)
                         0 to the rounding of meanXY (0.1 mm) when both take the same photons
     thetaC error, pixel centre, of each photon   dThetaPix, in the order of fTrue
     thetaC error, fracOfTrackPath assumed and pixel centre, of each photon   dThetaFPix, in the order of fTrue
     split: other primary mirror, min |thetaC error|   split optics: Min |dTheta| with the other primary mirror
     photons through the quartz window
   One line per photon, sorted by mirror, phiC and fTrue, by heading:
     primary mirror, true phiC (rad), true fracOfTrackPath   as above
     wavelength tag of the Optica ray (nm)
                         the WaveLength of the ray: the wavelength plus k nm for the k-th emission point of the track
                         (backTraceReadPhotons joins the segments of a photon by it)
     focal surface, hit u, v on the focal surface (mm)
                         the focal surface hit and the 2D coordinates of the hit on it: SurfaceCoordinates of Optica
                         (doEvalOpticsPerformance takes them swapped: v, u)
     through the quartz window
     roots of the quartic in [0, Theta]   1 expected
     true thetaC (mrad)
     check, true emission point and hit: thetaC error (rad)   dThetaExact: rounding expected
     thetaC error, fracOfTrackPath assumed / pixel centre / fracOfTrackPath assumed and pixel centre   dThetaF, dThetaPix, dThetaFPix
     split: thetaC error with the other primary mirror   dTheta with the other primary mirror (E at fracOfTrackPath, hit D) *)
backTraceMatchTolerance = 1.;   (* mm *)
(* a list of values in mrad on one line: "-0.207  0.  0.206" ("-" for a missing value) *)
backTraceList[x_List] := StringRiffle[ToString[backTraceMrad[#]] & /@ x, "  "];
(* 2026-12-21: what "thetaC error" and fracOfTrackPath mean, printed above the tables and written in the run summary *)
backTraceLegend = "  thetaC error = thetaC back-traced - thetaC true; fracOfTrackPath = the fraction of the track path at the emission point " <>
  "(0 at the track entrance, 1 on the primary mirror); split optics: H and L";
(* 2026-12-21: a heading cut into lines of at most w characters (at spaces), for the narrow columns of the printed tables *)
backTraceWrapHeading[s_String, w_Integer] := StringRiffle[Map[StringRiffle[#, " "] &,
    Fold[If[#1 =!= {} && StringLength[StringRiffle[Append[Last[#1], #2], " "]] <= w,
        Append[Most[#1], Append[Last[#1], #2]], Append[#1, {#2}]] &, {}, StringSplit[s]]], "\n"];
backTraceAzimuthHeader = {"primary mirror", "true phiC (rad)", "photons", "true fracOfTrackPath of each photon",
  "thetaC error, fracOfTrackPath assumed, of each photon (mrad)", "emission-point error, emission uniform along the useful path (mrad)",
  "focusing error of doEvalOpticsPerformance, same azimuth (mrad)", "azimuth of doEvalOpticsPerformance (rad)",
  "distance of the mean hits, back-tracing to doEvalOpticsPerformance (mm)", "thetaC error, pixel centre, of each photon (mrad)",
  "thetaC error, fracOfTrackPath assumed and pixel centre, of each photon (mrad)", "split: other primary mirror, min |thetaC error| (mrad)",
  "photons through the quartz window"};
backTraceAzimuthRows[res_Association, i_Integer] := Module[{ex},
  ex = If[ListQ[res["existingAzimuths"]] && Length[res["existingAzimuths"]] >= i, res["existingAzimuths"][[i]], Missing["NotStored"]];
  Map[Function[a, Module[{half = If[TrueQ[res["configuration"]["split"]], a["pri"], "M"], cand, best, dist},
      cand = If[AssociationQ[ex] && ListQ[Lookup[ex, half, Missing[]]], Select[ex[half], VectorQ[#[[3]], NumericQ] &], {}];
      (* 2026-12-20: doEvalOpticsPerformance swaps u and v of the 2D hits (swapTheXYCoords of src/optics.wl, applied to
         allPhotonHitsOnTheFS2D in optics.nb): its meanXY is compared with the mean hit swapped, Reverse[uvMean]. On
         LHCb22Upg1 and LHCb35Upg2Split RICH1 every azimuth matches to 0.07 mm (meanXY is rounded to 0.1 mm). *)
      best = If[cand === {} || ! VectorQ[a["uvMean"], NumericQ], Missing["NoMatch"], First[MinimalBy[cand, Norm[#[[3]] - Reverse[a["uvMean"]]] &]]];
      dist = If[MissingQ[best], Missing["NoMatch"], Norm[best[[3]] - Reverse[a["uvMean"]]]];
      (* 2026-12-21: numbers padded with zeros (backTraceFixed) *)
      {a["pri"], backTraceFixed[a["phiCTrue"], 3], a["photons"], StringRiffle[backTraceFixed[#, 3] & /@ a["fTrue"], "  "],
        backTraceList[a["dThetaF"]], backTraceMrad[a["emissionUniform"]],
        If[NumericQ[dist] && dist < backTraceMatchTolerance && NumericQ[best[[2]]], backTraceFixed[best[[2]], 3], "-"],
        If[MissingQ[best], "-", backTraceFixed[best[[1]], 3]], backTraceFixed[dist, 2],
        backTraceList[a["dThetaPix"]], backTraceList[a["dThetaFPix"]], backTraceMrad[a["otherMinAbs"]], a["window"]}]],
    qbtAzimuthTable[Select[res["rows"], #["track"] == i &]]]];
backTracePhotonHeader = {"primary mirror", "true phiC (rad)", "true fracOfTrackPath", "wavelength tag of the Optica ray (nm)",
  "focal surface", "hit u, v on the focal surface (mm)", "through the quartz window", "roots of the quartic in [0, Theta]",
  "true thetaC (mrad)", "check, true emission point and hit: thetaC error (rad)", "thetaC error, fracOfTrackPath assumed (mrad)",
  "thetaC error, pixel centre (mrad)", "thetaC error, fracOfTrackPath assumed and pixel centre (mrad)",
  "split: thetaC error with the other primary mirror (mrad)"};
(* 2026-12-21: numbers padded with zeros (backTraceFixed) *)
backTracePhotonRows[res_Association, i_Integer] := Map[Function[r, {
    r["pri"], backTraceFixed[r["phiCTrue"], 3], backTraceFixed[r["fTrue"], 3],
    If[NumericQ[r["wavelength"]], Round[1000*r["wavelength"]], "-"], r["fs"],
    If[VectorQ[r["uv"], NumericQ], StringRiffle[backTraceFixed[#, 2] & /@ r["uv"], ", "], "-"],
    If[TrueQ[r["window"]], "yes", "no"], r["roots"],
    backTraceMrad[r["thetaCTrue"]], backTraceSci[r["dThetaExact"]],
    backTraceMrad[r["dThetaF"]], backTraceMrad[r["dThetaPix"]], backTraceMrad[r["dThetaFPix"]],
    If[AssociationQ[r["dThetaOther"]] && r["dThetaOther"] =!= <||>,
      StringRiffle[KeyValueMap[#1 <> " " <> ToString[backTraceMrad[#2]] &, r["dThetaOther"]], ", "], "-"]}],
  SortBy[Select[res["rows"], #["track"] == i &], {#["pri"], Round[#["phiCTrue"], 10^-6], #["fTrue"]} &]];   (* phiC of one azimuth: equal to rounding *)

(* 2026-12-20: the track table is printed transposed (owner's request): one row per quantity, one column per track;
   the run summary file keeps one line per track (tab-separated).
   2026-12-21: the options renamed (owner's request: explicit names; they were "Level" and "Tracks"):
     "Tables" -> "Tracks" (default: the summary and the track table), "TracksAndAzimuths" (also, for each track, one
               line per azimuth), "TracksAzimuthsAndPhotons" (also one line per photon). One line per photon is long
               for a big run: 571 photons in LHCb22Upg1 RICH2 with the gun source of 2026-12-20;
     "TrackNumbers" -> All, or a list of the numbers of the tracks (row "track number"): the tracks of all the
               tables, the track table included (before 2026-12-21 it showed every track).
   2026-12-21: when the run computed the emission-point matrix (backTraceOpticsRun with n1), "Tracks" prints after the
   track table its RMS over the azimuths, track by track, and "TracksAndAzimuths" also the matrix of each azimuth.
   An option name that is not one of these two prints a warning (before, a misspelled name was silently ignored). *)
backTracePrintTablesValues = {"Tracks", "TracksAndAzimuths", "TracksAzimuthsAndPhotons"};
Options[backTracePrint] = {"Tables" -> "Tracks", "TrackNumbers" -> All};
backTracePrint[res_, opts : OptionsPattern[]] := Module[{given, tables, numbers, unknown, lines, rows, runNumbers, sel, em},
  If[! AssociationQ[res], Print[" QUARTIC BACK-TRACING: no results (", res, ")"]; Return[Null]];
  (* the options by name (a string or a symbol: "Tables" or Tables), the given ones over the defaults; not OptionValue,
     which adds its own message (OptionValue::nodef) for an unknown name *)
  given = Join[Association[(ToString[First[#]] -> Last[#]) & /@ Options[backTracePrint]],
    Association[(ToString[First[#]] -> Last[#]) & /@ Flatten[{opts}]]];
  tables = given["Tables"]; numbers = given["TrackNumbers"];
  unknown = Select[Keys[Flatten[{opts}]], ! MemberQ[{"Tables", "TrackNumbers"}, ToString[#]] &];
  If[unknown =!= {},
    Print[" backTracePrint: unknown option ", StringRiffle[ToString[#, InputForm] & /@ unknown, ", "], ", left out. The options: ",
      "\"Tables\" -> ", StringRiffle[ToString[#, InputForm] & /@ backTracePrintTablesValues, " or "],
      "; \"TrackNumbers\" -> All or a list of track numbers"]];
  If[! MemberQ[backTracePrintTablesValues, tables],
    Print[" backTracePrint: \"Tables\" is ", StringRiffle[ToString[#, InputForm] & /@ backTracePrintTablesValues, ", "],
      ", not ", ToString[tables, InputForm], ": \"Tracks\" taken"]; tables = "Tracks"];
  (* the numbers of the tracks with photons in this run, and those asked for *)
  runNumbers = #["track"] & /@ Select[res["trackTable"], #["photons"] > 0 &];
  sel = Which[numbers === All, runNumbers,
    VectorQ[Flatten[{numbers}], IntegerQ], Select[runNumbers, MemberQ[Flatten[{numbers}], #] &],
    True, Print[" backTracePrint: \"TrackNumbers\" is All or a list of track numbers, not ", ToString[numbers, InputForm],
      ": all taken"]; runNumbers];
  If[numbers =!= All && VectorQ[Flatten[{numbers}], IntegerQ] && Complement[Flatten[{numbers}], runNumbers] =!= {},
    Print[" backTracePrint: no track with photons numbered ", Complement[Flatten[{numbers}], runNumbers],
      "; the tracks with photons of this run: ", runNumbers]];
  lines = backTraceSummaryLines[res];
  Print[Column[Take[lines, LengthWhile[lines, # =!= "" &]]]];
  rows = Select[backTraceTrackRows[res], MemberQ[sel, First[#]] &];
  If[rows === {}, Print[" QUARTIC BACK-TRACING: no track with photons", If[numbers === All, "", " among those asked for"]]; Return[Null]];
  Print[" by track", If[numbers === All, "", " (tracks " <> ToString[sel] <> " of " <> ToString[runNumbers] <> ")"],
    ": each error next to its counterpart in doEvalOpticsPerformance (formulas in src/quarticBackTraceOptics.wl)"];
  Print[backTraceLegend];
  (* 2026-12-21: the row headings on one line each, the first column as wide as the longest (owner's request; they were
     wrapped at 48 characters). The wrap stays for the narrow columns of the azimuth and photon tables *)
  Print[TableForm[Transpose[rows], TableHeadings -> {backTraceTrackHeader, None}, TableAlignments -> Right]];
  (* 2026-12-21: the emission-point matrices of the tracks, RMS over the azimuths (by primary mirror) *)
  em = Lookup[res, "emissionMatrix", Missing["NotComputed"]];
  If[AssociationQ[em],
    Print[" emission-point matrix by track: RMS over the azimuths of the thetaC error (mrad); rows: true fracOfTrackPath (the emission ",
      "points of the source), columns: assumed fracOfTrackPath (", Length[em["fAssumed"]], " points from the first to the last true fracOfTrackPath)"];
    Scan[(Print[" ", backTraceMatrixTitle[#, "azimuths"]]; Print[backTraceMatrixForm[#["fTrue"], #["fAssumed"], #["rms"]]]) &,
      Select[em["byTrack"], MemberQ[sel, #["track"]] &]]];
  If[tables === "Tracks",
    Print[" tables by azimuth and by photon", If[AssociationQ[em], " (and the emission-point matrix of each azimuth)", ""],
      ": backTracePrint[backTraceResults, \"Tables\" -> \"TracksAndAzimuths\" or ",
      "\"TracksAzimuthsAndPhotons\", \"TrackNumbers\" -> {1, 3}]"];
    Return[Null]];
  Print[" by azimuth", If[tables === "TracksAzimuthsAndPhotons", " and by photon", ""], ", track by track"];
  Scan[Function[t,
      Print["---- track number ", t["track"], ": thetaTrnsvrs ", Round[1000*t["thetaTrnsvrs"]], ", thetaThrdDim ", Round[1000*t["thetaThrdDim"]], " mrad; ",
        t["photons"], " photons (", backTraceByMirror[t["byMirror"]], ")"];
      Print[TableForm[backTraceAzimuthRows[res, t["track"]], TableHeadings -> {None, backTraceWrapHeading[#, 16] & /@ backTraceAzimuthHeader},
        TableAlignments -> Right]];
      (* 2026-12-21: the emission-point matrix of each azimuth of the track *)
      If[AssociationQ[em],
        Print[" emission-point matrix by azimuth: thetaC error (mrad) of the photon emitted at the true fracOfTrackPath (rows), ",
          "back-traced from the assumed fracOfTrackPath (columns)"];
        Scan[(Print[" ", backTraceMatrixTitle[#, "azimuth"]]; Print[backTraceMatrixForm[#["fTrue"], #["fAssumed"], #["matrix"]]]) &,
          Select[em["byAzimuth"], #["track"] == t["track"] &]]];
      If[tables === "TracksAzimuthsAndPhotons",
        Print[TableForm[backTracePhotonRows[res, t["track"]], TableHeadings -> {None, backTraceWrapHeading[#, 16] & /@ backTracePhotonHeader},
          TableAlignments -> Right]]]],
    Select[res["trackTable"], MemberQ[sel, #["track"]] &]];
  Null];
