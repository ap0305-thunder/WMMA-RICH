# Paraxial (ABCD) matrix of an optics run

Created 2026-12-23 (owner's request). Code: `src/paraxialMatrixOptics.wl`; called from `optics.nb`, section SINGLE
HIGH-MOMENTUM TRACK PERFORMANCE > PARAXIAL MATRIX, after the ray trace; tests: `tests/ParaxialTests.wlt`.
Report with the formulas, a worked example and the use (2026-12-24): `docs/paraxial-report/paraxial-matrix.pdf`.

## What it does

For each track and primary mirror (L, H; M for the non-split optics) it takes the *central ray*: from the mean emission
point of the photons of that track and mirror that reach the focal surface, in their mean direction. Close to this ray the
optics is linear:

    position at the screen  = A . (sideways displacement) + B . (change of direction)
    direction at the screen = C . (sideways displacement) + D . (change of direction)

A, B, C, D are 2x2 matrices: direction 1 in the plane where the mirrors are tilted (x-y of Optica), direction 2 across it.
Positions are measured in the plane perpendicular to the central ray at its hit on the screen.

- **Focus.** Light with the same direction from different positions meets where A = 0. At a distance s beyond the screen
  A becomes A + s C; the two foci are the solutions of Det[A + s C] = 0. Negative: before the screen.
- **Astigmatism**: the distance between the two foci. Moving the screen cannot remove it.
- **Best screen move**: the s that makes the sum of the squares of A + s C smallest, for that track and mirror alone.
- **Focal lengths**: 1/(singular values of C).
- **Emission-point error on thetaC**: a photon emitted 1 mm farther along the track is displaced sideways by q; its angle
  changes by Inverse[B] . A . q, and the part along q is the change of thetaC. Times L/Sqrt[12] (L: the length of track with
  emission), in absolute value, averaged over the photons: the definition of the focusing error of `doEvalOpticsPerformance`,
  so the two rows compare directly. L is the length for all the photons of the track, also when the mirror gets only a part
  of the emission points (H of the split optics), as in `doEvalOpticsPerformance`.
- **Second order** (2026-12-23, owner's request, for H: shorter radius, angle of incidence about 12 degrees). Still one central
  ray and one set of coefficients for each track and mirror, but A and B change linearly with alpha, the direction of the
  photon with respect to the central ray (up to about 50 mrad): A + dA . alpha, B + dB . alpha. dA, dB: the second
  derivatives position x direction and direction x direction, from 24 more rays (5 mm, 5 mrad), traced with the others.
  The term position x position is left out (small displacements).

## The matrix as formulas

Added 2026-12-24: `matrixAfterMirror[strt, dir, rMirr, norm, hPlane]` in `src/geometricalOptics.wl`, with the arguments of
`hitAfterMirror`. One spherical mirror and a flat screen, with any tilt; flat mirror and quartz window: see the section below. No ray trace.

R: mirror radius; i: angle of incidence, c = Cos[i]; L: path from the start to the mirror; d: path from the mirror to the screen.
Direction 1 is in the plane of incidence, on the side of the normal of the mirror; direction 2 is across it.

- **Powers**: p1 = 2/(R c), p2 = 2 c/R.
- **First order**, in each direction: A = 1 - d p, B = L + d - L d p, C = -p, D = 1 - L p.
- **Foci** from the mirror: R c/2 and R/(2 c), whatever L is. **Astigmatism**: (R/2) Sin[i]^2/c.
- **Best screen distance** for one track: d = (R/2) c (1 + c^2)/(1 + c^4).
- **Second order**, screen perpendicular to the central ray, k = 2 Sin[i]/R^2 (zero at normal incidence); the first index is the
  position, the others the displacement and the direction (dA) or the two directions (dB); the elements not listed are zero:

```
dA[1,1,1] =  k (L d + (L - d) R c)/c^3
dA[1,2,2] =  k (L d (1 + 2 c^2) - (L + d) R c)/c
dA[2,1,2] = -k (L d - (L - d) R c)/c
dA[2,2,1] = -k (L d - (L + d) R c)/c
dB[1,1,1] =  k L (L d + (L - 2 d) R c)/c^3
dB[1,2,2] =  k L (L d (1 + 2 c^2) - (L + 2 d) R c)/c
dB[2,1,2] =  dB[2,2,1] = k L^2 (R c - d)/c
```

- **Tilted screen**: the position changes by -(t . x) * slope; t: tangents of the tilt in the two directions, x: first-order
  position, slope: first-order direction at the screen.

Checks: numerical derivatives of `hitAfterMirror` (equal to rounding); `paraxialMatrix` and `paraxialSecondOrder` (within their finite
steps); the tests in `tests/GeometricalOpticsTests.wlt`. Emission-point error on thetaC of single RICH1 tracks of
`geometricalOptics.nb`, averaged over the ring (mrad; emission along 1 m, thetaC = 50 mrad, screen of the definition):

| Track {V, H} (rad) | i (degrees) | Foci from the screen (mm) | Exact | First order | Second order |
|---|---|---|---|---|---|
| Upg2 {0.05, 0} | 1.7 | +3.5, +5.8 | 0.006 | 0.010 | 0.010 |
| Upg2 {0.05, 0.3} | 10.2 | -0.3, +82.4 | 0.093 | 0.088 | 0.099 |
| 2022 {0.05, 0} | 16.0 | -81.4, +63.0 | 0.209 | 0.201 | 0.206 |
| 2022 {0.05, 0.3} | 17.5 | -46.9, +125.5 | 0.256 | 0.255 | 0.259 |
| 2022 {0.124, 0} | 17.7 | -51.1, +126.2 | 0.260 | 0.260 | 0.262 |
| 2022 {0.25, 0} | 20.4 | +18.4, +255.4 | 0.570 | 0.579 | 0.579 |
| 2022 {0.25, 0.3} | 21.4 | +59.9, +321.0 | 0.820 | 0.829 | 0.828 |

The Upg2 screen is at z = 2584.6 mm from the centre of curvature; the table in `docs/GEOMETRICAL_OPTICS_REVIEW.md` has it at R/2, 3.7 mm
before.

## Best screen for many tracks

Added 2026-12-24: `bestScreen[tracks, chrAngle, emisLen, rMirr, norm, pntCen, axis]` in `src/geometricalOptics.wl`. One flat screen for
all the tracks, moved along its normal and turned around `axis`, through its centre (`None`: only moved); the mirror is fixed. It
minimises the quadratic mean over the tracks, with equal weights (owner's choice), of the emission-point error on thetaC
(`emissionPointError`: exact tracing, no matrix approximation). About 4 s for 5 tracks.

Geometries of `geometricalOptics.nb`, thetaC = 50 mrad, emission along 1 m. All the moves are away from the mirror. The tilt is in the
vertical plane; for 2022 it moves the side of the large V farther away.

| Tracks {V, H} (rad) | Now (mrad) | Move only | Move and tilt |
|---|---|---|---|
| 2022: the 5 of the table above | 0.485 | 69 mm: 0.362 | 68 mm, 19 degrees: 0.312 |
| 2022: V 0.05, 0.124, 0.25 with H 0, 0.15, 0.3 | 0.453 | 67 mm: 0.343 | 62 mm, 16 degrees: 0.304 |
| 2022: the same without V = 0.25 | 0.273 | 26 mm: 0.258 | 27 mm, 2 degrees: 0.258 |
| Upg2: V 0.05 with H 0, 0.1, 0.2, 0.3 | 0.053 | 14 mm: 0.045 | 13 mm, -3 degrees: 0.045 |
| Upg2: V 0.025, 0.05, 0.1 with H 0, 0.15, 0.3 | 0.058 | 16 mm: 0.049 | 16 mm, 0 degrees: 0.049 |

The errors of the 5 tracks of 2022 (mrad); the last column: the best distance for that track alone, no tilt.

| Track {V, H} | Now | Moved and tilted | Alone |
|---|---|---|---|
| {0.05, 0} | 0.208 | 0.244 | 0.204 |
| {0.05, 0.3} | 0.257 | 0.269 | 0.242 |
| {0.124, 0} | 0.260 | 0.282 | 0.248 |
| {0.25, 0} | 0.570 | 0.346 | 0.328 |
| {0.25, 0.3} | 0.820 | 0.393 | 0.359 |

- 2022: the gain comes almost only from the tracks at the edge (V = 0.25). For the others the present screen is already close to the
  best: their error is set by the astigmatism. So the result depends on the weights.
- The minimum is flat in the tilt: between 10 and 25 degrees the mean changes by about 3 %.
- With the tilt the light reaches the 2022 screen at 13 to 21 degrees from its normal; now at 0 to 3 degrees.
- Upg2: little to gain. It is a compromise: {0.05, 0} goes from 0.006 to 0.030 mrad, {0.05, 0.3} from 0.093 to 0.075.
- The flat mirror and the quartz window: next section. Not included: size of the mirrors and of the screen, the other errors (pixel, chromatic).

## Flat mirror and quartz window

Added 2026-12-24, in `src/geometricalOptics.wl`:

- `mirrorImage[pnt, cenFlat, normFlat]`: the image in a flat mirror. The real screen is replaced by its image (the virtual screen); the
  hit found there is brought back with the same function. For 2022 the image of the real screen centre is {y, z} = {1113.782, 520.992} mm,
  the virtual screen of `geometricalOptics.nb`.
- `plate = {normal, thickness, index of the window / index of the gas}`: the quartz window. The photon leaves it parallel to itself, shifted
  by `windowShift[dir, plate]`; the distance of the window from the screen does not matter.
- `hitAfterMirrorWindow[strt, dir, rMirr, norm, hPlane, plate]`: the hit with the window, exact.
- `matrixAfterMirrorWindow[...]`, same arguments: A becomes A + W . C, B becomes B + W . D. For light perpendicular to the window
  W = -thickness (1 - 1/n): the foci move farther by 2.55 mm for 8 mm of quartz. First order only: no `dA`, `dB`.
- `emissionPointError` and `bestScreen` take `plate` as last argument; without it, no window.

Checks (in `tests/GeometricalOpticsTests.wlt`): random photons in the real 2022 positions, against a trace through the two mirrors and the two
faces of the window: below 1e-9 mm; the matrix against numerical derivatives, also with a window not parallel to the screen.

The 5 tracks of 2022, window of 8 mm parallel to the screen (`optics-def-LHCb22Upg1-rich1.wl`), n = 1.4701 (400 nm), gas 1.0014:

| | Without window | With window |
|---|---|---|
| Error now (mrad) | 0.485 | 0.493 |
| Move only | 69 mm: 0.362 | 72 mm: 0.362 |
| Move and tilt | 68 mm, 19.2 degrees: 0.312 | 72 mm, 19.3 degrees: 0.311 |

- In these errors the reconstruction knows the window. If it ignores it, thetaC is too small by 0.05 mrad on average; around the ring of
  {0.25, 0.3} the shift goes from -0.135 to +0.041 mrad.
- The best screen (move and tilt) in the real positions: the centre moves by +61 mm in y and +38 mm in z, `tiltScreen` from 57.8 to 38.5
  degrees. Not checked: whether there is room for it.
- The Upg2 definition files have no window (`useQuartzPlate=False`).

## Why not FindABCDMatrix

Optica's own function gives the two matrices (in the tilt plane and across it) for a ray exactly in the tilt plane. For the
rays of real tracks, even 2 mrad out of it, its result was not usable (2026-12-23, Optica EM 5.90, split RICH1). So Optica
traces the central ray and 8 rays displaced by 1 mm or 0.5 mrad, and the matrix comes from their differences. This also
works with curved secondary mirrors and with a window. Checks: against `FindABCDMatrix` in the tilt plane (L, 120 mrad):
A within 4e-7, B within 2e-4 mm; against the exact formulas of a tilted spherical mirror (the tests).

## First results (2026-12-23, gun source, version Ale)

Split RICH1, emission-point error on thetaC (mrad):

| Track thetaY, thetaX (mrad) | Mirror | Foci from the screen: tilt plane, across (mm) | Astigmatism (mm) | Best screen move (mm) | First order | Second order | Exact (back-tracing, uniform emission) | doEvalOpticsPerformance | Second order, screen at the best |
|---|---|---|---|---|---|---|---|---|---|
| 127, 2 | H | -74, +4 | 78 | -37 | 0.189 | 0.226 | 0.222 | 0.219 | 0.091 |
| 127, 152 | H | -64, +21 | 85 | -24 | 0.157 | 0.172 | 0.166 | 0.163 | 0.103 |
| 127, 2 | L | +3, +10 | 7 | +7 | 0.015 | 0.023 | 0.018 | 0.018 | 0.009 |
| 2, 152 | L | +27, +3 | 24 | +15 | 0.028 | 0.030 | 0.029 | 0.029 | 0.020 |
| 127, 152 | L | +29, +1 | 28 | +15 | 0.029 | 0.039 | 0.036 | 0.036 | 0.019 |

- H, track 1: the second order equals a separate matrix for each azimuth to 0.002 mrad (0.10 to 0.27 mrad around the ring).
- RICH2 LHCb22Upg1 (7 tracks): second order within 6 % of the exact value; astigmatism 540 to 690 mm.
- RICH1 LHCb35Upg2FTDR (3 tracks): second order 0.103, 0.071, 0.081; exact 0.118, 0.067, 0.084.

Not used to change the geometry; the screen moves are not tried in the ray trace.
