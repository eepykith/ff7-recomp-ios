# FF7Recomp Builder for Windows: finds FINAL FANTASY VII in your Steam libraries, then runs
# build_ipa.py (the same build as the Mac Builder's) with this folder's own Python and LLVM, and
# writes FF7Recomp.ipa in the "FF7Recomp Builder" folder. The IPA is for your own devices only.
#
#   powershell -ExecutionPolicy Bypass -File build.ps1 [-Game <folder>] [-Out <file.ipa>]
param(
    [string]$Game = "",
    [string]$Out = ""
)
$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path      # ...\FF7Recomp Builder\builder
$top = Split-Path -Parent $here                              # ...\FF7Recomp Builder
$python = Join-Path $here "python\python.exe"
$script = Join-Path $here "build_ipa.py"
$kit = Join-Path $here "kit"
$toolchain = Join-Path $here "toolchain"
$gameName = "FINAL FANTASY VII Steam Edition"

function Test-Game([string]$dir) {
    return (Test-Path -LiteralPath (Join-Path $dir "ff7\resources\ff7_1.02\ff7_en") -PathType Leaf) -and
           (Test-Path -LiteralPath (Join-Path $dir "ff7\workingdir\data\field") -PathType Container)
}

# Steam's libraries: Steam's own folder, then every library in its libraryfolders.vdf
function Find-Game {
    $steams = @()
    foreach ($key in "HKCU:\Software\Valve\Steam", "HKLM:\SOFTWARE\WOW6432Node\Valve\Steam") {
        try {
            $p = Get-ItemProperty -Path $key -ErrorAction Stop
            if ($p.SteamPath) { $steams += $p.SteamPath }
            if ($p.InstallPath) { $steams += $p.InstallPath }
        } catch { }
    }
    $steams += "${env:ProgramFiles(x86)}\Steam"
    $libraries = @()
    foreach ($s in $steams) {
        $s = $s -replace "/", "\"
        $libraries += $s
        $vdf = Join-Path $s "steamapps\libraryfolders.vdf"
        if (Test-Path -LiteralPath $vdf) {
            foreach ($m in [regex]::Matches((Get-Content -LiteralPath $vdf -Raw), '"path"\s+"([^"]+)"')) {
                $libraries += ($m.Groups[1].Value -replace "\\\\", "\")
            }
        }
    }
    foreach ($lib in ($libraries | Select-Object -Unique)) {
        $dir = Join-Path $lib "steamapps\common\$gameName"
        if (Test-Game $dir) { return $dir }
    }
    return $null
}

Write-Host "FF7Recomp Builder for Windows" -ForegroundColor Cyan
Write-Host "Builds FF7Recomp.ipa from your own copy of the 2026 Steam re-release of FINAL FANTASY VII (not the 2013 version). For your own devices only: never share the IPA."
Write-Host ""

foreach ($need in $python, $script, (Join-Path $kit "VERSION"), (Join-Path $toolchain "bin\clang.exe")) {
    if (-not (Test-Path -LiteralPath $need)) {
        Write-Host "The Builder is incomplete ($need is missing). Download FF7Recomp Builder for Windows again and unzip all of it." -ForegroundColor Red
        exit 1
    }
}

if (-not $Game) {
    $Game = Find-Game
    if ($Game) {
        Write-Host "Game: $Game"
    } else {
        Write-Host "FINAL FANTASY VII wasn't found in your Steam libraries. Pick the `"$gameName`" folder (the one with ff7 inside)."
        Add-Type -AssemblyName System.Windows.Forms
        $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
        $dlg.Description = "Pick the `"$gameName`" folder (the one with ff7 inside)"
        if ($dlg.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { Write-Host "No folder picked."; exit 1 }
        $Game = $dlg.SelectedPath
    }
}
if (-not $Out) { $Out = Join-Path $top "FF7Recomp.ipa" }
$work = Join-Path $env:LOCALAPPDATA "FF7Recomp Builder\work"
Write-Host "IPA:  $Out"
Write-Host ""

# Python's own errors come on stderr: shown, not thrown (Windows PowerShell 5.1 would stop on them)
$ErrorActionPreference = "Continue"
$started = Get-Date
$failed = $null
$done = $null
# -u: lines as they come; -I -B: only the Builder's own modules, no .pyc files left behind
& $python -u -I -B $script --kit $kit --toolchain $toolchain --game $Game --out $Out --work $work 2>&1 | ForEach-Object {
    $line = "$_"
    if ($line.StartsWith("STEP ")) {
        Write-Host ("  " + $line.Substring(5))
    } elseif ($line.StartsWith("PROGRESS ")) {
        $f = [double]::Parse($line.Substring(9), [Globalization.CultureInfo]::InvariantCulture)
        Write-Progress -Activity "Building FF7Recomp.ipa" -PercentComplete ([math]::Min(100, [int]($f * 100)))
    } elseif ($line.StartsWith("ERROR ")) {
        $failed = $line.Substring(6)
    } elseif ($line.StartsWith("DONE ")) {
        $done = $line.Substring(5)
    } elseif ($line) {
        Write-Host "    $line" -ForegroundColor DarkGray
    }
}
$code = $LASTEXITCODE
Write-Progress -Activity "Building FF7Recomp.ipa" -Completed
Write-Host ""
if ($code -ne 0 -or $failed) {
    if (-not $failed) { $failed = "The build stopped (exit $code)." }
    Write-Host "Build failed: $failed" -ForegroundColor Red
    Write-Host "Build again to go on: what was done is kept."
    exit 1
}
$mins = [int]((Get-Date) - $started).TotalMinutes
Write-Host "Done in about $mins min: $Out" -ForegroundColor Green
Write-Host "Sideload it with Sideloadly or AltStore; keep the extended virtual addressing entitlement."
Start-Process explorer.exe -ArgumentList "/select,`"$Out`""
