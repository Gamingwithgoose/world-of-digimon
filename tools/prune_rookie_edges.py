"""Run after roster generation to filter only Rookie-to-Rookie routes."""
import argparse
import re
from pathlib import Path


def prune(header, addon):
    species = {int(entry): int(stage) for entry, stage in
               re.findall(r'\{(\d+), "[^"]+", (\d+)\}', header)}
    rookies = {entry for entry, stage in species.items() if stage == 2}
    if not rookies:
        raise ValueError("No Rookie entries in generated header")
    for entry, stage in re.findall(r'mon\((\d+), "[^"]+", "([^"]+)"', addon):
        entry = int(entry)
        if entry in species and (stage == "Rookie") != (entry in rookies):
            raise ValueError(f"Conflicting stage for {entry}")
        if stage == "Rookie":
            rookies.add(entry)
    edge = re.compile(r'^[ \t]*\{(\d+), (\d+), \d+\},[ \t]*\r?\n', re.M)
    head = re.search(r'std::array<EvolutionEdge, (\d+)> EvolutionEdges', header)
    if not head or len(edge.findall(header)) != int(head[1]):
        raise ValueError("Unrecognized evolution array")
    removed = set()

    def invalid(a, b):
        return int(a) in rookies and int(b) in rookies

    def filter_edge(m):
        if not invalid(m[1], m[2]):
            return m[0]
        removed.add((m[1], m[2]))
        return ""

    header = edge.sub(filter_edge, header)
    header = header[:head.start(1)] + str(len(edge.findall(header))) + header[head.end(1):]
    removed_lua = set()

    def filter_row(m):
        owner = m[2]

        def filter_list(text, previous):
            entries = re.findall(r'\{\s*entry\s*=\s*(\d+)\b[^{}]*\}', text)
            parts = re.findall(r'\{\s*entry\s*=\s*\d+\b[^{}]*\}', text)
            if len(entries) != text.count('entry'):
                raise ValueError(f"Unrecognized addon edges for {owner}")
            keep = []
            for entry, part in zip(entries, parts):
                if invalid(entry, owner):
                    removed_lua.add((entry, owner) if previous else (owner, entry))
                else:
                    keep.append(part)
            return text if len(keep) == len(parts) else ' ' + ', '.join(keep) + ' '

        return m[1] + filter_list(m[3], True) + m[4] + filter_list(m[5], False) + m[6]

    pattern = r'^([ \t]*\[(\d+)\] = \{ prev = \{)(.*?)(\}, next = \{)(.*?)(\} \},[^\n]*)$'
    addon, rows = re.subn(pattern, filter_row, addon, flags=re.M)
    if not rows or rows != len(re.findall(r'^[ \t]*\[\d+\] = \{ prev =', addon, re.M)):
        raise ValueError("Unexpected addon graph layout")
    print('Rookie edges removed:', sorted(removed), 'addon:', sorted(removed_lua),
          'remaining server edges:', len(edge.findall(header)))
    return header, addon


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("data", type=Path, help="DigiviceUI/Data.lua")
    parser.add_argument("--header", type=Path, default=Path(__file__).resolve().parents[1]/"src/digivice_species.h")
    args = parser.parse_args()
    paths = (args.header, args.data)
    original = [p.read_bytes().decode("utf8") for p in paths]
    for p, old, new in zip(paths, original, prune(*original)):
        if old != new:
            p.write_bytes(new.encode("utf8"))
