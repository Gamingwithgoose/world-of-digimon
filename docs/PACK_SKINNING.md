# Ultimate Pack skinning and idle corrections

The batch regenerated 334 models. All 334 passed the in-memory conversion checks. No species failed. See [the species log](PACK_CONVERSION.log) and [the converter](../tools/convert_cs_pack.py). Trey handles game testing.

## Diagnosis

The previous exporter used the whole skeleton as an identity palette for every draw, copied skeleton indices into the skin, set every draw to four influences and filled unused slots with the strongest joint. This happened to work for small palettes. The reference TS Agumon, Greymon and Palmon use 23, 45 and 32 skeleton entries with unused slots zeroed. The CS converter created additional joints even for tiny scale differences. Allomon used just 49 weighted joints but addressed a palette of 104. Amaterasumon used 118 against 236.

The local client's Wolf and Raptor 00.skin files use 53-slot palettes with 29 and 33 entries respectively. Their skin properties select local slots in a per-section slice of the M2 bone lookup table. We adopted 53 as a conservative creature draw budget. The file format also supports other profile sizes. See the [skin structure definitions](https://github.com/wowdev/pywowlib/blob/master/file_formats/skin_format.py).

The affected examples had weights totaling 255, no out-of-skeleton weighted references and visible base geosets. No missing visibility toggle was found. The large draw palettes and extreme transforms on hidden attachments are plausible sources of detached geometry and disappearing meshes. The converter cannot confirm the client's rendering behavior or establish that every reported symptom has the same cause.

## Changes

- Keep skeleton indices in MD20. Partition complete triangles into section-local palettes, duplicate vertex lookup entries across seams as needed and encode local indices in SKIN. Declare the actual maximum influence count, zero unused slots and emit a visible opaque batch per section.
- Suppress helper joints for scale noise. Keep hidden attachments at a positive scale and remove extreme offset keys under collapsed parents. This applied to ArgomonUlt, Mihiramon and Opossummon. The source reader also reported a malformed quaternion during conversion. The existing finite-key interpolation handles DiJiangmon's death track.
- Recognize paired wing chains separately from arms on grounded rigs. Retain body movement while selecting a more folded wing pose. Eight models received a wing adjustment — Akatorimon, EosChampion, Jazarichmon, Kumbhiramon, Metallicdramon, Mihiramon, Phascomon and Swanmon.
- Before writing each model, check finite geometry and transforms, positive scale, key timing, joint hierarchy, byte weights, section bounds, triangle coverage, visible batches and every weighted local-to-global joint mapping against the source vertex. 174 models use multiple sections. The peak palette is 53.

| Reported case | Previous palette | New peak | Sections | Conversion result |
|---|---:|---:|---:|---|
| Akatorimon | 55 | 49 | 1 | Guard wing pose from bg01 over idle breathing |
| Allomon | 104 | 49 | 1 | 57 skeleton joints retained, neutral frame trimmed |
| Amaterasumon | 236 | 53 | 3 | Visible batches, 121 skeleton joints |
| Amphimon | 170 | 53 | 3 | Local palette remapping |
| AncientMermaimon | 182 | 53 | 2 | Local palette remapping |

## Size and scope

Before this change the posed first Stand frame measured 1.5994 yd for Agumon X and 1.6044 yd for TS Agumon. The ratio was 0.9969. The TS-derived height target stays unchanged. No SQL, server, plugin or manifest edits. No in-game, screenshot or separate post-conversion test pass.

## Installed archive

- `D:\Games\CoA\CoA-Fresh\Data\patch-ZZZZZZZ.MPQ` — 547,624,337 bytes, 1,891 members. The builder included all 749 portraits.
- Previous archive saved at `D:\Games\CoA\CoA-Fresh\mpq-backups\patch-ZZZZZZZ.MPQ.20261227-130738-465788.bak`.
