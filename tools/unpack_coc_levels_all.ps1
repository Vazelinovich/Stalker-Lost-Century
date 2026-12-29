param(
    [string]$GamePath = 'D:\Stalker\Games\CallOfChernobyl_1.5_R6',
    [string]$Converter = 'D:\Stalker\Tools\STK_Unpacker\bin\xrUnpacker32.exe',
    [string[]]$Only = @()
)
$ErrorActionPreference = 'Stop'
$mapsDir = Join-Path $GamePath 'database\maps'
$levelsDir = Join-Path $GamePath 'gamedata\levels'
New-Item -ItemType Directory -Path $levelsDir -Force | Out-Null
$dbs = Get-ChildItem -LiteralPath $mapsDir -File -Filter '*.db' | Sort-Object Name
if ($Only.Count -gt 0) { $dbs = $dbs | Where-Object { $Only -contains $_.BaseName } }
$ok = 0; $skip = 0; $fail = 0; $sw = [Diagnostics.Stopwatch]::StartNew()
foreach ($db in $dbs) {
    $name = $db.BaseName
    $dest = Join-Path $levelsDir $name
    $hasLevel = (Test-Path -LiteralPath (Join-Path $dest 'level')) -and (Test-Path -LiteralPath (Join-Path $dest 'level.ltx'))
    if ($hasLevel -and $name -ne 'fake_start') { $skip++; continue }
    if (Test-Path -LiteralPath $dest) { Remove-Item -LiteralPath $dest -Recurse -Force }
    New-Item -ItemType Directory -Path $dest -Force | Out-Null
    $err = Join-Path $env:TEMP ("coc_unpack_" + $name + "_err.txt")
    $proc = Start-Process -FilePath $Converter -ArgumentList @('-unpack','-xdb',('"' + $db.FullName + '"'),'-dir',('"' + $dest + '"')) -WorkingDirectory (Split-Path $Converter) -WindowStyle Hidden -RedirectStandardError $err -PassThru -Wait
    if ($proc.ExitCode -ne 0) { $fail++; Write-Output "[$name] unpacker exit $($proc.ExitCode)"; continue }
    $nested = Join-Path $dest ("levels\" + $name)
    if (Test-Path -LiteralPath $nested) {
        Get-ChildItem -LiteralPath $nested -Force | Move-Item -Destination $dest -Force
        Remove-Item -LiteralPath (Join-Path $dest 'levels') -Recurse -Force -ErrorAction SilentlyContinue
    }
    $files = Get-ChildItem -LiteralPath $dest -Recurse -File -ErrorAction SilentlyContinue
    if ($files.Count -eq 0 -or -not (Test-Path -LiteralPath (Join-Path $dest 'level'))) {
        $fail++; Write-Output "[$name] no level produced"; continue
    }
    $ok++
    Write-Output ("[{0}] {1} files {2} MB" -f $name, $files.Count, [math]::Round(($files | Measure-Object Length -Sum).Sum / 1MB, 1))
}
$sw.Stop()
Write-Output ("Done. ok={0} skipped={1} fail={2} time={3}s" -f $ok, $skip, $fail, [math]::Round($sw.Elapsed.TotalSeconds, 1))
