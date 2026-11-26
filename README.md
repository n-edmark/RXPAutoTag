# RXPAutoTag

A small WoW Forever addon for players who level with [RestedXP Guides](https://www.curseforge.com/wow/addons/rxp-guides).

RestedXP keeps a macro called `RXPTargeting` up to date with `/targetexact` lines for the mobs and NPCs in your current guide step. RXPAutoTag copies that macro into a per-character macro called **`RXPAutoTag`** and adds a few lines for your class. One press then:

1. targets the guide mob,
2. sends your pet in (pet classes),
3. tags the mob with an instant spell.

RestedXP itself is never modified.

- **Humans:** read [For players](#for-players).
- **AI agents:** read [For agents](#for-agents) (and `AGENTS.md`).

---

## For players

### Install

1. Install RestedXP Guides. RXPAutoTag does nothing without it.
2. Copy `RXPAutoTag.toc` and `RXPAutoTag.lua` to `<WoW>/_forever_/Interface/AddOns/RXPAutoTag/`.
   - Windows: usually `C:\Program Files (x86)\World of Warcraft\_forever_`
   - macOS: usually `/Applications/World of Warcraft/_forever_`
3. Restart the game. New addons are not picked up by `/reload`.
4. Open `/macro`, go to the character-specific tab and drag **RXPAutoTag** to your action bar.

### Defaults per class

Pet classes send the pet with `/petattack`. Every class that has one uses an **instant** spell with a long range, so you can press while running and tag the mob without stopping.

| Class | Pet | Tag spell | Notes |
|---|---|---|---|
| Warlock | `/petattack` | Bane of Agony | Cheap instant DoT that keeps ticking while you pull the next mob. |
| Hunter | `/petattack` (only when a pet is out) | Hunter's Mark, then Arcane Shot | See [Hunter](#hunter) below. |
| Priest | – | Shadow Word: Pain | Instant DoT. |
| Druid | – | Moonfire | Instant hit plus DoT. |
| Shaman | – | Earth Shock | Instant hit. Swap to Flame Shock if you want a DoT. |
| Mage | – | Fire Blast | Instant hit, shorter range than the others. |
| Rogue | – | target only | Throw is a possible tag spell if you want one. |
| Paladin | – | target only | No instant ranged damage spell. |
| Warrior | – | target only | No instant ranged attack. |

Spell names must match your spellbook exactly. If a press does nothing, compare the name in `RXPAutoTag.lua` with your spellbook.

### Hunter

The default is a cast sequence: the first press casts **Hunter's Mark**, the next press casts **Arcane Shot**, which tags the mob.

- The sequence starts over after each fight, or after 6 seconds without a press.
- **Serpent Sting** is a good alternative to Arcane Shot. Replace the spell name to use it.
- **You do not need Hunter's Mark.** If you only want the spell that tags, replace the sequence with a single cast:

  ```lua
  HUNTER = "/petattack [pet,harm,nodead]\n/cast [harm,nodead] Arcane Shot",
  ```

### Customizing

Everything the addon adds is set in the `CLASS_LINES` table at the top of `RXPAutoTag.lua`. Each entry is the macro text added after the `/targetexact` lines; separate lines with `\n`. After editing, `/reload` in game.

**Use another spell:**

```lua
WARLOCK = "/petattack [harm,nodead]\n/cast [harm,nodead] Corruption",
```

**Remove the pet:**

```lua
WARLOCK = "/cast [harm,nodead] Bane of Agony",
```

**Pet only, no spell:**

```lua
HUNTER = "/petattack [pet,harm,nodead]",
```

**Rogue with Throw:**

```lua
ROGUE = "/cast [harm,nodead] Throw",
```

Throw has a cast time, so it fails while you are moving.

**Target only** (a per-character copy of the RestedXP macro):

```lua
PALADIN = "",
```

**No macro at all on a class:** remove its line from the table.

Keep the extra text short. Macros are capped at 255 characters, and every character you add leaves less room for target lines.

### Good to know

- Every press casts the tag spell again. Macros cannot check whether a debuff is already on the target, so press once per mob and then use your normal rotation.
- `[harm,nodead]` means nothing is cast, and the pet stays put, when the macro targets a friendly NPC or a corpse.
- The macro is per character and needs a free character macro slot.
- Macros cannot be edited in combat. Changes during a fight are applied when combat ends.

---

## For agents

Read `AGENTS.md` for the full rules. In short:

- **WoW Forever only.** Do not use mechanics, spell names or APIs from retail, Classic Era or other versions. WoW Forever renames some spells (Curse of Agony is **Bane of Agony**). If you are not sure a name is correct for WoW Forever, say so.
- **Never modify RestedXP.** Only read its `RXPTargeting` macro.
- **English only** in code, comments, `.toc` and docs.
- **Keep this README in sync** with `CLASS_LINES`: the defaults table, the Hunter section and the customizing examples.

### Installing for a user

1. Ask which class(es) they play and whether they want the defaults or something else (another tag spell, no pet, no Hunter's Mark, target only). Ask once, in one message.
2. If they want changes, edit only their class lines in `CLASS_LINES`.
3. Find the game folder (`_forever_` containing `Wow.exe` on Windows or `World of Warcraft.app` on macOS) and check that `Interface/AddOns/RXPGuides` exists.
4. Copy `RXPAutoTag.toc` and `RXPAutoTag.lua` to `_forever_/Interface/AddOns/RXPAutoTag/`.
5. Tell the user to restart the game, then drag `RXPAutoTag` from `/macro` (character tab) to their action bar.

### How it works

- Listens for `UPDATE_MACROS` and also polls once a second (out of combat). RestedXP caches its own `EditMacro` reference at load, so hooking the global does not work.
- Rewrites `RXPAutoTag` only when the content differs, so its own edits do not loop.
- `CreateMacro`/`EditMacro` stay behind `InCombatLockdown()`; pending changes are applied on `PLAYER_REGEN_ENABLED`.
- When the result is over 255 characters, `BuildBody` drops the oldest target lines first, the same way RestedXP trims its own macro.

### Testing

There is no automated test. Install the addon, restart the game, advance a RestedXP step and check that `/macro` → character tab → `RXPAutoTag` follows `RXPTargeting` within about a second.
