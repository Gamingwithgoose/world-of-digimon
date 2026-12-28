# World of Digimon — Partner Attack System Design
Locked with Trey, 2026-12-27 night. Build this, adjust balance later.

## Goal
Partners use real Digimon attacks from Time Stranger data. Remove Hunter pet
Claw and Vicious Rend entirely. No raptor attacks on Digimon.

## Data sources (already extracted by Betamon, do not re-extract)
- `ts-species-attacks.csv` — 591 species, signature attack ID + English name,
  learnable skill IDs/levels.
- `ts-digimon-attacks.csv` — 1,277 skills: English name, Korean name,
  signature owners, category, target type, damage type, element, power,
  accuracy, SP cost, hit count.
- English names came from `app_text01.dx11.mvgl` in Trey's Steam install
  (`C:\Program Files (x86)\Steam\steamapps\common\Digimon Story Time Stranger\gamedata`).
  The D: extract was the Korean archive. Stats are language-neutral.
- Verified anchor: Agumon Pepper Breath ID 20501, Fire, physical, power 50,
  SP 55, accuracy 100, single target.
- Element/target/damage-type enum order still needs verification against known
  skills before spell generation. 1 = Fire confirmed. 11 elements total.

## Bars
- Energy/mana (native pet bar): basic attacks cost energy.
  Energy cost = TS SP / 2, clamped. Regen like a Hunter pet.
- Rage bar (custom, under pet frame like WoW warrior rage):
  - Fills from damage dealt and taken.
  - Refill target: 15-20 seconds of combat to 100%. Adjustable.
  - At 100% signature unlocks; using it drains the bar.
  - Signature also has ~20 second cooldown.
  - Server tracks rage in plugin, syncs to addon via STATE.

## Attacks
- Basic attacks: 1-2 per species from TS learnable/common skills matching
  its element. Energy cost, short/no cooldown.
- Signature: species' real TS signature. Damage scales with TS power and
  partner level/stage. Mega Flame > Pepper Breath.
- AoE signatures: damage all enemies within a yard radius around target,
  like regular WoW spells. Radius from TS target type.
- Status effects (poison, paralysis, etc.): second pass after damage works.
- Talents (phase two): partner levels grant talent points, unlock extra
  attacks from TS learnset, chosen in Digivice window. Data already in tables.

## Build split (standing rule: Betamon does everything it can first)
- Betamon: roster ID join, spell SQL generation, plugin rage tracking +
  attack teach/unlearn on summon/evolve, addon rage bar + STATE sync,
  enum verification.
- Codex: DLL build/install only, or create BuildDLLs.bat for Trey.
  Codex never runs builders; reports which builders Trey runs, in order.
- Trey: run SQL, BuildMPQ.bat if icons change, restart Faction Free, test.

## Test checklist
- Claw/Vicious Rend gone from pet bar.
- Basics cost energy, regen sustains rotation.
- Rage fills in 15-20s of combat, bar visible under pet frame, live updates.
- Signature locked below 100%, fires at 100%, drains bar, 20s cooldown.
- AoE signature hits all enemies in radius.
- Evolve/de-digivolve swaps attacks to new species, old attacks unlearned.
- Dismiss/recall keeps rage state sane.
