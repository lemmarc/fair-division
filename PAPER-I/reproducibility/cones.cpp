// Direct exact verifier, C++20. Reads the decompressed certificate on stdin.
// No previous atlas, LP, geometric sampling, or precomputed list of roots.
#include <algorithm>
#include <array>
#include <bitset>
#include <cstdint>
#include <iostream>
#include <numeric>
#include <set>
#include <stdexcept>
#include <vector>
using namespace std;
using Row = array<int,5>;
using Triple = array<Row,3>;
using Set = bitset<125>;
using i64 = int64_t;

void require(bool yes,const char *why) {
    if (!yes) throw runtime_error(why);
}
int read_byte() {
    int b=cin.get();
    require(0<=b && b<=255,"short read");
    return b;
}
int weight() {
    int w=0;
    for (int shift=0;shift<=21;shift+=7) {
        int b=read_byte();
        w+=(b%128)<<shift;
        if (b<128) {
            require(w>0 && w<=10000000,"weight out of range");
            return w;
        }
    }
    throw runtime_error("overlong weight");
}

const int power[5]={1,3,9,27,81};
Row normal(int f) {
    Row h{};
    for (int k=0;k<5;k++) h[k]=(f/power[k])%3-1;
    return h;
}
int dot(Row a,Row b) {
    return inner_product(a.begin(),a.end(),b.begin(),0);
}
vector<Row> rays;
Set positive[243];
bool four_independent(Row x) {
    // Fraction-free row elimination. For the first four pivots the
    // coefficients before reduction are bounded by 1,2,8,128.
    Row basis[5]{};
    int rank=0;
    for (int f=0;f<121;f++) {
        Row a=normal(f);
        if (dot(a,x)!=0) continue;
        for (int j=0;j<5;j++) if (a[j]) {
            if (!basis[j][j]) {
                basis[j]=a;
                if (++rank==4) return true;
                break;
            }
            int v=a[j];
            for (int k=j;k<5;k++)
                a[k]=a[k]*basis[j][j]-v*basis[j][k];
        }
    }
    return false;
}
void generate(Row x,int k) {
    if (k<5) {
        for (int y=k?x[k-1]:0;y<=16;y++) {
            x[k]=y;
            generate(x,k+1);
        }
    } else {
        int d=0;
        for (int y:x) d=gcd(d,y);
        if (d==1 && four_independent(x)) rays.push_back(x);
    }
}
vector<Row> orders;
pair<int,int> objective(const Triple &p) {
    int sum=0,squares=0;
    for (int i=0;i<3;i++) for (int j=0;j<i;j++) {
        int d=0;
        for (int g=0;g<5;g++) for (int h=0;h<g;h++) {
            auto before=[&](const Row &a) {
                return find(a.begin(),a.end(),g)<find(a.begin(),a.end(),h);
            };
            d+=before(p[i])!=before(p[j]);
        }
        sum+=d;
        squares+=d*d;
    }
    return {sum,squares};
}
// Verify coverage even if the certificate picked arbitrary orbit representatives.
set<Triple> needed;
void remove_orbit(Triple p) {
    bool found=false;
    sort(p.begin(),p.end());
    do {
        Row label{};
        for (int k=0;k<5;k++) label[p[0][k]]=k;
        Triple u=p;
        for (Row &r:u) for (int &g:r) g=label[g];
        if (needed.erase(u)) found=true;
    } while (next_permutation(p.begin(),p.end()));
    require(found,"repeated orbit");
}

