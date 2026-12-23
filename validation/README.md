# Wolfram 15 behavioural validation (v5)

This version fixes two diagnostic problems in the previous launcher:

1. logs are written directly to the real project under `validation/results/current/logs`, even when evaluation runs in a temporary workspace;
2. each Wolfram process has a PowerShell-enforced hard timeout and a heartbeat in `launcher.log`.

It also evaluates only the initialization cells of the original `base.nb`, matching the content extracted into `src/base.wl`.


## v5 command-line argument correction

When the standalone kernel is launched with `wolfram.exe -script`, Wolfram 15 leaves `$ScriptCommandLine` empty. The v5 runners therefore read the trailing script arguments from `$CommandLine`, while retaining `$ScriptCommandLine` support for `wolframscript.exe -file`. If argument parsing ever fails again, both variables are printed in the stdout log.

## First test: base only

From PowerShell in the project root:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\validation\RunValidation.ps1 -Cases base -ProcessTimeoutSeconds 240 -KeepWorkspace
```

## geometricalOptics top-level case

The `geometricalOptics` case compares the supplied legacy notebook with the
working notebook that uses the universal bootstrap. Its package source is a
deterministic textual selection from the Wolfram Save As baseline. Run it with
the longer timeout required by the existing RICH dependency chain:

```powershell
.\validation\RunValidation.ps1 `
  -Cases geometricalOptics `
  -ProcessTimeoutSeconds 900 `
  -KeepWorkspace
```

Check the three textually derived top-level sources without evaluating them:

```powershell
.\validation\BuildTopLevelSourceFromNative.ps1 -Case calculator -Check
.\validation\BuildTopLevelSourceFromNative.ps1 -Case optics -Check
.\validation\BuildTopLevelSourceFromNative.ps1 -Case geometricalOptics -Check
```

## Calculator runtime split

`src/calculator.wl` is the deterministic runtime derivation of the native
`SETUP` and `CALCULATOR` title sections only. It stops before `CALCULATOR BODY`,
removes the legacy protected `Get`/`Needs` hooks, and suppresses obsolete
direct dependency/bootstrap loads during managed project loading.
`notebooks/calculator.nb` contains the universal bootstrap followed by
`CALCULATOR BODY` and every later interactive section.

Normalize or verify the alphabetized, single-line public usage declarations in
`myNotebookInit.wl` with:

```powershell
.\validation\NormalizeUsageDeclarations.ps1
.\validation\NormalizeUsageDeclarations.ps1 -Check
```

The universal-bootstrap structural check verifies the canonical source headers
and footers, the identical three-cell opening of all nine managed notebooks,
and the absence of extra executable initialization in the six
package-bootstrap notebooks. It also verifies that the retired
`src/myDockedCells.wl` file is absent from every project profile, that the
merged `myNotebookInit`` toolbar API exists, and that its navigation callbacks
remain package-qualified:

```powershell
wolfram.exe -script validation\CheckUniversalBootstrap.wls
```

Use `wolframscript.exe`, `wolfram.exe`, or `WolframKernel.exe`, not `Mathematica.exe` or `WolframDesktop.exe`:

```powershell
.\validation\RunValidation.ps1 `
  -Cases base `
  -ProcessTimeoutSeconds 240 `
  -KeepWorkspace `
  -WolframExecutable "C:\Program Files\Wolfram Research\Wolfram\15.0\wolfram.exe"
