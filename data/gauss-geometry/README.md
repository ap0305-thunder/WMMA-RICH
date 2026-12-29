# Gauss RICH1 and RICH2 geometry, Rich_Run5_v4 and Rich_Run5_v3 (2026-12-27)

First RICH1 of Rich_Run5_v4 (the Run 3 optics, idealised), then RICH1 of Rich_Run5_v3 (the FTDR-like optics), then RICH2 (one geometry for both).

The optics and photodetector planes of the LHCb simulation (Gauss), as the DD4hep description builds them,
in a form comparable with the Optica optics-def files of this project.

## Source
- LHCb Detector project, branch `Rich-Run3-Run5-StackGlue-August29-2026`, commit `3d783238a5e0a06952d598a3aaf3c9476ff6e7b7`,
  `compact/components/Rich/Rich_Run5_v4/Rich1` (XML) and `Detector/Rich1` (C++ builder).
- The same RICH1 files are on `rich-run5-on-master` and `Rich-Run3-Run5-R1MS-May6-2024`; `Rich_Run5_v5` has the same RICH1 numbers.
- Method: the XML constants evaluated in include order (comments removed; mm, rad); the placements composed as
  `dd4hep::xml::createTransformation` does; the PMT array as `RichPmtGeoAux::CreateRich1Pmt*Transforms`.
  Not cross-checked against a DD4hep dump of the built geometry.
- Rotations: `dd4hep::RotationZYX(z, y, x)` is Rx*Ry*Rz (fixed axes, Z first; checked in the ROOT source, `3DConversions.cxx`). The first version of the
  script had Rz*Ry*Rx. For RICH1 that moved only the outlines of the spherical segments (up to 5.5 mm in v4, 1.7 mm in v3); the radii, the centres of
  curvature, the flat, the windows and the PMTs were right. The files and numbers here are the corrected ones.

## Files
- `gauss-Rich_Run5_v4-rich1-geometry_2026-12-27.wl`: data only, `Get` returns an Association (LHCb frame, mm):
  the 4 spherical-mirror quadrants, the 16 flat-mirror segments, the 2 gas quartz windows, the 2 photodetector planes,
  the 1888 MaPMTs, and the 2D sections that the optics-def template uses.
- `gauss-Rich_Run5_v4-rich1-pmts_2026-12-27.csv`: the 1888 photocathode centres (u, v in the plane frame; X, Y, Z in LHCb).
- Names (2026-12-28, owner): `gauss` is the `opticsType` of the three optics-def files (before: `GaussRun5v4`, `GaussRun5v3`); the run, version,
  branch and commit are written inside each file. The three files are in `src/` since 2026-12-28; the data stay here.
