$ErrorActionPreference = 'Stop'
# Unified PDA map for OGSR CoP: uses Call of Chernobyl 1.4.22 world-map layout
# (game_maps_single.ltx + ui_global_map.dds) as the geographic source.
# CoC repo reference: https://github.com/dancher743/stalker-coc-mods-compilation
# and https://github.com/cagyirey/call-of-chernobyl (config mirror, main branch).
$game = 'D:\Stalker\Games\CallOfPripyat_OGSR_3.615'
$source = 'D:\Stalker\Games\CallOfPripyat_1.6.02\gamedata\configs\game_maps_single.ltx'
$config = Join-Path $game 'gamedata\configs\game_maps_single.ltx'
$backup = 'D:\Stalker\Tools\backups\PDA_MAP_game_maps_single_pretest.ltx'
$research = 'D:\Stalker\Tools\research\coc_map'
$enc = [Text.Encoding]::GetEncoding(1251)

if (-not (Test-Path -LiteralPath $backup)) {
    Copy-Item -LiteralPath $config -Destination $backup -Force
}
$before = [IO.File]::ReadAllText($backup, $enc)

# Order: CS names first, then SoC names on top (main story), then CoP.
$list = @(
'escape','garbage','agroprom','agroprom_underground','darkvalley','yantar','military','stancia_2',
'red_forest','limansk','hospital','marsh',
'l01_escape','l02_garbage','l03_agroprom','l03u_agr_underground','l04_darkvalley','l04u_labx18',
'l05_bar','l06_rostok','l07_military','l08_yantar','l08u_brainlab','l10_radar','l10u_bunker',
'l11_pripyat','l12_stancia','l12_stancia_2','l12u_control_monolith','l12u_sarcofag',
'zaton','jupiter','jupiter_underground','pripyat','labx8'
)
$listBlock = "[level_maps_single]`r`n" + (($list | ForEach-Object { "        $_ =" }) -join "`r`n") + "`r`n`r`n"

# CoC unified world coordinates (from CoC configs/game_maps_single.ltx).
# SoC and CS levels of the same place share the CoC coordinates of that place;
# CS uses the CoC names k00_marsh / l10_red_forest / l10_limansk / l11_hospital.
$rects = @{
'l01_escape'            = '358.0,2022.0,564.0,2434.0'
'l02_garbage'           = '369.0,1776.0,573.0,1980.0'
'l03_agroprom'          = '164.0,1848.0,332.0,2016.0'
'l03u_agr_underground'  = '245.0,1960.0,245.0,1960.0'
'l04_darkvalley'        = '728.0,1705.0,852.0,1953.0'
'l04u_labx18'           = '824.0,1840.0,824.0,1840.0'
'l05_bar'               = '407.0,1414.0,556.0,1712.0'
'l06_rostok'            = '258.0,1414.0,407.0,1712.0'
'l07_military'          = '425.0,1231.0,590.0,1396.0'
'l08_yantar'            = '101.0,1572.0,249.0,1720.0'
'l08u_brainlab'         = '172.0,1612.0,172.0,1614.0'
'l10_radar'             = '527.0,975.0,769.0,1218.704712'
'l10u_bunker'           = '588.0,1082.0,588.0,1082.0'
'l11_pripyat'           = '607.0,762.0,740.0,909.0'
'l12_stancia'           = '322.0,298.0,728.0,495.0'
'l12_stancia_2'         = '322.0,101.0,728.0,298.0'
'l12u_control_monolith' = '393.0,302.0,393.0,302.0'
'l12u_sarcofag'         = '434.0,296.0,434.0,296.0'
'k00_marsh'             = '22.0,2113.0,352.0,2443.0'
'l10_red_forest'        = '198.0,1028.0,380.0,1210.0'
'l10_limansk'           = '66.0,874.0,182.0,1105.0'
'l11_hospital'          = '194.0,694.0,246.0,798.0'
'zaton'                 = '291.0,574.0,473.0,756.0'
'jupiter'               = '277.0,783.0,459.0,965.0'
'jupiter_underground'   = '425.0,886.0,425.0,886.0'
'pripyat'               = '679.0,718.0,888.0,927.0'
'labx8'                 = '761.0,841.0,761.0,841.0'
}
$mapRectName = @{}
foreach ($n in $rects.Keys) { $mapRectName[$n] = $n }
# Clear Sky names -> CoC unified positions of the same physical place.
$mapRectName['escape'] = 'l01_escape'
$mapRectName['garbage'] = 'l02_garbage'
$mapRectName['agroprom'] = 'l03_agroprom'
$mapRectName['agroprom_underground'] = 'l03u_agr_underground'
$mapRectName['darkvalley'] = 'l04_darkvalley'
$mapRectName['yantar'] = 'l08_yantar'
$mapRectName['military'] = 'l07_military'
$mapRectName['stancia_2'] = 'l12_stancia_2'
$mapRectName['red_forest'] = 'l10_red_forest'
$mapRectName['limansk'] = 'l10_limansk'
$mapRectName['hospital'] = 'l11_hospital'
$mapRectName['marsh'] = 'k00_marsh'

