# AGENTS.md

Guidance for AI agents working on RXPAutoTag.

## What this is

A WoW Forever addon (`## Interface: 16001`) that mirrors the RestedXP Guides macro `RXPTargeting` into a per-character macro `RXPAutoTag` and appends class-specific lines from `CLASS_LINES` in `RXPAutoTag.lua`. Two code files plus docs; no libraries, no SavedVariables.

## Rules

- **WoW Forever only.** Do not assume mechanics, spell names or APIs from retail, Classic Era or other versions. WoW Forever renames spells (e.g. Curse of Agony is **Bane of Agony**). If you are not sure a name is correct for WoW Forever, say so.
- **Never modify RestedXP.** Only read its macro. RestedXP caches a local `EditMacro` reference at load, so hooking the global `EditMacro` does not work; keep the `UPDATE_MACROS` event plus the one-second poll.
- **English only** in code, comments, `.toc` and docs.
- **Macro limit is 255 characters.** Keep appended lines short; `BuildBody` trims the oldest target lines to fit.
- **No macro edits in combat.** `CreateMacro`/`EditMacro` must stay behind `InCombatLockdown()`; queue and apply on `PLAYER_REGEN_ENABLED`.
- Keep `README.md` (defaults table, Hunter section and customizing examples) in sync with `CLASS_LINES`.

## Installing for a user

1. **Ask which class(es) they play** and whether they want the defaults or something else (another tag spell, no pet, no Hunter's Mark, target only). Ask once, in one message. If they want the defaults, do not edit the file.
2. If they want changes, edit only their class lines in `CLASS_LINES`. Leave other classes as they are.
3. Find the game: the `_forever_` folder containing `Wow.exe` (Windows, usually `C:\Program Files (x86)\World of Warcraft\_forever_`) or `World of Warcraft.app` (macOS, usually `/Applications/World of Warcraft/_forever_`).
4. Check that RestedXP Guides (`Interface/AddOns/RXPGuides`) is installed. Without it the addon does nothing; tell the user.
5. Copy `RXPAutoTag.toc` and `RXPAutoTag.lua` to `_forever_/Interface/AddOns/RXPAutoTag/` (docs are not needed in the game folder).
6. Tell the user to **restart the game** (not just `/reload`), then open `/macro`, go to the character-specific tab and drag `RXPAutoTag` to their action bar.

## Helping a user configure their class

1. **Pet classes: send the pet first.** Warlock uses `/petattack [harm,nodead]`; Hunter uses `/petattack [pet,harm,nodead]`, since there is no pet before level 10.
2. **Then one instant tag spell with a long range**, so the press works while running. Prefer a cheap DoT or an instant hit:

   | Class | Default line |
   |---|---|
   | Warlock | `/petattack [harm,nodead]\n/cast [harm,nodead] Bane of Agony` |
   | Hunter | `/petattack [pet,harm,nodead]\n/castsequence [harm,nodead] reset=6/combat Hunter's Mark, Arcane Shot` |
   | Priest | `/cast [harm,nodead] Shadow Word: Pain` |
   | Druid | `/cast [harm,nodead] Moonfire` |
   | Shaman | `/cast [harm,nodead] Earth Shock` (or Flame Shock) |
   | Mage | `/cast [harm,nodead] Fire Blast` |
   | Rogue | `""` (target only; `/cast [harm,nodead] Throw` is an option, but it has a cast time) |
   | Paladin, Warrior | `""` (target only) |

3. **Hunter options:** Serpent Sting is a good alternative to Arcane Shot. Hunter's Mark is optional: a user who only wants the tag spell can use `/cast [harm,nodead] Arcane Shot` instead of the sequence. Keep `reset=6/combat`, not `reset=target`: the RestedXP `/target` lines retarget on every press, which would reset the sequence so it only ever casts Hunter's Mark.
4. Always keep the `[harm,nodead]` conditional so nothing fires on friendly NPCs or corpses.
5. Avoid spells with long cooldowns, and point out cast times (they fail while moving).

## Testing

There is no automated test. Copy the files to `<WoW>/_forever_/Interface/AddOns/RXPAutoTag/`, restart the game the first time (later changes need only `/reload`), advance a RestedXP step and check that `/macro` → character tab → `RXPAutoTag` follows `RXPTargeting` within about a second.
