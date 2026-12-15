"""Independent exact five-good certificate replay in standard Python. No atlas input."""
from itertools import product,permutations,combinations_with_replacement
from functools import lru_cache
from math import gcd
from pathlib import Path
from collections import Counter
import gzip,sys

def need(ok):
    if not ok: raise ValueError('certificate rejected')

def dot(x,y):
    return x[0]*y[0]+x[1]*y[1]+x[2]*y[2]+x[3]*y[3]+x[4]*y[4]

def large_rank(normals):
    basis={}
    for r in normals:
        for j,x in basis.items():
            if r[j]: r=tuple(a*x[j]-b*r[j] for a,b in zip(r,x))
        if any(r):
            j=next(i for i,z in enumerate(r) if z)
            basis[j]=r
            if len(basis)==4: return True
    return False

ternary=list(product((-1,0,1),repeat=5))
# Use one normal for each pair of antipodes.
half=ternary[122:]
rays=[r for r in combinations_with_replacement(range(17),5)
      if gcd(*r)==1 and large_rank(u for u in half if dot(r,u)==0)]
pools={tuple(range(len(rays)))}
for u in half:
    v=[dot(u,r) for r in rays]
    refined=set()
    for cell in pools:
        refined.add(tuple(j for j in cell if v[j]>=0))
        refined.add(tuple(j for j in cell if v[j]<=0))
        refined.add(tuple(j for j in cell if v[j]==0))
    pools=refined
pools=sorted(pools)
rep=[tuple(sum(rays[j][h] for j in cell) for h in range(5)) for cell in pools]
print('rays',len(rays),'cells',len(pools),flush=True)
need(len(pools)==4772 and len(rays)==125)
every=(1<<len(pools))-1
def select(predicate):
    return sum(1<<j for j,r in enumerate(rep) if predicate(r))

faces=[select(lambda r: dot(r,u)>0) for u in ternary]
gaps=[select(lambda r: r[g]<r[g+1]) for g in range(4)]
incident=[sum(1<<j for j,c in enumerate(pools) if t in c) for t in range(len(rays))]
def sums(r):
    ans=[0]
    for item in r: ans += [x+item for x in ans]
    return ans
sv=list(map(sums,rep))
beats=[[sum(1<<j for j,v in enumerate(sv) if v[a]>v[b]) for b in range(32)] for a in range(32)]
# Prohibit exactly the cells with a ray violating this fixed comparison.
@lru_cache(maxsize=100000)
def forbidden(margin):
    bad=0
    for d,mask in zip(rays,incident):
        if dot(d,margin)<0: bad |= mask
    return bad
orders=list(permutations(range(5)))
precedence=[{(a,b) for j,b in enumerate(p) for a in p[:j]} for p in orders]
dist=[[len(x-y) for y in precedence] for x in precedence]
# Necessity of strict adjacent positions via individual disagreement counts.
def root(index,j,k):
    pool=every
    for p in range(4):
        x,y=orders[index][p:p+2]
        m=(x,y) in precedence[j]; n=(x,y) in precedence[k]
        if (m and dist[index][j]>=dist[index][k]) or (n and dist[index][k]>=dist[index][j]):
            pool &= gaps[p]
    return pool
assignments=list(product(range(3),repeat=5))
raw=[[sum(1<<g for g,x in enumerate(a) if x==s) for a in assignments] for s in range(3)]
mapped=[[sum(1<<j for j,g in enumerate(p) if m>>g&1) for m in range(32)] for p in orders]
competitors=[]
for seat in range(3):
    block=[]
    for p in range(120):
        ways=[0]*32
        for i,a in enumerate(raw[seat]): ways[mapped[p][a]]|=1<<i
        block.append(ways)
    competitors.append(block)
@lru_cache(maxsize=150000)
def improvable(group,held):
    weak=[]; strict=[]
    for m,forced in enumerate(beats[held]):
        if group & ~forced:
            weak.append(m)
            if group & beats[m][held]: strict.append(m)
    return weak,strict
def outcomes(words,group,held):
    weak,strong=improvable(group,held)
    return sum(words[m] for m in weak),sum(words[m] for m in strong)
def verify(block,groups,words):
    sums=[[0]*5 for _ in range(3)]
    for serial,mass in block:
        for g,s in enumerate(assignments[serial]): sums[s][g]+=mass
        weak=all_competitors;strict=0
        for a in range(3):
            part=[maps[a][raw[b][serial]] for b in range(3)]
            held=part[a]
            for x in part:
                remainder=x-(1<<(x.bit_length()-1)) if x else 0
                need(not (groups[a]&beats[remainder][held]))
            w,s=outcomes(words[a],groups[a],held)
            weak &= w
            strict |= s
        need(not (weak&strict))
    for a in range(3):
        for b in range(3):
            if a!=b:
                coeff=tuple(sums[a][g]-sums[b][g] for g in orders[ids[a]])
                need(not (groups[a]&forbidden(coeff)))
def replay(groups,depth):
    global leaves,branches,high,volume,massmax
    need(depth<=100)
    n=next(stream)
    if n==0:
        branches+=1
        seat,u=next(stream),next(stream)
        need(seat<3 and u<243)
        g=groups[seat]
        test=faces[ternary.index(ternary[u][::-1])]
        for part in (g&~test,g&test):
            need(part)
            child=groups.copy()
            child[seat]=part
            replay(child,depth+1)
    else:
        block=[]
        for _ in range(n):
            a=next(stream)
            need(a<243)
            digits=[]
            while True:
                byte=next(stream)
                digits.append(byte&127)
                need(len(digits)<=4)
                if byte<128: break
            mass=sum(x*128**i for i,x in enumerate(digits))
            need(0<mass<=10000000)
            block.append((a,mass))
        need(len(set(a for a,w in block))==n)
        verify(block,groups,words)
        volume+=groups[0].bit_count()*groups[1].bit_count()*groups[2].bit_count()
        massmax=max(massmax,sum(w for a,w in block))
        sizes[n]+=1
        high=max(high,depth)
        leaves+=1
path=Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).resolve().parent/'forest.bin.gz'
stream=iter(gzip.decompress(path.read_bytes()))
all_competitors=(1<<243)-1
seen=set()
leaves=branches=high=volume=massmax=0
sizes=Counter()
for t in range(2467):
    ids=[next(stream) for _ in range(3)]
    need(all(i<120 for i in ids))
    need(tuple(ids) not in seen)
    seen.add(tuple(ids))
    maps=[mapped[i] for i in ids]
    words=[competitors[a][i] for a,i in enumerate(ids)]
    groups=[root(ids[a],ids[(a+1)%3],ids[(a+2)%3]) for a in range(3)]
    need(all(groups))
    replay(groups,0)
    if t%250==0: print('root',t,'leaves',leaves,flush=True)
need(next(stream,None) is None)
# For each recorded root, reorder seats freely. Relabel goods by the unique
# bijection sending the first ordering to identity. Require all 120^2 pairs.
covered=set()
for solution in seen:
    for ref,a,b in permutations(solution):
        rename=orders[ref].index
        covered.add((tuple(map(rename,orders[a])),tuple(map(rename,orders[b]))))
need(covered==set(product(orders,orders)))
print('normalized',len(covered),'trees',len(seen),'branches',branches,'leaves',leaves,
      'depth',high,'mass ceiling',massmax,'sum leaf sizes allowing overlaps',volume,
      'support frequencies',sorted(sizes.items()))
