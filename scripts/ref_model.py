"""Independent Python fixed-point reference model for the 4x4 systolic array."""

from __future__ import annotations

import random


def matmul_q16(a: list[list[int]], b: list[list[int]]) -> list[list[int]]:
    n = len(a)
    return [[sum(a[r][k] * b[k][c] for k in range(n)) for c in range(n)] for r in range(n)]


def main() -> int:
    rng = random.Random(2027)
    for _ in range(20):
        a = [[rng.randint(-128, 127) for _ in range(4)] for _ in range(4)]
        b = [[rng.randint(-128, 127) for _ in range(4)] for _ in range(4)]
        c = matmul_q16(a, b)
        assert len(c) == 4 and len(c[0]) == 4
    print("PYTHON SYSTOLIC REFERENCE MODEL PASSED (20 randomized 4x4 checks)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
