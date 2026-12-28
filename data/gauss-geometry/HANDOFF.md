# Handoff: Gauss RICH simulation, validation with a Wolfram reference model (2026-12-27)

Work done in a Claude chat (Project "RICH SW", 2026-10-15 to 2026-12-27), handed over to Claude Code.
Claude Code cannot read that chat or the Project notes: this file carries what is needed.

## Goal
The owner (EC Coordinator, LHCb RICH, INFN) wants to know what is and is not in the RICH simulation of Gauss,
which values and functions it really uses, and to validate it against a Wolfram reference model, using the
optical CAD of this project (Optica). The owner does not write C++; Wolfram is the working language.

Validation plan, 4 levels: (1) inventory of the code; (2) input tables from the Detector XML; (3) photon-by-photon
geometry check: a CSV dump of MCRichOpticalPhoton (emission point, theta, phi, energy, parent momentum, reflection
points on the spherical and flat mirrors, incidence point on the PD) re-traced with Optica; (4) physics observables.

## Where things are
- Gauss: the clone `C:\Users\Ale\Dropbox\Gauss\Gauss-git` (made 2026-10-15) is no longer there; re-clone
  `https://gitlab.cern.ch/lhcb/Gauss.git` if needed. Extracted snapshot folders `Gauss-master*`, `Gauss-RICH-*` are in `Dropbox\Gauss`.
  Refs: master 17abbf0; tag Run5-TDR-2026.08.02 (b690713); "RICH dev" `RICH-GaussOptix-lhcb-sim11-dev-Run5-From-May06-2024`
  (5f1a21c); "RICH StackGlue" `RICH-GaussOptixPhotonics-Wrt-StackGlue-Run5-From-Oct05-2026` (81f0da4).
- Detector (the geometry): clone `C:\Users\Ale\Dropbox\Gauss\Detector-git`, master dce41ded4 (2026-12-20). Master has no Run 5 RICH.
  `Rich_Run5_v3/v4/v5` are on `origin/Rich-Run3-Run5-StackGlue-August29-2026` (3d783238a5e0); the same v4 RICH1 on
  `rich-run5-on-master` and `Rich-Run3-Run5-R1MS-May6-2024`; `Rich-Run3-Run5-R1MS-Dec15-2026` only deletes
  `Rich1/GeomParam/RichRun3TestGeomParam.xml`; `Rich_Run5_v4_SplitOptics` is different.
