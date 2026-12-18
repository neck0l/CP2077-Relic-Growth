# Relic Growth

Earn Relic (Espionage) perk points organically through combat in Cyberpunk 2077. Defeating enemies builds progress toward the next point, with harder enemies contributing more. Points are granted through the same vanilla path used by Relic Data Terminals, including the native RelicUp notification and sound.

Tested on Cyberpunk 2077 2.51. Compatible with redscript 0.5.32 (the build currently published on NexusMods) and redscript 1.0.5 (GitHub).

NexusMods page: https://www.nexusmods.com/cyberpunk2077/mods/41581

## How it works

- Defeating an enemy adds its tier percentage to your progress: Weak/Trash 50%, Normal 100%, Rare/Elite/Officer 200%, Boss/Cyberpsycho/MaxTac 500%.
- The cost of the next point is `(Base Threshold + Scaling Per Point × points earned through Relic Growth) × 100` progress units. With defaults, the first point takes 8 normal kills, the next 9, and so on through 22 to earn all 15 points needed for the full Relic tree (225 normal-equivalent kills total).
- Progress is granted as real unspent Espionage points and Espionage proficiency levels via the vanilla `AddDevelopmentPoints` request. The game's own RelicUp notification, sound and perk-tree UI handle the rest.
- If one kill crosses several thresholds, the points are granted in one batch. With the native notification enabled, one RelicUp popup shows the batch delta.
- There is no custom HUD, overlay, popup, or visual gimmick, only standard Mod Settings entries.

## Mod Settings

Find **Relic Growth** in Mod Settings. Defaults are shown below.

### General

| Option | Default | What it does |
| --- | --- | --- |
| Enable Relic Growth | ON | Master switch for progress and point grants. |
| Require Relic Tree Unlocked | ON | Only counts kills and grants points after vanilla fact `ep1_tree_unlocked` is set. Turn off to earn early. |
| Stop When Relic Tree Is Maxed | ON | Stops once your unspent Espionage points already cover every remaining Relic perk (full tree = 15 points), preventing useless leftovers. |
| Native Relic Point Notification | ON | Shows the vanilla RelicUp notification and sound when a point is earned. Turn off for silent grants. |
| Count Non-Lethal Takedowns | ON | Counts knocked-out enemies from non-lethal takedowns and non-lethal defeats. |

### Progression

| Option | Default | Range | What it does |
| --- | --- | --- | --- |
| Base Threshold (Normal Kills) | 8 | 1–100 | Normal-enemy equivalents needed for the first Relic point. |
| Scaling Per Point | 1 | 0–20 | Extra normal-enemy equivalents added to the threshold for each Relic point earned through Relic Growth. Set to 0 for a flat cost. |

### Enemy Multipliers

| Option | Default | Range | Enemies |
| --- | --- | --- | --- |
| Weak / Trash Enemy (%) | 50 | 10–300 | Weak and Trash enemies |
| Normal Enemy (%) | 100 | 25–500 | Normal enemies (threshold baseline) |
| Rare / Elite / Officer (%) | 200 | 50–1000 | Rare, Elite and Officer enemies |
| Boss / Cyberpsycho / MaxTac (%) | 500 | 100–2500 | Bosses, Cyberpsychos and MaxTac |

## Defeat rules and safety guards

- Only player-attributed neutralizations count: lethal kills, defeats, quickhack/DoT/grenade/cyberware/melee kills and non-lethal takedowns (when enabled).
- Civilians, crowd NPCs, children, player companions and non-hostile NPCs are excluded.
- Each victim is counted once using a saved recent-victim list, so finishing an already-counted enemy does not grant progress twice.
- If the vanilla Relic tree is not unlocked (`ep1_tree_unlocked` is 0) and **Require Relic Tree Unlocked** is on, kills are ignored completely (no progress is accumulated).
- The mod reads the 9 vanilla Relic perks to compute remaining tree cost. With **Stop When Relic Tree Is Maxed** on, it stops once remaining cost minus unspent Espionage points reaches 0. Espionage proficiency level is never pushed past its vanilla maximum of 16. If the stop toggle is off, any surplus above the level cap is added only as unspent points.

## Save safety and uninstall

- No inventory, equipment, hotkey, stat modifier or quest fact changes. Nothing is hidden, removed, or rewritten.
- Progress is stored in Relic Growth's own `ScriptableSystem` persistent fields (progress units, points granted, recent-victim EntityIDs), scoped to the save. Relic points already earned live in the vanilla Espionage development points.
- Uninstalling is safe: delete the mod folder. Existing earned points remain valid vanilla points; any partial progress toward the next point is dropped automatically when the save is next written without the mod. No leftover facts or runtime modifiers are left behind.

## Compatibility

- **Finisher Unlocked / Clean Wheel**: no hook overlap; compatible alongside each other.
- **Relic Enhanced**: no direct hook overlap. If Relic Enhanced exposes the Relic tree without setting vanilla `ep1_tree_unlocked`, turn **Require Relic Tree Unlocked** off.
- **Simple XP Multiplier**: independent XP multiplier; Relic Growth uses its own combat-progress counter so pacing is unaffected.
- **Enemies of Night City**: compatible; Relic Growth reads each victim's runtime NPC rarity/boss/cyberpsycho state, so tier rewards follow the overhaul's enemy tiers.
- Closed-source third-party mods were checked against public descriptions only; the installed Finisher Unlocked and Clean Wheel hooks were source-verified with no conflicts.

## Requirements

- [redscript](https://github.com/jac3km4/redscript/releases) 0.5.32 or newer (both the NexusMods 0.5.32 build and GitHub 1.0.5 are supported)
- [Mod Settings](https://github.com/jackhumbert/mod_settings/releases) (which requires [RED4ext](https://github.com/WopsS/RED4ext/releases))

ArchiveXL, TweakXL, Codeware and Cyber Engine Tweaks are not required.

## Install

1. Install redscript, RED4ext, and Mod Settings.
2. Extract `RelicGrowth-v1.0.1.zip` into your Cyberpunk 2077 game folder (the folder containing `bin`, `r6`, and `engine`). The archive contains only `r6\scripts\RelicGrowth\RelicGrowthSettings.reds` and `r6\scripts\RelicGrowth\RelicGrowthHooks.reds`.

The toggles appear under **Mod Settings -> Relic Growth**.

## Uninstall

Delete `r6\scripts\RelicGrowth\`. Earned Relic points stay in your save; any partial progress stored by the mod is removed on the next save write.

## Build verification

- redscript 0.5.32 (NexusMods latest) compile: 0 errors.
- Strict `redscript-cli.exe` 1.0.5 compile with all warnings enabled: 0 warnings, 0 errors.
- Official `scc.exe` 1.0.5 compile: 0 warnings, 0 errors.
- Compiled bundle decompiled and verified: both wrappers, the persistent `RelicGrowthSettings` system and all 11 Mod Settings entries are present.
- v1.0.0 tested in-game on Cyberpunk 2077 2.51; v1.0.1 only adds explicit `ref<>` annotations and wrapper visibility cleanup, with no gameplay or save-format changes.

## License

MIT. See [LICENSE](LICENSE).

---
This mod is completely free and open-source. If you enjoy it and feel like buying me a coffee, you can optionally tip on [Ko-fi](https://ko-fi.com/neck0l) — zero pressure.
