# Распаковывает уровень CoC 1.5b R6 из database\maps\<name>.db в gamedata\levels\<name>.
# xrUnpacker32 создаёт вложенную levels\<name>; скрипт поднимает файлы и убирает лишнее.
param(
    [Parameter(Mandatory=$true)][string]$LevelName,
    [string]$GamePath = 'D:\Stalker\Games\CallOfChernobyl_1.5_R6',
    [string]$Converter = 'D:\Stalker\Tools\STK_Unpacker\bin\xrUnpacker32.exe'
)

$ErrorActionPreference = 'Stop'
$archive = Join-Path $GamePath "database\maps\$LevelName.db"
if (-not (Test-Path -LiteralPath $archive)) { throw "Level archive not found: $archive" }
if (-not (Test-Path -LiteralPath $Converter)) { throw "Unpacker not found: $Converter" }

$destination = Join-Path $GamePath "gamedata\levels\$LevelName"
if (Test-Path -LiteralPath $destination) { throw "Destination already exists: $destination" }
New-Item -ItemType Directory -Path $destination -Force | Out-Null

$errLog = Join-Path $env:TEMP ("coc_unpack_" + $LevelName + "_err.txt")
$proc = Start-Process -FilePath $Converter -ArgumentList @('-unpack','-xdb',('"' + $archive + '"'),'-dir',('"' + $destination + '"')) -WorkingDirectory (Split-Path $Converter) -WindowStyle Hidden -RedirectStandardError $errLog -PassThru -Wait
if ($proc.ExitCode -ne 0) { throw "Unpacker failed: exit $($proc.ExitCode)" }

$nested = Join-Path $destination "levels\$LevelName"
if (Test-Path -LiteralPath $nested) {
    Get-ChildItem -LiteralPath $nested -Force | Move-Item -Destination $destination -Force
    Remove-Item -LiteralPath (Join-Path $destination 'levels') -Recurse -Force -ErrorAction SilentlyContinue
}

$files = Get-ChildItem -LiteralPath $destination -Recurse -File
if ($files.Count -eq 0) { throw "No files extracted for level $LevelName" }
Write-Output ("Level {0}: {1} files, {2} MB" -f $LevelName, $files.Count, [math]::Round(($files | Measure-Object Length -Sum).Sum / 1MB, 1))
