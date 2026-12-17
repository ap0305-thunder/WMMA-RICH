(* ::Package:: *)
(* RICHSimCore.wl -- core definitions of the RICH simulation (docs/SIMULATION_DESIGN.md). Created 2026-12-17.

   What is here, in order:
     1. units and constants;
     2. the particle table (PDG code, name, mass, charge);
     3. frames: the check of a rotation matrix, and the maps between the detector frame and the experiment frame;
     4. random numbers: the seed of each event (SplitMix64), and the uniform numbers of the simulation;
     5. status codes;
     6. tables (the data model of design section 7): their columns, and how to build and check a table;
     7. JSON, the file format of the run configuration.

   Units: mm, ns, GeV/c, GeV/c^2, eV (photons), T, rad (design section 3). Machine precision.
   Core layer (design section 2): the functions depend on their arguments only, so that a later C++ translation
   is easy. Code style: plain Wolfram Language with detailed comments (design section 10).
   Load with LoadRICHCase["sim"], or Get this file after LoadRICHCase["RICH"] (the particle masses come from
   physicsGeneral). Written directly as .wl (no native copy, as ARCBarrel.wl). No Print at load.
   Tests: tests/SimTests.wlt.
   2026-12-17: rewritten in plain style (the owner's recommendation, design section 10); same functions. *)

BeginPackage["RICHSimCore`", {"physicsGeneral`"}];

$RICHSimSchemaVersion::usage = "$RICHSimSchemaVersion is the version of the data model (tables, event record, run \
configuration) of docs/SIMULATION_DESIGN.md, section 7.";
$RICHSimUnits::usage = "$RICHSimUnits gives the units of the simulation by quantity (docs/SIMULATION_DESIGN.md, \
section 3).";
$RICHSimSpeedOfLight::usage = "$RICHSimSpeedOfLight is the speed of light in mm/ns.";
$RICHSimBendingConstant::usage = "$RICHSimBendingConstant is 2.99792458*^-4: a unit charge bends with radius \
R = pT/($RICHSimBendingConstant B), R in mm, pT in GeV/c (perpendicular to B), B in T.";
$RICHSimHcEVnm::usage = "$RICHSimHcEVnm is the photon energy times the vacuum wavelength, in eV nm (the value of \
theConstantWavLenFromToEnergy in inputDataForRICH.wl).";

$RICHSimParticles::usage = "$RICHSimParticles lists the particles as <|\"PDG\", \"Name\", \"MassGeV\", \"Charge\"|>: \
e, mu, pi, K, p and their antiparticles, with the masses of physicsGeneral.";
RICHSimParticle::usage = "RICHSimParticle[pdg] gives the entry of $RICHSimParticles with that PDG code, or Missing.";

RICHSimRotationQ::usage = "RICHSimRotationQ[m] is True for a proper rotation: a real 3 x 3 matrix with \
m.Transpose[m] = 1 and Det[m] = 1, within 1e-12.";
RICHSimToExperiment::usage = "RICHSimToExperiment[rotation, translationMm, r] maps r (a 3-vector or an n x 3 array, \
detector frame) to the experiment frame: rotation.r + translationMm. For directions and fields, translationMm = \
{0, 0, 0}. The columns of rotation are the detector axes e1, e2, e3 in experiment coordinates.";
RICHSimToDetector::usage = "RICHSimToDetector[rotation, translationMm, r] is the inverse of RICHSimToExperiment: \
Transpose[rotation].(r - translationMm).";

RICHSimEventSeed::usage = "RICHSimEventSeed[runSeed, i] gives the seed of event i (i = 1, 2, ...): the i-th output \
of the SplitMix64 generator started at runSeed (0 <= runSeed < 2^64), as in its reference C code, so that a C++ \
program gets the same seeds (docs/SIMULATION_DESIGN.md, section 6).";
RICHSimWithSeed::usage = "RICHSimWithSeed[seed, expr] evaluates expr with the random generator seeded with seed, and \
keeps the random state of the caller.";
RICHSimUniforms::usage = "RICHSimUniforms[n] gives n uniform reals in [0, 1) as a packed array: the only source of \
random numbers of the simulation core (docs/SIMULATION_DESIGN.md, section 6).";

$RICHSimStatusCodes::usage = "$RICHSimStatusCodes gives the status codes by name; 0 = alive (docs/SIMULATION_DESIGN.md, \
section 7).";
$RICHSimStatusRanges::usage = "$RICHSimStatusRanges gives the range of status codes of each module, where it records \
why a track or photon was lost.";

$RICHSimTableSchemas::usage = "$RICHSimTableSchemas gives, for each table kind (Tracks, Photons, Hits, Pixels), its \
columns in order as <|\"Name\", \"Type\", \"Width\", \"Unit\", \"Meaning\"|>: Type \"Integer64\" or \"Real64\"; \
Width 1 (a vector) or 2, 3 (an n x Width array).";
RICHSimEmptyTable::usage = "RICHSimEmptyTable[kind] gives a table of that kind with no rows.";
RICHSimMakeTable::usage = "RICHSimMakeTable[kind, columns] builds a table <|\"Kind\", \"SchemaVersion\", \"Rows\", \
\"Columns\"|> from an Association column -> values that has every column of the schema, all of the same length; \
the columns are packed with the types of the schema and put in its order. $Failed, with a message, otherwise.";
RICHSimTableQ::usage = "RICHSimTableQ[table] is True for a table whose kind, schema version, row count and column \
names, types and shapes agree with $RICHSimTableSchemas.";

RICHSimToJSON::usage = "RICHSimToJSON[expr] gives the compact JSON string of a run configuration (strings, numbers, \
lists, Associations, Null).";
RICHSimFromJSON::usage = "RICHSimFromJSON[json] reads a JSON string written by RICHSimToJSON.";

RICHSimEventSeed::arg = "The run seed must be an integer from 0 to 2^64 - 1 and the event index a positive integer; \
got `1` and `2`.";
RICHSimMakeTable::kind = "Unknown table kind `1`; known kinds: `2`.";
RICHSimMakeTable::cols = "The columns of a `1` table must be `2`; got `3`.";
RICHSimMakeTable::len = "The columns of a table must have the same length; got the lengths `1`.";
RICHSimMakeTable::type = "Column `1` must be `2`.";

Begin["`Private`"];

(*=========================================================================*)
(* 1. UNITS AND CONSTANTS (design section 3)                               *)
(*=========================================================================*)
(* the version of the tables, event record and run configuration; it changes when a column is added or changed *)
$RICHSimSchemaVersion = 1;

$RICHSimUnits = <|
  "Length" -> "mm", "Time" -> "ns", "Momentum" -> "GeV/c", "Mass" -> "GeV/c^2",
  "PhotonEnergy" -> "eV", "MagneticField" -> "T", "Angle" -> "rad"
|>;

(* speed of light: 299 792 458 m/s = 299.792458 mm/ns *)
$RICHSimSpeedOfLight = 299.792458;

(* bending radius of a unit charge in a magnetic field B:
     R [m]  = pT [GeV/c] / (0.299792458 B [T])
     R [mm] = pT [GeV/c] / (0.299792458e-3 B [T]) = pT / ($RICHSimBendingConstant B)
   pT is the momentum component perpendicular to B. Example: pT = 1 GeV/c, B = 1 T gives R = 3335.6 mm. *)
$RICHSimBendingConstant = 2.99792458*^-4;

(* photon energy times vacuum wavelength: E [eV] = 1239.84198... / lambda [nm]
   (the same number as theConstantWavLenFromToEnergy of inputDataForRICH.wl; a test checks that they agree) *)
$RICHSimHcEVnm = 1239.8419843320026;

(*=========================================================================*)
(* 2. PARTICLES                                                            *)
(*=========================================================================*)
(* One row per particle: {PDG code, name, key of its mass in physicsGeneral`toMass, charge}.
   PDG codes: the numbering of the Particle Data Group, used by every simulation program (Geant4, ...);
   an antiparticle has the opposite code. The masses (GeV/c^2) are those of physicsGeneral, which takes them from
   ParticleData, as in the rest of the project. *)
particleRows = {
  {11, "e-", "Ele", -1},     {-11, "e+", "Ele", +1},
  {13, "mu-", "Muo", -1},    {-13, "mu+", "Muo", +1},
  {211, "pi+", "Pio", +1},   {-211, "pi-", "Pio", -1},
  {321, "K+", "Kao", +1},    {-321, "K-", "Kao", -1},
  {2212, "p", "Pro", +1},    {-2212, "pbar", "Pro", -1}
};

$RICHSimParticles = Table[
  <|"PDG" -> particleRows[[i, 1]],
    "Name" -> particleRows[[i, 2]],
    "MassGeV" -> N[physicsGeneral`toMass[particleRows[[i, 3]]]],
    "Charge" -> particleRows[[i, 4]]|>,
  {i, 1, Length[particleRows]}];

(* RICHSimParticle[pdg]: the entry of the particle with that PDG code.
   Example: RICHSimParticle[211] -> <|"PDG" -> 211, "Name" -> "pi+", "MassGeV" -> 0.13957, "Charge" -> 1|>.
   An unknown code gives Missing["UnknownPDG", code]. *)
RICHSimParticle[pdg_] := Module[{found, i},
  found = Missing["UnknownPDG", pdg];
  Do[
    If[$RICHSimParticles[[i]]["PDG"] === pdg, found = $RICHSimParticles[[i]]],
    {i, 1, Length[$RICHSimParticles]}];
  found
];

(*=========================================================================*)
(* 3. FRAMES (design section 4)                                            *)
(*=========================================================================*)
(* A detector is placed in the experiment frame by a rotation matrix and a translation:
     rExp = rotation . rDet + translationMm
   The columns of the rotation are the detector axes e1 (beam), e2 (transverse), e3 (third), written in experiment
   coordinates. Example, LHCb RICH1: e1 = +z, e2 = +y, e3 = -x, so rotation = {{0,0,-1},{0,1,0},{1,0,0}}. *)

(* RICHSimRotationQ[m]: True when m is a proper rotation, that is
   - a 3 x 3 matrix of real numbers;
   - orthogonal: m . Transpose[m] = identity matrix (its columns are unit vectors, perpendicular to each other);
   - with determinant +1 (a rotation, not a reflection).
   The last two conditions are checked within 1e-12, to allow for rounding. *)
RICHSimRotationQ[m_] := Module[{r, orthogonal, determinantOne},
  If[! (MatrixQ[m, NumericQ] && Dimensions[m] === {3, 3}), Return[False]];
  r = N[m];
  If[! FreeQ[r, _Complex], Return[False]];
  orthogonal = Max[Abs[r . Transpose[r] - IdentityMatrix[3]]] < 1.*^-12;
  determinantOne = Abs[Det[r] - 1] < 1.*^-12;
  orthogonal && determinantOne
];

(* RICHSimToExperiment[rotation, translationMm, r]: from the detector frame to the experiment frame.
   Inputs: rotation, the 3 x 3 matrix above; translationMm, the position of the detector origin in the experiment
   frame (mm); r, one point {r1, r2, r3} in the detector frame (mm), or a list of n points (an n x 3 array).
   Output: the point(s) in the experiment frame, rExp = rotation . r + translationMm.
   For a direction or a field (vectors, not points) use translationMm = {0, 0, 0}.
   Example: RICHSimToExperiment[{{0,0,-1},{0,1,0},{1,0,0}}, {0,0,0}, {1, 0, 0}] -> {0., 0., 1.}
   (the RICH1 axis e1 is the beam axis z). *)
RICHSimToExperiment[rotation_, translationMm_, r_] := Module[{rot, t, points, i},
  rot = N[rotation];
  t = N[translationMm];
  (* no point *)
  If[r === {}, Return[{}]];
  (* one point *)
  If[VectorQ[r], Return[rot . N[r] + t]];
  (* a list of points: the same formula for each point *)
  points = N[r];
  Table[rot . points[[i]] + t, {i, 1, Length[points]}]
];

(* RICHSimToDetector[rotation, translationMm, r]: the inverse map, from the experiment frame to the detector frame:
     rDet = Transpose[rotation] . (rExp - translationMm)
   (for a rotation matrix the inverse is the transpose). Same inputs and shapes as RICHSimToExperiment.
   Example, the LHCb field (vertical up, +y) in the RICH1 frame:
     RICHSimToDetector[{{0,0,-1},{0,1,0},{1,0,0}}, {0,0,0}, {0, 1, 0}] -> {0., 1., 0.}, along +e2. *)
RICHSimToDetector[rotation_, translationMm_, r_] := Module[{rotT, t, points, i},
  rotT = Transpose[N[rotation]];
  t = N[translationMm];
  If[r === {}, Return[{}]];
  If[VectorQ[r], Return[rotT . (N[r] - t)]];
  points = N[r];
  Table[rotT . (points[[i]] - t), {i, 1, Length[points]}]
];

(*=========================================================================*)
(* 4. RANDOM NUMBERS (design section 6)                                    *)
(*=========================================================================*)
(* The seed of each event comes from the run seed through SplitMix64 (G. Steele, D. Lea, C. Flood, "Fast splittable
   pseudorandom number generators", OOPSLA 2014; reference C code by S. Vigna, https://prng.di.unimi.it/splitmix64.c).
   SplitMix64 is defined on the integers from 0 to 2^64 - 1 (an unsigned 64-bit integer in C++, uint64_t), so a C++
   program gets exactly the same seeds. One step of the generator:
     state  = state + gamma                       (gamma = 9E3779B97F4A7C15, hexadecimal)
     z      = state
     z      = (z XOR (z >> 30)) * BF58476D1CE4E5B9
     z      = (z XOR (z >> 27)) * 94D049BB133111EB
     output = z XOR (z >> 31)
   where:
     - "z >> k" moves the binary digits of z by k places to the right (BitShiftRight[z, k]);
     - "XOR" compares the binary digits of two integers, giving 1 where they differ (BitXor);
     - all the sums and products are taken modulo 2^64 (Mod[..., 2^64]): C++ keeps only the lowest 64 binary digits.
   Starting from state s, the state after i steps is s + i gamma (modulo 2^64), so the i-th output is
   mix64[s + i gamma] below: event i gets the i-th output, and any event can be simulated again alone. *)
two64 = 2^64;
gamma64 = 16^^9E3779B97F4A7C15;    (* 16^^... is an integer written in hexadecimal *)

(* the "mixing" part of one step: from the state to the output *)
mix64[state_Integer] := Module[{z},
  z = state;
  z = Mod[BitXor[z, BitShiftRight[z, 30]]*16^^BF58476D1CE4E5B9, two64];
  z = Mod[BitXor[z, BitShiftRight[z, 27]]*16^^94D049BB133111EB, two64];
  z = BitXor[z, BitShiftRight[z, 31]];
  z
];

(* RICHSimEventSeed[runSeed, i]: the seed of event i (i = 1, 2, ...) of a run with seed runSeed.
   Example: RICHSimEventSeed[0, 1] -> 16^^e220a8397b1dcdaf, the first published reference output of SplitMix64. *)
RICHSimEventSeed[runSeed_, i_] := Module[{},
  If[! (IntegerQ[runSeed] && 0 <= runSeed < two64 && IntegerQ[i] && i >= 1),
    Message[RICHSimEventSeed::arg, runSeed, i];
    Return[$Failed]];
  mix64[Mod[runSeed + i*gamma64, two64]]
];

(* RICHSimWithSeed[seed, expr]: evaluates expr with Wolfram's random generator seeded with seed.
   BlockRandom saves the random state of the caller and puts it back afterwards, so the random numbers of the caller
   are the same with or without this call. HoldRest: expr is evaluated inside, after SeedRandom. *)
SetAttributes[RICHSimWithSeed, HoldRest];
RICHSimWithSeed[seed_Integer, expr_] := BlockRandom[
  SeedRandom[seed];
  expr
];

(* RICHSimUniforms[n]: n random numbers, uniform in [0, 1), as a packed array of machine reals.
   Every random number of the simulation core comes from here (design section 6): the samplers (Poisson, energies,
   angles, ...) are built from these numbers. Today it is Wolfram's generator; a portable generator, which a C++
   program could reproduce number by number, would replace this one line. *)
RICHSimUniforms[n_Integer?NonNegative] := RandomReal[1, n];

(*=========================================================================*)
(* 5. STATUS CODES (design section 7)                                      *)
(*=========================================================================*)
(* 0 = alive. A track or photon that is lost gets the code of the place where it was lost; each module adds its
   codes, in its own range, when it is written. Integers, not strings: the same codes in Wolfram and in C++. *)
$RICHSimStatusCodes = <|"Alive" -> 0|>;
$RICHSimStatusRanges = <|
  "Track" -> {10, 19}, "Emission" -> {20, 29}, "Optics" -> {30, 39}, "Sensor" -> {40, 49}, "Pixels" -> {50, 59}
|>;

(*=========================================================================*)
(* 6. TABLES (design section 7, schema version 1)                          *)
(*=========================================================================*)
(* A table holds one kind of object (tracks, photons, hits, pixels), one row per object, stored by columns:
     <|"Kind" -> "Hits", "SchemaVersion" -> 1, "Rows" -> n, "Columns" -> <|"HitID" -> {...}, "Position" -> {...}, ...|>|>
   Each column has one type: "Integer64" (a list of n integers) or "Real64" (a list of n reals, or an n x Width
   array: Width 3 for a position or a direction, Width 2 for {u, v}). The columns are packed arrays (Wolfram stores
   them as plain blocks of machine numbers: fast, and the same layout as a C++ std::vector).
   "Rows" is given explicitly because Wolfram does not keep the shape of an empty array: an empty n x 3 array is
   just {}. *)

(* one column of the schema: name, type, width, unit, meaning *)
column[name_, type_, width_, unit_, meaning_] :=
  <|"Name" -> name, "Type" -> type, "Width" -> width, "Unit" -> unit, "Meaning" -> meaning|>;

$RICHSimTableSchemas = <|
  "Tracks" -> {
    column["TrackID", "Integer64", 1, "", "track ID, from 1 in each event"],
    column["PDG", "Integer64", 1, "", "PDG code of the particle"],
    column["Charge", "Integer64", 1, "e", "charge"],
    column["MassGeV", "Real64", 1, "GeV/c^2", "mass"],
    column["MomentumGeV", "Real64", 1, "GeV/c", "momentum |p| at Origin"],
    column["Origin", "Real64", 3, "mm", "point where the track is defined"],
    column["Direction", "Real64", 3, "", "unit direction at Origin"],
    column["TimeNs", "Real64", 1, "ns", "time at Origin"],
    column["RadiatorEntryMm", "Real64", 1, "mm", "arc length from Origin where the track enters the radiator"],
    column["RadiatorExitMm", "Real64", 1, "mm", "arc length from Origin where the track leaves the radiator"],
    column["Status", "Integer64", 1, "", "status code"]},
  "Photons" -> {
    column["PhotonID", "Integer64", 1, "", "photon ID, from 1 in each event"],
    column["TrackID", "Integer64", 1, "", "track that emitted the photon"],
    column["EnergyEV", "Real64", 1, "eV", "photon energy"],
    column["Position", "Real64", 3, "mm", "emission point"],
    column["Direction", "Real64", 3, "", "unit direction at emission"],
    column["Polarisation", "Real64", 3, "", "unit polarisation vector at emission"],
    column["TimeNs", "Real64", 1, "ns", "emission time"],
    column["ArcLengthMm", "Real64", 1, "mm", "arc length of the emission point on the track"],
    column["ThetaC", "Real64", 1, "rad", "Cherenkov angle (truth)"],
    column["PhiC", "Real64", 1, "rad", "azimuth around the track (truth)"],
    column["Status", "Integer64", 1, "", "status code"]},
  "Hits" -> {
    column["HitID", "Integer64", 1, "", "hit ID, from 1 in each event"],
    column["PhotonID", "Integer64", 1, "", "photon of the hit"],
    column["TrackID", "Integer64", 1, "", "track of the photon"],
    column["PlaneID", "Integer64", 1, "", "sensor plane"],
    column["Position", "Real64", 3, "mm", "point on the sensor plane"],
    column["LocalUV", "Real64", 2, "mm", "{u, v} in the sensor-plane frame"],
    column["TimeNs", "Real64", 1, "ns", "arrival time"],
    column["Status", "Integer64", 1, "", "status code"]},
  (* provisional: fixed with the pixel scheme, Phase 5 *)
  "Pixels" -> {
    column["ModuleID", "Integer64", 1, "", "sensor module"],
    column["PixelID", "Integer64", 1, "", "pixel in the module"],
    column["Hits", "Integer64", 1, "", "number of hits in the pixel"],
    column["TimeNs", "Real64", 1, "ns", "time of the first hit"],
    column["FirstHitID", "Integer64", 1, "", "first hit"]}
|>;

(* the column names of a table kind, in the order of the schema *)
columnNames[kind_] := Module[{schema, i},
  schema = $RICHSimTableSchemas[kind];
  Table[schema[[i]]["Name"], {i, 1, Length[schema]}]
];

(* RICHSimEmptyTable[kind]: a table with no rows; every column is {}.
   Example: RICHSimEmptyTable["Hits"]["Rows"] -> 0. *)
RICHSimEmptyTable[kind_] := Module[{names, columns, i},
  If[! KeyExistsQ[$RICHSimTableSchemas, kind],
    Message[RICHSimMakeTable::kind, kind, Keys[$RICHSimTableSchemas]];
    Return[$Failed]];
  names = columnNames[kind];
  columns = <||>;
  Do[columns[names[[i]]] = {}, {i, 1, Length[names]}];
  <|"Kind" -> kind, "SchemaVersion" -> $RICHSimSchemaVersion, "Rows" -> 0, "Columns" -> columns|>
];

(* True when values is a list (or array) of real numbers: numbers, and no complex ones *)
realNumbersQ[values_] := ArrayQ[values, _, NumericQ] && FreeQ[N[values], _Complex];

(* packColumn[col, values, rows]: the values of one column, as a packed array of the type of the schema column col;
   $Failed when they do not fit (wrong type or shape). An integer column must hold integers; a real column may be
   given integers, which become reals (N). *)
packColumn[col_, values_, rows_] := Module[{},
  If[rows == 0, Return[{}]];
  If[col["Type"] === "Integer64",
    If[VectorQ[values, IntegerQ], Return[Developer`ToPackedArray[values]], Return[$Failed]]];
  (* a real column of width 1: a list of n numbers *)
  If[col["Width"] == 1,
    If[VectorQ[values] && realNumbersQ[values], Return[Developer`ToPackedArray[N[values]]], Return[$Failed]]];
  (* a real column of width 2 or 3: an n x Width array *)
  If[Dimensions[values] === {rows, col["Width"]} && realNumbersQ[values],
    Return[Developer`ToPackedArray[N[values]]]];
  $Failed
];

(* the expected type of a column, in words, for the error message *)
typeText[col_] := Which[
  col["Type"] === "Integer64", "a list of integers",
  col["Width"] == 1, "a list of real numbers",
  True, "an n x " <> ToString[col["Width"]] <> " array of real numbers"];

(* RICHSimMakeTable[kind, columns]: a table built from an Association column name -> list of values.
   Every column of the schema must be there (in any order), all with the same number of values n.
   Output: the table, with its columns packed and in the order of the schema; $Failed and a message otherwise.
   Example: RICHSimMakeTable["Pixels", <|"ModuleID" -> {1}, "PixelID" -> {7}, "Hits" -> {1}, "TimeNs" -> {2.5},
     "FirstHitID" -> {1}|>] gives a table with "Rows" -> 1. *)
RICHSimMakeTable[kind_, columns_] := Module[{schema, names, lengths, rows, packed, values, badColumn, i},
  If[! KeyExistsQ[$RICHSimTableSchemas, kind],
    Message[RICHSimMakeTable::kind, kind, Keys[$RICHSimTableSchemas]];
    Return[$Failed]];
  If[! AssociationQ[columns],
    Message[RICHSimMakeTable::cols, kind, "an Association column -> values", columns];
    Return[$Failed]];
  schema = $RICHSimTableSchemas[kind];
  names = columnNames[kind];
  (* the same column names as the schema (in any order) *)
  If[Sort[Keys[columns]] =!= Sort[names],
    Message[RICHSimMakeTable::cols, kind, names, Keys[columns]];
    Return[$Failed]];
  (* every column a list, all of the same length *)
  lengths = Table[If[ListQ[columns[names[[i]]]], Length[columns[names[[i]]]], -1], {i, 1, Length[names]}];
  If[Min[lengths] < 0 || Length[Union[lengths]] > 1,
    Message[RICHSimMakeTable::len, lengths];
    Return[$Failed]];
  rows = lengths[[1]];
  (* pack each column with its type, in the order of the schema; badColumn = the first column that does not fit *)
  packed = <||>;
  badColumn = 0;
  Do[
    If[badColumn == 0,
      values = packColumn[schema[[i]], columns[names[[i]]], rows];
      If[values === $Failed, badColumn = i, packed[names[[i]]] = values]],
    {i, 1, Length[schema]}];
  If[badColumn > 0,
    Message[RICHSimMakeTable::type, names[[badColumn]], typeText[schema[[badColumn]]]];
    Return[$Failed]];
  <|"Kind" -> kind, "SchemaVersion" -> $RICHSimSchemaVersion, "Rows" -> rows, "Columns" -> packed|>
];

(* columnOkQ[col, values, rows]: True when the values of one column have the type and shape of the schema column col *)
columnOkQ[col_, values_, rows_] := Module[{},
  If[rows == 0, Return[values === {}]];
  If[col["Type"] === "Integer64", Return[Developer`PackedArrayQ[values, Integer, 1] && Length[values] == rows]];
  If[col["Type"] =!= "Real64", Return[False]];
  If[col["Width"] == 1, Return[Developer`PackedArrayQ[values, Real, 1] && Length[values] == rows]];
  Developer`PackedArrayQ[values, Real, 2] && Dimensions[values] === {rows, col["Width"]}
];

(* RICHSimTableQ[table]: True for a well-formed table (as RICHSimMakeTable and RICHSimEmptyTable build them) *)
RICHSimTableQ[table_] := Module[{kind, schema, rows, columns, ok, i},
  If[! AssociationQ[table], Return[False]];
  If[Keys[table] =!= {"Kind", "SchemaVersion", "Rows", "Columns"}, Return[False]];
  kind = table["Kind"];
  If[! KeyExistsQ[$RICHSimTableSchemas, kind], Return[False]];
  If[table["SchemaVersion"] =!= $RICHSimSchemaVersion, Return[False]];
  rows = table["Rows"];
  If[! (IntegerQ[rows] && rows >= 0), Return[False]];
  columns = table["Columns"];
  If[! AssociationQ[columns], Return[False]];
  If[Keys[columns] =!= columnNames[kind], Return[False]];
  (* each column: its type and shape *)
  schema = $RICHSimTableSchemas[kind];
  ok = True;
  Do[
    If[! columnOkQ[schema[[i]], columns[schema[[i]]["Name"]], rows], ok = False],
    {i, 1, Length[schema]}];
  ok
];

(*=========================================================================*)
(* 7. JSON: the file format of the run configuration (design section 2, rule 5) *)
(*=========================================================================*)
(* JSON is a text format that every language reads (C++ with a library such as nlohmann/json). "RawJSON" maps an
   Association to a JSON object, a list to a JSON array, Null to null; "Compact" -> True writes one line. *)
RICHSimToJSON[expr_] := ExportString[expr, "RawJSON", "Compact" -> True];
RICHSimFromJSON[json_String] := ImportString[json, "RawJSON"];

End[];
EndPackage[];