# Underground maps are shown as small 14 px squares around their CoC point,
# otherwise a 0-size rectangle is invisible on the overview.
$undergrounds = @('l03u_agr_underground','agroprom_underground','l04u_labx18','l08u_brainlab','l10u_bunker','l12u_sarcofag','l12u_control_monolith','jupiter_underground','labx8')
$ENLARGE = 14.0
function Get-FinalRect([string]$name) {
    $raw = $rects[$mapRectName[$name]]
    $p = @($raw.Split(',') | ForEach-Object { [double]$_.Trim() })
    if ($undergrounds -contains $name) {
        $cx = ($p[0] + $p[2]) / 2.0
        $cy = ($p[1] + $p[3]) / 2.0
        $h = $ENLARGE / 2.0
        return ('{0},{1},{2},{3}' -f ($cx-$h), ($cy-$h), ($cx+$h), ($cy+$h))
    }
    return $raw
}

$globalBlock = @'
[global_map]
        bound_rect = 0.0, 0.0, 1024.0, 2634.0
        max_zoom = 6.0
        texture = ui\ui_global_map_all

'@
$globalBlock = $globalBlock.Replace("`n", "`r`n")

$defs = @'
; ---- Unified geography: Call of Chernobyl 1.4.22 world-map coordinates ----
; Shadow of Chernobyl
[l01_escape]
 texture = map\map_soc_escape
 bound_rect = -317.164,-633.718,404.880,811.627
 weathers = default
[l02_garbage]
 texture = map\map_soc_garbage
 bound_rect = -322.334,-347.225,321.685,318.0
 weathers = default
[l03_agroprom]
 texture = map\map_soc_agroprom
 bound_rect = -266.505,-355.611,331.388,213.838
 weathers = default
[l03u_agr_underground]
 texture = map\map_agr_underground
 bound_rect = -137.0,-147.0,-35.302,50.254
 weathers = indoor
[l04_darkvalley]
 texture = map\map_soc_darkvalley
 bound_rect = -445.320,-663.867,449.864,231.317
 weathers = default
[l04u_labx18]
 texture = map\map_labx18_map
 bound_rect = -51.236,-37.911,47.999,81.159
 weathers = indoor_x18
[l05_bar]
 texture = map\map_bar
 bound_rect = 0.0,-512.030,512.0,512.001
 weathers = default
[l06_rostok]
 texture = map\map_rostok
 bound_rect = -512.0,-512.030,0.0,512.001
 weathers = default
[l07_military]
 texture = map\map_soc_military
 bound_rect = -443.567,-130.466,196.434,509.534
 weathers = default
[l08_yantar]
 texture = map\map_soc_yantar
 bound_rect = -282.869,-432.963,287.342,138.271
 weathers = default
[l08u_brainlab]
 texture = map\map_mind
 bound_rect = -146.670,-41.626,153.227,21.611
 weathers = indoor
[l10_radar]
 texture = map\map_soc_radar
 bound_rect = -136.256,-503.108,714.384,353.524
 weathers = default
[l10u_bunker]
 texture = map\map_stub_no_map
 bound_rect = 0.0,0.0,100.0,100.0
 weathers = indoor
[l11_pripyat]
 texture = map\map_soc_pripyat
 bound_rect = -529.399,-457.516,574.854,769.050
 weathers = default
[l12_stancia]
 texture = map\map_aes_1
 bound_rect = -256.776,-747.782,1398.440,850.523
 weathers = default
[l12_stancia_2]
 texture = map\map_aes_1
 bound_rect = -256.776,-747.782,1398.440,850.523
 weathers = default
[l12u_control_monolith]
 texture = map\map_l12u_control_monolith
 bound_rect = -256.0,-256.0,256.0,256.0
 weathers = indoor
[l12u_sarcofag]
 texture = map\map_stub_no_map
 bound_rect = 0.0,0.0,100.0,100.0
 weathers = indoor
