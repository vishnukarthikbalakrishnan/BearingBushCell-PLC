<#
 Runs one of the repository's CODESYS scripting-engine scripts headless (no UI) on the native project.
 Requires CODESYS V3.5 SP21 Patch 1 (3.5.21.10). Adjust $exe/$profileName if your installation differs.
 Results are written to tests/results/. Process exit alone is NOT proof of success: read the logs.
 The native project is not published: place your own project at codesys/BearingBushCell.project (the scripts expect the application "Application" on the simulation device "EducationalSimulation"). Close it in any other CODESYS instance before running.
#>
param([ValidateSet('compile_check','validate','run_audit_tests')][string]$Action = 'validate')
$ErrorActionPreference = 'Stop'
$exe = 'C:\Program Files\CODESYS 3.5.21.10\CODESYS\Common\CODESYS.exe'
$profileName = 'CODESYS V3.5 SP21 Patch 1'
if (-not (Test-Path -LiteralPath $exe)) { throw "CODESYS executable not found: $exe" }
$script = Join-Path $PSScriptRoot ($Action + '.py')
if ($Action -eq 'run_audit_tests') {
    $env:BEARING_CELL_CASES = 'audit_cases.json'
    $env:BEARING_CELL_AUDIT_LABEL = 'final_audit_tests'
}
$p = Start-Process -FilePath $exe -ArgumentList @("--profile=`"$profileName`"", "--runscript=`"$script`"", '--noUI') -WindowStyle Hidden -PassThru -Wait
if ($p.ExitCode -ne 0) { throw "CODESYS exited with code $($p.ExitCode). Inspect tests/results." }
Write-Output "Finished $Action. Inspect tests/results; exit code alone does not establish success."
