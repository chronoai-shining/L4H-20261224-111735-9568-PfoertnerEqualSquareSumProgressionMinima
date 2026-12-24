# Equal minima through length 43

Hugo Pfoertner asks whether the least endpoint of a progression of sums of two squares is the same when both coordinates must be positive, for every length from 13 onward. [OEIS A398603](https://oeis.org/A398603) · [OEIS A093365](https://oeis.org/A093365)

`BoundedEquality.lean` checks both minima for every length 13 through 33 using the proof of the companion endpoint table and its witnesses with positive coordinates. Compile it with the companion proof modules at the pinned commit below. The two admitted targets use identical definitions of the square sums, progressions and minima.

[Companion Lean proof](https://github.com/lean4human/L4H-20261224-111735-9567-PfoertnerSquareSumProgressionEndpoints/tree/d0a7f641dd496fc5e1efbc049d933f474f20eca5/lean/proofs/proposition)

`PrimeSieve.lean` checks a necessary condition used to search larger lengths. For a prime `p` equal to 19, 23 or 31 with `p ≤ n`, if `p` does not divide the common difference, a term at some index `k` with `n-p ≤ k < p` is divisible by `p²`. There would be two terms divisible by `p²` separated by `p` steps if the first index were smaller. Their difference would imply that `p` divides the common difference.

`Search.cpp` checks the remaining candidates using an exact bit table of all sums of two squares. At a least endpoint, a common square factor of all terms can be divided out. This justifies excluding starting terms divisible by 4 or by an odd prime dividing the common difference. At lengths 33 through 37 the common difference is divisible by 924. The search combines the necessary residue classes modulo `19²`, `23²` and `31²` when their primes do not divide that difference, and checks every remaining candidate below the best endpoint.

```sh
c++ -O3 -std=c++20 Search.cpp -o search
./search 33 33344305
./search 34 582855065
./search 35 595776281
./search 36 608697497
./search 37 621618713
```

Each reported minimum has a witness with positive coordinates. At lengths 34 through 43 the minimum exclusions come from exhaustive C++ checks. AlyciaBHZ independently compared the two minima through length 43 by looking for progressions with a term that can only be represented using a zero coordinate. The unrestricted conjecture remains open. [Independent comparison through length 43](https://github.com/lean4human/L4H-20261224-111735-9568-PfoertnerEqualSquareSumProgressionMinima/issues/2#issuecomment-8033842781)

At lengths 38 and above, the same prime argument forces the common difference to be divisible by 19 as well as 924. The longer search uses this restriction and the analogous residue exclusions for larger primes, then checks the actual square sums using an exact integer bit table. `LongWitnesses.lean` checks the attaining progressions with positive coordinates at lengths 38 through 43 against the admitted target's definitions.

```sh
c++ -O3 -std=c++20 -pthread SearchLonger.cpp -o search-longer
./search-longer 38 14905571017
./search-longer 39 24370924033
./search-longer 40 55515583973
```

`SearchPrefixBound.cpp` stores only the square-sum table entries in residue classes allowed for a minimal progression. An optional previous minimum further narrows the search. If $L$ is the least endpoint at length $n-1$, every progression of length $n$ with endpoint at most $U$ satisfies $a+(n-2)d\ge L$ and $d\le U-L$, where $a$ is its start and $d$ its difference. `PrefixMinimum.lean` verifies this reduction. Run the length-41 search first to obtain the lower bound for length 42, then use that minimum as the lower bound for the prefix at length 43.

```sh
c++ -O3 -std=c++20 -pthread SearchPrefixBound.cpp -o search-prefix
./search-prefix 41 107102625629
./search-prefix 42 108179124437 107102625629
./search-prefix 43 266008058993 108179124437
```

The length-41 and length-42 minima both use start 64,042,673,309 and difference 1,076,498,808. The length-43 minimum uses start 31,921,656,905 and difference 5,573,485,764. The search divides the gap range among four workers, so the number of candidates considered before the current best bound can vary.
