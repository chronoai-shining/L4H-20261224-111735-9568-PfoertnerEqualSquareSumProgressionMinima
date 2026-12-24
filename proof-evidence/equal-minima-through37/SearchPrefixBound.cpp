#include <array>
#include <atomic>
#include <cassert>
#include <cmath>
#include <cstdint>
#include <iostream>
#include <mutex>
#include <thread>
#include <vector>

using Int = uint64_t;
constexpr Int step = 4*3*7*11*19;
constexpr int workers = 4;

Int sqrt_int(Int x) {
    Int r = std::sqrt(static_cast<long double>(x));
    while ((r+1)*(r+1) <= x) ++r;
    while (r*r > x) --r;
    return r;
}

bool isPrimitive(Int a) {
    return (a%4==1 || a%4==2) && a%3 && a%7 && a%11 && a%19;
}

class SquareSums {
    static constexpr Int colors = 2*2*6*10*18;
    Int limit;
    Int firstRow;
    Int rows;
    std::array<int,step> lane{};
    std::vector<Int> words;
public:
    explicit SquareSums(Int bound, Int firstValue)
        : limit(bound), firstRow(firstValue/step), rows(limit/step+1-firstRow), words((rows*colors+63)/64) {
        lane.fill(-1);
        int position=0;
        for (Int a=0; a<step; ++a) if (isPrimitive(a)) lane[a]=position++;
        assert(position==colors);
    }
    void markSegment(int part) {
        // Two quotient rows contain a whole number of machine words.
        const Int granularity = 2*((rows+2*workers-1)/(2*workers));
        const Int low = (firstRow+part*granularity)*step;
        const Int high = std::min(limit+1, (firstRow+(part+1)*granularity)*step);
        for (Int x=0; 2*x*x<high; ++x) {
            const Int x2=x*x;
            const Int remainder=low>x2 ? low-x2 : 0;
            Int lower=sqrt_int(remainder);
            if (lower*lower<remainder) ++lower;
            lower=std::max(x,lower);
            const Int upper=sqrt_int(high-1-x2);
            for (Int y=lower; y<=upper; ++y) {
                const Int t=x2+y*y, quotient=t/step;
                const int index=lane[t%step];
                if (index<0) continue;
                const Int packed=(quotient-firstRow)*colors+index;
                words[packed/64] |= Int{1} << (packed%64);
            }
        }
    }
    bool contains(Int t) const {
        const int index=lane[t%step];
        if (index<0) return false;
        assert(t/step>=firstRow);
        const Int packed=(t/step-firstRow)*colors+index;
        return (words[packed/64] >> (packed%64)) & 1;
    }
};

Int inverse(Int a, Int m) {
    for (Int x=1; x<m; ++x) if ((a*x)%m==1) return x;
    std::abort();
}

template<Int p>
class Admissible {
    std::array<bool,p*p> allowed{};
public:
    Admissible(Int gap, Int length) {
        if (gap%p == 0) {
            for (Int a=0; a<p*p; ++a) allowed[a]=a%p!=0;
            return;
        }
        allowed.fill(true);
        for (Int i=0; i<length; ++i) {
            const Int required = (p*p - (i*gap)%(p*p))%(p*p);
            for (Int a=required%p; a<p*p; a+=p) if (a!=required) allowed[a]=false;
        }
    }
    bool admits(Int a) const { return allowed[a%(p*p)]; }
};

struct Lane {
    Int m=1, r=0;
};

Lane intersect(Lane x, Int r, Int m, Int inv) {
    const Int shift = ((r + m - x.r%m) * inv) % m;
    return {x.m*m,x.r+x.m*shift};
}

std::vector<Lane> sieveAllLanes(Int d, Int length) {
    std::vector<Lane> lanes{{}};
    for (Int p : {23,31}) {
        if (d%p==0) continue;
        const Int m=p*p;
        const Int inv=inverse(lanes.front().m%m,m);
        std::vector<Lane> next;
        for (Int k=length-p; k<p; ++k) {
            const Int residue=(m-(k*d)%m)%m;
            for (Lane x : lanes) next.push_back(intersect(x,residue,m,inv));
        }
        lanes.swap(next);
    }
    constexpr Int p=43;
    if (d%p==0) return lanes;
    std::array<bool,p> noMultiple;
    noMultiple.fill(true);
    const Int inv=inverse(lanes.front().m%(p*p),p*p);
    std::vector<Lane> more;
    for (Int k=0; k<length; ++k) {
        const Int residue=(p*p-(k*d)%(p*p))%(p*p);
        noMultiple[residue%p]=false;
        for (Lane x : lanes) more.push_back(intersect(x,residue,p*p,inv));
    }
    for (Int r=0; r<p; ++r) if (noMultiple[r])
        for (Lane x : lanes) more.push_back(intersect(x,r,p,inv%p));
    return more;
}

