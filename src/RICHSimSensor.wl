(* ::Package:: *)
(* RICHSimSensor.wl -- quartz window, sensor plane, PDE and pixels (docs/SIMULATION_DESIGN.md, section 8). Created 2026-12-17.

   Empty until Phases 2 and 5: the package fixes the name, the load order (loader case "sim") and the dependencies.
   Planned:
   - RICHSimWindow: plane fused-silica plate (Snell, Fresnel at both faces, absorption);
   - RICHSimDetect: PDE and constant factors, from the tables of RICHSimYield;
   - RICHSimPixelize: pixel layout, local {u, v} -> {module, pixel} (the plan's RICHSimDetector.wl, renamed:
     "detector" now means RICH1, RICH2, ... in the experiment registry).
   Layer: core (design section 2); C++ counterpart: sensor.h.
   Written directly as .wl (no native copy). No Print at load. Tests: tests/SimTests.wlt. *)

BeginPackage["RICHSimSensor`", {"RICHSimCore`"}];

Begin["`Private`"];

End[];
EndPackage[];
