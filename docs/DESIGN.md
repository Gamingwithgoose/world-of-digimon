# World of Digimon — Agumon pipeline test
Repo: Gamingwithgoose/world-of-digimon (README only as of 2026-12-25)
Goal: prove full pipeline with ONE Digimon (Agumon) before roster work.
Trey: use Codex as little as possible, only if Betamon truly cannot reliably do it.
Later: Trey may decomp newer Digimon games for better models/more options.

## Pieces
1. Model: DW1 AGUM.MMD + ALLTIM.TIM texture -> WoW M2 + BLP, in custom MPQ.
   Client DBC: CreatureModelData + CreatureDisplayInfo rows (new IDs, audit first).
2. Server module (plugin DLL route, like Travel Permit; no core rebuild):
   - PlayerScript login: grant Original Digivice once (custom table tracks grant).
   - Item script on Original Digivice: gossip "What color do you prefer?" -> 10 colors
     (Original, Orange, Blue, RedOrange, Purple, Green, Gray, Yellow, Pink, Black);
     replaces item with colored Digivice (item entry = color; icons already made).
   - Colored Digivice, no partner: gossip partner list (test: Agumon only).
     Gossip chosen over literal vendor window: no vendor creature/purchase intercept needed,
     same window style as Travel Permit which Trey already tested.
   - Partner stored per character: mod_digivice_partner (guid, digimon_entry, stage).
   - Colored Digivice with partner: summon/dismiss partner pet.
   - Partner = combat pet following owner; attack spell per species/variant
     (Agumon fireball; SnowAgumon ice later).
3. SQL: items (11 Digivice entries), creature_template Agumon, gossip npc_text,
   partner table. IDs audited against target realm DB before choosing.
4. Realm scope: TBD by Trey (main / Faction Free / both). Module built once;
   install + SQL per realm like Travel Permit manual route.
