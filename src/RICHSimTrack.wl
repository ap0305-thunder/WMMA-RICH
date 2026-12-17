(* ::Package:: *)
(* RICHSimTrack.wl -- tracks in the magnetic field (docs/SIMULATION_DESIGN.md, section 8). Created 2026-12-17.

   Empty until Phase 1: the package fixes the name, the load order (loader case "sim") and the dependencies.
   Planned:
   - RICHSimHelixPoint: exact helix of a charged track in a constant field;
   - RICHSimRadiatorSegments: the radiator segment of a curved track, from the intersections of the helix with the
     radiator surfaces (root finding along the arc length; plan section 5.5);
   - hooks for multiple scattering in the gas (Phase 6).
   Layer: core (design section 2); C++ counterpart: track.h.
   Written directly as .wl (no native copy). No Print at load. Tests: tests/SimTests.wlt. *)

BeginPackage["RICHSimTrack`", {"RICHSimCore`"}];

Begin["`Private`"];

End[];
EndPackage[];
