(* ::Package:: *)
(* RICHSimAnalysis.wl -- analysis of simulated runs (docs/SIMULATION_DESIGN.md, section 8). Created 2026-12-17.

   Empty until Phase 2 onwards: the package fixes the name, the load order (loader case "sim") and the dependencies.
   Planned:
   - hit maps, rings per track, photon counts, hit spreads by source (chromatic, emission point, pixel, field),
   - comparisons between the optics options and with the oracles of the plan (section 8).
   Layer: Wolfram only (design section 2); C++ counterpart: none (ROOT or Python).
   Written directly as .wl (no native copy). No Print at load. Tests: tests/SimTests.wlt. *)

BeginPackage["RICHSimAnalysis`", {"RICHSimCore`"}];

Begin["`Private`"];

End[];
EndPackage[];
