# Equal minima through length 37

Hugo Pfoertner asks whether the least endpoint of a progression of sums of two squares is the same when both coordinates must be positive, for every length from 13 onward. [OEIS A398603](https://oeis.org/A398603) · [OEIS A093365](https://oeis.org/A093365)

 checks both minima for every length 13 through 33 using the proof of the companion endpoint table and its witnesses with positive coordinates. Compile it with the companion proof modules at the pinned commit below. The two admitted targets use identical definitions of the square sums, progressions and minima.

[Companion Lean proof](https://github.com/chronoai-shining/L4H-20261224-111735-9567-PfoertnerSquareSumProgressionEndpoints/tree/ae429c10cf75ca0d93af3e66579f95129bb25e43/lean/proofs/proposition)

 checks a necessary condition used to search larger lengths. For a prime  equal to 19, 23 or 31 with , if  does not divide the common difference, a term at some index  with  is divisible by . There would be two terms divisible by  separated by  steps if the first index were smaller. Their difference would imply that  divides the common difference.

 checks the remaining candidates using an exact bit table of all sums of two squares. At a least endpoint, a common square factor of all terms can be divided out. This justifies excluding starting terms divisible by 4 or by an odd prime dividing the common difference. At lengths 33 through 37 the common difference is divisible by 924. The search combines the necessary residue classes modulo ,  and  when their primes do not divide that difference, and checks every remaining candidate below the best endpoint.



Each reported minimum has a witness with positive coordinates. Lengths 34 through 37 are exhaustive C++ checks. Their bit-table and candidate enumeration do not yet have a Lean certificate. Equality for all lengths at least 38 remains open.
