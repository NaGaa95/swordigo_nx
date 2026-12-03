# Swordigo — Nintendo Switch port

A wrapper port of the Android version of **Swordigo** (v1.4.12) for the
Nintendo Switch. It loads the original arm64 game binary, resolves its imports
with native Switch libraries and runs it.

Based on the original [Swordigo Vita](https://github.com/) port by TheFloW and
Rinnegatamante, and [max_nx](https://github.com/fgsfdsfgs/max_nx) AArch64
Switch wrapper by fgsfds.

## Install

You need the **Swordigo 1.4.12** `.apk`

1. Make a folder for the game on your SD card, e.g. `/switch/swordigo/`.
2. From the APK, copy into that folder:
   - `lib/arm64-v8a/libswordigo.so`
   - the **`assets/`** folder (so you have `.../swordigo/assets/resources/...`)
   - the **`res/`** folder (the `.mp3` music, so `.../swordigo/res/*.mp3`)
3. Copy `swordigo_nx.nro` into the same folder.

Final layout:

```
/switch/swordigo/swordigo_nx.nro
/switch/swordigo/libswordigo.so
/switch/swordigo/assets/resources/...
/switch/swordigo/res/*.mp3
```

Launch via a **game override** (hold R on an installed title) or a forwarder

**Nintendo Switch 2:** use `swordigo_nx2.nro` instead of `swordigo_nx.nro`, in the same folder with the
same files, and start it from kaiHEN's Homebrew Menu (hold R while launching a game).
It runs at 1080p in handheld mode and at the TV's resolution, up to 2160p, when docked.

## Controls

- Left stick / D-pad — move
- B — jump and continue from the game-over screen
- Y — attack
- A — magic
- X — use item
- Minus — magic selection
- Plus — pause/menu
- ZL — back/escape
- Touchscreen — shows the touch overlay again after controller input

## Build

Install devkitA64 and the portlibs:

```
pacman -S switch-dev switch-mesa switch-libdrm_nouveau \
          switch-openal switch-mpg123 switch-sdl2 switch-zlib
```

For the Switch 2 (`swordigo_nx2.nro`), build with `make SWITCH2=1`. It needs the ounce-devkit's libounce
and libkaihen, and the Switch 2 Mesa SDK (`mesa-26.2.7-switch2-horizon-sdk`) in
`portlibs/switch2` or given with `SWITCH2_MESA=<path>`.

## Credits

- **TheFloW** — original Swordigo `.so` loader.
- **Rinnegatamante** — Vita port, audio and JNI work.
- **fgsfds** — `max_nx`, the Switch AArch64 wrapper framework.

## Support

If you enjoy my work and want to support me :

[![ko-fi](https://ko-fi.com/img/githubbutton_sm.svg)](https://ko-fi.com/D1D1P2MOG)

## Legal

Not affiliated with Touchfoo / Ville Mäkynen. "Swordigo" is the property of its
owner. No assets or original program code are included; obtain the game
legally. The wrapper source here is MIT licensed (see `LICENSE`).
