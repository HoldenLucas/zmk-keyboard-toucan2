#!/usr/bin/env python3
"""Check that no two combos claim the same positions on the same layer.

ZMK picks the first declared candidate among all combos that are complete, so
a later combo on identical positions is dead code -- e.g. { } silently losing
to [ ] on the NAV layer.
"""

import re
from itertools import combinations
from pathlib import Path

KEYMAP = Path("config/toucan.keymap").resolve()

COMBO = re.compile(
    r"(combo_\w+)\s*\{(.*?)\};", re.DOTALL
)


def parse():
    out = []
    for name, body in COMBO.findall(KEYMAP.read_text()):
        positions = re.search(r"key-positions = <([\d\s]+)>", body)
        layers = re.search(r"layers = <([\d\s]+)>", body)
        out.append(
            (
                name,
                frozenset(map(int, positions.group(1).split())),
                frozenset(map(int, layers.group(1).split())),
            )
        )
    return out


combos = parse()
assert combos, f"no combos found in {KEYMAP}"

clashes = [
    (a, b, a_layers & b_layers)
    for (a, a_pos, a_layers), (b, b_pos, b_layers) in combinations(combos, 2)
    if a_pos == b_pos and a_layers & b_layers
]

assert not clashes, "combos shadowed by an earlier one on the same layer:\n" + "\n".join(
    f"  {a} shadows {b} on layers {sorted(layers)}" for a, b, layers in clashes
)

print(f"OK: {len(combos)} combos, no position clashes on a shared layer.")
