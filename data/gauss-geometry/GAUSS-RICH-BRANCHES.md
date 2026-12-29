# Map of the RICH branches of Gauss (2026-12-28)

What each branch with the current RICH simulation is for, who works on it, and which can be ignored.
Clone: `C:\Users\Ale\Dropbox\Gauss\Gauss-git`, updated from `gitlab.cern.ch/lhcb/Gauss` on 2026-12-28: all 566 branches of the server, plus 21
that the server has deleted. The files in the folder are still master of 2026-10-15: read a branch with `git show origin/<branch>:<file>`.

Method: every branch was searched for the packages `Sim/GaussPhotonics` and `Sim/GaussOptix`; 46 have at least one. The state (merged, open,
closed) is that of the merge request on the server. "Can be ignored" is a judgement from state, dates and content: ask the author when it matters.
Not visible from here: private copies, work on people's own machines, branches deleted before the clone was made.

## The short version
- Master has no working RICH: the two old packages are there but not built, and the RICH is switched off.
- Run 5 studies: `run5_stackglue_June2026`, where the RICH updates of Sajan Easo are merged. Packages `GaussPhotonics` + `GaussOptix`.
- The new line: `gaussoptix-port` (Witek Pokorski), one package `GaussPhotonics` for Run 3 and Run 5. `GaussOptix` disappears.
- Production of today (Sim10): the old packages `GaussRICH` and `GaussCherenkov`, in branch `Sim10`.

## Branches to follow (8)
"Last commit" is the last one of the branch, on any subject.

| Branch | What it is | Author of the RICH part | Last commit | Merge request |
|---|---|---|---|---|
| `run5_stackglue_June2026` | main Run 5 branch, all detectors | S. Easo, merged by R. Quagliani | 2026-11-26 | - |
| `Rich-Gauss-Updates-wrtStackGlue-FromDec10-2026` | newest RICH update: larger inner region of the RICH2 photodetector plane, Low scenario | S. Easo | 2026-12-20 | !1493, open (draft) |
| `gaussoptix-port` | merges `GaussOptix` into `GaussPhotonics`; Run 3 and Run 5; contains the next one | W. Pokorski | 2026-12-15 | !1487, open |
| `g4opt_processes_replacement` | replaces the copied Geant4 optical processes with small extensions of the Geant4 ones | W. Pokorski | 2026-12-15 | !1428, open |
| `sim11-optical-physics-dev` | target of the two above; `GaussPhotonics` only | D. Popov | 2026-12-20 | none |
| `RICH-GaussPhotonics-lhcb-sim11-dev-Run3-FromJan10-2024` | Run 3 RICH for master | S. Easo | 2026-10-05 | !1040, open (draft) |
| `RICH-GaussOptix-lhcb-sim11-dev-Run5-From-May06-2024` | Run 5 RICH for master | S. Easo | 2026-10-07 | !1067, open (draft) |
| `RICH-GaussOptix-lhcb-sim11_SplitOptics` | split optics, in place of v4 | E. Spadaro Norella | 2026-08-24 | none |

`gaussoptix-port` has all the options of the `GaussOptix` of the main Run 5 branch except the two monitoring ones
(`ActivateRichOptixMonitor`, `ActivateRichOptixDetailedMonitor`), and not the new option of the 20 December update
(`Use_Rich2UpgradeLowSce_ExtraSafeOccup`). Only the names of the options were compared, not the results.

## Smaller open proposals (8)
| Branch | RICH content | Merge request |
|---|---|---|
| `rquaglia/run5_stack_glue_24November_low_rich_consistency` | corrects the RICH2 pixels in the Low scenario | !1451 (draft) |
| `rquaglia/refine_spillover_hacks` | no Cherenkov photons in the neighbouring bunch crossings, optional | !1425 |
| `RICH-GaussOptixPhotonics-Wrt-StackGlue-Run5-From-Oct05-2026` | the RICH of !1067 for the main Run 5 branch ("RICH StackGlue" of HANDOFF.md) | !1364 (draft) |
| `rquaglia/run5_richrun3_picocal` | Run 3 RICH in an earlier Run 5 set-up, "not to merge" | !1253 (draft) |
| `run5_stackglue_June2026-fixes` | none: same RICH as the main Run 5 branch | !1517 |
| `rquaglia/run5_stackglue_June2026-evtgen3` | none | !1411 |
| `baudurie_run5_hi_and_fixedtarget` | none | !1351 |
| `rquaglia-rquaglia/run5_stackglue_June2026-patch-8d1d` | none | !1313 |

