# World of Digimon

The Agumon pilot runs on CoA Faction Free, realm 4 on KANTO (192.168.1.242, world port 8088). Keep Descension and its stock Travel Permit unchanged.

A character receives one Digivice on first login. Right-click it to choose a color and then a Rookie partner. The colored device summons or dismisses the saved combat pet. Agumon is the only available partner.

## Confirmed on Faction Free, December 25, 2026

The player confirmed the Travel Permit works and the Black Digivice shows its custom icon with Agumon summoned and textured. Both plugins reported ready, the server loaded six enabled destinations and port 8088 accepted a connection. The saved-pet change, instant use, 1.25 scale and slowed animation tracks are installed. The cast animation, visual size and playback speed were not separately rated in game.

The working client archive is `Data\patch-ZZZZZZZ.MPQ` (15 members, 5,676,708 bytes). A repeat build produced SHA-256 `a00106e9480a8efe0b6580936f2642b7c4969cc469c1f401df60695b29d9a11b`. The base DBC records and original strings were compared byte for byte. Use the packaging instructions below after any client update.

- [Realm architecture, IDs and repairs](docs/DESIGN.md)
- [Build, manual install and recovery](module/README.md)
- [Client packaging and model notes](client/agumon/M2_NOTES.md)
- [DW1 format research](docs/MMD_FORMAT.md)

The build inputs are at the repository root in `src/`, `conf/` and `data/sql/db-world/base/`. The `module/` directory holds instructions only.

**Make Gamingwithgoose/world-of-digimon private again once the in-game result is confirmed.** The temporary public setting was for Manager fetches. Keep the converted assets for personal server use.
