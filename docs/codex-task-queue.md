# Codex Task Queue — approved by Trey 2026-12-28

Queue mode: Betamon writes tasks in order, Trey approves the queue before
launch. Codex runs one task, reports via muse-cli to side chat
d320ac6a-295c-48dd-86a5-c34a2be039ef, Betamon inspects outputs, then
replies exactly one directive:

- NEXT_TASK: outputs verified, start the next queued task.
- ACK_STOP: queue done or paused; stop.
- TREY_DECISION / TREY_ACTION: stop; Trey decides/acts.

Guardrails: lean mode, no builders (DLL exception only if no
BuildDLLs.bat route, report why), no Betamon work, no commit/push, exact
scope per task, no credentials anywhere. Any partial/failed task stops
the queue; never skip ahead, never build on unverified work. Codex never
asks Trey questions while he is AFK; questions go to Betamon, and if
Betamon cannot answer from locked design, the task parks and queue stops.
Task cap per launch is the approved queue length.

## Attack system decisions (Trey, 2026-12-28)

1. AoE: WoW-style. Hits focused target plus enemies within 5 yards of
   that target to start.
2. Signatures from three sources: Time Stranger, Cyber Sleuth, Ultimate
   Digimon Pack (C:\Users\maver\OneDrive\Desktop\Digimon Wow Stuff\
   Ultimate Digimon Pack (correct files) 8 5.7 2026-12-03T10-25Z
   95Lofy0mz). Only species with no signature in any source are left out
   and documented.
3. Damage scaled to WoW stats/HP pools, not raw TS numbers. A basic
   must not one-shot a same-level enemy.
4. Energy cost = SP / 2 clamped 10-50. Rage refill 15-20s (target 17s),
   signature at 100% drains bar, ~20s cooldown.
5. Pet bar: Basic, Signature, utility. Claw/Vicious Rend removed.
   Basic autocast on, signature manual.
6. Status effects map to WoW: paralyze = 2s stun, poison = DoT debuff,
   daze/confuse = WoW daze. Buffs wait.
7. Talents wait until Trey is awake. Signature + one basic tonight.
8. Spell IDs: Betamon allocates checked-free block, reports range.
9. Element icons: Betamon converts DDS to BLP first; Codex only if that
   fails. Icons pack via Trey's BuildMPQ.
10. Stop at ready-for-Trey: builders/SQL/restart/test list. Nothing
    commits, pushes, or builds without Trey.

## Queue

Betamon prep first (no Codex usage): signature extraction from CS/Pack,
alias mapping, AoE/status flags, damage table, spell SQL, plugin rage/
teach-unlearn edits, addon rage bar, element icon BLPs.

Codex tasks, in order, only after Betamon prep verifies:
1. Create BuildDLLs.bat in repo root (builds DLL + installs to Faction
   Free) if feasible; otherwise build/install DLL and report why no bat.
2. Binary icon conversion only if Betamon BLP route failed.

Then ACK_STOP with Trey action list.

## Pet tab enabler (Trey 2026-12-28)
Family 860 in DB verified; Pet tab still greyed, food rejected. Audit:
client CreatureFamily row correct; server CreatureFamily.dbc on KANTO
lacks row 860. Codex task: append row 860 to Faction Free server
data/dbc/CreatureFamily.dbc (backup first, append only, CoA families to
859), check pet tab enabler logic for family list, report. Trey restarts
Faction Free, clears WDB cache, verifies UnitCreatureFamily/HasPetUI.
Then Digivice viewer clones pet tab view; retire manual camera fits.

Workaround applied by Trey 2026-12-28 01:28 CST:
UPDATE creature_template SET family = 11 WHERE family = 860; (680 rows)
Pet tab back as Raptor after restart. After Codex appends server row 860,
re-apply family 860 to all 680 manifest species (family-860.sql), restart
Faction Free once, clear WDB, verify Digimon family + all-food diet.
