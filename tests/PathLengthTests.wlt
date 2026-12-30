(* ::Package:: *)

(* PathLengthTests.wlt -- the functions of src/pathLengthsOptics.wl that need no Optica (2026-12-29): the path of the photons
   from their segments, and the table by track. The rest is checked with optics.nb runs (validation/RunOpticsCheck.ps1). *)

Get[FileNameJoin[{DirectoryName[$InputFileName], "RegressionHelpers.wl"}]];
Get[FileNameJoin[{RICHRegression`$ProjectRoot, "src", "pathLengthsOptics.wl"}]];

(* rows {start, end, intersection number, component, SourceID, RaySourceNumber, WaveLength}; the focal surface is component 4.
   Photon 1: 3-4-5 triangle (5 mm), then 10 and 2 mm, its segments not in order: 17 mm. Photon 2 ends on component 9 (the box):
   not a hit. Photon 3: its second segment does not start where the first ends: not used *)
VerificationTest[
  timingPathChains[{
     {{3., 4., 10.}, {3., 4., 12.}, 3, 4, 7, 1, 0.3},
     {{0., 0., 0.}, {3., 4., 0.}, 1, 1, 7, 1, 0.3},
     {{3., 4., 0.}, {3., 4., 10.}, 2, 3, 7, 1, 0.3},
     {{0., 0., 0.}, {1., 0., 0.}, 1, 1, 7, 2, 0.3}, {{1., 0., 0.}, {5., 0., 0.}, 2, 9, 7, 2, 0.3},
     {{0., 0., 0.}, {1., 0., 0.}, 1, 1, 7, 3, 0.3}, {{1., 1., 0.}, {5., 0., 0.}, 2, 4, 7, 3, 0.3}}, {4}],
  {{{{7, 1, 0.3}, {0., 0., 0.}, {3., 4., 12.}, 17., 4}}, 1},
  TestID -> "photon-path-from-its-segments"
]

(* two tracks, given in the other order; the photons of track 1 go to both focal surfaces: one row for each. A row: {track, focal
   surface, photons, mean particle, mean photon, mean sum, RMS, shortest, longest}. Then the differences from the mean, for the plots *)
VerificationTest[
  Module[{photon, results},
    photon[t_, screen_, f_, a_, b_] := <|"track" -> t, "screen" -> screen, "fracOfTrackPath" -> f, "particlePath" -> a, "photonPath" -> b, "totalPath" -> a + b|>;
    results = {photon[2, "H", 0.5, 1., 1.], photon[1, "L", 0., 10., 20.], photon[1, "H", 0., 10., 620.], photon[1, "L", 1., 12., 22.]};
    {timingPathTrackRows[results], timingPathDifferences[results]}],
  {{{1, "H", 1, 10., 620., 630., 0., 630., 630.}, {1, "L", 2, 11., 21., 32., N[2*Sqrt[2]], 30., 34.}, {2, "H", 1, 1., 1., 2., 0., 2., 2.}},
   {{{0., 0.}}, {{0., -2.}, {1., 2.}}, {{0.5, 0.}}}},
  TestID -> "timing-table-by-track-and-focal-surface"
]

(* the start of the useful path, with a stand-in for the crossing found by Optica: flat L crossed, flat H not; both crossed (the
   last one counts); none crossed (the entrance); a crossing before the entrance (the entrance counts) *)
VerificationTest[
  Block[{detectorFamily = "LHCb", trackAngles = {{0., 0.}}, allREnd = {{2000., 0., 0.}}, radiatorPathFlats, radiatorPathCrossing, backTraceTracks},
    radiatorPathFlats[] := {{"L", 1}, {"H", 2}};
    backTraceTracks[] := {<|"thetaTrnsvrs" -> 0., "thetaThrdDim" -> 0., "rEnd" -> {2000., 0., 0.}, "trackDir" -> {1., 0., 0.}|>};
    Map[Function[z, radiatorPathCrossing[k_, _] := If[NumericQ[z[[k]]], {z[[k]], 0., 0.}, Missing["NotCrossed"]];
      Lookup[First[radiatorPathRun[1100.]], {"startsAt", "length", "fromEntrance"}]],
     {{1300., None}, {1300., 1500.}, {None, None}, {1000., None}}]],
  {{"L", 700., 900.}, {"H", 500., 900.}, {"gas entrance", 900., 900.}, {"gas entrance", 900., 900.}},
  TestID -> "useful-path-starts-at-the-last-flat-crossed"
]

(* 2026-12-29: the useful part of the gas path (radiatorPathParts), the scale of the emission-point errors. Three tracks, flat at
   x = 1500 (z here) crossed by the first two only; the gas from 1000 to the mirror at 2000: 0.5, 0.5 and exactly 1. A track that is not
   in the list (the beam line): 1. The part goes to the tracks of the back-tracing. No list of tracks (ARC): empty, so 1 for all *)
VerificationTest[
  Block[{detectorFamily = "LHCb", zFrstEmission = 1000., trackAngles = {{0.1, 0.}, {0.05, 0.02}, {0., 0.}}, allREnd = ConstantArray[{2000., 0., 0.}, 3],
      radiatorPathFlats, radiatorPathCrossing, backTraceTracks, parts},
    radiatorPathFlats[] := {{"L", 1}};
    backTraceTracks[] := Map[<|"thetaTrnsvrs" -> #[[1]], "thetaThrdDim" -> #[[2]], "rEnd" -> 2000.*{1., Tan[#[[1]]], Tan[#[[2]]]},
      "trackDir" -> {1., Tan[#[[1]]], Tan[#[[2]]]}|> &, trackAngles];
    radiatorPathCrossing[_, dir_] := If[dir[[2]] > 0.01, 1500.*dir, Missing["NotCrossed"]];
    parts = radiatorPathParts[];
    {Round[parts, 10.^-9], Round[radiatorPathPartOf[parts, 50, 20], 10.^-9], radiatorPathPartOf[parts, 0, 0], radiatorPathPartOf[parts, 7, 7],
     Round[radiatorPathTracks[][[All, "usefulPart"]], 10.^-9], Block[{detectorFamily = "ARC"}, radiatorPathParts[]]}],
  {<|{100, 0} -> 0.5, {50, 20} -> 0.5, {0, 0} -> 1.|>, 0.5, 1., 1., {0.5, 0.5, 1.}, <||>},
  TestID -> "useful-part-of-the-gas-path"
]
