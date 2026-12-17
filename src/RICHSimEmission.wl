(* ::Package:: *)
(* RICHSimEmission.wl -- Cherenkov emission along the track (docs/SIMULATION_DESIGN.md, section 8). Created 2026-12-17.

   Empty until Phase 1: the package fixes the name, the load order (loader case "sim") and the dependencies.
   Planned:
   - RICHSimEmit: number of photons (Poisson), emission points uniform in arc length, photon energy from the
     beta = 1 spectrum with the beta-dependent acceptance (plan section 6), Cherenkov angles, direction around the
     local tangent (photon frame of design section 4), emission time and polarisation; truth ThetaC, PhiC.
   Layer: core (design section 2); C++ counterpart: emission.h.
   Written directly as .wl (no native copy). No Print at load. Tests: tests/SimTests.wlt. *)

BeginPackage["RICHSimEmission`", {"RICHSimCore`"}];

Begin["`Private`"];

End[];
EndPackage[];
