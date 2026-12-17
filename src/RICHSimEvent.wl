(* ::Package:: *)
(* RICHSimEvent.wl -- run configuration and event loop of the RICH simulation (docs/SIMULATION_DESIGN.md, sections 6
   and 7). Created 2026-12-17.

   - RICHSimRunConfiguration (preparation layer) copies from the registry $RICHSimExperiments what a run needs into
     one Association that can be written as JSON: the run configuration.
   - RICHSimRunEvent and RICHSimRun (core layer) are the event loop: they read the configuration only.
     Each event has its own seed, derived from the run seed (RICHSimEventSeed), so that any event can be simulated
     again alone, and gives the same result.
   Phase 0: the only track generator is "None" (no tracks), so the events are empty. The later phases fill the tables
   in RICHSimRunEvent, in this order: tracks -> radiator segments -> photons -> hits -> pixels.
   Code style: plain Wolfram Language with detailed comments (design section 10).
   Load with LoadRICHCase["sim"]. Written directly as .wl (no native copy). No Print at load.
   Tests: tests/SimTests.wlt.
   2026-12-17: rewritten in plain style (the owner's recommendation, design section 10); same functions. *)

BeginPackage["RICHSimEvent`", {"RICHSimCore`", "RICHSimExperiments`"}];

RICHSimRunConfiguration::usage = "RICHSimRunConfiguration[experiment, detector, variant] gives the run configuration \
(docs/SIMULATION_DESIGN.md, section 7): a JSON-compatible Association with everything the simulation core needs, \
copied from $RICHSimExperiments (placement, field in the detector frame, radiator, sensor). Options: \"Events\" (1), \
\"RunSeed\" (20261217, an integer from 0 to 2^64 - 1).";
RICHSimRunEvent::usage = "RICHSimRunEvent[configuration, i] simulates event i (1 <= i <= configuration[\"Events\"]) \
and gives its event record <|\"EventID\", \"Seed\", \"Tracks\", \"Photons\", \"Hits\", \"Pixels\"|>. It depends only \
on the configuration and i. Phase 0: no tracks are generated, so the tables are empty.";
RICHSimRun::usage = "RICHSimRun[configuration] simulates the events 1 to configuration[\"Events\"] and gives the run \
record <|\"Configuration\", \"Events\", \"EventSeconds\"|>.";

RICHSimRunConfiguration::unknown = "Unknown `1` `2`; known: `3`.";
RICHSimRunConfiguration::notinuse = "Experiment `1` is not in use (InUse -> False in $RICHSimExperiments).";
RICHSimRunConfiguration::incomplete = "Detector `1` of `2` has no placement yet (Rotation, TranslationMm).";
RICHSimRunConfiguration::opt = "Option `1` must be `2`; got `3`.";
RICHSimRunEvent::config = "Not a run configuration of schema version `1` (made by RICHSimRunConfiguration).";
RICHSimRunEvent::index = "The event index must be an integer from 1 to `1`; got `2`.";

Begin["`Private`"];

(* the keys of a run configuration, in this order (design section 7) *)
configurationKeys = {"SchemaVersion", "Experiment", "Detector", "Variant", "Events", "RunSeed", "Generator",
  "Optics", "LossMode", "Radiator", "Sensor", "Rotation", "TranslationMm", "FieldDirection", "FieldMagnitudeT"};

(*=========================================================================*)
(* RUN CONFIGURATION                                                       *)
(*=========================================================================*)
(* RICHSimRunConfiguration[experiment, detector, variant, options]: the run configuration.
   Inputs: the names of an experiment, a detector and a variant of $RICHSimExperiments; options "Events" (number of
   events, a positive integer) and "RunSeed" (an integer from 0 to 2^64 - 1).
   Output: an Association with the keys configurationKeys (strings, numbers, lists, Associations, Null only, so
   RICHSimToJSON can write it); $Failed and a message when an input is wrong.
   The field direction is turned into the detector frame, where the core works.
   Example: RICHSimRunConfiguration["LHCb", "RICH1", "LHCb22Upg1", "Events" -> 10]. *)
Options[RICHSimRunConfiguration] = {"Events" -> 1, "RunSeed" -> 20261217};

RICHSimRunConfiguration[experiment_String, detector_String, variantName_String, OptionsPattern[]] := Module[
  {exp, det, var, nEvents, runSeed, fieldInDetectorFrame},
  nEvents = OptionValue["Events"];
  runSeed = OptionValue["RunSeed"];

  (* the experiment: known, and in use *)
  exp = Lookup[$RICHSimExperiments, experiment, None];
  If[! AssociationQ[exp],
    Message[RICHSimRunConfiguration::unknown, "experiment", experiment, Keys[$RICHSimExperiments]];
    Return[$Failed]];
  If[! TrueQ[exp["InUse"]],
    Message[RICHSimRunConfiguration::notinuse, experiment];
    Return[$Failed]];

  (* the detector and the variant *)
  det = RICHSimDetectorEntry[experiment, detector];
  If[MissingQ[det],
    Message[RICHSimRunConfiguration::unknown, "detector", detector, Keys[exp["Detectors"]]];
    Return[$Failed]];
  var = RICHSimVariantEntry[experiment, detector, variantName];
  If[MissingQ[var],
    Message[RICHSimRunConfiguration::unknown, "variant", variantName, Keys[det["Variants"]]];
    Return[$Failed]];
  If[det["Rotation"] === Null || det["TranslationMm"] === Null,
    Message[RICHSimRunConfiguration::incomplete, detector, experiment];
    Return[$Failed]];

  (* the options *)
  If[! (IntegerQ[nEvents] && nEvents >= 1),
    Message[RICHSimRunConfiguration::opt, "\"Events\"", "a positive integer", nEvents];
    Return[$Failed]];
  If[! (IntegerQ[runSeed] && 0 <= runSeed < 2^64),
    Message[RICHSimRunConfiguration::opt, "\"RunSeed\"", "an integer from 0 to 2^64 - 1", runSeed];
    Return[$Failed]];

  (* the field direction, from the experiment frame to the detector frame (a direction: no translation) *)
  fieldInDetectorFrame = RICHSimToDetector[det["Rotation"], {0, 0, 0}, exp["FieldDirection"]];

  <|"SchemaVersion" -> $RICHSimSchemaVersion,
    "Experiment" -> experiment, "Detector" -> detector, "Variant" -> variantName,
    "Events" -> nEvents, "RunSeed" -> runSeed,
    "Generator" -> <|"Type" -> "None"|>,      (* Phase 0: no tracks; the particle gun comes in Phase 2 *)
    "Optics" -> "None",                      (* Phase 2: "Toy"; Phase 3: "Exact"; Phase 4: "Optica" *)
    "LossMode" -> "Analogue",                (* every loss as a random trial where it happens (plan section 5.10) *)
    "Radiator" -> var["Radiator"], "Sensor" -> var["Sensor"],
    "Rotation" -> det["Rotation"], "TranslationMm" -> det["TranslationMm"],
    "FieldDirection" -> fieldInDetectorFrame,
    "FieldMagnitudeT" -> exp["FieldMagnitudeT"]|>
];

(* True for an Association made by RICHSimRunConfiguration (or read back from its JSON) *)
configurationQ[c_] := AssociationQ[c] && Keys[c] === configurationKeys &&
  c["SchemaVersion"] === $RICHSimSchemaVersion && IntegerQ[c["Events"]] && IntegerQ[c["RunSeed"]];

(*=========================================================================*)
(* EVENT LOOP                                                              *)
(*=========================================================================*)
(* RICHSimRunEvent[configuration, i]: event i of the run.
   Output: <|"EventID" -> i, "Seed" -> the event seed, "Tracks", "Photons", "Hits", "Pixels" -> tables|>.
   All its random numbers are drawn after SeedRandom[event seed], so the event depends only on the configuration and
   on i: event 7 is the same whether it is simulated alone or in a run of 1000 events.
   Example: RICHSimRunEvent[RICHSimRunConfiguration["LHCb", "RICH1", "LHCb22Upg1"], 1]. *)
RICHSimRunEvent[configuration_, i_] := Module[{seed, tracks, photons, hits, pixels},
  If[! configurationQ[configuration],
    Message[RICHSimRunEvent::config, $RICHSimSchemaVersion];
    Return[$Failed]];
  If[! (IntegerQ[i] && 1 <= i <= configuration["Events"]),
    Message[RICHSimRunEvent::index, configuration["Events"], i];
    Return[$Failed]];

  seed = RICHSimEventSeed[configuration["RunSeed"], i];

  RICHSimWithSeed[seed,
    (* Phase 0: generator "None", no tracks, so every table is empty.
       Phases 1-5 fill them here: tracks (generator) -> radiator segments -> photons -> hits -> pixels. *)
    tracks = RICHSimEmptyTable["Tracks"];
    photons = RICHSimEmptyTable["Photons"];
    hits = RICHSimEmptyTable["Hits"];
    pixels = RICHSimEmptyTable["Pixels"]
  ];

  <|"EventID" -> i, "Seed" -> seed, "Tracks" -> tracks, "Photons" -> photons, "Hits" -> hits, "Pixels" -> pixels|>
];

(* RICHSimRun[configuration]: all the events of the run, one after the other.
   Output: <|"Configuration" -> configuration, "Events" -> {event records}, "EventSeconds" -> {time of each event}|>.
   The times are kept apart from the event records, which therefore depend only on the configuration. *)
RICHSimRun[configuration_] := Module[{events, seconds, time, event, i},
  If[! configurationQ[configuration],
    Message[RICHSimRunEvent::config, $RICHSimSchemaVersion];
    Return[$Failed]];
  events = {};
  seconds = {};
  Do[
    {time, event} = AbsoluteTiming[RICHSimRunEvent[configuration, i]];
    AppendTo[events, event];
    AppendTo[seconds, time],
    {i, 1, configuration["Events"]}];
  <|"Configuration" -> configuration, "Events" -> events, "EventSeconds" -> seconds|>
];

End[];
EndPackage[];
