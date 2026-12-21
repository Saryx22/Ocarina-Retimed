# Ocarina Retimed 1.1

**Longshot 4.2.0** · [Download](https://github.com/Saryx22/Ocarina-Retimed/releases/latest)

**English** · [Deutsch](README.de.md)

**by [Saryx22](https://github.com/Saryx22)** · A mod for **The Legend of Zelda: Ocarina of Time** (Nintendo Switch 2, game version 2.0.0)
on PC with [**Longshot 4**](https://git.magicbean.dev/MagicBeanDev/Longshot).

**All 16 languages of the game are supported:** the menu, the rules and the changed sentences appear in the language
the game runs in (English, German, French, Italian, Spanish, Portuguese, Dutch, Polish, Russian, Japanese, Korean,
Chinese).

![File select with three files](bilder/auswahl.jpg)

| Adventurer | Hero | Legend |
|---|---|---|
| ![Adventurer](bilder/modus-abenteurer.jpg) | ![Hero](bilder/modus-held.jpg) | ![Legend](bilder/modus-legende.jpg) |
| ![Red hearts](bilder/herzen-abenteurer.jpg) | ![Pink hearts](bilder/herzen-held.jpg) | ![Blue hearts](bilder/herzen-legende.jpg) |

| ![Navi grows a tree](bilder/navi.jpg) | ![Navi builds a roller coaster](bilder/navi-achterbahn.jpg) |
|:---:|:---:|

*Tip: on the file select screen, just press nothing for 30 seconds* 😉

## What the mod does

### In all modes

- **File select with three files** like in the old days: each shows a picture of where you are, the place, your
  Game Overs, the mode, your hearts and the Triforce (silver after Ganon, golden without a single Game Over). A new
  game lets you choose **Adventurer, Hero or Legend**.
- **Navi lives in the file select.** Leave the menu alone for 30 seconds and she starts to play: about a hundred
  little acts, from drawings in fairy dust to a roller coaster, a Ferris wheel and a birthday cake. Any key wakes
  the menu up again.
- **Game Overs are counted** per file and cannot be dodged by closing the game. A fairy in a bottle still saves you
  without a count.
- **Three modes**: Adventurer is the game as Nintendo made it. The hearts show the mode: red, pink, blue.
- **No amiibo and no Zelda Notes.** The inventory has its five bottles in the middle instead.
- **Easier fishing.** Large bass and the Hylian loach now take an interest in your lure as readily as small bass.
  Reeling them in is still just as challenging. The sinking lure keeps its advantage.
- **Sleeping only at home** in Kokiri Forest and in Impa's house.
- **The Hall of Fallen Foes without the green swirl** above the beds; you still get there through Navi at the bed.
- **Steady wind**, no random storms (the Lost Woods stay original). Nintendo gives every area its own wind range,
  from a lowest to a highest value; the mod keeps each area at its own lowest value. The wind is not switched off:
  it is never zero, grass, leaves and cloth keep moving, and the areas still differ, some with more wind and some
  with less. But the game has no regular rain either, only in a few events, so why stormy wind? It only made
  everything restless. Without it the world simply feels calmer and nicer.
- **Rain you can hear and see**: wet footsteps and small splashes, for Link, Boris and the boy at the graveyard.
  Getting wet takes time, exactly as in Nintendo's original: only after 60 seconds in the rain you are completely
  wet. So wait a moment at the graveyard before you look for the water effects.
- **Saria's song** without the green note effect in the Lost Woods and at the Gorons.
- **German voices** as loud as the English ones.
- **After choosing a file** Longshot restarts once behind a black screen and loads the adventure.
- The mod is **one entry** in Longshot's mod list; switched off, you have plain Longshot with its own save files.

### Only in Hero and Legend

- **Double damage** in Hero, **quadruple damage** in Legend.
- **No hearts to find**: they become green rupees. Buying hearts still works.
- **Sleeping and the Hall of Fallen Foes heal nothing**, and the owl no longer announces the hall.
- **No seeds for Business Scrubs**: the seeds that summon them become blue rupees.
- **No fairy thoughts in dungeons**: no hints and no healing by song there.
- **The sixth Great Fairy is gone**: a rock closes her fountain.
- **Fewer on-screen hints**: only the A button's hint and those for riding and fishing.
- **Tighter time and score limits** in the Zoras' diving game, Boris' race, Malon's obstacle course, Biggoron's
  errands and horseback archery; the characters name the new numbers.
- **Low health without the alarm**: no beep and no red flashing; the hearts still blink.
- **No sun hint at Lake Hylia** and **no purple flames at the Big Poes' fences**.
- **The enemies of the last three tower rooms come back** after you leave the castle.

Every detail (in German): `Docs (German)/Projektstand.md` in the package.

## What you need

- your **own NUP** of the game, game version 2.0.0 (`[0400486024DEC000][v131072]` in the file name)
- an installed **Longshot 4.2.0 or newer**
- Windows 10 or 11 (64-bit), internet for the first install, about 25 GB of free space

**The package contains no game files and no game.** The changed files are made on your own PC from your own NUP
during the install; the NUP is only read.

## Install

1. Download the ZIP from [Releases](../../releases) and unpack it into a **short folder**, for example `C:\Retimed`.
2. Double-click **`Install.cmd`**.
3. Choose your NUP in the window and confirm with **Yes**.
4. Wait. The first time takes from a quarter of an hour to more than an hour, depending on the PC, because Longshot
   builds the game for your PC.
5. Play with **`Game\Start Zelda.cmd`**.

The game takes the language of your Windows, and you can change it later in Longshot's menu. Your installed Longshot
and its save files stay untouched; the mod gets a folder of its own. Help with errors and every detail:
[`Install guide.md`](Install%20guide.md), also in the package.

## Why does it build?

The file select, the modes and the Game Over counter are changes to Longshot itself. So the package holds the source
code of Longshot 4.2.0 with the mod's changes, and Longshot builds its own Longshot from it on your PC
(`Longshot.exe from-source`).

## Notes

- Six German voice lines (two of Darunia's among them) stay as quiet as in the game: making them louder would mean
  shipping recordings from the game.
- The Hero mode builds on the mod "Hero Mode".
- Unofficial fan project, not affiliated with Nintendo or the Longshot team. The Legend of Zelda and Ocarina of Time
  are trademarks of Nintendo.

## License

Longshot is under the [GNU General Public License, version 3 or later](LICENSE); the mod's changes to it and the
installer are under the same license. The complete source code is in the package (`Source/source.tar.gz`, with
the unchanged source of Longshot 4.2.0 and the list of changed files). `libzstd.dll` is Zstandard (BSD license,
`Mod/Zstandard-License.txt`).

## More projects by Saryx22

[NFS HP2 Redrive](https://github.com/Saryx22/NFS-HP2-Redrive) · [SMW Rerun](https://github.com/Saryx22/SMW-Rerun) · [All projects](https://github.com/Saryx22#readme)

## 🗡️ It's dangerous to mod alone!

Even the Hero of Time needs a little help on his journey. If you enjoyed your adventure through Hyrule, consider leaving a few Rupees behind.

[☕ Donate a few Rupees](https://ko-fi.com/saryx22)
