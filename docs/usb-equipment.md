# USB Equipment

Partner equipment for the Digivice Equipment tab (2 slots). 18 items:
ATK (red), DEF (yellow), HP (green), each in ranks I, II, III, IV, V, MAX.
Percentage curve +5/10/15/20/25/30%; partner level gates 1/15/30/45/60/70.

Status: manifest entries and SQL written, **not run**. No icon BLPs, no plugin
equip/stat logic, and no vendor/loot source yet. Do not run BuildMPQ.bat until
all 18 `client\icons\INV_USB_*.blp` exist, or the builder will fail on the
missing icons.

## Items

| Item | Display | Name | Icon | Gate (partner lvl) | Bonus | Quality |
|---:|---:|---|---|---:|---:|---|
| 900412 | 977111 | ATK USB I | INV_USB_ATK_I | 1 | +5% | 2 |
| 900413 | 977112 | ATK USB II | INV_USB_ATK_II | 15 | +10% | 2 |
| 900414 | 977113 | ATK USB III | INV_USB_ATK_III | 30 | +15% | 3 |
| 900415 | 977114 | ATK USB IV | INV_USB_ATK_IV | 45 | +20% | 3 |
| 900416 | 977115 | ATK USB V | INV_USB_ATK_V | 60 | +25% | 4 |
| 900417 | 977116 | ATK USB MAX | INV_USB_ATK_MAX | 70 | +30% | 5 |
| 900418 | 977117 | DEF USB I | INV_USB_DEF_I | 1 | +5% | 2 |
| 900419 | 977118 | DEF USB II | INV_USB_DEF_II | 15 | +10% | 2 |
| 900420 | 977119 | DEF USB III | INV_USB_DEF_III | 30 | +15% | 3 |
| 900421 | 977120 | DEF USB IV | INV_USB_DEF_IV | 45 | +20% | 3 |
| 900422 | 977121 | DEF USB V | INV_USB_DEF_V | 60 | +25% | 4 |
| 900423 | 977122 | DEF USB MAX | INV_USB_DEF_MAX | 70 | +30% | 5 |
| 900424 | 977123 | HP USB I | INV_USB_HP_I | 1 | +5% | 2 |
| 900425 | 977124 | HP USB II | INV_USB_HP_II | 15 | +10% | 2 |
| 900426 | 977125 | HP USB III | INV_USB_HP_III | 30 | +15% | 3 |
| 900427 | 977126 | HP USB IV | INV_USB_HP_IV | 45 | +20% | 3 |
| 900428 | 977127 | HP USB V | INV_USB_HP_V | 60 | +25% | 4 |
| 900429 | 977128 | HP USB MAX | INV_USB_HP_MAX | 70 | +30% | 5 |

IDs were the first free block in `client\item-manifest.txt` (Digivices end at
900411 / display 977110). Next free after USBs: item 900430, display 977129.
SQL: `data\sql\db-world\base\mod_digivice_usb.sql` (Faction Free world DB,
idempotent upserts, mirrors `mod_digivice.sql` conventions).

## Icons (to create)

- Base art: the original Time Stranger USB icons Trey supplied
  (`ui_icon_item_083/084/085.dds`, red/yellow/green in that order — verify the
  colour order against the files before converting), not generated art.
- One BLP per rank: same coloured USB with a roman-numeral badge (I, II, III,
  IV, V) in a corner; MAX gets an "M" badge. WoW's own roman-numeral badge
  art is an option for the overlay so it reads at bag size.
- Output: 64x64 BLP at `client\icons\INV_USB_<ATK|DEF|HP>_<I|II|III|IV|V|MAX>.blp`,
  matching the manifest icon names exactly. BLP conversion is a binary step
  (Codex); the manifest/SQL/doc side is done.

## Pending decisions / work

- Plugin: equip/unequip from the Equipment tab, store gear per partner,
  enforce the partner-level gate on equip (SQL `RequiredLevel` only mirrors
  it for the tooltip), apply the % on summon and on equip change.
- DEF mapping in WoW terms (armor vs. flat damage-taken reduction) — decide
  before plugin work. ATK = partner damage, HP = max health.
- Stacking: two slots, so ATK+HP etc. combine. Same-stat pair (e.g. ATK V +
  ATK MAX) — recommend only the highest applies; needs Trey's call.
- Source: vendor, quest reward, or drops — TBD. Buy/Sell prices are 0 and
  bonding is bind-on-pickup until then.
- Batch the launch: icons + BuildMPQ + SQL + DLL, one Faction Free restart.