## Can be ignored (30)
- Merged into the main Run 5 branch (4): `Rich_Run5_Update_Nov03_Gauss_WrtStackGlue` (!1399), `Gauss-RICH-Update-From-Nov09-Run5-studies` (!1416),
  `Gauss-Stack-Glue-Update-GaussProcG411-Nov13-2026` (!1421), `Rich_Gauss_Updates_Run5_Studies_from_Nov18_2026` (!1429).
- Merge request closed without merging (11): `cherry-pick-cffb525a`, `cherry-pick-e7a7ed04`, `g4opt_cleanup`, `g4opt_processes_replacement_clean`,
  `rquaglia/run5-spillover`, `rquaglia/run5_stack_glue_24November`, `rquaglia/run5_stackglue_June2026-align-master`,
  `rquaglia/run5_stackglue_June2026-optix-coupledtransport`, `run5_stackglue_June2026_LowExt_Test`,
  `RICH-Sim-Gaussino-Futurev4-GaussPhotonics-FromMarch01-2022`, `RICH-Sim-WithGaussino-GaussPhotonics-FromFeb21-2022`.
- Copies with no RICH work of their own (7): `mpizzich_run5_stackglue_June2026`, `..._allvolumes`, `..._allvolumes_v2`,
  `rquaglia/run5_stackglue_June2026`, `u2-tdr`, `cherry-pick-cffb525a-2`, `rquaglia/run5_simstack`.
- Some RICH work of their own, no merge request, older or one-off (8): `cburr/spillover-rich-passive` (2026-11),
  `zekun_rquaglia_fanjie/run5_simstack_april2026`, `rquaglia_run5_workingbanch` (2025), `zekun_dev` (2025), `sim11-RICH_zekun` (2025), `richTorch` (2024),
  `RICH-GaussPhotonics-Futurev5-FromJuly26-2023`, `yoyang-Local-Dev-Rich-Branch` (2023).

## Old packages, Sim10
`Sim10` builds `GaussRICH` and `GaussCherenkov`. Three branches of Chris Burr change them, all open since November 2026:
`cburr/rich-deterministic-order-sim10` (!1450, reproducible order of the output), `cburr/rich-photon-preselection-sim10` (!1445, fewer photons to follow,
optional), `cburr/rich-optical-forced-only-where-active-sim10` (!1444, speed, optional).

## The two wavelength cut-off defects, by branch (code read, not run)
| Branch | RICH1 value overwritten by the RICH2 one | RICH2 energy compared with a wavelength |
|---|---|---|
| `RICH-GaussOptixPhotonics-...-Oct05-2026`, `RICH-GaussOptix-...-May06-2024` | present | present |
| `run5_stackglue_June2026` | fixed on 2026-11-08 (!1410) | **present** |
| `Rich-Gauss-Updates-wrtStackGlue-FromDec10-2026` | fixed | **present** |
| `gaussoptix-port` | not present | not present: rewritten, both RICHes use the energy |

The other defects of HANDOFF.md were found in the October code and have not been checked in the newer branches.

## The geometry that goes with them (Detector project)
Detector is a separate project, and its branches are not in this clone. 47 of them (among those changed since March 2024 and not merged) have
`Rich_Run5_v3/v4/v5`, in 9 variants.

| Gauss branch | Detector branch | Against the geometry extracted here |
|---|---|---|
| `run5_stackglue_June2026` | `run5_stackglue_June2026` (same name; assumed) | v3, v4 and v5 the same |
| `gaussoptix-port` | `Rich-Run3-Run5-R1MS-May6-2024` (named in !1487) | v4 and v5 the same, **v3 different** (difference not looked at) |

Boole, LHCb and Rec have their own RICH branches for Run 5 (seen by name only), for example `Rich-Boole-Update-Dec07-2026`,
`Rich-Run5-Studies-Updates-LHCb-FromDec11-2026`, `Rich-Rec-Updates-Run5-studies-wrt-StackGlue-Oct12-2026`.
