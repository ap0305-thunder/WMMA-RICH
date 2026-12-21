# RunOpticsCheck.ps1 -- run validation/RunOpticsCheck.wls for several configurations, one kernel each, one after
# the other, with a memory and time watchdog (2026-12-16).
#
#   .\validation\RunOpticsCheck.ps1                                   # the six LHCb baseline configurations
#   .\validation\RunOpticsCheck.ps1 -Configurations "LHCb-RICH1,LHCb22Upg1,Ale"
#   .\validation\RunOpticsCheck.ps1 -Configurations "LHCb-RICH1,LHCb35Upg2Split,Ale,chr"   # 2026-12-17: optional source
#   .\validation\RunOpticsCheck.ps1 -Configurations "LHCb-RICH1,LHCb22Upg1,Ale,notebook=C:/path/optics.nb"
#        # 2026-12-21: a candidate copy of optics.nb instead of notebooks/optics.nb (no spaces or commas in the path)
#
# Each configuration runs in a fresh kernel (wolfram.exe -script; optics.nb keeps its state in globals). Every 10 s
# the watchdog adds up the working set of the kernel and of the processes it started (the helper front end): above
# -MaxMemoryGB, or after -MaxMinutes, it stops them and goes on with the next configuration.
# A line per configuration is appended to validation/results/optics-run-check.log.

param(
  [string[]]$Configurations = @(
    "LHCb-RICH1,LHCb22Upg1,Ale", "LHCb-RICH2,LHCb22Upg1,Ale",
    "LHCb-RICH1,LHCb35Upg2FTDR,Ale", "LHCb-RICH2,LHCb35Upg2FTDR,Ale",
    "LHCb-RICH1,LHCb35Upg2Split,Ale", "LHCb-RICH2,LHCb35Upg2Split,Ale"),
  [string]$Kernel = "C:\Program Files\Wolfram Research\Wolfram\15.0\wolfram.exe",
  [double]$MaxMemoryGB = 30,
  [int]$MaxMinutes = 180
)

$root = Split-Path -Parent $PSScriptRoot
$script = Join-Path $root "validation\RunOpticsCheck.wls"
$log = Join-Path $root "validation\results\optics-run-check.log"
New-Item -ItemType Directory -Force (Split-Path $log) | Out-Null

function Get-ProcessTree([int]$id) {
  $all = @(Get-CimInstance Win32_Process)
  $ids = @($id); $grew = $true
  while ($grew) {
    $kids = @($all | Where-Object { $ids -contains [int]$_.ParentProcessId -and $ids -notcontains [int]$_.ProcessId } | ForEach-Object { [int]$_.ProcessId })
    $grew = $kids.Count -gt 0; $ids += $kids
  }
  $ids
}

foreach ($cfg in $Configurations) {
  $a = $cfg.Split(","); $t0 = Get-Date; $peak = 0.0; $why = "finished"
  $p = Start-Process -FilePath $Kernel -ArgumentList (@("-script", "`"$script`"") + $a) -WorkingDirectory $root -PassThru -WindowStyle Hidden
  while (-not $p.HasExited) {
    Start-Sleep -Seconds 10
    $tree = Get-ProcessTree $p.Id
    $gb = ((Get-Process -Id $tree -ErrorAction SilentlyContinue | Measure-Object WorkingSet64 -Sum).Sum) / 1GB
    if ($gb -gt $peak) { $peak = $gb }
    $why = if ($gb -gt $MaxMemoryGB) { "KILLED: memory {0:N1} GB" -f $gb } elseif (((Get-Date) - $t0).TotalMinutes -gt $MaxMinutes) { "KILLED: over $MaxMinutes min" } else { "" }
    if ($why) { Stop-Process -Id $tree -Force -ErrorAction SilentlyContinue; break }
    $why = "finished"
  }
  $p.WaitForExit()
  $line = "{0}  {1,-40} {2}  exit {3}  {4:N1} min  peak {5:N1} GB" -f (Get-Date -Format "yyyy-MM-dd HH:mm"), $cfg, $why, $p.ExitCode, ((Get-Date) - $t0).TotalMinutes, $peak
  # the log may be open in another program (e.g. tail -f): retry for 20 s
  for ($i = 0; $i -lt 10; $i++) { try { Add-Content -Path $log -Value $line -ErrorAction Stop; break } catch { Start-Sleep -Seconds 2 } }
  Write-Output $line
}
