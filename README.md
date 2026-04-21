# Dota 2 AutoHotkey Hero Profile Loader

Lightweight AutoHotkey tool for fast hero script/profile activation during Dota 2 hero pick or gameplay.

## What this project provides
- A desktop AHK manager (`DotaProfileManager.ahk`) with very fast hero search.
- Folder-based hero-to-script mapping (`heroes_index.ini`).
- Example hero script for Invoker (`scripts/heroes/Invoker.ahk`).
- Strict Dota-2-only hotkey activation in hero scripts using `#IfWinActive ahk_exe dota2.exe`.

## Core behavior
1. Start `DotaProfileManager.ahk`.
2. In Dota 2, press `Ctrl+Space` to open the selector.
3. Type a few letters (e.g. `INV`).
4. Press `Enter` to activate the selected hero script.
5. Only one hero script stays active at a time (previous one is closed).

## Why this is reliable
- External AHK workflow (no Dota `exec/config` dependency).
- Keyboard-first, low-latency filtering.
- Hero scripts are scoped to Dota window focus only.

## Extending with more heroes
1. Add hero script file to `scripts/heroes/`.
2. Add mapping in `heroes_index.ini` under `[Heroes]`.
3. Add optional aliases under `[Aliases]`.

Example:
```ini
[Heroes]
Pudge=scripts\heroes\Pudge.ahk

[Aliases]
PUD=pudge
BUTCHER=Pudge
```

## Dota key layout and Invoker combos
The included Invoker script follows:
- Orbs: `Q/W/E`
- Invoke: `R`
- Spell slots: `D/F`
- Combo trigger example: `WheelUp` for full combo

## Camera-position guidance
See `profiles/camera_positions_example.txt` for recommended camera position bindings:
- F3 Top Rune
- F4 Bottom Rune
- F5 Roshan
- F7 Mid/River

F6 (Screenshot) and F10 (Console) are intentionally not reused.

## Notes
- This repo is for profile loading and hotkey organization.
- Ally direct-hero hotkeys are treated as unsupported unless Dota provides a native and reliable bind path.
