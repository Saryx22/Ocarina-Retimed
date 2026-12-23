<#
Ocarina Retimed by Saryx22 for Longshot 4: the install in one pass.

  powershell -NoProfile -ExecutionPolicy Bypass -File Install.ps1 [-Nup <file.nup>] [-Longshot <Longshot.exe>]
                                                                  [-Target <folder>] [-Language <en-US|de|fr|...>] [-Shader] [-NoQuestions]

What it does (all of it is also in "Install guide.md", to do by hand):
  1. checks the package (file list and Mod/Source hashes against Package-SHA256.txt), the NUP and the Longshot program (version 4.3 or
     newer, with the command from-source)
  2. makes the mod's files from the NUP (Mod\Mod.bbm holds only the mod's changes, no game files; Mod\ModBauen.cs
     applies them to the game's files and checks each one against its checksum)
  3. has that Longshot build a Longshot of its own from Source\source.tar.gz (with the mod's changes) into
     <Target>\Longshot.exe
  4. sets up <Target>\profile: profile.json and mods\OcarinaRetimed
  5. has the new Longshot build the game from the NUP (<Target>\builds\default)
  6. writes <Target>\Start Zelda.cmd

The NUP is only read. Save files (<Target>\profile\saves) and settings are never touched.
Without -Nup: the only *.nup next to or above this folder, otherwise a window asks. Without -Longshot: the newest
version the Longshot launcher has installed, otherwise a window asks. Without -Target: the folder "Game" next to this
file; a window shows what will happen before it starts and lets you choose another folder. Without -Language: the
language of Windows (one of the game's 16; you can change it later in Longshot's menu).
-NoQuestions: no windows (for calls from a script or by an AI); what is missing is an error then.
The first pass needs internet (Longshot downloads its build tools) and, depending on the PC, a quarter of an hour to
more than an hour; a later one a few minutes.
(The old German names -Ziel, -Sprache and -OhneFragen still work.)
#>
param(
    [string]$Nup,
    [string]$Longshot,
    [Alias('Target')][string]$Ziel,
    [Alias('Language')][string]$Sprache = '',
    [switch]$Shader,
    [Alias('NoQuestions')][switch]$OhneFragen
)
$ErrorActionPreference = 'Stop'
$hier = Split-Path -Parent $MyInvocation.MyCommand.Path
$commit = 'd5018a967f6b31bc1f1663e3f2c43ec5efc2a961'   # Longshot 4.3.1: the state the mod's source code stands on
$marke = '[0400486024DEC000][v131072]'                # game version 2.0.0 in the NUP's name
$name = '4.3.1-bb'
$mindest = [version]'4.3'                             # an older build program: not tried with this source code

$titel = 'Ocarina Retimed by Saryx22'
$fragen = -not $OhneFragen
if ($fragen) {
    try { Add-Type -AssemblyName System.Windows.Forms } catch { $fragen = $false }
}

function Sag([string]$t) { Write-Host $t }
function Halt([string]$t) {
    Write-Host ('ERROR: ' + $t) -ForegroundColor Red
    if ($fragen) { [void][Windows.Forms.MessageBox]::Show($t, $titel + ': install stopped', 'OK', 'Error') }
    exit 1
}
# A window to choose a file; empty when cancelled.
function Waehle-Datei([string]$ueberschrift, [string]$filter) {
    $d = New-Object Windows.Forms.OpenFileDialog
    $d.Title = $ueberschrift; $d.Filter = $filter; $d.CheckFileExists = $true
    if ($d.ShowDialog() -eq 'OK') { return $d.FileName }
    return ''
}
function Lang([string]$p) { if ($p -match '^[A-Za-z]:\\') { return '\\?\' + $p }; return $p }
function Frei-GB([string]$pfad) {
    try { return [math]::Floor((New-Object IO.DriveInfo ([IO.Path]::GetPathRoot($pfad))).AvailableFreeSpace / 1GB) } catch { return -1 }
}

# Starts a Longshot program, writes its output to a log and waits; returns the exit code.
function Longshot-Lauf([string]$exe, [string]$argumente, [string]$protokoll, [string]$was) {
    Sag ('  ' + $was + ' ... (log: ' + $protokoll + ')')
    $p = Start-Process -FilePath $exe -ArgumentList $argumente -NoNewWindow -PassThru `
        -RedirectStandardOutput $protokoll -RedirectStandardError ($protokoll + '.errors')
    $griff = $p.Handle   # (otherwise PowerShell does not know the exit code later)
    $start = Get-Date
    $zuletzt = ''
    while (-not $p.HasExited) {
        Start-Sleep -Seconds 20
        $zeile = Get-Content -LiteralPath $protokoll -Tail 1 -ErrorAction SilentlyContinue
        if ($zeile -and $zeile -ne $zuletzt) {
            $zuletzt = $zeile
            $kurz = $zeile.Trim(); if ($kurz.Length -gt 100) { $kurz = $kurz.Substring(0, 100) }
            Sag ('    {0,3} min: {1}' -f [int]((Get-Date) - $start).TotalMinutes, $kurz)
        }
    }
    $p.WaitForExit()
    return $p.ExitCode
}

function Longshot-Version([string]$exe) {
    $aus = Join-Path $env:TEMP ('bb-version-' + $PID + '.txt')
    try {
        $p = Start-Process -FilePath $exe -ArgumentList '--version' -NoNewWindow -Wait -PassThru -RedirectStandardOutput $aus
        return (Get-Content -LiteralPath $aus -TotalCount 1)
    } catch { return '' } finally { Remove-Item -LiteralPath $aus -ErrorAction SilentlyContinue }
}

Sag ($titel + ' for Longshot 4: install')
if ([IntPtr]::Size -ne 8) { Halt 'The install needs a 64-bit Windows and the 64-bit PowerShell.' }

# --- the game's language: -Language, otherwise that of Windows (the game's 16; changeable later in Longshot's menu)
$sprachen = 'en-US','en-GB','fr','fr-CA','de','it','es','es-419','pt-BR','nl','pl','ru','ja','ko','zh-Hans','zh-Hant'
if (-not $Sprache) {
    $w = (Get-UICulture).Name
    $Sprache = switch -Regex ($w) {
        '^de'                    { 'de'; break }
        '^en-GB'                 { 'en-GB'; break }
        '^fr-CA'                 { 'fr-CA'; break }
        '^fr'                    { 'fr'; break }
        '^it'                    { 'it'; break }
        '^es-ES'                 { 'es'; break }
        '^es'                    { 'es-419'; break }
        '^pt'                    { 'pt-BR'; break }
        '^nl'                    { 'nl'; break }
        '^pl'                    { 'pl'; break }
        '^ru'                    { 'ru'; break }
        '^ja'                    { 'ja'; break }
        '^ko'                    { 'ko'; break }
        '^zh-(TW|HK|MO|Hant)'    { 'zh-Hant'; break }
        '^zh'                    { 'zh-Hans'; break }
        default                  { 'en-US' }
    }
}
$treffer = $sprachen | Where-Object { $_ -ieq $Sprache }
if (-not $treffer) { Halt ('The game does not have the language "' + $Sprache + '". Possible: ' + ($sprachen -join ', ') + '.') }
$Sprache = @($treffer)[0]

# --- 1. the package
$archiv = Join-Path $hier 'Source\source.tar.gz'
$bbm = Join-Path $hier 'Mod\Mod.bbm'
$modbau = Join-Path $hier 'Mod\ModBauen.cs'
$zstd = Join-Path $hier 'Mod\libzstd.dll'
foreach ($teil in @($archiv, $bbm, $modbau, $zstd)) {
    if (-not (Test-Path -LiteralPath $teil)) { Halt ('Missing from the package: ' + $teil + ' (fully unpacked? Unpack into a short path.)') }
}
# Every file of the list Package-SHA256.txt must be there and right (when unpacking, Windows leaves out files whose
# whole path is longer than 260 characters).
$liste = Join-Path $hier 'Package-SHA256.txt'
if (-not (Test-Path -LiteralPath $liste)) { Halt ('Missing from the package: ' + $liste) }
$rechner = [Security.Cryptography.SHA256]::Create()
$fehlt = @(); $falsch = @(); $zahl = 0
foreach ($zeile in [IO.File]::ReadAllLines($liste, [Text.Encoding]::UTF8)) {
    if ($zeile.Length -lt 67) { continue }
    $soll = $zeile.Substring(0, 64)
    $rel = $zeile.Substring(66)
    $pfad = Join-Path $hier $rel.Replace('/', '\')
    if ($pfad.Length -ge 248 -and $pfad -match '^[A-Za-z]:\\') { $pfad = '\\?\' + $pfad }
    if (-not [IO.File]::Exists($pfad)) { $fehlt += $rel; continue }
    $zahl++
    if (-not ($rel.StartsWith('Mod/') -or $rel.StartsWith('Source/'))) { continue }
    $strom = [IO.File]::OpenRead($pfad)
    try { $ist = [BitConverter]::ToString($rechner.ComputeHash($strom)).Replace('-', '').ToLower() } finally { $strom.Dispose() }
    if ($ist -ne $soll) { $falsch += $rel }
}
if ($fehlt.Count -gt 0) {
    Halt ($fehlt.Count.ToString() + ' files are missing from the package, the first: ' + $fehlt[0] + '. Not fully unpacked (path too long?): unpack the package into a short folder, for example C:\Retimed.')
}
if ($falsch.Count -gt 0) {
    Halt ($falsch.Count.ToString() + ' files of the package are damaged, the first: ' + $falsch[0] + '. Unpack the package again or download it again.')
}
Sag ('  Package complete: ' + $zahl + ' files.')

# --- the NUP
if (-not $Nup) {
    $gefunden = @()
    foreach ($ordner in @($hier, (Split-Path -Parent $hier))) {
        if ($ordner) { $gefunden += @(Get-ChildItem -LiteralPath $ordner -Filter '*.nup' -File -ErrorAction SilentlyContinue) }
    }
    if ($gefunden.Count -eq 1) { $Nup = $gefunden[0].FullName }
    elseif ($fragen) {
        $Nup = Waehle-Datei 'Please choose your own NUP of Zelda: Ocarina of Time (game version 2.0.0)' 'The game''s NUP (*.nup)|*.nup'
        if (-not $Nup) { Sag 'Cancelled: no NUP chosen.'; exit 1 }
    }
    else { Halt ('Please name the NUP: -Nup <file.nup> (found next to the package: ' + $gefunden.Count + ')') }
}
if (-not (Test-Path -LiteralPath $Nup -PathType Leaf)) { Halt ('The NUP does not exist: ' + $Nup) }
$Nup = (Get-Item -LiteralPath $Nup).FullName
if (-not (Split-Path -Leaf $Nup).Contains($marke)) {
    Sag ('  Note: the NUP''s name does not contain ' + $marke + '. The mod is made for game version 2.0.0;')
    Sag  '  with another game version its files do not fit. Going on anyway.'
}

# --- the Longshot program that builds
if (-not $Longshot) {
    $kandidaten = @()
    $versionen = Join-Path $env:LOCALAPPDATA 'Longshot\data\versions'
    if (Test-Path -LiteralPath $versionen) {
        foreach ($v in Get-ChildItem -LiteralPath $versionen -Directory) {
            $exe = Join-Path $v.FullName 'Longshot.exe'
            if (Test-Path -LiteralPath $exe) { $kandidaten += Get-Item -LiteralPath $exe }
        }
    }
    $kandidaten = @($kandidaten | Sort-Object LastWriteTime -Descending)
    if ($kandidaten.Count -gt 0) { $Longshot = $kandidaten[0].FullName }
    elseif ($fragen) {
        [void][Windows.Forms.MessageBox]::Show("No installed Longshot was found on this PC.`n`nThe mod needs Longshot 4.3 or newer (https://git.magicbean.dev/MagicBeanDev/Longshot/releases). If it is already there, choose its Longshot.exe in the next window.", $titel, 'OK', 'Information')
        $Longshot = Waehle-Datei 'Please choose the Longshot.exe of Longshot 4.3 or newer' 'Longshot.exe|Longshot.exe'
        if (-not $Longshot) { Sag 'Cancelled: no Longshot chosen.'; exit 1 }
    }
    else { Halt 'No installed Longshot found. Please name it: -Longshot <path to the Longshot.exe of a version 4.3 or newer>' }
}
if (-not (Test-Path -LiteralPath $Longshot -PathType Leaf)) { Halt ('The Longshot program does not exist: ' + $Longshot) }
$Longshot = (Get-Item -LiteralPath $Longshot).FullName
$version = Longshot-Version $Longshot
if ($version -notmatch 'longshot-builder\s+v?(\d+)\.(\d+)') { Halt ('This is not a Longshot build program (its answer to --version: "' + $version + '"): ' + $Longshot) }
if ([version]($Matches[1] + '.' + $Matches[2]) -lt $mindest) {
    Halt ('Longshot ' + $mindest + ' or newer is needed as the build program, found: ' + $version + '. Update in the Longshot launcher or name one: -Longshot <Longshot.exe of a newer version>.')
}

# --- the target
$zielGenannt = [bool]$Ziel
if (-not $Ziel) { $Ziel = Join-Path $hier 'Game' }
$Ziel = $Ziel.TrimEnd('\')
# Without -Target a window shows what will happen and lets you choose another folder.
while ($fragen -and -not $zielGenannt) {
    $knapp = ''
    $frei = Frei-GB $Ziel
    if ($frei -ge 0 -and $frei -lt 5) { $knapp += "`n`nNote: the drive of the target folder has only $frei GB free; about 4 GB are needed." }
    $frei = Frei-GB $env:LOCALAPPDATA
    if ($frei -ge 0 -and $frei -lt 22) { $knapp += "`n`nNote: the Windows drive has only $frei GB free; Longshot needs about 20 GB there for its build files." }
    $text = "The game with the mod will now be set up.`n`n" +
            "Your NUP (only read, never changed):`n   $Nup`n`n" +
            "The Longshot that builds (stays unchanged):`n   $version`n`n" +
            "Target folder:`n   $Ziel`n`n" +
            "Game language: $Sprache (like Windows; you can change it later in Longshot's menu)`n`n" +
            "The first time this takes a quarter of an hour to more than an hour, depending on the PC and the internet. Just leave the window with the progress open." +
            $knapp + "`n`n" +
            "Yes = install now`nNo = choose another target folder`nCancel = do nothing"
    $antwort = [Windows.Forms.MessageBox]::Show($text, $titel + ': install', 'YesNoCancel', 'Question')
    if ($antwort -eq 'Yes') { break }
    if ($antwort -ne 'No') { Sag 'Cancelled: nothing was changed.'; exit 1 }
    $d = New-Object Windows.Forms.FolderBrowserDialog
    $d.Description = 'Folder for the game with the mod (a short path is best, for example C:\Retimed)'
    $d.ShowNewFolderButton = $true
    if ($d.ShowDialog() -eq 'OK') {
        $wahl = $d.SelectedPath.TrimEnd('\')
        # an empty folder or an earlier install becomes the target itself, otherwise a subfolder in it
        $leer = -not (Get-ChildItem -LiteralPath $wahl -Force -ErrorAction SilentlyContinue | Select-Object -First 1)
        if ($leer -or (Test-Path -LiteralPath (Join-Path $wahl 'profile'))) { $Ziel = $wahl } else { $Ziel = Join-Path $wahl 'OcarinaRetimed' }
    }
}
if (-not (Test-Path -LiteralPath $Ziel)) { New-Item -ItemType Directory -Path $Ziel | Out-Null }
$Ziel = (Get-Item -LiteralPath $Ziel).FullName.TrimEnd('\')
$protokolle = Join-Path $Ziel 'Install-Logs'
if (-not (Test-Path -LiteralPath $protokolle)) { New-Item -ItemType Directory -Path $protokolle | Out-Null }

if (Get-Process -Name 'longshot-game' -ErrorAction SilentlyContinue) { Halt 'The game is running. Close it first, then install.' }

Sag ('  NUP:      ' + $Nup)
Sag ('  Longshot: ' + $Longshot + '  (' + $version + ')')
Sag ('  Target:   ' + $Ziel)
Sag ('  Language: ' + $Sprache)

# --- 2. the mod's files from the NUP (first: a NUP that does not fit shows after a minute this way, not only after
#        the long build). They are made in a temporary folder and go into the profile in step 4.
Sag '  Step 1 of 3: making the mod''s files from the NUP (about a minute) ...'
$mod = Join-Path $Ziel 'Install-Temp\Mod'
if ([IO.Directory]::Exists((Lang (Split-Path -Parent $mod)))) { [IO.Directory]::Delete((Lang (Split-Path -Parent $mod)), $true) }
try {
    Add-Type -Path $modbau
    $zahl = [BBMod]::Bauen($Nup, $bbm, $zstd, $mod)
} catch {
    $grund = $_.Exception.Message
    if ($_.Exception.InnerException) { $grund = $_.Exception.InnerException.Message }
    Halt ('The mod''s files could not be made from this NUP: ' + $grund)
}
Sag ('    ' + $zahl + ' files made and checked.')

# --- 3. our Longshot from the source code
$merk = Join-Path $Ziel 'source.json'   # (otherwise from-source takes the same state as already built)
if (Test-Path -LiteralPath $merk) { Remove-Item -LiteralPath $merk }
$ende = Longshot-Lauf $Longshot ('from-source --archive "{0}" --commit {1} --out "{2}" --name {3} --output text' -f $archiv, $commit, $Ziel, $name) `
    (Join-Path $protokolle 'longshot.log') 'Step 2 of 3: building Longshot with the mod''s changes'
$eigenes = Join-Path $Ziel 'Longshot.exe'
if ($ende -ne 0 -or -not (Test-Path -LiteralPath $eigenes)) { Halt ('Building Longshot failed (exit code ' + $ende + '). See ' + (Join-Path $protokolle 'longshot.log')) }

# --- 4. the profile with the mod folder
$profil = Join-Path $Ziel 'profile'
$modZiel = Join-Path $profil 'mods\OcarinaRetimed'
if (-not (Test-Path -LiteralPath (Join-Path $profil 'mods'))) { New-Item -ItemType Directory -Path (Join-Path $profil 'mods') | Out-Null }
& robocopy.exe $mod $modZiel /MIR /R:2 /W:2 /NFL /NDL /NJH /NP | Out-File -FilePath (Join-Path $protokolle 'mod-copy.log') -Encoding utf8
if ($LASTEXITCODE -ge 8) { Halt ('The mod folder was not copied completely. See ' + (Join-Path $protokolle 'mod-copy.log')) }
[IO.Directory]::Delete((Lang (Split-Path -Parent $mod)), $true)
foreach ($teil in @('romfs', 'Held\romfs', 'Legende\romfs', 'Auswahl\romfs', 'Start\romfs')) {
    if (-not (Test-Path -LiteralPath (Join-Path $modZiel $teil))) { Halt ('Missing from the copied mod folder: ' + $teil) }
}
$profilDatei = Join-Path $profil 'profile.json'
if (Test-Path -LiteralPath $profilDatei) {
    $text = [IO.File]::ReadAllText($profilDatei)
    if (-not $text.Contains('"local/OcarinaRetimed"')) {
        Halt ($profilDatei + ' does not name the mod. The list "mods" needs: {"id": "local/OcarinaRetimed", "path": "mods/OcarinaRetimed", "on": true, "copied": true} and next to it "mods_recorded": 1 (see Install guide.md).')
    }
    Sag '  The profile is already there: save files and settings stay, the mod folder is renewed.'
} else {
    $spiel = $Nup.Replace('\', '\\').Replace('"', '\"')
    $zeilen = @(
        '{',
        '  "v": 1,',
        '  "name": "Default",',
        ('  "game": "' + $spiel + '",'),
        ('  "language": "' + $Sprache + '",'),
        '  "prepare_shaders": false,',
        '  "mods_recorded": 1,',
        '  "mods": [',
        '    {"id": "local/OcarinaRetimed", "path": "mods/OcarinaRetimed", "on": true, "copied": true}',
        '  ]',
        '}'
    )
    [IO.File]::WriteAllText($profilDatei, ($zeilen -join "`n") + "`n", (New-Object Text.UTF8Encoding $false))
}

# --- 5. the game from the NUP
$vorbereiten = 'off'; if ($Shader) { $vorbereiten = 'on' }   # (not $shader: PowerShell does not tell upper from lower case)
$ende = Longshot-Lauf $eigenes ('build --profile "{0}" --game "{1}" --language {2} --upscaler none --prepare-shaders {3} --output text' -f $profil, $Nup, $Sprache, $vorbereiten) `
    (Join-Path $protokolle 'game.log') 'Step 3 of 3: building the game from the NUP'
if ($ende -ne 0 -or -not (Test-Path -LiteralPath (Join-Path $Ziel 'builds\default\longshot-game.exe'))) {
    Halt ('Building the game failed (exit code ' + $ende + '). See ' + (Join-Path $protokolle 'game.log'))
}

# --- 6. the starter
$starter = Join-Path $Ziel 'Start Zelda.cmd'
$inhalt = @(
    '@echo off',
    'rem Starts Longshot 4 with Ocarina Retimed. Save files and settings are in profile\ next to this file.',
    'start "" /D "%~dp0" "%~dp0Longshot.exe"'
)
[IO.File]::WriteAllText($starter, ($inhalt -join "`r`n") + "`r`n", [Text.Encoding]::ASCII)

Sag ''
Sag 'Done.'
Sag ('  Start with: ' + $starter)
Sag ('  Save files: ' + (Join-Path $profil 'saves\Abenteuer'))
Sag  '  On its first start the game prepares its shaders; that takes a few minutes, once.'
Sag  '  Expected: "Start" on the title screen opens the file select with three files.'
if ($fragen -and -not $zielGenannt) {
    [void][Windows.Forms.MessageBox]::Show("Done.`n`nStart with:`n   $starter`n`nOn its first start the game prepares its shaders; that takes a few minutes, once.", $titel + ': install done', 'OK', 'Information')
}
exit 0
