<#
sim.ps1 - host-side launcher for Windows (PowerShell 5.1 or 7+). Needs only Docker Desktop.
  .\sim.cmd            open the workspace (builds the image the first time)
  .\sim.cmd shell      plain shell instead of the tmux workspace
  .\sim.cmd build      rebuild the image
  .\sim.cmd ckad ...   run one ckad command, e.g. .\sim.cmd ckad validate --all
  .\sim.cmd test       run the offline test suite
  .\sim.cmd down       delete the kind cluster
  .\sim.cmd purge      delete the cluster, the image and all saved progress
sim.cmd runs this script with -ExecutionPolicy Bypass; .\sim.ps1 works too where scripts are allowed.
#>
$Compose = Join-Path $PSScriptRoot 'compose.yaml'

function Invoke-Compose {
  & docker compose -f $Compose @args
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

# The container wants an IANA zone (Europe/Rome); Windows names it "W. Europe Standard Time".
function Get-IanaTimeZone {
  if ($env:TZ) { return $env:TZ }
  $id = [System.TimeZoneInfo]::Local.Id
  $iana = $null
  try {
    # .NET 6+ (PowerShell 7). Windows PowerShell 5.1 lacks it and falls through.
    if ([System.TimeZoneInfo]::TryConvertWindowsIdToIanaId($id, [ref]$iana)) { return $iana }
  } catch { }
  $map = @{
    'UTC' = 'UTC'; 'GMT Standard Time' = 'Europe/London'; 'W. Europe Standard Time' = 'Europe/Rome'
    'Romance Standard Time' = 'Europe/Paris'; 'Central Europe Standard Time' = 'Europe/Budapest'
    'Central European Standard Time' = 'Europe/Warsaw'; 'GTB Standard Time' = 'Europe/Bucharest'
    'E. Europe Standard Time' = 'Europe/Chisinau'; 'FLE Standard Time' = 'Europe/Kiev'
    'Russian Standard Time' = 'Europe/Moscow'; 'Turkey Standard Time' = 'Europe/Istanbul'
    'Eastern Standard Time' = 'America/New_York'; 'Central Standard Time' = 'America/Chicago'
    'Mountain Standard Time' = 'America/Denver'; 'Pacific Standard Time' = 'America/Los_Angeles'
    'E. South America Standard Time' = 'America/Sao_Paulo'; 'India Standard Time' = 'Asia/Kolkata'
    'China Standard Time' = 'Asia/Shanghai'; 'Tokyo Standard Time' = 'Asia/Tokyo'
    'Singapore Standard Time' = 'Asia/Singapore'; 'Arabian Standard Time' = 'Asia/Dubai'
    'AUS Eastern Standard Time' = 'Australia/Sydney'
  }
  if ($map.ContainsKey($id)) { return $map[$id] }
  return 'UTC'
}

function Initialize-Image {
  & docker image inspect ckad-harness:local *> $null
  if ($LASTEXITCODE -ne 0) { Invoke-Compose build }
}

& docker info *> $null
if ($LASTEXITCODE -ne 0) {
  Write-Host 'Docker is not running. Start Docker Desktop (Linux containers) and retry.' -ForegroundColor Red
  exit 1
}
$env:TZ = Get-IanaTimeZone

$cmd = if ($args.Count -gt 0) { $args[0] } else { 'workspace' }
$rest = @(if ($args.Count -gt 1) { $args[1..($args.Count - 1)] })

switch ($cmd) {
  { $_ -in 'workspace', 'up' } { Initialize-Image; Invoke-Compose run --rm ckad }
  'shell' { Initialize-Image; Invoke-Compose run --rm ckad shell }
  'build' { Invoke-Compose build }
  'ckad'  { Initialize-Image; Invoke-Compose run --rm ckad ckad @rest }
  'test'  { Initialize-Image; Invoke-Compose run --rm --no-deps -T ckad bash /opt/ckad/tests/run.sh }
  'down'  { Initialize-Image; Invoke-Compose run --rm ckad ckad cluster down --yes }
  'purge' {
    $a = Read-Host 'Delete the cluster, the image and all saved progress? [y/N]'
    if ($a -notmatch '^[Yy]$') { exit 0 }
    & docker compose -f $Compose run --rm ckad ckad cluster down --yes
    Invoke-Compose down --volumes --rmi local
  }
  { $_ -in '-h', '--help', 'help' } {
    (Get-Content $PSCommandPath)[1..9] | ForEach-Object { $_ -replace '^  ', '' }
  }
  default { Write-Host "Unknown command '$cmd'. See .\sim.cmd help" -ForegroundColor Red; exit 1 }
}
