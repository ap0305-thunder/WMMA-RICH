(* ::Package:: *)
(* thetaPhiFromHit.wl -- from a hit back to the Cherenkov angles, the easy way (owner's request). Created 2026-12-30.

   THE QUESTION     A photon of a fast track made a hit on the photodetector plane. At which angles was it emitted?

        thetaPhiFromHit[hit, fracOfTrackPath, {thetaTrnsvrs, thetaThrdDim}]          gives {thetaC, phiC}

   WHAT YOU GIVE    hit                the hit, in mm: {u, v} on the photodetector plane, or {z, y, x} in space (see below);
                                       or a list of hits: then the result is a list too
                    fracOfTrackPath    where you assume that the photon was emitted: 0 where the track enters the gas,
                                       0.5 in the middle, 1 on the primary mirror
                    the track          its two angles in rad: thetaTrnsvrs in the tilt plane of the mirrors, thetaThrdDim across it.
                                       The track is a straight line from the origin (high momentum)
   WHAT YOU GET     thetaC             the Cherenkov angle, in rad
                    phiC               the azimuth of the photon around the track, in rad, as in the source of optics.nb:
                                       0 towards smaller thetaTrnsvrs, Pi/2 towards larger thetaThrdDim
                    Missing["..."]     if there is no answer; a printed line says why

   BEFORE           run optics.nb up to the section MATRICES FROM THE RAYS OF THE RUN, with the gun type manyTracks. The function uses
                    the optics loaded there and the matrices fitted there (raysFit).

   OPTIONS (the first value is the default)
     "Method"       "SecondOrder"      paraxial matrices with the second-order terms: fast
                    "FirstOrder"       the matrix B only: simpler, less precise
                    "Exact"            the quartic back-tracing: possible if the primary is the only curved mirror
     "Matrices"     "Fit"              the matrices fitted over the tracks of the run: any track inside the angles of the fit
                    "Track"            the matrices of this track alone: Optica traces 60 photons around it (no fit needed; about 5 s)
     "Mirror"       Automatic          the primary mirror of the photon. "M" if there is only one. In the split optics, the one of the
                                       plane where the hit is: this needs the hit in space
                    "L", "H"           split optics: you say it. Needed for a hit {u, v}, because each half has its own plane
     "Compiled"     True               only for "Method" -> "Exact" (2027-01-02): the compiled quartic back-tracing
                    False              the previous code, slower; the same result to rounding

   HOW PRECISE      the largest difference of thetaC from "Exact", for the photons of the six LHCb optics (2026-12-30):
                    default                    0.05 mrad (0.07 for a track outside the angles of the fit: a printed line says it)
                    "Matrices" -> "Track"      0.004 mrad
                    "FirstOrder"               0.1 to 0.33 mrad

   THE TWO WAYS TO GIVE A HIT
     {u, v}         on the plane, from its centre: u in the tilt plane, v across it; the same order as the two angles of the track.
                    These are the SurfaceCoordinates of Optica. allPhotonHitsOnTheFS2D of optics.nb has them in the other order: Reverse it
     {z, y, x}      in space, in the frame of Optica: along the beam, in the tilt plane, across it (table at the top of optics.wl)

   EXAMPLES
     thetaPhiFromHit[{120., -45.}, 0.5, {0.12, 0.10}]
     thetaPhiFromHit[{120., -45.}, 0.5, {0.12, 0.10}, "Method" -> "Exact"]
     thetaPhiFromHit[{120., -45.}, 0.5, {0.12, 0.10}, "Matrices" -> "Track"]
     thetaPhiFromHit[{120., -45.}, 0.5, {0.12, 0.10}, "Mirror" -> "H"]                 split optics
     {1000, 1/Degree}*thetaPhiFromHit[{120., -45.}, 0.5, {0.12, 0.10}]                thetaC in mrad, phiC in degrees

   HOW IT WORKS     docs/optics/optics.pdf: section 9 the matrices, section 8 the quartic. Nothing new is calculated here: the work is
                    done by paraxialMatrixOptics.wl and quarticBackTrace.wl. This file only prepares their input.
   Runs in Global`, read after those files. The variables of the run are only read. Written directly as .wl (no native copy). *)

ClearAll[thetaPhiFromHit, thetaPhiWrongInput, thetaPhiMirrors, thetaPhiScreen, thetaPhiDistance, thetaPhiMirrorOfHit, thetaPhiPoint,
  thetaPhiMatricesOfFit, thetaPhiMatricesOfTrack, thetaPhiTrack, thetaPhiExactSetup, thetaPhiExact, thetaPhiReasons, thetaPhiExplain];

thetaPhiFromHit::usage = "thetaPhiFromHit[hit, fracOfTrackPath, {thetaTrnsvrs, thetaThrdDim}] gives the Cherenkov angles {thetaC, phiC} (rad) of the photon that made the hit, emitted at fracOfTrackPath (0 gas entrance, 1 primary mirror) by a fast track with these angles (rad).
hit: {u, v} on the photodetector plane or {z, y, x} in space (mm), or a list of hits.
Options: \"Method\" -> \"SecondOrder\" (default), \"FirstOrder\", \"Exact\"; \"Matrices\" -> \"Fit\" (default), \"Track\"; \"Mirror\" -> Automatic (default), \"L\", \"H\"; \"Compiled\" -> True (default), False (only for \"Exact\").
Explanations and examples: top of src/thetaPhiFromHit.wl.";

Options[thetaPhiFromHit] = {"Method" -> "SecondOrder", "Matrices" -> "Fit", "Mirror" -> Automatic, "Compiled" -> True};

(* ==================================================================================================================
   THE FUNCTION
   ================================================================================================================== *)
thetaPhiFromHit[hit_, fracOfTrackPath_, track_List, OptionsPattern[]] := Module[
  {method = OptionValue["Method"], from = OptionValue["Matrices"], mirror = OptionValue["Mirror"], wrong, oneHit, hits, mirrors, points,
   prepare, prepared, angles, results},

  (* STEP 1. Is the input right? If not, say what is wrong and stop *)
  wrong = thetaPhiWrongInput[fracOfTrackPath, track, method, from, mirror];
  If[wrong =!= "", Print[" thetaPhiFromHit: ", wrong]; Return[Missing["WrongInput"]]];

  (* STEP 2. One hit is treated as a list with one hit *)
  oneHit = ! (hit === {} || MatchQ[hit, {(_List | _Missing) ..}]);
  hits = If[oneHit, {hit}, hit];

  (* STEP 3. For each hit: the primary mirror of the photon, and the hit as a point {z, y, x} in space *)
  mirrors = If[mirror === Automatic, Map[thetaPhiMirrorOfHit, hits], Map[mirror &, hits]];
  points = MapThread[thetaPhiPoint, {hits, mirrors}];

  (* STEP 4. What the method needs, once for each mirror: the matrices, or the geometry for the exact method *)
  prepare[m_] := Which[
    method === "Exact", thetaPhiExactSetup[m, fracOfTrackPath, track],
    from === "Fit", thetaPhiMatricesOfFit[m, fracOfTrackPath, track],
    True, thetaPhiMatricesOfTrack[m, fracOfTrackPath, track]];
  prepared = AssociationMap[prepare, Union[Select[mirrors, StringQ]]];

  (* STEP 5. The angles of each hit *)
  angles[point_, m_] := Which[
    MissingQ[point], point,
    MissingQ[prepared[m]], prepared[m],
    method === "Exact", thetaPhiExact[prepared[m], point, OptionValue["Compiled"]],
    method === "FirstOrder", paraxialRaysAngles[prepared[m], point, 1],
    True, paraxialRaysAngles[prepared[m], point, 2]];
  results = MapThread[angles, {points, mirrors}];

  (* STEP 6. If something is missing, say why (once for each reason) *)
  Scan[thetaPhiExplain, Union[Cases[results, _Missing]]];
  If[oneHit, First[results], results]
];

(* anything else: show how to call it *)
thetaPhiFromHit[___] := (Print[thetaPhiFromHit::usage]; Missing["WrongInput"]);

(* ==================================================================================================================
   STEP 1: THE INPUT
   ================================================================================================================== *)
(* the names of the primary mirrors: two in the split optics, one in the others *)
thetaPhiMirrors[] := If[whichOptics === "LHCb35Upg2Split", {"L", "H"}, {"M"}];

(* a sentence that says what is wrong, or "" *)
thetaPhiWrongInput[fracOfTrackPath_, track_, method_, from_, mirror_] := Which[
  detectorFamily =!= "LHCb" || ! NumericQ[zFrstEmission], "no LHCb optics is loaded: run optics.nb first, up to the ray tracing",
  ! (VectorQ[track, NumericQ] && Length[track] == 2), "the track is {thetaTrnsvrs, thetaThrdDim}: two numbers, in rad",
  Max[Abs[track]] > 1, "the angles of the track are in rad, not in mrad",
  ! (NumericQ[fracOfTrackPath] && 0 <= fracOfTrackPath <= 1), "fracOfTrackPath is a number from 0 (gas entrance) to 1 (primary mirror)",
  ! MemberQ[{"SecondOrder", "FirstOrder", "Exact"}, method], "\"Method\" is \"SecondOrder\", \"FirstOrder\" or \"Exact\"",
  ! MemberQ[{"Fit", "Track"}, from], "\"Matrices\" is \"Fit\" or \"Track\"",
  ! MemberQ[Prepend[thetaPhiMirrors[], Automatic], mirror], "\"Mirror\" is Automatic or, in this optics, " <> StringRiffle[thetaPhiMirrors[], " or "],
  True, ""];

(* ==================================================================================================================
   STEP 3: THE MIRROR AND THE POINT OF A HIT
   ================================================================================================================== *)
(* the photodetector plane that belongs to a primary mirror, from the definition file: {z, y of its centre, tilt (rad)} *)
thetaPhiScreen[mirror_] := Switch[mirror,
  "L", {zScreenL, xScreenL, tiltScreenL},
  "H", {zScreenH, xScreenH, tiltScreenH},
  _, {zScreen, xScreen, tiltScreen}];

(* how far a point {z, y, x} is from that plane (mm) *)
thetaPhiDistance[point_, mirror_] := Module[{z0, y0, tilt},
  {z0, y0, tilt} = thetaPhiScreen[mirror];
  Abs[(point - {z0, y0, 0.}) . {Cos[tilt], Sin[tilt], 0.}]];

(* the primary mirror of the photon: with two of them, the one whose plane is nearest to the hit *)
thetaPhiMirrorOfHit[hit_] := Which[
  Length[thetaPhiMirrors[]] == 1, First[thetaPhiMirrors[]],
  VectorQ[hit, NumericQ] && Length[hit] == 3, First[MinimalBy[thetaPhiMirrors[], thetaPhiDistance[hit, #] &]],
  VectorQ[hit, NumericQ] && Length[hit] == 2, Missing["WhichMirror"],
  True, Missing["NoHit"]];

(* the hit as a point {z, y, x}. A hit {u, v}: from the centre of the plane, u along the plane in the tilt plane, v across it *)
thetaPhiPoint[hit_, mirror_] := Module[{z0, y0, tilt},
  If[MissingQ[mirror], Return[mirror]];
  {z0, y0, tilt} = thetaPhiScreen[mirror];
  Which[
    ! VectorQ[hit, NumericQ], Missing["NoHit"],
    Length[hit] == 2, {z0, y0, 0.} + hit[[1]]*{-Sin[tilt], Cos[tilt], 0.} + hit[[2]]*{0., 0., 1.},
    Length[hit] == 3 && thetaPhiDistance[hit, mirror] < 1., hit,
    Length[hit] == 3, Missing["NotOnThePlane"],
    True, Missing["NoHit"]]
];

(* ==================================================================================================================
   STEP 4, PARAXIAL: THE MATRICES
   ================================================================================================================== *)
(* from the fit of the run. Check: the hit of the track, from the fit, must be on the photodetector plane that is loaded now;
   if it is not, the fit belongs to another optics *)
thetaPhiMatricesOfFit[mirror_, fracOfTrackPath_, track_] := Module[{matrices},
  If[! (AssociationQ[raysFit] && AssociationQ[raysFit[mirror]]), Return[Missing["NoFit"]]];
  matrices = paraxialRaysFromFit[raysFit, mirror, fracOfTrackPath, track];
  If[ListQ[matrices["hit"]] && thetaPhiDistance[matrices["hit"], mirror] > 1., Missing["FitOfAnotherOptics"], matrices]
];

(* of this track alone. Optica traces a ring of photons around the track, at the Cherenkov angle of a very fast particle: 5 emission points
   and 12 azimuths. paraxialRaysMatrix takes the matrices from them, as it does with the photons of a run.
   The 5 points are near the assumed one, not along the whole track: the matrices are straight lines in the emission point, a good
   approximation only on a short piece of the track (with the whole track the error on thetaC was about ten times larger) *)
thetaPhiMatricesOfTrack[mirror_, fracOfTrackPath_, track_] := Module[{t = thetaPhiTrack[track], thetaRing, axes, points, ring, photons, matrix},
  If[MissingQ[t], Return[t]];
  If[t["mirror"] =!= mirror || MissingQ[t["hit"]], Return[Missing["TrackNotOnThisPlane"]]];
  thetaRing = ArcCos[1/radiatorGasOpticaIndex[1000.*defaultWavLen]];
  axes = paraxialFrame[t["direction"]];   (* two directions perpendicular to the track *)
  points = Clip[fracOfTrackPath + {-0.1, -0.05, 0., 0.05, 0.1}, {0.001, 0.999}];   (* the emission points, inside the track *)
  ring = Flatten[Table[
    {t["start"] + f*(t["end"] - t["start"]), Cos[thetaRing]*t["direction"] + Sin[thetaRing]*(Cos[phi]*axes[[1]] + Sin[phi]*axes[[2]])},
    {f, points}, {phi, 2.*Pi*Range[0, 11]/12}], 1];
  photons = hitsFromOPTICATrace[ring, opticsWithoutMirrorBack[myOptics]];
  (* only the photons that meet the same mirrors (and window) as the track *)
  photons = Select[photons, Round[#[[All, 3]]] === t["path"] &];
  (* for each photon: start, direction there, direction at the plane, hit *)
  matrix = paraxialRaysMatrix[
    Map[{#[[1, 1]], Normalize[#[[1, 2]] - #[[1, 1]]], Normalize[#[[-1, 2]] - #[[-1, 1]]], #[[-1, 2]]} &, photons], t["direction"], t["start"]];
  (* the matrices at the assumed emission point *)
  paraxialRaysAt[<|"matrix" -> matrix, "pathGas" -> Norm[t["end"] - t["start"]], "hit" -> t["hit"]|>, fracOfTrackPath]
];

(* the track, traced by Optica as if it were a photon: where it enters the gas, its direction, where it meets the primary mirror and
   which one, the components it meets, and where it would arrive on the photodetector plane *)
thetaPhiTrack[{thetaTrnsvrs_, thetaThrdDim_}] := Module[{line = N[{1, Tan[thetaTrnsvrs], Tan[thetaThrdDim]}], start, direction, traced, segments, path, halves, mirror},
  RICHCheckGasIndex[];   (* stops here if another notebook changed the gas index in this kernel (detectors.wl) *)
  start = zFrstEmission*line;
  direction = Normalize[line];
  traced = hitsFromOPTICATrace[{{start, direction}}, opticsWithoutMirrorBack[myOptics]];
  If[traced === {}, Return[Missing["TrackWithoutMirror"]]];
  segments = First[traced];               (* {start, end, component where it ends} for each straight piece *)
  path = Round[segments[[All, 3]]];
  halves = backTraceConfiguration[]["halves"];
  mirror = First[Select[Keys[halves], backTraceComponent[halves[#]["pri"]] === First[path] &], Missing["TrackWithoutMirror"]];
  If[MissingQ[mirror], Return[mirror]];
  <|"start" -> start, "direction" -> direction, "end" -> segments[[1, 2]], "mirror" -> mirror, "path" -> path,
    "hit" -> If[Last[path] === backTraceComponent[halves[mirror]["fs"]], segments[[-1, 2]], Missing["TrackNotOnThisPlane"]]|>
];

(* ==================================================================================================================
   STEPS 4 AND 5, EXACT: THE QUARTIC
   ================================================================================================================== *)
(* the geometry for the back-tracing: the emission point, the spherical mirror, the flat mirrors after it, the quartz window *)
thetaPhiExactSetup[mirror_, fracOfTrackPath_, track_] := Module[{configuration = backTraceConfiguration[], half, flats, window, wavLenNm, t},
  If[fracOfTrackPath == 1, Return[Missing["EmissionOnTheMirror"]]];
  half = configuration["halves"][mirror];
  flats = Map[backTraceDefinitionPlane[#[[2]]] &, backTraceFlatSelectors[half]];
  If[AnyTrue[flats, MissingQ], Return[Missing["NotOnlyOneCurvedMirror"]]];
  t = thetaPhiTrack[track];
  If[MissingQ[t], Return[t]];
  (* the window: its normal, its thickness, and the index of quartz over the one of the gas, at the default wavelength *)
  window = configuration["window"];
  wavLenNm = 1000.*defaultWavLen;
  If[AssociationQ[window], window = {window["normal"], window["thickness"], nRefrFQrtz[wavLenNm]/radiatorGasOpticaIndex[wavLenNm]}];
  <|"emissionPoint" -> qbtEmissionPoint[t["start"], t["end"], fracOfTrackPath], "direction" -> t["direction"],
    "mirrors" -> <|"mirror" -> half["mirror"], "flats" -> flats|>, "window" -> window|>
];

(* the angles of one hit; 3 rounds for the window are enough (exact to rounding) *)
(* 2027-01-02: compiled: True or False, the option "Compiled" of quarticBackTrace.wl *)
thetaPhiExact[setup_, point_, compiled_] := Module[{result},
  result = qbtBackTraceHit[setup["emissionPoint"], point, setup["mirrors"], setup["window"], setup["direction"], 3,
    "Compiled" -> compiled];
  If[ListQ[result], Take[result, 2], Missing["NoSolution"]]
];

(* ==================================================================================================================
   STEP 6: WHY THERE IS NO RESULT
   ================================================================================================================== *)
thetaPhiReasons = <|
  "NoHit" -> "A hit is {u, v} on the photodetector plane, or {z, y, x} in space, in mm",
  "NotOnThePlane" -> "The hit {z, y, x} is more than 1 mm away from the photodetector plane: check the order, z along the beam, y in the tilt plane, x across it",
  "WhichMirror" -> "Split optics: for a hit {u, v} add the option \"Mirror\" -> \"L\" or \"Mirror\" -> \"H\"",
  "NoFit" -> "There are no fitted matrices for this mirror. Run MATRICES FROM THE RAYS OF THE RUN in optics.nb with the gun type manyTracks, or add the option \"Matrices\" -> \"Track\"",
  "FitOfAnotherOptics" -> "The fitted matrices (raysFit) are not those of the optics loaded now: run MATRICES FROM THE RAYS OF THE RUN again, or add the option \"Matrices\" -> \"Track\"",
  "NoSecondOrder" -> "The fit has no second order, because too few tracks reach this plane: use the gun type manyTracks, or add the option \"Method\" -> \"FirstOrder\"",
  "NoHitOfTheTrack" -> "The fit does not know where the track arrives, because too few tracks reach this plane: use the gun type manyTracks, or add the option \"Matrices\" -> \"Track\"",
  "TrackWithoutMirror" -> "This track does not meet a primary mirror",
  "TrackNotOnThisPlane" -> "This track, reflected, does not arrive on the photodetector plane of the hit (split optics: it goes to the other half): use the matrices of the fit, \"Matrices\" -> \"Fit\"",
  "FewPhotons" -> "Too few photons around this track arrive by the same mirrors: use the matrices of the fit, \"Matrices\" -> \"Fit\"",
  "TooFewDifferentPhotons" -> "Too few photons around this track arrive by the same mirrors: use the matrices of the fit, \"Matrices\" -> \"Fit\"",
  "NotOnlyOneCurvedMirror" -> "The exact method needs flat mirrors after the primary one: use \"Method\" -> \"SecondOrder\"",
  "EmissionOnTheMirror" -> "The exact method needs an emission point before the mirror: fracOfTrackPath below 1",
  "NoSolution" -> "No reflection point on the primary mirror joins this emission point and this hit"|>;

thetaPhiExplain[Missing[why_, ___]] := Print[" thetaPhiFromHit: no result, ", why, ". ", Lookup[thetaPhiReasons, why, ""]];
