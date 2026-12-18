# Changelog

## v1.0.1 - 2026-12-18

Compatibility fix for redscript 0.5.32, the build currently published on NexusMods.

- Added explicit `ref<...>` annotations to all class-handle parameters and locals. redscript 0.5.32 rejects bare class names in type annotations (`INVALID_TYPE`) and does not bind those parameters/locals, causing cascading `UNRESOLVED_REF` errors; redscript 1.0.x treats bare class names as strong references, so it compiled without this change.
- Removed redundant visibility qualifiers on the `@wrapMethod` declarations so they cleanly inherit the target method visibility in both 0.5.32 and 1.0.x.
- No gameplay, save-format, or Mod Settings changes. Verified with redscript 0.5.32 and strict redscript-cli / scc 1.0.5 (0 warnings, 0 errors).

## v1.0.0 - 2026-12-17

Initial release.

- Earn Relic (Espionage) perk points by defeating enemies in combat.
- Enemy tier multipliers: Weak/Trash 50%, Normal 100%, Rare/Elite/Officer 200%, Boss/Cyberpsycho/MaxTac 500%.
- Tunable progression: Base Threshold (default 8 normal kills) and Scaling Per Point (default +1 per point).
- All 11 options exposed in Mod Settings:
  - Enable Relic Growth
  - Require Relic Tree Unlocked (`ep1_tree_unlocked` gate)
  - Stop When Relic Tree Is Maxed (15-point full-tree budget)
  - Native Relic Point Notification (vanilla RelicUp popup and sound)
  - Count Non-Lethal Takedowns
  - Base Threshold (Normal Kills)
  - Scaling Per Point
  - Weak / Trash Enemy (%)
  - Normal Enemy (%)
  - Rare / Elite / Officer (%)
  - Boss / Cyberpsycho / MaxTac (%)
- Native point granting through the vanilla `AddDevelopmentPoints` request, preserving vanilla Espionage points, proficiency level, and Relic tree UI flow.
- Defeat filters exclude civilians, crowd NPCs, children, companions, and non-hostile NPCs; each victim is counted once.
- Save-scoped persistent progress with safe uninstall behavior; no inventory, hotkey, stat or quest-fact changes.
- No custom UI, HUD, popups, or overlays.
- Verified with strict `redscript-cli.exe` and official `scc.exe` (0 warnings, 0 errors), decompiled bundle inspection, and in-game testing on Cyberpunk 2077 2.51.