- `Dropbox\Gauss\geometry-extraction\`: source tarballs of the Detector files used, and the outputs.
- This folder (`data\gauss-geometry\`): the RICH1 (v4, v3) and RICH2 geometry, README with the comparisons, the two extraction scripts, this file.
- Web pages, for the owner (Claude Code cannot open them): report "RICH Simulation Software Map (Gauss)"
  https://claude.ai/code/artifact/779616b5-9ba8-405a-b044-895690bb34f1 ; sheet "RICH simulation inventory, pass A"
  https://claude.ai/artifact/J7rfHmbgDKpndKUPH4uFq3

## What the RICH simulation is (Gauss)
- Current packages, Gaussino/DD4hep: `Sim/GaussPhotonics` (Run 3, default `RichRunConfigType` "trunk") and
  `Sim/GaussOptix` (Run 5, `Rich_Run5_v3/v4/v5`; a fork of GaussPhotonics). Legacy `Sim/GaussRICH`, `Sim/GaussCherenkov` are not built.
  Neither current package is in Gauss master.
- Standard Run 5 options (`Run5.py`, geometry `run5/branch-baseline`) run GaussPhotonics, not GaussOptix. No option file selects GaussOptix.
- Optical photons get only Transportation and `RhCkvG4OpBoundaryProcess` (no absorption, Rayleigh or Mie in the gas);
  Cherenkov step capped at 40 mean photons per step (hard-wired); TIR-trapped photons killed after 5000 steps.

## Defects found (line numbers on RICH StackGlue)
- High: RICH2 PDE wavelength cut-off never applied: `GaussOptix/src/OptixPhysPDet/RichOptixPDProperties.cpp`, the 8 `Fill...AtInit`
  functions compare energies with `m_Rich2_SiPM_Wavelength_Cutoff` instead of `m_Rich2_SiPM_PhotEn_Cutoff`.
- High: `GaussOptix/python/GaussOptix/Configuration.py` lines 340-344: the Rich1 cut-off is overwritten by the Rich2 value.
- High (latent): with `ActivateOptimizeWithMaxProp=False` the GaussPhotonics yield doubles (suppression factor 0.5 default).
- High (latent): a misspelt PDE table name gives an empty map, then undefined behaviour in `RichPmtQuantEff.cpp` line 29.
- GaussOptix counts the gaps between pixels as active (`InitializePDGeomProperties` line 438); `PixelPositionFinder` line 638 uses `||` for `&&`.
- `RichOptixPdePixSetup` has an empty constructor: with `ActivateRichPdePixSelection=False` its members are uninitialised.
- Lower: inner-region pixel setters write the outer member (`RichOptixPdePixSetup.h` lines 64, 66); missing `slot` in
  `GaussOptixConf.SetupRICHExtractionImpl` (line 479); unlocked static singletons; sensitive detectors attached twice.

## Inventory, pass A (done 2026-12-15, the sheet above)
Configurations x features, 43 options with status (about 10 have no effect), 143 geometry inputs (111 live DD4hep constants).
Not done: pass B (numbers hard-coded in the C++), pass C (the values behind the geometry constants).

## RICH1 geometry, Rich_Run5_v4 (done 2026-12-27; README.md in this folder)
- v4 = the Run 3 optics, idealised (one centre of curvature (0, +/-932.897, -1493.286), R = 3650 for all quadrants; flat segment radii
  632.6-2654.1 m; MaPMT anode 25 mm). v5 = v4 for RICH1. v3 = FTDR-like optics (R = 3800, CoC (0, +/-529.27, -1653.11), flat tilt
  0.41457 rad, PD normal (0, 0.891207, 0.453596)). Run 3 trunk: per-quadrant CoC and R 3658.2-3661.5.
- Against `src/optics-def-LHCb22Upg1-rich1.wl`: same primary sphere and PD plane; the Gauss flat reflecting face is 8.42 mm further
  downstream along its normal; Gauss quartz window 6 mm, entry face 395.9 mm before the photocathode plane, 49.4 mm off axis
  (Upgrade I file: 8 mm at 200 mm).
- `optics-def-LHCb22Upg1-rich1-gauss.wl` (in `src/`) is the Upgrade I file with its parameter section replaced. It parses;
  its first version had the primary mirror turned around (0 hits in optics.nb), see "Pitfalls"; corrected 2026-12-27.
  `detectors.wl` registers it from its name.
- The geometry was rebuilt from the XML and C++, not cross-checked against a dump of the built DD4hep geometry (needs lxplus).

## RICH1 Rich_Run5_v3 and RICH2 (done 2026-12-27; README.md in this folder)
- RICH1 v3 against `src/optics-def-LHCb35Upg2FTDR-rich1.wl`: two designs of the same idea. Photodetector planes within 12 mm and 0.5 degrees, mirrors not
  (Gauss: R 3800 not 3650, primary axis 3 degrees off z, flat 7 degrees less).
- RICH2: v3, v4 and the Run 3 trunk of that branch have the same numbers, so it was compared with `src/optics-def-LHCb22Upg1-rich2.wl`: the same optics,
  at the survey position, photocathode plane 4.95 mm nearer to the mirrors. `Rich_Run5_v5` RICH2 differs and is not extracted.
- The headless optics.nb runs are in README.md. The three `optics-def-...-gauss.wl` files are in `src/` since 2026-12-28 (`opticsType` `gauss`).

## Pitfalls
- `calcSphericalPrimaryMirror` (`src/optics.wl`) took the first of the two solutions of its equations: with `thetaMinPriMir` small but not 0 it was
  the mirror turned around. Corrected 2026-12-28 (the solution with x increasing along the chord); the results of the optics files do not change.
  The Gauss files keep the chord prolonged to x = 0 and `thetaMinPriMir` = 0.0.
- `dd4hep::RotationZYX(z, y, x)` is Rx*Ry*Rz, not Rz*Ry*Rx (corrected in the scripts on 2026-12-27; RICH1: only the segment outlines had been wrong).

## Extraction scripts
`extract_gauss_rich1_geometry.py`, `extract_gauss_rich2_geometry.py` (Python 3 with numpy; the second imports the first).
```
python extract_gauss_rich1_geometry.py --detector C:\Users\Ale\Dropbox\Gauss\Detector-git ^
    --ref origin/Rich-Run3-Run5-StackGlue-August29-2026 --version Rich_Run5_v3 --pipe proto-run5-v00.00 --out <folder>
python extract_gauss_rich2_geometry.py --detector C:\Users\Ale\Dropbox\Gauss\Detector-git ^
    --ref origin/Rich-Run3-Run5-StackGlue-August29-2026 --version Rich_Run5_v4 --out <folder>
```
- `--pipe` (the Pipe version named in `compact/run5/Rich/v3/trunk/versions.xml`) is needed only by RICH1 of v3: its flat-mirror hole uses the `UX851...` constants.
- The `-template-params` output gives the values for an optics-def file; its primary chord must be prolonged to x = 0 for RICH1 (see "Pitfalls").

## Next steps
1. lxplus DD4hep dump to cross-check the placements (none of the three geometries has been checked against a built one).
2. Optional: RICH2 of `Rich_Run5_v5`; inventory passes B and C; validation levels 2-4.
The owner is usage-conscious: estimate the cost of a step before starting a large one.
