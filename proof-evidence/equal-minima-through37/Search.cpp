#include <algorithm>
#include <array>
#include <cassert>
#include <cmath>
#include <cstdint>
#include <iostream>
#include <numeric>
#include <vector>

using Integer = uint64_t;
class Bits {
    std::vector<Integer> words;
public:
    explicit Bits(Integer bound) : words(bound / 64 + 1) {}
    void set(Integer value) { words[value / 64] |= Integer{1} << (value % 64); }
    bool get(Integer value) const { return ((words[value / 64] >> (value % 64)) & 1) != 0; }
};

struct Residues {
    Integer modulus = 1;
    std::vector<Integer> classes{0};
};

Integer inverse(Integer base, Integer modulus) {
    for (Integer w = 1; w < modulus; ++w)
        if ((base * w) % modulus == 1) return w;
    std::abort();
}

void restrict_by_prime(Residues& base, Integer gap, Integer length, Integer prime) {
    if (gap % prime == 0) return;
    assert(prime <= length && length < 2*prime);
    const Integer square = prime*prime;
    const Integer inv = inverse(base.modulus % square, square);
    std::vector<Integer> classes;
    for (Integer j = length-prime; j < prime; ++j) {
        const Integer allowed = (square - (j*gap)%square) % square;
        for (Integer a : base.classes) {
            const Integer shift = ((allowed + square - a % square) * inv) % square;
            classes.push_back(a + base.modulus * shift);
        }
    }
    base.modulus *= square;
    base.classes.swap(classes);
}

int main(int argc, char** argv) {
    if (argc != 3) return 2;
    const Integer length = std::stoull(argv[1]), maxLast = std::stoull(argv[2]);
    assert(length >= 31 && length < 38);
    Bits positive(maxLast);
    for (Integer x = 1; 2*x*x <= maxLast; ++x)
        for (Integer y = x; x*x + y*y <= maxLast; ++y)
            positive.set(x*x + y*y);
    Bits all = positive;
    for (Integer x = 0; x*x <= maxLast; ++x) all.set(x*x);
    std::array<bool,924> primitive{};
    for (Integer r = 0; r < 924; ++r)
        primitive[r] = ((r%4 == 1) || (r%4 == 2)) && r%3 && r%7 && r%11;
    Integer best = maxLast+1, first = 0, bestGap = 0, candidates = 0;
    for (Integer d = 924; (length-1)*d < best; d += 924) {
        Residues starts;
        for (Integer p : {19, 23, 31}) restrict_by_prime(starts, d, length, p);
        for (Integer residue : starts.classes) {
            for (Integer a = residue; a + (length-1)*d < best; a += starts.modulus) {
                if (!primitive[a%924]) continue;
                if ((d%19 == 0 && a%19 == 0) || (d%23 == 0 && a%23 == 0) ||
                    (d%31 == 0 && a%31 == 0)) continue;
                ++candidates;
                Integer i = 0;
                while (i < length && all.get(a+i*d)) ++i;
                if (i == length) {
                    best = a+(length-1)*d;
                    first = a;
                    bestGap = d;
                    std::cout << "lowered endpoint to " << best << " at " << first
                              << " + i*" << bestGap << std::endl;
                }
            }
        }
    }
    if (best == maxLast+1) {
        std::cout << "No endpoint <= " << maxLast << " for length " << length
                  << " after checking " << candidates << " candidates." << std::endl;
        return 0;
    }
    bool allPositive = true;
    for (Integer i = 0; i < length; ++i) allPositive &= positive.get(first+i*bestGap);
    std::cout << "length=" << length << " minimum=" << best << " start=" << first
              << " gap=" << bestGap << " allPositive=" << allPositive
              << " checkedCandidates=" << candidates << std::endl;
    for (Integer i = 0; i < length; ++i) {
        const Integer value = first+i*bestGap;
        for (Integer x = positive.get(value) ? 1 : 0; 2*x*x <= value; ++x) {
            const Integer y = std::sqrt(static_cast<double>(value-x*x));
            if (x*x + y*y == value) {
                std::cout << value << " " << x << " " << y << '\n';
                break;
            }
        }
    }
}