- `optics-def-LHCb22Upg1-rich1-gauss.wl`: `optics-def-LHCb22Upg1-rich1.wl` with its parameter section replaced by
  the Gauss values (top half; the template's x is the LHCb y). `detectors.wl` finds it from
  its name (optics `LHCb22Upg1`, `opticsType` `gauss`), no line to add.
- `gauss-Rich_Run5_v3-rich1-geometry_2026-12-27.wl`, `gauss-Rich_Run5_v3-rich1-pmts_2026-12-27.csv`: the same data for Rich_Run5_v3.
- `optics-def-LHCb35Upg2FTDR-rich1-gauss.wl`: the same template with the Rich_Run5_v3 values (optics `LHCb35Upg2FTDR`,
  `opticsType` `gauss`). Below the parameters it is the Upgrade I file, because that one has the quartz window.
- `gauss-Rich_Run5_v4-rich2-geometry_2026-12-27.wl`, `gauss-Rich_Run5_v4-rich2-pmts_2026-12-27.csv`: the same data for RICH2: 56 hexagons of the
  spherical mirror, 40 segments of the secondary mirror, windows, planes, 1152 MaPMTs.
- `optics-def-LHCb22Upg1-rich2-gauss.wl`: `optics-def-LHCb22Upg1-rich2.wl` with the Gauss values (side x > 0; the template's x is the LHCb x).
- `extract_gauss_rich1_geometry.py`, `extract_gauss_rich2_geometry.py`: the scripts that write the geometry, PMT and template-parameter files
  (the second imports the first).

## Against optics-def-LHCb22Upg1-rich1.wl (top half, (z, y) in mm)
| | Gauss Rich_Run5_v4 | Upgrade I file |
|---|---|---|
| primary radius | 3650.0 | 3650 |
| primary centre of curvature | (-1493.286, 932.897) | (-1493.285, 932.897) |
| primary section x = 0, ends | (2037.417, 7.35) to (2145.634, 648.713) | (2035.483, 0) to (2145.001, 640.707) |
| primary size (section x third dim) | 650.427 x 1485.62 | 650 x 1500 |
| flat tilt (rad) | 0.25656 | 0.25656 |
| flat reflecting face, ends | (1107.473, 1194.156) to (1331.555, 340.06) | (1099.242, 1191.994) to (1323.307, 337.896) |
| flat plane n.r | 1374.159 (segments +0.04 to +0.07) | 1365.736 |
| flat size | 883.003 x 1489 | 883 x 1489 |
| photocathode plane centre | (1641.417, 1407.716) | (1641.417, 1407.716) |
| photocathode plane normal | (0, 0.846193, 0.532877) | the same |
| quartz window | 6 mm, entry face -395.9 from the photocathode plane, centre 49.4 off axis along the plane | 8 mm at -200 |

The flat mirror of the Upgrade I file passes through the point that Gauss calls `Rh1Mirror2BotCornerOfTopMirr`
(337.896, 1323.307), the upstream corner of the 11 mm mirror holder; Gauss places its nominal reflecting plane
0.5*(11+6) - 0.077 = 8.42 mm further along the normal.

## What the 2D template does not hold
- Primary: 2 x 2 quadrants of 740.1 x 650.4 on one sphere per half; the halves leave 14.7 mm around y = 0 and a
  hole of radius 63.98 mm at the beam pipe. The inner edges of Q0 and Q1 are at x = 0.6
  and -1.4 at the bottom, 6.5 and -6.8 at the top.
- Flat: 2 x 4 segments of 370 x 440 x 6 mm, 3 mm gaps, each a sphere of radius 632.6 to 2654.1 m.
- Photodetector: 1888 MaPMTs (944 per half), 6 x 11 modules per half (pitch 224 x 56.5), the two outer-row corner modules
  empty and the edge columns with 3 of 4 ECs; 8 x 8 pixels of 2.875 mm (23 mm active) on the inner face of a 0.8 mm window.

## Against the Run 3 description (Detector master `dce41ded4`, `trunk` = `2025-v00.01`)
Rich_Run5_v4 idealises the mirrors: one centre (0, +/-932.897, -1493.286) and R = 3650 for all quadrants (trunk: per-quadrant
centres, e.g. (0.08, 932.82, -1502.55), R = 3658.2 to 3661.5); flat segment radii 632.6 to 2654.1 m (trunk: 211.3 to 774.7 m) and no
flat-quadrant tilts (trunk: up to 0.84 mrad); MaPMT anode 25 mm (trunk 23) and new pixel parameters. Flat position, photodetector plane
and quartz window: the same numbers.

## Rich_Run5_v3 against optics-def-LHCb35Upg2FTDR-rich1.wl (top half, (z, y) in mm)
Same branch, commit and method, `compact/components/Rich/Rich_Run5_v3/Rich1`, with the beam-pipe constants of
`compact/components/Pipe/proto-run5-v00.00` (the version named in `compact/run5/Rich/v3/trunk/versions.xml`).
| | Gauss Rich_Run5_v3 | FTDR file (first design, 2026-12-20) |
|---|---|---|
| primary radius | 3800.0 | 3650 |
| primary centre of curvature | (-1653.112, 529.271) | (-1490.558, 325.635) |
| primary axis to z (degrees) | 3.02 | 0.01 |
| primary section x = 0, ends | (2110.596, 5.34) to (2144.813, 654.839) | (2144.888, 0) to (2145.001, 650) |
| primary size (section x third dim) | 650.402 x 1484.52 | 650 x 1500 |
| flat normal to z (degrees) | 23.75 (0.41457 rad) | 31 |
| flat reflecting face, ends | (974.306, 869.842) to (1329.991, 61.645) | (995.9, 805.9) to (1480.1, 0.1) |
| flat plane n.r | 1242.054 (segments +0.04 to +0.07) | 1268.733 |
| flat size | 883.003 x 1489 | 940 x 1489 |
| photocathode plane centre | (1497.245, 1285.736) | (1485, 1295) |
| photocathode plane normal to z (degrees) | 63.03 | 62.5 |
| photodetector size | 621.5 x 1232 (active 616 x 1227) | 700 x 1500 |
| quartz window | 6 mm, entry face -186.1 from the photocathode plane, centre 6.8 off axis along the plane | none |

The two are different designs of the same idea (flat mirror inside the acceptance, primary mirror nearly on axis). The photodetector
planes almost coincide (12 mm in z, 9 mm in y, 0.5 degrees); the mirrors do not: Gauss tilts the primary by 3 degrees and the flat 7 degrees less.

Against Rich_Run5_v4, the XML of v3 changes only: the primary (R, centres), the flat tilt and position, the photodetector normal and
position, the quartz-window position, and materials: the flat segments are carbon fibre (v4: Simex glass) and the flat supports are gas.
Segments, gaps, segment radii and the PMT array in its plane (1888 MaPMTs) are the same.

Notes:
- The upper end of the flat (z = 974) is upstream of the nominal start of the gas, `Rh1SubMasterUpstrZLim` = 990, but inside the volume:
  the gas box runs from z = 795 to 2455 (`Rh1SubMasterZSize` = 1660 centred at 1625) less the VELO tank (radius 600, up to z = 970), the
  TT volume and other parts. The optics-def file therefore has `zBoxMin` = 970 instead of 985.
- The lower end of the flat is cut at y = 58.21 (`Rh1Mirror2BeamPipeHoleRad`), the pipe radius at z = 2210 plus 2 mm, not the one at
  the mirror (34 mm at z = 1322): the flat starts at 46 mrad.
- The flat is in the way of the tracks, and Optica does not see its back (the primary mirror is first in the component list). In an exact trace of
  104 tracks (thetaC = 52.7 mrad, emission uniform from z = 990 to the mirror, quarter ellipse of 250 x 300 mrad) the photons that cross
  the flat before the primary mirror are 20 % in v3, 32 % in the FTDR file, 0.1 % in v4 and in the Upgrade I file. Gauss loses them.

## In Optica: headless runs of optics.nb (`validation/RunOpticsCheck.wls`, 2026-12-27, in a scratch copy of the project)
MAPMT22, `gun` source, compared with the reference runs of `tests/reference/optics/`.
| | tracks with hits | hits | focusing error, mean / median (mrad) | emission-point error (mrad) | focal length (mm) |
|---|---|---|---|---|---|
| RICH1 Gauss v4 | 6 of 8 | 1088 | 0.559 / 0.552 | 0.539 | 1737 |
| RICH1 Upgrade I (reference) | 6 of 8 | 1224 | 0.526 / 0.516 | 0.505 | 1749 |
| RICH1 Gauss v3 | 6 of 8 | 953 | 0.315 / 0.332 | 0.329 | 1854 |
| RICH1 FTDR (reference) | 8 of 8 | 1466 | 0.127 / 0.116 | 0.115 | 1823 |
| RICH2 Gauss v4 | 12 of 14 | 2448 | 0.189 / 0.180 | 0.183 | 4292 |
| RICH2 Upgrade I (reference) | 12 of 14 | 2448 | 0.189 / 0.181 | 0.184 | 4297 |
- Emission-point error: emission uniform along the track, median over the tracks (quartic back-tracing).
- The means are over the tracks of each run: the FTDR file has two tracks more than v3.
- The v4 run was stopped: the kernel hung at cell 315 (MATRICES FROM THE RAYS OF THE RUN), after these numbers; cause not known. The v3 run got to the end,
  with one failure, `$Aborted` in cell 6 (run control panel).
- Both RICH1 runs had the primary mirror 1475.43 (v4) and 1481.42 (v3) wide, before the correction of the rotations: 5 mm and 1.5 mm less on each side. Not repeated.

## RICH2: Rich_Run5_v4 against optics-def-LHCb22Upg1-rich2.wl (side x > 0, (z, x) in mm)
On this branch the RICH2 of `Rich_Run5_v3`, `Rich_Run5_v4` and `trunk` (Run 3) come out of the script with the same numbers: Gauss has no FTDR-like
RICH2, so the comparison is with the Upgrade I file. Only `Rich_Run5_v5` differs (secondary mirror, gas enclosure, TORCH envelope); not extracted.
| | Gauss Rich_Run5_v4 | Upgrade I file |
|---|---|---|
| primary radius | 8600 (segments 8513 to 8654) | 8600 |
| primary centre of curvature | (3287.770, 3269.005), y = 17.4 | (3291, 3270) |
| primary section, ends | (11242.241, 0) to (11746.212, 1715.056) | (11245.062, 0) to (11705, 1491.067) |
| primary size (section x third dim) | 1787.57 x 2827.18, hexagons of 510 diagonal | 1560.39 x 2500 |
| secondary centre | (9728.794, 2041.223) | (9729, 2041) |
| secondary tilt (degrees) | 10.607 | 10.598 |
| secondary size | 1649 x 1912 | 1642.01 x 2000 |
| photocathode plane centre | (10754.738, 3889.807), y = 10.3 | (10761, 3892) |
| photocathode plane normal to z (rad) | 1.06512 | 1.065 |
| photodetector size | 678 x 1344 (active 672.5 x 1336.5) | 682 x 1500 |
| quartz window | 6 mm, entry face -44.8 from the photocathode plane | 8 mm at -200 |
| gas along z | 9497.35 to 11829.35 | 9450 (9578 until 2026-12-29) to 11705 |

The two are the same optics. Gauss puts it at the survey position, and its photocathode plane is 4.95 mm nearer to the mirrors along the normal
(survey offsets of the panel included).

What the 2D template does not hold:
- y: Gauss tilts the whole RICH2 by 2.935 mrad about x and shifts the panels by about +15 mm in y.
- Spherical mirror: 2 x 28 hexagons (8 are halves, at x = 0), each with its own radius; the centre of curvature is moved so that the segment stays on the
  nominal sphere (its centre within 0.9 mm).
- Secondary mirror: 2 x 20 segments of 410 x 380 mm, 3 mm gaps, spheres of radius 70.7 to 96.4 m with parallel axes: at its edge a segment is inclined by up to 2.9 mrad.
- Photodetector: per side 12 active columns x 6 rows; the 2 central rows have 1-inch MaPMTs (384 per side, pixels of 2.875 mm), the 4 outer rows 2-inch ones
  (192 per side, pixels of 6 mm).

Exact trace (156 tracks, thetaC = 30.5 mrad, emission uniform from z = 9578 to the mirror; 2D RMS of the emission-point spread on the plane, focal length 4300 mm):
0.267 mrad for the Upgrade I file, 0.267 for the Gauss template, 0.267 with the 3D planes of Gauss (image 1.7 mm lower in y). With the single segments
it is 0.59 mrad, nearly all from the secondary (0.27 with only the primary segmented): the slope changes inside a segment, and jumps for the photons that change
segment along the track. The template leaves this out; a reconstruction that knows the segments can correct part of it. In all the cases every photon reaches the photodetector.
