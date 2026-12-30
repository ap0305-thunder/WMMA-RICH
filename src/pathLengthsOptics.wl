(* ::Package:: *)
(* pathLengthsOptics.wl -- two lengths of an optics.nb run (owner's request). Created 2026-12-29.

   1. radiatorPathRun: for each track, the length of its path where the emitted photons can be detected. The path ends on
      the spherical primary mirror. It starts where the track crosses the flat mirror (FTDR and split optics: the photons
      emitted before the flat meet its back), or at the entrance in the gas if the track does not cross a flat mirror
      (LHCb22Upg1, where the flat is outside the acceptance). There is no list of optics here: each track is traced with
      Optica against each flat mirror alone, so the edges of the mirrors are taken into account. In the FTDR and split
      optics a track that passes beside the flat therefore counts from the entrance (column "starts at" of the table).
      It replaces the old cell "gas radiator path length - old AP" of optics.nb.
      It looks at the track only: near the edge of the flat, some photons of a track that crosses it can pass beside it,
      and some photons of a track that passes beside it can meet its back.
      2026-12-29 (owner): this is also the length of the emission-point errors (radiatorPathParts, radiatorPathTracks).
   2. timingPathRun: for each photon that reaches a focal surface, in mm: the path of the particle from the origin to the
      emission point, the path of the photon from there to the focal surface, and their sum. The particle is taken at the
      speed of light. These are geometric lengths: the refractive index (gas, quartz window) is not in them.
      sum / c is the arrival time without the index. The table has one row per track and focal surface: in the split optics the
   photons of one track can go to both, and the two paths differ by several hundred mm.

   2026-12-30: the axes and the angles of a track, thetaTrnsvrs (tilt plane) and thetaThrdDim (across it), are explained at the top of
   optics.wl.

   Runs in Global`, as optics.wl; read after quarticBackTraceOptics.wl, whose functions read the run (backTraceTracks,
   backTraceConfiguration, backTraceRead). The globals of the run are only read. Written directly as .wl (no native copy). *)

ClearAll[radiatorPathFlats, radiatorPathCrossing, radiatorPathRun, radiatorPathParts, radiatorPathPartOf, radiatorPathTracks, radiatorPathPrint, timingPathChains, timingPathRun,
  timingPathTrackRows, timingPathDifferences, timingPathPrint, pathLengthsTracksQ];

(* the lists of tracks are there (gun and chr sources of the LHCb optics) *)
pathLengthsTracksQ[] := detectorFamily === "LHCb" && ListQ[trackAngles] && ListQ[allREnd] && trackAngles =!= {} &&
  Length[trackAngles] == Length[allREnd];

(*=========================================================================*)
(* 1. THE PATH OF THE TRACKS IN THE RADIATOR *)
(*=========================================================================*)
(* the flat mirrors of this optics: {name, Optica component} (the tertiary mirror is not used by any optics now) *)
radiatorPathFlats[] := If[whichOptics == "LHCb35Upg2Split",
  {{"flat mirror L", secMirrorL}, {"flat mirror H", secMirrorH}},
  {{"flat mirror", secMirror}}];

(* the point where a straight track from the origin crosses one flat mirror; Missing if it passes beside it.
   Only the flat and the box are traced: the first segment ends on component 1 if the track meets the flat *)
radiatorPathCrossing[flat_, trackDir_] := Module[{traced, segments},
  traced = PropagateSystem[{Move[SingleRay[], {0., 0., 0.}, trackDir], flat, myBoundary}, SequentialTrace -> True];
  segments = ReadRays[traced, {RayEnd, ComponentNumber}];
  If[ListQ[segments] && segments =!= {} && Round[segments[[1, 2]]] == 1, N[segments[[1, 1]]], Missing["NotCrossed"]]
];

(* zEntrance: z of the entrance in the gas (mm), set in optics.nb: radiatorPathEntranceZ = zFrstEmission = zBoxMin, where
   the photons of the source start too (985 in RICH1, 9450 in RICH2). One association per track *)
radiatorPathRun[zEntrance_?NumericQ] := Module[{flats},
  If[! pathLengthsTracksQ[],
    Print[" RADIATOR PATH LENGTH: LHCb optics with the gun or chr source only: skipped"]; Return[Missing["NoTracks"], Module]];
  flats = radiatorPathFlats[];
  Map[Function[track, Module[{entrance, starts, start},
      entrance = zEntrance*{1., Tan[track["thetaTrnsvrs"]], Tan[track["thetaThrdDim"]]};
      (* the possible starts: the entrance, and the crossings before the primary mirror. The last one along the track counts *)
      starts = Prepend[Map[{#[[1]], radiatorPathCrossing[#[[2]], track["trackDir"]]} &, flats], {"gas entrance", entrance}];
      starts = Select[starts, ListQ[#[[2]]] && Norm[#[[2]]] < Norm[track["rEnd"]] &];
      If[starts === {}, starts = {{"gas entrance", entrance}}];
      start = Last[SortBy[starts, Norm[#[[2]]] &]];
      <|"thetaTrnsvrs" -> track["thetaTrnsvrs"], "thetaThrdDim" -> track["thetaThrdDim"], "startsAt" -> start[[1]], "start" -> start[[2]], "end" -> track["rEnd"],
        "length" -> Norm[track["rEnd"] - start[[2]]], "fromEntrance" -> Norm[track["rEnd"] - entrance]|>]],
    backTraceTracks[]]
];

(* 2026-12-29 (owner): the emission-point (focusing) errors are for the emission along the useful path only: the light emitted before a
   flat mirror is lost. Before, the errors of the FTDR and split optics were scaled to the whole path in the gas: too large.
   The part of the gas path of each track that is useful: useful path / path from the gas entrance; it is exactly 1 for a track that
   does not cross a flat mirror. An Association {thetaTrnsvrs, thetaThrdDim} (mrad, rounded as in the SourceID of the track) -> part;
   empty if there are no tracks. Used by doEvalOpticsPerformance (optics.nb), the back-tracing and the paraxial matrix *)
radiatorPathParts[] := If[! pathLengthsTracksQ[], <||>,
  Association[Map[Round[1000*{#["thetaTrnsvrs"], #["thetaThrdDim"]}] -> #["length"]/#["fromEntrance"] &, radiatorPathRun[zFrstEmission]]]];
(* the useful part of one track, angles in mrad; 1 for a track that is not in the list (for example the beam line) *)
radiatorPathPartOf[parts_Association, thetaTrnsvrs_, thetaThrdDim_] := Lookup[parts, Key[Round[{thetaTrnsvrs, thetaThrdDim}]], 1.];
(* the tracks of the run (backTraceTracks), each with its "usefulPart" *)
radiatorPathTracks[] := With[{parts = radiatorPathParts[]},
  Map[Append[#, "usefulPart" -> radiatorPathPartOf[parts, 1000*#["thetaTrnsvrs"], 1000*#["thetaThrdDim"]]] &, backTraceTracks[]]];

radiatorPathPrint[results_List] := Module[{lengths = results[[All, "length"]]},
  Print[Grid[Prepend[
      MapIndexed[{#2[[1]], NumberForm[1000.*#1["thetaTrnsvrs"], {6, 1}], NumberForm[1000.*#1["thetaThrdDim"], {6, 1}], #1["startsAt"],
        NumberForm[#1["start"][[1]], {8, 1}], NumberForm[#1["end"][[1]], {8, 1}], NumberForm[#1["length"], {8, 1}],
        NumberForm[#1["fromEntrance"], {8, 1}]} &, results],
      {"track", "thetaTrnsvrs\n(mrad)", "thetaThrdDim\n(mrad)", "starts at", "z start\n(mm)", "z end\n(mm)", "useful path\n(mm)",
        "from the gas\nentrance (mm)"}], Frame -> All, Alignment -> Right]];
  Print[" useful radiator path (mm):   mean ", Round[Mean[lengths], 0.1], "   shortest ", Round[Min[lengths], 0.1],
    "   longest ", Round[Max[lengths], 0.1], "   tracks that cross a flat mirror: ",
    Count[results[[All, "startsAt"]], s_ /; s =!= "gas entrance"], " of ", Length[results]];
];
radiatorPathPrint[_Missing] := Null;

(*=========================================================================*)
(* 2. PARTICLE + PHOTON PATH, FOR THE TIMING *)
(*=========================================================================*)
(* The path of each photon from its segments. rows: {start point, end point, intersection number, component number, key...},
   one per segment; the key is {SourceID, RaySourceNumber, WaveLength}, as in quarticBackTraceOptics.wl. fsComponents: the
   component numbers of the focal surfaces. Gives {photons, number not used}: one {key, first point, last point, length, component
   number of the focal surface} for each photon whose last segment ends on a focal surface. A photon is not used if its segments are not one after the other
   (two photons with the same key). No Optica here: tested alone in tests/PathLengthTests.wlt *)
timingPathChains[rows_List, fsComponents_List] := Module[{chains, joinedQ, good},
  chains = Map[SortBy[#, #[[3]] &] &, GroupBy[rows, Drop[#, 4] &]];
  chains = Select[chains, MemberQ[fsComponents, Round[Last[#][[4]]]] &];
  (* each segment starts where the one before ends, within 0.001 mm *)
  joinedQ[chain_] := AllTrue[Partition[chain, 2, 1], Norm[#[[2, 1]] - #[[1, 2]]] < 0.001 &];
  good = Select[chains, joinedQ];
  {KeyValueMap[{#1, #2[[1, 1]], #2[[-1, 2]], Total[Map[Norm[#[[2]] - #[[1]]] &, #2]], Round[#2[[-1, 4]]]} &, good], Length[chains] - Length[good]}
];

(* one association per photon: its track, the fraction of the track path at its emission point (0 at z = zFrstEmission, 1 on
   the primary mirror), its azimuth number in the cone, the focal surface it reaches ("M" non-split optics, "L" or "H" split
   optics) and the three lengths (mm) *)
timingPathRun[system_] := Module[{tracks, dirs, screens, rows, photons, notUsed, trackOf, results},
  If[! pathLengthsTracksQ[],
    Print[" PARTICLE + PHOTON PATH: LHCb optics with the gun or chr source only: skipped"]; Return[Missing["NoTracks"], Module]];
  tracks = backTraceTracks[];
  dirs = tracks[[All, "trackDir"]];
  (* component number of each focal surface -> its name *)
  screens = Association[KeyValueMap[backTraceComponent[#2["fs"]] -> #1 &, backTraceConfiguration[]["halves"]]];
  rows = ReadRays[system, {RayStart, RayEnd, IntersectionNumber, ComponentNumber, SourceID, RaySourceNumber, WaveLength}];
  rows = Select[rows, ListQ[#] && Length[#] == 7 && VectorQ[#[[1]], NumericQ] && VectorQ[#[[2]], NumericQ] &];
  {photons, notUsed} = timingPathChains[rows, Keys[screens]];
  (* the track of a photon: its emission point is on the track line, which starts at the origin *)
  trackOf[point_] := Module[{distances = Map[Norm[Normalize[point] - #] &, dirs]},
    If[Min[distances] < 1.*^-6, First[Ordering[distances, 1]], 0]];
  results = Map[Function[p, Module[{i = trackOf[p[[2]]], track},
      If[i == 0, Nothing,
        track = tracks[[i]];
        <|"track" -> i, "screen" -> screens[p[[5]]], "fracOfTrackPath" -> Norm[p[[2]] - track["rEnt"]]/Norm[track["rEnd"] - track["rEnt"]],
          "azimuthNumber" -> p[[1, 2]], "emission" -> p[[2]], "hit" -> p[[3]],
          "particlePath" -> Norm[p[[2]]], "photonPath" -> p[[4]], "totalPath" -> Norm[p[[2]]] + p[[4]]|>]]], photons];
  If[results === {}, Print[" PARTICLE + PHOTON PATH: no photon on a focal surface: skipped"]; Return[Missing["NoPhotons"], Module]];
  If[notUsed > 0 || Length[results] < Length[photons],
    Print[" PARTICLE + PHOTON PATH: photons not used: ", notUsed, " (segments not joined), ", Length[photons] - Length[results], " (not on a track)"]];
  results
];

(* one row per track and focal surface: {track, focal surface, photons, mean particle path, mean photon path, mean, RMS, shortest and
   longest sum} (mm) *)
timingPathTrackRows[results_List] := Map[Function[group, With[{total = group[[All, "totalPath"]]},
    {group[[1, "track"]], group[[1, "screen"]], Length[group], Mean[group[[All, "particlePath"]]], Mean[group[[All, "photonPath"]]],
      Mean[total], If[Length[total] > 1, StandardDeviation[total], 0.], Min[total], Max[total]}]],
  SortBy[GatherBy[results, {#["track"], #["screen"]} &], {#[[1, "track"]], #[[1, "screen"]]} &]];

(* for the plots: the sum of each photon minus the mean sum of its track and focal surface (mm). One list for each of them, in the
   order of timingPathTrackRows, of {fraction of the track path, difference} *)
timingPathDifferences[results_List] := Map[Function[group, With[{mean = Mean[group[[All, "totalPath"]]]},
    Map[{#["fracOfTrackPath"], #["totalPath"] - mean} &, group]]],
  SortBy[GatherBy[results, {#["track"], #["screen"]} &], {#[[1, "track"]], #[[1, "screen"]]} &]];

timingPathPrint[results_List] := Module[{tracks = backTraceTracks[], rows = timingPathTrackRows[results]},
  Print[" particle from the origin at the speed of light, then the photon to the focal surface: geometric lengths (mm), without the refractive index"];
  Print[Grid[Prepend[
      Map[Join[{#[[1]], NumberForm[1000.*tracks[[#[[1]], "thetaTrnsvrs"]], {6, 1}], NumberForm[1000.*tracks[[#[[1]], "thetaThrdDim"]], {6, 1}], #[[2]], #[[3]]},
        Map[NumberForm[#, {8, 1}] &, #[[4 ;; 6]]], {NumberForm[#[[7]], {6, 2}]}, Map[NumberForm[#, {8, 1}] &, #[[8 ;; 9]]],
        {NumberForm[#[[9]] - #[[8]], {6, 2}]}] &, rows],
      {"track", "thetaTrnsvrs\n(mrad)", "thetaThrdDim\n(mrad)", "focal\nsurface", "photons", "particle\nmean", "photon\nmean", "sum\nmean", "sum\nRMS",
        "sum\nshortest", "sum\nlongest", "longest -\nshortest"}], Frame -> All, Alignment -> Right]];
];
timingPathPrint[_Missing] := Null;
