(* ::Package:: *)

(* GeometricalOpticsTests.wlt -- tests of src/geometricalOptics.wl (docs/GEOMETRICAL_OPTICS_REVIEW.md).
   Created 2026-12-24. Fast, no Optica.
   hitAfterMirror (the hit of a photon on a plane after a spherical mirror) against:
     - an exact ray trace written here, step by step: mirror point, reflected direction, crossing of the plane;
     - the formulas of geometrical optics for a photon parallel to the axis, and for a photon in a plane with the axis.
   Lengths in mm. The origin is the centre of curvature of the mirror. *)

Get[FileNameJoin[{DirectoryName[$InputFileName], "RegressionHelpers.wl"}]];

(* the package needs rich`, base` and statDataAnal`. It has many public short names (a, b, f, r, ...) and it changes
   $Assumptions: the Block keeps both away from the other tests, so its functions are called here with the full name.
   Its short names give shadowing messages (::shdw) here: only these are silenced, any other message makes the test fail *)
VerificationTest[
  RICHRegression`LoadProjectForTests[];
  Block[{Global`$RICHProjectManagedLoad = True, Print = (Null &), $ContextPath = $ContextPath, $Assumptions = $Assumptions},
    Quiet[Get[FileNameJoin[{RICHRegression`$ProjectRoot, "src", "geometricalOptics.wl"}]], General::shdw]];
  Length[DownValues[geometricalOptics`hitAfterMirror]],
  1,
  TestID -> "geometricalOptics-loads"
]

(* the exact trace. The mirror point: |goStart + goPath*u| = goR, the solution after the start *)
goTrace[start_, dir_, rMirr_, normal_, pointOfPlane_] := Module[{u, path, mirr, mirrNormal, refl},
  u = Normalize[dir];
  path = -start . u + Sqrt[(start . u)^2 - start . start + rMirr^2];
  mirr = start + path*u;
  mirrNormal = Normalize[mirr];
  refl = u - 2*(u . mirrNormal)*mirrNormal;
  mirr + refl*((pointOfPlane - mirr) . normal)/(refl . normal)];

{goR, goF} = {3650., 1700.};

(* 200 random photons and tilted planes: starts up to 500 mm from the axis, photons and planes tilted by up to about 25 degrees.
   The directions and the normals are not unit vectors: the function takes any length *)
goPhotons = BlockRandom[SeedRandom[20261224];
  Table[{RandomReal[{-300, 300}, 3] + {0, 0, 1500}, {RandomReal[{-0.3, 0.3}], RandomReal[{-0.3, 0.3}], 1},
    {RandomReal[{-0.3, 0.3}], RandomReal[{-0.3, 0.3}], 1}, RandomReal[{-100, 100}, 3] + {0, 0, goF}}, {200}]];
VerificationTest[
  Max[Map[Norm[geometricalOptics`hitAfterMirror[#[[1]], #[[2]], goR, #[[3]], #[[3]] . #[[4]]] -
      goTrace[#[[1]], #[[2]], goR, #[[3]], #[[4]]]] &, goPhotons]] < 1.*^-9,
  True,
  TestID -> "hitAfterMirror-exact-trace"
]

(* photon parallel to the axis, at the distance d from it: i is the angle of incidence, Sin[i] = d/R. The reflected photon makes
   the angle 2 i with the axis and crosses it at R/(2 Cos[i]) from the centre *)
VerificationTest[
  Module[{hit, expected},
    hit = Map[geometricalOptics`hitAfterMirror[{#, 0., 1500.}, {0., 0., 1.}, goR, {0, 0, 1}, goF] &, {0., 1., 200., 800.}];
    expected = Map[Function[d, With[{i = ArcSin[d/goR]}, {(goF - goR/(2*Cos[i]))*Tan[2*i], 0., goF}]], {0., 1., 200., 800.}];
    Max[Abs[hit - expected]] < 1.*^-9],
  True,
  TestID -> "hitAfterMirror-parallel-to-the-axis"
]

(* photon in a plane that contains the axis: the formula of geometricalOptics.nb, section Prequel (meridRaySol). The photon starts
   at z = 0, at the distance h from the axis, with the angle alpha; screen at z = R/2 *)
VerificationTest[
  Module[{meridional, angles, heights, hit, expected},
    meridional[alpha_, h_] := With[{i = ArcSin[h*Cos[alpha]/goR]},
      h*goR/(2*h*Cos[i]*Sin[alpha] - goR*Cos[2*i]) + goR/2*Tan[alpha + 2*i]];
    angles = {0.3, 0.7, 0.1}; heights = {-500., -1700., 250.};
    hit = Table[geometricalOptics`hitAfterMirror[{0., heights[[k]], 0.}, {0., Sin[angles[[k]]], Cos[angles[[k]]]}, goR, {0, 0, 1}, goR/2], {k, 3}];
    expected = Table[{0., meridional[angles[[k]], heights[[k]]], goR/2}, {k, 3}];
    Max[Abs[hit - expected]] < 1.*^-9],
  True,
  TestID -> "hitAfterMirror-meridional"
]

(* photon parallel to the plane before the mirror: the short form of the notebook divides by 0, the function does not *)
VerificationTest[
  Module[{start = {100., -50., 1500.}, dir = {0.2, 0.1, 1.}, normal, pointOfPlane = {300., 0., 0.}},
    normal = Cross[dir, {0., 1., 0.}];
    Norm[geometricalOptics`hitAfterMirror[start, dir, goR, normal, normal . pointOfPlane] -
      goTrace[start, dir, goR, normal, pointOfPlane]] < 1.*^-9],
  True,
  TestID -> "hitAfterMirror-parallel-to-the-plane"
]
