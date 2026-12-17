(* ::Package:: *)
(* RICHSimOptics.wl -- optics options Toy and Exact (docs/SIMULATION_DESIGN.md, section 8). Created 2026-12-17.

   Empty until Phases 2 and 3: the package fixes the name, the load order (loader case "sim") and the dependencies.
   Planned:
   - system description (spheres, quadrics, planes, apertures; integer surface codes, parameter vectors);
   - RICHSimTracePhotons[system, photons, option]: hits on the sensor plane and photon status, option "Toy"
     (ideal focusing) or "Exact" (sequential tracer). The Optica option (RICHSimOptica.wl, Phase 4) has the
     same signature.
   Layer: core (design section 2); C++ counterpart: optics.h.
   Written directly as .wl (no native copy). No Print at load. Tests: tests/SimTests.wlt. *)

BeginPackage["RICHSimOptics`", {"RICHSimCore`"}];

Begin["`Private`"];

End[];
EndPackage[];
