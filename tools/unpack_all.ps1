# ============================================================
#  S.T.A.L.K.E.R. universal gamedata unpacker (SoC / CS / CoP)
#  Finds ALL .db archives in the chosen game folder and unpacks
#  them into gamedata, auto-detecting format (xdb = CS/CoP,
#  2947 = SoC).
# ============================================================

param(
    [string]$GamePath = "",
    [string]$OutputPath = "",
    [ValidateSet('auto','xdb','2947ru','2947ww')]
    [string]$Format = 'auto'
)

$ErrorActionPreference = 'Stop'
$conv = 'D:\Stalker\Tools\STK_Unpacker\bin\xrUnpacker32.exe'

function Pick-Folder([string]$Title) {
    Add-Type -AssemblyName System.Windows.Forms
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = $Title
    $dlg.ShowNewFolderButton = $false
    if ($dlg.ShowDialog() -eq 'OK') { return $dlg.SelectedPath }
    return ''
}

if (-not (Test-Path -LiteralPath $conv)) {
    Write-Host "Converter not found: $conv"; exit 1
}

if (-not $GamePath) {
    $GamePath = Pick-Folder 'Select the GAME ROOT folder (the one with bin, gamedata, resources, levels...)'
}
if (-not $GamePath) { Write-Host 'Cancelled: game folder not selected.'; exit 1 }
$GamePath = (Resolve-Path -LiteralPath $GamePath).Path

if (-not $OutputPath) { $OutputPath = Join-Path $GamePath 'gamedata' }
New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null
$OutputPath = (Resolve-Path -LiteralPath $OutputPath).Path

Write-Host "Game    : $GamePath"
Write-Host "Output  : $OutputPath"
Write-Host ''

if ($Format -eq 'auto') {
    if (Test-Path (Join-Path $GamePath 'gamedata.dbx')) { $Format = 'xdb' }
    elseif (Get-ChildItem $GamePath -File -Filter 'gamedata.db*' | Where-Object { $_.Name -match '^gamedata\.db[0-9]*$' }) { $Format = 'xdb' }
    elseif (Test-Path (Join-Path $GamePath 'level.db')) { $Format = 'xdb' }
    else { $Format = '2947ru' }
}
Write-Host "Format  : $Format"
Write-Host ''

$archives = Get-ChildItem -LiteralPath $GamePath -Recurse -File -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -match '\.(db|db0|db1|db2|db3|db4|db5|db6|db7|db8|db9|dbx)$' }

if (-not $archives) { Write-Host 'No .db archives found in the selected folder.'; exit 1 }

$base   = @($archives | Where-Object { $_.FullName -notmatch '\\patches\\' })
$patch  = @($archives | Where-Object { $_.FullName -match '\\patches\\' } | Sort-Object Name)
$ordered = @($base | Sort-Object FullName) + $patch

Write-Host "Archives found: $($ordered.Count) (base: $($base.Count), patches: $($patch.Count))"
Write-Host ''

$ok = 0; $fail = 0
$i = 0
foreach ($a in $ordered) {
    $i++
    $rel = $a.FullName.Substring($GamePath.Length).TrimStart('\')
    Write-Host ("[{0}/{1}] {2}" -f $i, $ordered.Count, $rel) -NoNewline
    try {
        $tmpOut = Join-Path $OutputPath ('__tmp_' + $a.BaseName)
        $errLog = Join-Path $env:TEMP ('unpack_' + $a.BaseName + '_err.txt')
        $proc = Start-Process -FilePath $conv -ArgumentList @('-unpack', "-$Format", ('"' + $a.FullName + '"'), '-dir', ('"' + $tmpOut + '"')) -WorkingDirectory (Split-Path $conv) -WindowStyle Hidden -RedirectStandardError $errLog -PassThru -Wait
        if (Test-Path $tmpOut) {
            Get-ChildItem -LiteralPath $tmpOut -Recurse -File | ForEach-Object {
                $sub = $_.FullName.Substring($tmpOut.Length).TrimStart('\')
                $dest = Join-Path $OutputPath $sub
                New-Item -ItemType Directory -Path (Split-Path $dest) -Force | Out-Null
                Move-Item -LiteralPath $_.FullName -Destination $dest -Force
            }
            Remove-Item -LiteralPath $tmpOut -Recurse -Force -ErrorAction SilentlyContinue
        }
        $ok++
        Write-Host '  OK'
    } catch {
        $fail++
        Write-Host '  ERROR'
    }
}

Write-Host ''
Write-Host "Done. Unpacked: $ok, errors: $fail"
Write-Host "Files in: $OutputPath"
$total = Get-ChildItem -LiteralPath $OutputPath -Recurse -File
Write-Host "Total files: $($total.Count)"