; Clear Sky (distinct maps of the same geographic places)
[escape]
 texture = map\map_escape
 bound_rect = -335.0,-630.0,415.0,870.0
 weathers = dynamic_default
[garbage]
 texture = map\map_garbage
 bound_rect = -370.0,-422.0,370.0,327.866848
 weathers = dynamic_default
[agroprom]
 texture = map\map_agroprom
 bound_rect = -275.0,-370.0,335.0,240.0
 weathers = dynamic_default
[agroprom_underground]
 texture = map\map_agroprom_underground
 bound_rect = -13.0,-220.0,167.0,140.0
 weathers = indoor
[darkvalley]
 texture = map\map_darkvalley
 bound_rect = -215.0,-665.0,235.0,235.0
 weathers = dynamic_default
[yantar]
 texture = map\map_yantar
 bound_rect = -270.0,-405.0,270.0,135.0
 weathers = dynamic_default
[military]
 texture = map\map_military
 bound_rect = -420.0,-105.0,180.0,495.0
 weathers = dynamic_default
[stancia_2]
 texture = map\map_stancia_2
 bound_rect = -165.0,-45.0,1135.000064,605.0
 weathers = dynamic_default
[red_forest]
 texture = map\map_red_forest
 bound_rect = -285.0,-485.0,375.0,175.0
 weathers = dynamic_default
[limansk]
 texture = map\map_limansk
 bound_rect = -210.0,-415.0,210.0,425.0
 weathers = dynamic_default
[hospital]
 texture = map\map_hospital
 bound_rect = -180.0,537.0,10.0,917.0
 weathers = dynamic_default
[marsh]
 texture = map\map_marsh
 bound_rect = -445.0,-445.0,755.0,755.0
 weathers = dynamic_default
; Call of Pripyat
[zaton]
 texture = map\map_zaton
 bound_rect = -600.0,-615.0,600.0,585.0
 weathers = dynamic_default
[jupiter]
 texture = map\map_jupiter
 bound_rect = -600.0,-600.0,600.0,600.0
 weathers = dynamic_default
[jupiter_underground]
 texture = map\map_jupiter_underground
 bound_rect = -390.807584,-265.132240,349.192416,474.867776
 weathers = indoor_ambient
[pripyat]
 texture = map\map_pripyat
 bound_rect = -550.0,-550.0,550.0,550.0
 weathers = dynamic_default
[labx8]
 texture = map\map_labx8
 bound_rect = -122.440560,44.614076,-40.440560,126.614072
 weathers = indoor
'@
$defs = $defs.Replace("`n", "`r`n")
if ($defs -notmatch "`r`n$") { $defs += "`r`n" }
# Insert the global_rect inside every definition section.
foreach ($n in $list) {
    $pattern = '(?ms)^\[' + [regex]::Escape($n) + '\]\r?\n(?:(?!^\[).*\r?\n)*?(?=^\[|\z)'
    $m = [regex]::Match($defs, $pattern)
    if (-not $m.Success) { throw "Definition section missing for $n" }
    $r = Get-FinalRect $n
    $sec = $m.Value.TrimEnd("`r", "`n") + "`r`n global_rect = $r`r`n`r`n"
    $defs = $defs.Substring(0, $m.Index) + $sec + $defs.Substring($m.Index + $m.Length)
}

$text = [regex]::Replace($before, '(?ms)^\[global_map\]\s*.*?(?=^\[level_maps_single\])', [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $globalBlock }, 1)
$text = [regex]::Replace($text, '(?ms)^\[level_maps_single\]\s*.*?(?=^\[stohe_selo\])', [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $listBlock }, 1)
$text = [regex]::Replace($text, '(?ms)^\[stohe_selo\]\s*.*?(?=^;\[weapons_test\])', [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $defs }, 1)

