# Ocarina Retimed by Saryx22 for Longshot 4 – Install guide

A guide for the person or the AI setting up this mod on a PC. The mod changes *The Legend of Zelda: Ocarina of Time*
(Switch 2, **game version 2.0.0**) and runs on **Longshot 4** (built and checked on 4.3.1).

**All 16 languages of the game are supported.** The file select, the rules of the modes and the changed sentences
appear in the language the game runs in: English (US, UK), French (France, Canada), German, Italian, Spanish (Spain,
Latin America), Portuguese, Dutch, Polish, Russian, Japanese, Korean, Chinese (simplified, traditional). The install
takes the language of your Windows; you can change it later in Longshot's menu.

## What you need

| From the PC's owner | From this package |
|---|---|
| your own NUP of the game, game version 2.0.0 (`[0400486024DEC000][v131072]` in the file name) | everything else |
| an installed Longshot **4.3.1 or newer** (or just its `Longshot.exe`) | |
| internet for the first install (Longshot downloads its build tools) | |
| about 25 GB of free space (around 20 GB of Longshot's build files under `%LOCALAPPDATA%\Longshot\cache`, 4 GB for the folder `Game`), Windows 10 or 11 | |

The install needs no Python or other programs.

**In short:** unpack the package into a short folder (for example `C:\Retimed`), double-click `Install.cmd`, choose
your own NUP in the window, wait, play with `Game\Start Zelda.cmd`.

**There are no game files in the package.** The mod's files are made on your own PC from your own NUP during the
install (see "Why it builds").

## Why it builds

With Longshot 4 it is not enough to put files into a mod folder. The file select with Navi, the three modes
(Adventurer, Hero, Legend), the Game Over counter, the louder German voices and more are changes to the program
itself. So this package holds the **whole source code of Longshot 4.3.1 with our changes**, and Longshot builds a
Longshot of its own from it on this PC (Longshot 4 can do that by itself: `Longshot.exe from-source`). Finished
programs are left out on purpose: Longshot builds the game for the processor of each PC.

Then there is the mod folder `OcarinaRetimed` with the changed game files. It is not in the package ready-made
either, because it consists of files of the game: `Mod\Mod.bbm` holds only what the mod changes in each file (just
under 3 MB for 220 files). The install reads each file of the game from your own NUP, applies the change, checks the
result against a checksum and writes it into the mod folder (`Mod\ModBauen.cs`, compiled by PowerShell during the
install; `Mod\libzstd.dll` packs and unpacks; `Mod\Contents.txt` lists the files). If the NUP does not fit game
version 2.0.0, the install stops here after about a minute with a message.

The owner's installed Longshot is **not changed**. A folder of its own is made (`Game`) with its own profile; the
existing Longshot save files and settings stay where they are.

## Rules (never break them)

1. **The NUP is never written**, moved or renamed. Read only. The built game reads its data from the NUP where it is:
   if it is moved later, run the install once more.
2. **Never install or build while the game is running.**
3. **Never change or delete the owner's save files.** They are in `Game\profile\saves`.
4. Licence terms (for example NVIDIA's for DLSS) are accepted only by the owner in person.

## Install

1. Unpack the package into a **short path** (for example `C:\Retimed`), not deep inside subfolders: Windows leaves
   out, silently or with a message, files whose whole path is longer than 260 characters. The folder you unpack into
   should be at most about 60 characters long. The install first checks every file against `Package-SHA256.txt` and
   says if something is missing.
2. Start `Install.cmd` (double-click). Without options it takes the only `*.nup` next to or above the package folder
   (otherwise a window asks for the NUP), the newest version the Longshot launcher has installed
   (`%LOCALAPPDATA%\Longshot\data\versions\<version>\Longshot.exe`; otherwise a window asks for the `Longshot.exe`),
   and builds into `Game` in the package folder. Before it starts, a window shows what will happen: Yes = install,
   No = choose another target folder, Cancel = do nothing. With options (the better way for an AI, without windows
   and without the `pause` of the CMD):

   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File Install.ps1 -Nup "<path>\<name>.nup" -Longshot "<path>\Longshot.exe" -Target "<folder>" -NoQuestions
   ```

   `-ExecutionPolicy Bypass` applies to this one call only and changes no setting of the PC. `-Shader` has the
   shaders prepared right away (otherwise the game does it on its first start). `-Language <code>` sets the game's
   language (`en-US`, `en-GB`, `fr`, `fr-CA`, `de`, `it`, `es`, `es-419`, `pt-BR`, `nl`, `pl`, `ru`, `ja`, `ko`,
   `zh-Hans`, `zh-Hant`); without it the install takes the language of Windows.
3. Wait. The first pass takes a quarter of an hour to more than an hour, depending on the PC and the connection (let
   it run in the background), a later one with the build files of the first time about ten minutes; the script shows
   the last line of the log every 20 seconds. Logs: `Game\Install-Logs`.
4. Start with `Game\Start Zelda.cmd`.

**Expected:** "Start" on the title screen opens the file select with three files; on an empty file, A opens the
choice Adventurer, Hero, Legend. After 30 seconds without input the frame fades out and Navi takes off. After the
choice Longshot restarts once and loads the adventure.

## What the script does (to do by hand)

```text
[BBMod]::Bauen(<NUP>, Mod\Mod.bbm, Mod\libzstd.dll, <Target>\Install-Temp\Mod)   (from Mod\ModBauen.cs, with Add-Type)
        -> the mod folder, made from the NUP and checked file by file
<Longshot.exe 4.3.1+> from-source --archive Source\source.tar.gz --commit d5018a967f6b31bc1f1663e3f2c43ec5efc2a961
                 --out <Target> --name 4.3.1-bb --output text
        -> <Target>\Longshot.exe (our Longshot). Delete <Target>\source.json first, or the state counts as built.
<Target>\Install-Temp\Mod  ->  <Target>\profile\mods\OcarinaRetimed   (robocopy /MIR; long paths), delete the temp folder
create <Target>\profile\profile.json if it is missing:
        {"v": 1, "name": "Default", "game": "<NUP>", "language": "<code>", "prepare_shaders": false, "mods_recorded": 1,
         "mods": [{"id": "local/OcarinaRetimed", "path": "mods/OcarinaRetimed", "on": true, "copied": true}]}
<Target>\Longshot.exe build --profile <Target>\profile --game <NUP> --language <code> --upscaler none
                 --prepare-shaders off --output text
        -> <Target>\builds\default (the game)
<Target>\Longshot.exe without options starts the game with <Target>\profile.
```

`Longshot.exe` is a window program: start it from PowerShell with `Start-Process -Wait -RedirectStandardOutput <file>`,
or you will not see its output. Longshot keeps its build files under `%LOCALAPPDATA%\Longshot\cache` (several GB;
that is Longshot's own place).

## Where things are (after the install)

| Place | What |
|---|---|
| `Game\Longshot.exe` | our Longshot: starts the game, rebuilds when needed |
| `Game\builds\default` | the built game |
| `Game\profile\mods\OcarinaRetimed` | the mod folder: `romfs` (for all modes) and the parts `Held` (Hero), `Legende` (Legend), `Auswahl` (file select), `Start` |
| `Game\profile\saves\Abenteuer\Datei-1` to `Datei-3` | the mod's three save files (each a card `Abenteuer.dat` and the folder `Spiel`) |
| `Game\profile\saves\save` | Longshot's own save list (only used when the mod is off) |
| `Game\profile\settings` | the settings (F1 in the game) |

Some folder names inside the profile are German (`Held`, `Legende`, `Auswahl`, `Abenteuer`, `Datei-1`): the program
looks for exactly these names, so do not rename them.

## The mod can be switched off

Longshot's mod list shows **one** mod, "OcarinaRetimed". Off (from the next start): plain Longshot 4 without the file
select, without the modes, with Longshot's own save list. On: the whole mod. The save files of both sides stay apart.
The program itself switches the parts `Held`, `Legende`, `Auswahl`, `Start` in the mod folder on and off depending on
the chosen mode; do not reorder or rename anything there.

## Settings

The package brings no settings; Longshot picks its defaults for this PC on the first start. Set resolution, HDR,
sound and controls in the game with **F1**. DLSS and other upscalers are off in the install (`--upscaler none`); if
you want them, set them up by Longshot's own instructions (licence!).

## Renewing the mod (a new package)

Unpack the new package and run `Install.cmd` once more with **the same target** (`-Target` if it is not the folder
`Game` in the new package). The profile stays: save files and settings are not touched, only `Longshot.exe`, the game
and the mod folder are renewed. With the build files of the first time this takes minutes.

## A newer Longshot version

- **As the build program** Longshot 4.3.1 and newer will do (checked with the build program of release 4.3.1): it
  builds the Longshot **of this package** (state 4.3.1 plus the mod). So the result is always 4.3.1 with the mod,
  even when a newer version builds. The install refuses an older build program. If a newer version refuses to build,
  take 4.3.1 from `https://git.magicbean.dev/MagicBeanDev/Longshot/releases` (download only with the owner's
  permission).
- **Lifting the mod to a newer Longshot version** (to get its novelties): carry our changes over into the new source
  code. For that the package includes `Source\original-4.3.1.tar.gz` (the unchanged source code we stand on),
  `Source\Changes.txt` (which files are new or changed), `Tools\quellumzug.py` (carries our changes over to the new
  source code and names the places to solve by hand; needs Python) and `Docs (German)\Longshot-4-Umzug.md` (where
  each change sits and why, in German; its section "Update auf 4.1.0" describes the whole procedure with a real
  example). Our places in the source code carry the note `(own)`. `Tools\quellarchiv.py` packs the new archive in the
  form `from-source --archive` wants; `--commit` is then the state of the new version. Afterwards check everything
  under "Checking".
- The Windows build fix previously backported to 4.1.0 is included upstream in 4.3.1.
- If a newer version takes over something the mod has too, and the two get in each other's way: rather switch
  Longshot's part off than show something half or twice. When in doubt, ask the owner.

## Checking

1. Start as under "Expected" above.
2. A new game can be begun in all three modes; in Hero the hearts are pink, in Legend blue.
3. Damage from the same height of fall: Adventurer −2, Hero −4, Legend −8 quarter hearts (at 12 m).
4. When Link dies, "Game Over" on the file's card goes up by one; also when the game is closed while dying (then the
   next start counts it).
