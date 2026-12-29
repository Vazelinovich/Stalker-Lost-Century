<#
  Устанавливает overlay «Сталкер: Потерянный век» поверх рабочей копии CoC 1.5b R6.
  Ничего не меняет в эталонной распакованной сборке (Downloads).
  Все изменяемые файлы рабочей копии предварительно сохраняются в бэкап.

  Использование:
    powershell -NoProfile -ExecutionPolicy Bypass -File install_coc_overlay.ps1
    powershell ... -File install_coc_overlay.ps1 -GamePath "D:\Stalker\Games\CallOfChernobyl_1.5_R6"
#>
param(
    [string]$GamePath = 'D:\Stalker\Games\CallOfChernobyl_1.5_R6',
    [string]$OverlaySource = '',
    [switch]$SkipQuickTravel,
    [switch]$SkipTitle
)

$ErrorActionPreference = 'Stop'
$enc = [Text.Encoding]::GetEncoding(1251)
$backupRoot = 'D:\Stalker\Tools\backups'

if (-not (Test-Path -LiteralPath $GamePath)) { throw "Game not found: $GamePath" }
if (-not $OverlaySource) {
    $OverlaySource = Join-Path $PSScriptRoot '..\overlay\coc_1.5R6\gamedata'
}
if (-not (Test-Path -LiteralPath $OverlaySource)) { throw "Overlay source not found: $OverlaySource" }

$gamedata = Join-Path $GamePath 'gamedata'
New-Item -ItemType Directory -Path $backupRoot -Force | Out-Null

function Backup-File([string]$relative) {
    $target = Join-Path $gamedata $relative
    if (-not (Test-Path -LiteralPath $target)) { return }
    $name = ($relative -replace '[\\/]', '_')
    $dest = Join-Path $backupRoot ("coc_overlay_" + $name + ".bak")
    if (-not (Test-Path -LiteralPath $dest)) {
        Copy-Item -LiteralPath $target -Destination $dest -Force
    }
}

function Ensure-Dir([string]$path) {
    if (-not (Test-Path -LiteralPath $path)) {
        New-Item -ItemType Directory -Path $path -Force | Out-Null
    }
}

# 1) Русская локализация.
Backup-File 'configs\localization.ltx'
Ensure-Dir (Join-Path $gamedata 'configs')
$loc = Join-Path $gamedata 'configs\localization.ltx'
if (Test-Path -LiteralPath $loc) {
    $t = [IO.File]::ReadAllText($loc, $enc)
    if ($t -match '(?m)^\s*language\s*=') {
        $t = $t -replace '(?m)^(\s*language\s*=\s*)\S+', '${1}rus'
    } else {
        $t = $t.TrimEnd() + "`r`n        language = rus`r`n"
    }
    [IO.File]::WriteAllText($loc, $t, $enc)
} else {
    Copy-Item -LiteralPath (Join-Path $OverlaySource 'configs\localization.ltx') -Destination $loc -Force
}
Write-Output 'localization: rus'

# 2) Быстрое перемещение/проводник (встроенный модуль CoC).
if (-not $SkipQuickTravel) {
    Backup-File 'configs\plugins\quick_travel.ltx'
    Ensure-Dir (Join-Path $gamedata 'configs\plugins')
    $qt = Join-Path $gamedata 'configs\plugins\quick_travel.ltx'
    if (Test-Path -LiteralPath $qt) {
        $t = [IO.File]::ReadAllText($qt, $enc)
        if ($t -match '(?m)^\s*enable\s*=\s*false') {
            $t = $t -replace '(?m)^(\s*enable\s*=\s*)false', '${1}true'
            [IO.File]::WriteAllText($qt, $t, $enc)
            Write-Output 'quick_travel: enabled'
        } else {
            Write-Output 'quick_travel: already enabled (or section missing)'
        }
    } else {
        Copy-Item -LiteralPath (Join-Path $OverlaySource 'configs\plugins\quick_travel.ltx') -Destination $qt -Force
        Write-Output 'quick_travel: installed from overlay'
    }
}

# 3) Старт новой игры без выбора фракции + надпись в меню.
if (-not $SkipTitle) {
    Backup-File 'scripts\ui_main_menu.script'
    Ensure-Dir (Join-Path $gamedata 'scripts')
    $p = Join-Path $gamedata 'scripts\ui_main_menu.script'
    if (Test-Path -LiteralPath $p) {
        $t = [IO.File]::ReadAllText($p, $enc)
        $t = $t -replace '(?m)^local SKIP_FACTION_SELECTION\s*=\s*false.*$', 'local SKIP_FACTION_SELECTION = true -- Lost Century: старт за Меченого без меню фракции'
        $t = [regex]::Replace($t, '_ver:TextControl\(\):SetText\s*\("[^"]*"\)', '_ver:TextControl():SetText		("СТАЛКЕР: Потерянный век")')
        [IO.File]::WriteAllText($p, $t, $enc)
        Write-Output 'ui_main_menu: skip faction select + project title'
    } else {
        Write-Output 'WARNING: ui_main_menu.script not found in overlay/base; coC loads it from scripts.db'
    }
}

Write-Output "Готово. Overlay установлен в: $gamedata"