int main(int argc, char** argv) {
    if (argc != 3 && argc != 4) return 2;
    const Int length=std::stoull(argv[1]), limit=std::stoull(argv[2]);
    if (length < 38 || length > 43 || limit > 266008058993) return 2;
    const Int prefixBound = argc == 4 ? std::stoull(argv[3]) : 0;
    if (prefixBound > limit) return 2;
    const Int maxDifference = std::min(limit/(length-1), (limit-prefixBound));
    const Int maxPrefixSpan = (length-2)*maxDifference;
    const Int minStart = prefixBound > maxPrefixSpan ? prefixBound-maxPrefixSpan : 0;
    SquareSums sums(limit,minStart);
    {
        std::vector<std::jthread> jobs;
        for (int i=0; i<workers; ++i) jobs.emplace_back([&,i]{sums.markSegment(i);});
    }
    std::cerr<<"square-sum table complete"<<std::endl;
    std::array<bool,step> primitive{};
    for (Int a=0; a<step; ++a)
        primitive[a] = isPrimitive(a);
    std::atomic<Int> best(limit+1), foundGaps(0), candidates(0);
    std::mutex write;
    Int first=0, gap=0;
    {
        std::vector<std::jthread> jobs;
        for (int i=0; i<workers; ++i) jobs.emplace_back([&,i]{
            Int tested=0;
            for (Int d=step*(i+1); d<=maxDifference && (length-1)*d<best.load(std::memory_order_relaxed);
                 d+=step*workers) {
                const Admissible<47> test47(d,length);
                const Admissible<59> test59(d,length);
                const Admissible<67> test67(d,length);
                const Admissible<71> test71(d,length);
                const Admissible<79> test79(d,length);
                const Int span=(length-1)*d;
                const Int prefixSpan=(length-2)*d;
                const Int minFirst=prefixBound>prefixSpan ? prefixBound-prefixSpan : 0;
                for (Lane lane : sieveAllLanes(d,length)) {
                    const Int snapshot=best.load(std::memory_order_relaxed);
                    if (span>=snapshot) break;
                    const Int bound=snapshot-span;
                    const Int firstPossible = lane.r>=minFirst ? lane.r :
                        lane.r+((minFirst-lane.r+lane.m-1)/lane.m)*lane.m;
                    for (Int a=firstPossible; a<bound; a+=lane.m) {
                        if (!test47.admits(a) || !test59.admits(a) || !primitive[a%step]) continue;
                        if (!test67.admits(a) || !test71.admits(a) || !test79.admits(a)) continue;
                        if ((d%23==0 && a%23==0) || (d%31==0 && a%31==0) || (d%43==0 && a%43==0)) continue;
                        ++tested;
                        Int k=0;
                        while (k<length && sums.contains(a+k*d)) ++k;
                        if (k!=length) continue;
                        const Int last=a+span;
                        std::lock_guard guard(write);
                        if (last<best.load(std::memory_order_relaxed)) {
                            best.store(last,std::memory_order_relaxed);
                            first=a;
                            gap=d;
                            std::cerr<<"endpoint="<<last<<" start="<<first<<" gap="<<gap<<std::endl;
                        }
                    }
                }
                const Int gaps=1+foundGaps.fetch_add(1,std::memory_order_relaxed);
                if (gaps%1000==0) std::cerr<<"differences checked="<<gaps<<std::endl;
            }
            candidates.fetch_add(tested,std::memory_order_relaxed);
        });
    }
    const Int endpoint=best.load();
    if (endpoint==limit+1) {
        std::cout<<"No endpoint <= "<<limit<<" after "<<candidates.load()<<" candidate tests."<<std::endl;
        return 0;
    }
    std::cout<<"length="<<length<<" minimum="<<endpoint<<" start="<<first<<" gap="<<gap
             <<" checkedCandidates="<<candidates.load()<<std::endl;
    bool positive=true;
    for (Int k=0; k<length; ++k) {
        const Int value=first+k*gap;
        bool represented=false;
        for (Int x=1; 2*x*x<=value; ++x) {
            const Int y=sqrt_int(value-x*x);
            if (x*x+y*y!=value) continue;
            std::cout<<value<<" "<<x<<" "<<y<<'\n';
            represented=true;
            break;
        }
        if (!represented) {
            positive=false;
            std::cout<<value<<" axis only\n";
        }
    }
    std::cout<<"allPositive="<<positive<<std::endl;
}
