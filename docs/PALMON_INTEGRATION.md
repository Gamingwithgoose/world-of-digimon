# Palmon integration — plugin changes (apply in src/mod_digivice.cpp + conf)

IDs: Palmon creature/display/model **977202**, Poison Ivy **977309**,
melee = shared Claw 977307. Stage 1 only for this test; Togemon line
(349 -> Lillymon 359 -> Rosemon 47 CS internal) slots into the same
PartnerEntry/Stage structure later — do not hardcode Agumon-only paths.

## Config (conf/mod_digivice.conf.dist + Config enum/cache)
- Add `Digivice.PalmonEntry = 977202` mirroring AgumonEntry/GreymonEntry.

## Species table (replace Agumon-only assumptions)
Introduce a small partner-line table keyed by base PartnerEntry:
{ baseEntry, stage2Entry (0 = none yet), stage1Spell, stage2Spell }.
Agumon: {977200, 977201, PepperBreath 977306, MegaFlame 977308}.
Palmon: {977202, 0, PoisonIvy 977309, 0}.
- `StageEntry(state)`: stage>=2 and line has stage2 -> stage2Entry, else PartnerEntry.
- `IsPartnerEntry(entry)`: any base or stage2 entry in table.
- `CheckEvolution`: only when line has stage2Entry; message uses species
  names from table (Palmon must never "digivolve to Greymon").
- Follow distance: stage-based as now (2.0 Rookie / 4.5 Champion),
  right-rear angle -2.2 for ALL partners (Trey rule).

## Spells
- Add `SpellPoisonIvy = 977309` to SpellId enum; add to PartnerSpells
  learn list (9 spells). Gate in spell_digivice_partner_attack:
  Poison Ivy only when PartnerEntry == PalmonEntry; Pepper Breath only
  Agumon stage1; Mega Flame only Agumon stage2; Claw any partner.
  Wrong-species cast -> clear message, SPELL_FAILED_DONT_REPORT.
- Projectile cast-stand (Trey rule, all partners): Poison Ivy cast time
  1633 ms in SQL (Ready 51 1300 ms + vine peak 333 ms into Cast 53).
  Apply same treatment to Pepper Breath/Mega Flame: set cast time to
  spitfire wind-up duration from M2 sequence table, projectile releases
  at cast end. Verify pet AI halts movement while casting in fork; if
  PetAI keeps chasing, root pet during cast via spell aura/attribute
  audit — do not ship running-while-shooting.

## Gossip partner menu
- ShowPartnerMenu: add "Palmon" item, ActionPartnerPalmon = 202
  (Agumon 200, Noop 201). OnGossipSelect: set PartnerEntry=PalmonEntry,
  Stage=1, save, learn spells, message "Palmon is now your partner!",
  summon. Mirror Agumon branch exactly.

## Today's fix list
1. **Color auto-open on login** (until color chosen; partner optional):
   OnLogin, if state.Color == 0, queue delayed color menu (~3 s after
   login, world loaded). Implement via WorldScript OnUpdate queue of
   {guid, fireTime}; on fire, re-check Color==0, player alive/in world,
   then ShowColorMenu with Original item. Never auto-open once colored.
   First-login grant path also queues it.
2. **Relog stale animation**: OnLogin, if partner pet already out
   (core-restored), force fresh state: Clear motion, SyncPartnerLevel,
   ApplyFollowPosition; if animation still stale in test, escalate to
   dismiss+resummon fresh (evolution path) preserving health %.
3. **Summon roar, no whoosh/slash**: on every successful SummonPartner,
   HandleEmoteCommand(EMOTE_ONESHOT_ROAR) (Palmon roar seq 74/113,
   Greymon 74). Remove whoosh source: audit Call Partner spell visual +
   creature SoundID (stream rows SoundID 0 already); if whoosh is core
   summon effect, document donor/visual to null in spell_dbc 977301.
   Real cry audio later from CS DSDBvo/DSDBse extraction.
4. **Follow revert after combat** (morning audit): reapply
   ApplyFollowPosition when pet exits combat / evade return. Implement
   periodic check in WorldScript OnUpdate (2 s throttle): partner out,
   alive, not in combat, owner not in combat -> MoveFollow right-rear.
   Verify MoveFollow reissue does not stutter movement in test.
5. **Stat compounding** (morning audit): SyncPartnerLevel currently
   erases base capture then ApplyStageStats recaptures — if SetLevel
   does not recompute stats, scaled values become new base and 1.5x
   compounds per level. Fix: store capture level with BaseStats; only
   recapture after verified stat recompute, else derive base by
   dividing current scaled stats by multiplier. Greymon-only path;
   Palmon stage1 unaffected but fix ships together.
6. **Evolution pop-in masking** (desirable): delay evolved resummon
   ~1 s with light-pillar visual at partner spot once donor visual ID
   audited; roar on appear. Do not invent visual ID.

## Unverified / Codex audit
Plugin API names (existing TODO-verify list), ID collisions DB+DBC,
SpellCastTimes index for 1633 ms, SpellIcon row, nature visual donor,
pet AI cast halt, MoveFollow sign/override, HandleEmoteCommand enum.