```

## Logs available while it is running

Inspect:

```text
validation\results\current\logs\launcher.log
validation\results\current\logs\original-base.log.stdout.log
validation\results\current\logs\original-base.log.stderr.log
```

`launcher.log` is created before Wolfram starts and receives a heartbeat every ten seconds. A process that does not exit is forcibly terminated after the selected timeout.

The combined log is written to:

```text
validation\results\current\logs\original-base.log
```

## Diagnostic interpretation

- No `launcher.log`: the PowerShell script was not started from this package.
- `launcher.log` stops before `Started PID`: executable discovery or `Start-Process` failed.
- PID heartbeat with zero-byte stdout/stderr: Wolfram itself has not reached script output, commonly because command-line startup or Front End startup is blocked.
- The stdout log reaches `Opening source notebook` but not `Reading notebook expression`: `NotebookOpen` or Front End startup is blocked.
- It reaches `Evaluating initialization cells`: notebook initialization code is running or blocked.


## Command-line switch used

The launcher selects the switch from the executable name:

- `wolfram.exe`, `WolframKernel.exe`, `MathKernel.exe`: `-script`
- `wolframscript.exe`: `-file`

Using `wolfram.exe -file` opens an interactive kernel at `In[1]:=` and the harness will eventually time out.

## v6 correction

Before validation, `RegenerateSources.wls` rebuilds every notebook-derived `.wl`
file with `NotebookImport[..., "InputText"]`, the programmatic equivalent of
**Copy As -> Input Text**. This prevents nested cell-group lists and blank lines
from being serialized as malformed expressions such as `{expr1, , expr2}`.
Script targets are evaluated from a temporary notebook, so `EvaluationNotebook[]`,
`NotebookDirectory[]`, styles, and other Front End-dependent code have a real
notebook context.


## v8 corrections

- Correctly selects explicit evaluatable initialization `Input`/`Code` cells from notebook expressions.
- Treats zero selected cells as an error instead of silently creating empty `.wl` files.
- Emits and recovers an explicit Wolfram exit-code marker when Windows PowerShell reports a blank native exit code.

## v8 source-selection correction

The source regenerator now matches the literal notebook options `InitializationCell -> True` and `Evaluatable -> False` directly. Earlier generic rule-head matching failed to recognize these options and incorrectly reported zero initialization code cells. The regeneration log now prints the number of selected initialization Input/Code cells and, on failure, diagnostic counts for all Input/Code cells and initialization options.


## v9 corrections

- The temporary source notebook now formats the path argument with `StandardForm`, so its input cell evaluates `Get["..."]` instead of producing `ToBoxes::boxfmt`.
- `None` values in comparison metadata are converted to JSON `null`, preventing `Export::jsonstrictencoding`.


## v10 runner correction

Script targets are evaluated directly with `Get` in the same validation kernel whose symbols are captured. The project `src`, `legacy-original`, and working directories are added temporarily to `$Path`. The comparer now limits itself to the cases requested on the PowerShell command line.


## optics.nb baselines (2026-12-16)

`RunOpticsCheck.wls` runs `notebooks/optics.nb` headless for one configuration (detector, optics, version of the
detector list `src/detectors.wl`): every evaluatable cell before the OPTICS OPTIMIZATION title, i.e. system
definition, gun source, ray tracing (PropagateSystem), hit analysis and the single high-momentum track performance,
which writes the run summary. The configuration replaces `whichDetector`, `whichOptics` and `opticsType` (`opticsVersion` until 2026-12-23) right
after the cell *** DEFINE RUN OPTIONS; every other option keeps the value of that cell. A fourth item of the
configuration, `gun`, `chr`, `grd` or `line`, sets the source (`whichSource`); its type can follow after a hyphen
(`gun-chromatic`: `sourceType`, 2026-12-23), otherwise it is the first type of that source. The run folder name then ends
with `_<source>`. One configuration per kernel (the notebook keeps its state in globals); random numbers seeded (default
20261216).

Use the launcher, which runs one kernel per configuration (Wolfram 15 `wolfram.exe -script`) with a watchdog (the
kernel and its helper front end are stopped above 30 GB or after 180 min) and appends a line per configuration to
`validation/results/optics-run-check.log`; without arguments it runs the six LHCb baseline configurations
(about 35 min):

```powershell
.\validation\RunOpticsCheck.ps1
.\validation\RunOpticsCheck.ps1 -Configurations "LHCb-RICH1,LHCb22Upg1,Ale"
.\validation\RunOpticsCheck.ps1 -Configurations "LHCb-RICH1,LHCb35Upg2Split,Ale,chr"
.\validation\RunOpticsCheck.ps1 -Configurations "LHCb-RICH1,LHCb35Upg2Split,Ale,gun-chromatic"
```

Two things the runner does that the notebook does not need (see the comments in `RunOpticsCheck.wls`):
Optica's loader reads the last input line `DownValues[In]` and loops for ever in a kernel without input history, so
the runner defines one; and `Print` writes short InputForm text (the notebook prints whole Optica systems, which as
OutputForm text grew the kernel to 62.7 GB), with each cell limited to 12 GB.

The run folder `validation/results/optics-run-check--<tag>--<yyyy-mm-dd--HHMM>/` holds `progress.log`,
`report.txt`, `cells.json`, `results.wxf` (run options, optics file, geometry, yield, source, hits on the focal
surface, per-track performance table) and `exports-folder.txt`, the path of the
folder with the exported files (the notebook's PDFs and `run-summary--*.txt`): `validation/results/exports--<date and
time>-<process>/` (2026-12-23; it was `exports/` in the run folder, whose paths passed the 260 characters of Windows).

The baselines are in `tests/reference/optics/`: `<tag>.wxf` (the `results.wxf` of the run) and
`<tag>--run-summary.txt`. Compare a new run with its baseline:

```powershell
wolframscript -file validation\CompareOpticsRuns.wls tests\reference\optics\LHCb-RICH1_LHCb22Upg1_Ale.wxf validation\results\optics-run-check--LHCb-RICH1_LHCb22Upg1_Ale--<stamp>
```

Exit code 0 when every item agrees within the relative tolerance (default 1e-9; optional third argument).
