"""Element icon BLP2 header repair/validation.

Bug fixed 2026-12-28: mip offsets/sizes were shifted one slot, leaving a
zero-size top mip (purple-square icons in game). The mip table MUST start
at slot zero: offsets[0] = 1172 (header size), sizes[0] = top-mip length.
DXT1 64x64, 7 mips: lengths 2048,512,128,32,8,8,8.
Run: python element_icons.py [icons-dir]  (repairs headers in place)
"""
import struct, sys
from pathlib import Path
HEADER = 1172
LENGTHS = [2048, 512, 128, 32, 8, 8, 8]
def repair(path):
    data = bytearray(path.read_bytes())
    if data[:4] != b'BLP2':
        raise ValueError(f'{path}: not BLP2')
    offsets, pos = [], HEADER
    for length in LENGTHS:
        offsets.append(pos); pos += length
    # Slot zero first: 16 offset slots then 16 size slots, zero-padded.
    struct.pack_into('<16I', data, 20, *(offsets + [0]*9))
    struct.pack_into('<16I', data, 84, *(LENGTHS + [0]*9))
    assert struct.unpack_from('<I', data, 20)[0] == HEADER
    assert struct.unpack_from('<I', data, 84)[0] == LENGTHS[0]
    path.write_bytes(bytes(data))
    return len(data)
if __name__ == '__main__':
    folder = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).parent.parent / 'client' / 'icons'
    icons = sorted(folder.glob('INV_Digimon_Element_*.blp'))
    assert len(icons) == 12, f'expected 12 element icons, found {len(icons)}'
    for icon in icons:
        print(icon.name, repair(icon))