struct Cone {
    Set compatible;
    vector<int> strict;
    Set restrict_to(int f) const { return compatible & ~positive[242-f]; }
    bool attainable(Set s) const {
        // The zero row works when there are no strict requirements.
        for (int h:strict) if ((s & positive[h]).none()) return false;
        return true;
    }
};
using Product = array<Cone,3>;
// Sorting positions are local to an observer, even for other seats' bundles.
int position[3][5];
int bundle[3][243][3],trimmed[3][243][3];
void prepare(const Triple &ordersHere) {
    for (int i=0;i<3;i++) for (int g=0;g<5;g++) position[i][ordersHere[i][g]]=g;
    for (int i=0;i<3;i++) for (int a=0;a<243;a++) {
        int last[3]{};
        for (int j=0;j<3;j++) bundle[i][a][j]=0;
        for (int k=0;k<5;k++) {
            int good=ordersHere[i][k], owner=a/power[4-good]%3;
            bundle[i][a][owner]+=power[k];
            last[owner]=power[k];
        }
        for (int j=0;j<3;j++) trimmed[i][a][j]=bundle[i][a][j]-last[j];
    }
}
i64 leaves=0,splits=0,outcomes=0;
int maxdepth=0,maxsupport=0;
i64 maxmass=0;
void check_allocation(const Product &c,int a) {
    int self[3];
    for (int i=0;i<3;i++) {
        self[i]=bundle[i][a][i];
        for (int j=0;j<3;j++) if (i!=j) {
            int fail=121+trimmed[i][a][j]-self[i];
            require((c[i].compatible & positive[fail]).none(),"EF1");
        }
    }
    for (int b=0;b<243;b++) {
        bool weak=true,strict=false;
        for (int i=0;i<3;i++) {
            int gain=121+bundle[i][b][i]-self[i];
            if ((c[i].compatible & positive[gain]).any()) strict=true;
            else if (!c[i].attainable(c[i].restrict_to(gain))) {
                weak=false;
                break;
            }
        }
        require(!(weak && strict),"integral PO");
    }
}
void visit(Product &c,int depth) {
    require(depth<=64,"tree depth");
    maxdepth=max(depth,maxdepth);
    int k=read_byte();
    if (!k) {
        splits++;
        int i=read_byte(),f=read_byte();
        require(i<3 && f<243,"split label");
        Set old=c[i].compatible;
        c[i].compatible=c[i].restrict_to(242-f); // h <= 0
        require(c[i].attainable(c[i].compatible),"empty left");
        visit(c,depth+1);
        c[i].compatible=old & ~positive[242-f];  // h > 0
        c[i].strict.push_back(f);
        require(c[i].attainable(c[i].compatible),"empty right");
        visit(c,depth+1);
        c[i].strict.pop_back();
        c[i].compatible=old;
        return;
    }
    leaves++;
    require(k<=243,"support size");
    maxsupport=max(k,maxsupport);
    i64 mass=0;
    i64 marginal[3][5]{};
    bitset<243> seen;
    for (int j=0;j<k;j++) {
        int a=read_byte(),w=weight();
        require(a<243 && !seen[a],"allocation");
        seen.set(a);
        mass+=w;
        outcomes++;
        check_allocation(c,a);
        for (int g=0;g<5;g++) marginal[a/power[4-g]%3][g]+=w;
    }
    maxmass=max(maxmass,mass);
    for (int i=0;i<3;i++) for (int j=0;j<3;j++) if (i!=j)
        for (int r=0;r<125;r++) if (c[i].compatible[r]) {
            i64 margin=0;
            for (int g=0;g<5;g++) {
                int k0=position[i][g];
                margin+=(marginal[i][g]-marginal[j][g])*rays[r][k0];
            }
            require(margin>=0,"expected EF");
        }
}
int main() try {
    cin.sync_with_stdio(false);
    cin.tie(nullptr);
    generate({},0);
    require(rays.size()==125,"ray count");
    for (int f=0;f<243;f++) for (int r=0;r<125;r++)
        positive[f][r]=dot(normal(f),rays[r])>0;
    Row id{0,1,2,3,4};
    do {orders.push_back(id);} while(next_permutation(id.begin(),id.end()));
    for (Row x:orders) for (Row y:orders) needed.insert({orders.front(),x,y});
    int roots=0;
    while (!needed.empty()) {
        Triple p;
        for (auto &r:p) r=orders.at(read_byte());
        remove_orbit(p);
        prepare(p);
        Product c;
        for (int i=0;i<3;i++) {
            c[i].compatible.set();
            for (int j=1;j<5;j++) {
                Triple alt=p;
                swap(alt[i][j-1],alt[i][j]);
                if (objective(alt)>objective(p))
                    c[i].strict.push_back(121+power[j]-power[j-1]);
            }
        }
        visit(c,0);
        roots++;
    }
    require(cin.get()==EOF && !cin.bad(),"trailing data or read error");
    cout<<"Verified all normalized orders. Rays "<<rays.size()<<", roots "<<roots
        <<", splits "<<splits<<", leaves "<<leaves<<", supported occurrences "<<outcomes
        <<", competitor checks "<<outcomes*243<<".\nMaximum depth "<<maxdepth
        <<", maximum support "<<maxsupport<<", maximum total mass "<<maxmass<<".\n";
} catch (const exception &e) {
    cerr<<"REJECTED: "<<e.what()<<'\n';
    return 1;
}