# Validate list.
$listBody = [regex]::Match($text, '(?ms)^\[level_maps_single\]\s*(.*?)(?=^\[|\z)').Groups[1].Value
$listed = @([regex]::Matches($listBody, '(?m)^\s*([A-Za-z0-9_]+)\s*=') | ForEach-Object { $_.Groups[1].Value })
if ($listed.Count -ne 35) { throw "Expected 35 entries, got $($listed.Count)" }
if (@($listed | Sort-Object -Unique).Count -ne 35) { throw 'Duplicate level name in map list' }
$sections = @([regex]::Matches($text, '(?m)^\[([^\]]+)\]\s*$') | ForEach-Object { $_.Groups[1].Value })
if (@($sections | Sort-Object -Unique).Count -ne $sections.Count) { throw 'Duplicate sections in generated map config' }
foreach ($n in $listed) {
    if ($sections -notcontains $n) { throw "Missing map section for $n" }
    $body = [regex]::Match($text, '(?ms)^\[' + [regex]::Escape($n) + '\]\s*(.*?)(?=^\[|\z)').Groups[1].Value
    if ($body -notmatch '(?m)^\s*global_rect\s*=') { throw "Missing global_rect for $n" }
}
[IO.File]::WriteAllText($config, $text, $enc)
Write-Output "Installed unified PDA config: entries=$($listed.Count), sections=$($sections.Count), bytes=$((Get-Item $config).Length)"

# Copy CoC unified world map as ui_global_map_all (original OGSR texture untouched).
$cocMap = Join-Path $research 'coc_ui_global_map.dds'
if (-not (Test-Path -LiteralPath $cocMap)) { throw "Unified map texture not found: $cocMap" }
Copy-Item -LiteralPath $cocMap -Destination (Join-Path $game 'gamedata\textures\ui\ui_global_map_all.dds') -Force
Copy-Item -LiteralPath (Join-Path $game 'gamedata\textures\ui\ui_global_map.thm') -Destination (Join-Path $game 'gamedata\textures\ui\ui_global_map_all.thm') -Force

# Control Monolith map from the same CoC repository.
$cocControl = Join-Path $research 'map_l12u_control_monolith.dds'
if (Test-Path -LiteralPath $cocControl) {
    Copy-Item -LiteralPath $cocControl -Destination (Join-Path $game 'gamedata\textures\map\map_l12u_control_monolith.dds') -Force
    Write-Output 'Control Monolith map copied.'
} else {
    Write-Output 'WARNING: map_l12u_control_monolith.dds missing in research folder.'
}

# Map-only level.ltx descriptors for the 29 not-yet-playable levels.
# Real ZP levels and the copied Clear Sky escape are left untouched.
$stubCount = 0; $rewritten = 0
foreach ($n in $listed) {
    if ($n -in @('zaton','jupiter','pripyat','jupiter_underground','labx8','escape')) { continue }
    $dir = Join-Path $game "gamedata\levels\$n"
    $file = Join-Path $dir 'level.ltx'
    $section = [regex]::Match($text, '(?ms)^\[' + [regex]::Escape($n) + '\]\s*(.*?)(?=^\[|\z)').Groups[1].Value
    $tex = [regex]::Match($section, '(?m)^\s*texture\s*=\s*([^\r\n]+)').Groups[1].Value.Trim()
    $bounds = [regex]::Match($section, '(?m)^\s*bound_rect\s*=\s*([^\r\n]+)').Groups[1].Value.Trim()
    if (-not $tex -or -not $bounds) { throw "Missing texture/bound_rect for $n" }
    $stub = "; Map-only descriptor for the PDA overview. Not a playable level yet.`r`n[level_map]`r`ntexture = $tex`r`nbound_rect = $bounds`r`n"
    if (Test-Path -LiteralPath $file) {
        $cur = [IO.File]::ReadAllText($file, $enc)
        if ($cur -match 'Map-only descriptor') {
            if ($cur -ne $stub) { [IO.File]::WriteAllText($file, $stub, $enc); $rewritten++ }
            continue
        }
        # Existing real level.ltx without level_map: don't touch (not expected for these names).
        continue
    }
    if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    [IO.File]::WriteAllText($file, $stub, $enc)
    $stubCount++
}
Write-Output "Map-only descriptors created=$stubCount, updated=$rewritten"

# Basic texture presence check for every map definition.
$missing = @()
foreach ($n in $listed) {
    $body = [regex]::Match($text, '(?ms)^\[' + [regex]::Escape($n) + '\]\s*(.*?)(?=^\[|\z)').Groups[1].Value
    $tex = [regex]::Match($body, '(?m)^\s*texture\s*=\s*([^\r\n]+)').Groups[1].Value.Trim()
    if ($tex) {
        $tp = Join-Path $game ('gamedata\textures\' + ($tex -replace '/','\') + '.dds')
        if (-not (Test-Path -LiteralPath $tp)) { $missing += "$n -> $tp" }
    }
}
if ($missing.Count) { Write-Output 'MISSING TEXTURES:'; $missing | ForEach-Object { Write-Output $_ }; exit 1 }
Write-Output 'All referenced map textures exist.'
