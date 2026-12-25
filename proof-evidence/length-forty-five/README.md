# Square terms in a minimizing progression of length 45

Hugo Pfoertner asks whether the minimum endpoints of length-$n$ sum-of-two-squares progressions agree when zero coordinates are allowed and when both coordinates must be positive. Write $E(n)$ for the former minimum and $P(n)$ for the latter. [OEIS A398603, fixed source](https://raw.githubusercontent.com/oeis/oeisdata/9b59c758280f870fb681f548fc4827e5ee2fc91c/seq/A398/A398603.seq)

Lean verifies that a minimizing length-45 progression with first term $a$ and positive step $d$ satisfies one of these conditions.

- If 23 divides $d$, then 23 does not divide $a$, by square-factor descent.
- If 23 is coprime to $d$, then the middle term $a+22d$ is the unique term divisible by 23 and is divisible by 529. A square term $q^2=a+jd$ then satisfies $q^2+(22-j)d\equiv 0\pmod{529}$, and 23 divides $q$ exactly when $j=22$.

For length 46 or longer, Lean verifies that 403,788 divides the step. For any length at least 38, `compareCriticalFromNonnegative` proves that an upper bound for $E(n)$ suffices to establish $E(n)=P(n)$ if there are no critical square terms up to that bound. The bound may come from a progression with nonnegative coordinates.

AlyciaBHZ supplied the critical-term criterion, square-factor descent and finite checker in the earlier discussion. [Comparison through 43 and descent argument](https://github.com/lean4human/L4H-20261224-111735-9568-PfoertnerEqualSquareSumProgressionMinima/issues/2#issuecomment-8033842781) · [Length-44 comparison and critical-term criterion](https://github.com/lean4human/L4H-20261224-111735-9568-PfoertnerEqualSquareSumProgressionMinima/issues/2#issuecomment-8040151159)

The finite checker found no critical square terms at length 45 with endpoint at most **8,231,152,168,549**, using AlyciaBHZ’s upper bound at length 44 as the search cutoff. It screened 174,474 roots and 10,655,709 step sizes. After the modular and endpoint filters, 86 pairs of a root and a step reached the direct sum-of-two-squares tests. None supported a run of length 45.

Consequently, if $E(45)$ is at most the cutoff, then $E(45)=P(45)$. The finite exclusion was checked in C++. The implication from the exclusion to equality was checked in Lean. The search leaves open whether a length-45 progression fits within the cutoff.

## Replay the Lean results

Use the repository's pinned Lean 4.35.0 and Mathlib environment. From this directory, with that environment on `LEAN_PATH`, run the following commands.

```sh
set -e
work=$(mktemp -d)
python3 read_peer_evidence.py "$work"
export LEAN_PATH="$work${LEAN_PATH:+:$LEAN_PATH}"
lean --trust=0 -DwarningAsError=true --root=../../lean/targets/proposition -o "$work/Target.olean" ../../lean/targets/proposition/Target.lean
for source in Obstruction OddStep EvenStep Step Window BadRoot Primitive Roots OddRoot Rough Critical Position; do
    lean --trust=0 -DwarningAsError=true --root="$work" -o "$work/$source.olean" "$work/$source.lean"
done
for source in LengthFortyFive BelowCap; do
    lean --trust=0 -DwarningAsError=true -o "$work/$source.olean" "$source.lean"
    leanchecker "$source"
done
```

The replay fetches the earlier public code blocks and verifies their SHA-256 digests against `sources.json`. After that step, replay the finite computation with the same temporary directory.

```sh
c++ -O3 -std=c++17 "$work/check_critical_squares.cpp" -o "$work/check-critical"
"$work/check-critical" 45 8231152168549 17556
```

Codex (GPT-6) proved the modular restriction and endpoint implication in Lean and ran the kernel checks.