5. Tools for invisible measuring runs are in `Tools` (`messlauf4.py`, `stimmtest4.py`; they need Python and test
   saves of their own, which are not in the package: never use real save files for them). How to use them and which
   values to expect: `Docs (German)\Longshot-4-Umzug.md`.

## Notes on what the mod changes

Six German voice lines the mod would otherwise make louder (two of Darunia's are clearly quieter in the game than the
rest) stay as loud as in the game in this published version: their difference to the game's file would be the whole
recording, and recordings of the game are not in the package. The program itself makes all other voices louder.

The Hero mode builds on the mod "Hero Mode". Everything the mod changes is listed in
`Docs (German)\Projektstand.md` (in German; parts of it describe the older version for Longshot 3.2.0, whose folders
and scripts are not in this package).

## Common pitfalls

| What | Cause | Remedy |
|---|---|---|
| "files are missing from the package" | unpacked into a long path | unpack into a short folder, for example `C:\Retimed` |
| "No installed Longshot found" | Longshot is somewhere else (portable version) | name it: `-Longshot <path to Longshot.exe>` |
| "Longshot 4.3 or newer is needed as the build program" | an older version is installed | update in the Longshot launcher, or point `-Longshot` at a newer `Longshot.exe` |
| Building Longshot stops | no internet the first time, too little space, antivirus blocks | read the log `Install-Logs\longshot.log`, fix the cause, start again (it goes on from there) |
| The game stops with `nup_moved` | the NUP was moved | run the install again with the new place |
| "Start" does not open a file select with three files | the mod is off in Longshot's list, or `profile.json` does not name it | switch the mod on; for the entry see "What the script does" |
| Hero/Legend play like Adventurer | parts in the mod folder renamed or moved | put the mod folder in again from the package (run the install once more) |
| Stutter in the first minutes | shaders are prepared on the first start | wait, or install with `-Shader` |

## Fishing

Large bass and the Hylian loach use the same lure interest settings as small bass in all modes. Weather and lure bonuses still apply. Hook timing and the fight are unchanged.
