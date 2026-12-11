
# axial_census.py -- census of pairs (G, chi) for real curves of bidegree (n,n).
# f = sum A_ij X^i Y^j / (1+XY)^n on the sphere (X=z, Y=conj z), A Hermitian.
# G: one of the seven axial families with axis {0, infinity}; chi: G -> {+1,-1}; f o g = chi(g) f.
import random, math, cmath, itertools, zlib
import numpy as np
from flint import nmod_poly
P_MOD = 1009
IOTA = next(x for x in range(2, P_MOD) if (x*x+1) % P_MOD == 0)

class UF:
    def __init__(s, m): s.p=list(range(m)); s.sg=[1]*m; s.z=[False]*m
    def find(s, x):
        path=[]; 
        while s.p[x]!=x: path.append(x); x=s.p[x]
        r=x
        # compress
        acc=1
        for y in reversed(path):
            acc*=s.sg[y]; s.p[y]=r; s.sg[y]=acc
        return r
    def fs(s, x):
        r=s.find(x); return r, (s.sg[x] if x!=r else 1)
    def union(s, a, b, sign):      # x_a = sign * x_b
        ra,sa=s.fs(a); rb,sb=s.fs(b)
        if ra==rb:
            if sa!=sign*sb: s.z[ra]=True
        else:
            s.p[ra]=rb; s.sg[ra]=sa*sign*sb; s.z[rb]=s.z[rb] or s.z[ra]
    def kill(s, a): s.z[s.find(a)]=True

def idx(n,i,j,part): return ((i*(n+1))+j)*2+part

def gens_for(family, N, n, signs):
    """returns (c, list of (target_fn, sign_fn, chi)). signs: dict."""
    def sv(i,j): return (j,i), 1
    def sh(i,j): return (n-j,n-i), 1
    def U(i,j):  return (n-i,n-j), 1
    def S(i,j):  return (n-j,n-i), (-1)**((i-j)//N)   # z -> zeta_2N / conj z, on support i=j mod N
    c = 0 if signs.get('R',1)==1 else N//2
    g=[]
    if family=='Cv': g=[(sv,signs['v'])]
    if family=='Ch': g=[(sh,signs['h'])]
    if family=='S':  g=[(S,signs['s'])]
    if family=='D':  g=[(U,signs['u'])]
    if family=='Dd': g=[(S,signs['s']),(U,signs['u'])]
    if family=='Dh': g=[(U,signs['u']),(sh,signs['h'])]
    return c, g

def char_list(family, N):
    Rs=[1,-1] if N%2==0 else [1]
    out=[]
    if family=='C':  out=[{'R':r} for r in Rs]
    if family=='Cv': out=[{'R':r,'v':v} for r in Rs for v in (1,-1)]
    if family=='Ch': out=[{'R':r,'h':h} for r in Rs for h in (1,-1)]
    if family=='S':  out=[{'s':s} for s in (1,-1)]
    if family=='D':  out=[{'R':r,'u':u} for r in Rs for u in (1,-1)]
    if family=='Dd': out=[{'s':s,'u':u} for s in (1,-1) for u in (1,-1)]
    if family=='Dh': out=[{'R':r,'u':u,'h':h} for r in Rs for u in (1,-1) for h in (1,-1)]
    return out

def system(family, N, n, signs):
    c, gens = gens_for(family, N, n, signs)
    uf=UF(2*(n+1)**2)
    for i in range(n+1):
        for j in range(n+1):
            if (i-j-c) % N != 0:
                uf.kill(idx(n,i,j,0)); uf.kill(idx(n,i,j,1))
            uf.union(idx(n,j,i,0), idx(n,i,j,0), 1)
            uf.union(idx(n,j,i,1), idx(n,i,j,1), -1)
    for fn,chi in gens:
        for i in range(n+1):
            for j in range(n+1):
                if (i-j-c) % N != 0: continue
                (ti,tj), s = fn(i,j)
                for part in (0,1):
                    uf.union(idx(n,ti,tj,part), idx(n,i,j,part), chi*s)
    roots=sorted({uf.find(x) for x in range(2*(n+1)**2) if not uf.z[uf.find(x)]})
    return uf, roots

def member(uf, roots, n, rng):
    val={r: rng.choice([-1,1])*rng.randint(1,97) for r in roots}
    Ar=np.zeros((n+1,n+1),dtype=object); Ai=np.zeros((n+1,n+1),dtype=object)
    for i in range(n+1):
        for j in range(n+1):
            for part,M in ((0,Ar),(1,Ai)):
                r,s=uf.fs(idx(n,i,j,part))
                M[i,j]= 0 if uf.z[r] else s*val[r]
    return Ar, Ai

def exact_degree(Ar, Ai, n):
    # P not divisible by (1+XY)
    for d in range(-n, n+1):
        sr=si=0
        for j in range(n+1):
            i=j+d
            if 0<=i<=n:
                sr+=(-1)**j*Ar[i,j]; si+=(-1)**j*Ai[i,j]
        if sr!=0 or si!=0: return True
    return False

def subset_sums(degs):
    s={0}
    for d in degs: s|={x+d for x in s}
    return s

def one_direction(M, n, rng, K=60):
    inter=None; smooth=False
    ys=rng.sample(range(1,P_MOD), K)
    for y0 in ys:
        pw=[pow(y0,j,P_MOD) for j in range(n+1)]
        co=[int(sum(int(M[i][j])*pw[j] for j in range(n+1)) % P_MOD) for i in range(n+1)]
        if co[n]==0: continue
        lead, fac = nmod_poly(co, P_MOD).factor()
        degs=[]
        for f,e in fac:
            degs+= [f.degree()]*e
            if f.degree()==1 and e==1: smooth=True
        ss=subset_sums(degs)
        inter = ss if inter is None else inter & ss
        if inter=={0,n} and smooth: break
    return inter, smooth

def certificate(Ar, Ai, n, rng):
    """True => absolutely irreducible of bidegree (n,n) over C (rigorous). False => no certificate."""
    M=[[int((int(Ar[i,j])+IOTA*int(Ai[i,j])) % P_MOD) for j in range(n+1)] for i in range(n+1)]
    # rank >= 2
    ok=False
    for i1 in range(n+1):
        for i2 in range(i1+1,n+1):
            for j1 in range(n+1):
                for j2 in range(j1+1,n+1):
                    if (M[i1][j1]*M[i2][j2]-M[i1][j2]*M[i2][j1]) % P_MOD: ok=True; break
                if ok: break
            if ok: break
        if ok: break
    if not ok: return False
    ix, sx = one_direction(M, n, rng)
    if ix != {0,n}: return False
    MT=[[M[j][i] for j in range(n+1)] for i in range(n+1)]
    iy, sy = one_direction(MT, n, rng)
    return iy=={0,n} and (sx or sy)

FORMS={'rot':lambda n,i,j:(i,j), 'refl':lambda n,i,j:(j,i), 'U':lambda n,i,j:(n-i,n-j), 'inv':lambda n,i,j:(n-j,n-i)}
def stabilizer(A, n, tol=1e-7):
    """numeric: all maps a z, a conj z, a/z, a/conj z preserving the curve. returns dict form -> list of a."""
    supp=[(i,j) for i in range(n+1) for j in range(n+1) if abs(A[i,j])>0]
    out={}
    for name,pi in FORMS.items():
        sols=[]
        B={}
        good=True
        for (i,j) in supp:
            t=pi(n,i,j)
            if abs(A[t])==0: good=False; break
            B[(i,j)]=A[t]
        if not good: out[name]=[]; continue
        rows=np.array([[i+j,-1.0] for (i,j) in supp]); rhs=np.array([math.log(abs(B[s]))-math.log(abs(A[s])) for s in supp])
        sol,res,rk,_=np.linalg.lstsq(rows,rhs,rcond=None)
        if np.max(np.abs(rows@sol-rhs))>tol: out[name]=[]; continue
        rho=math.exp(sol[0]) if rk==2 else 1.0
        d=[i-j for (i,j) in supp]; beta=[cmath.phase(B[s])-cmath.phase(A[s]) for s in supp]
        r0=0
        diffs=[(abs(dk-d[r0]),k) for k,dk in enumerate(d) if dk!=d[r0]]
        if not diffs: out[name]=[]; continue
        q,k0=min(diffs); qs=d[k0]-d[r0]
        for k in range(q):
            th=(beta[k0]-beta[r0]+2*math.pi*k)/qs
            ok=True
            for kk in range(len(supp)):
                e=(d[kk]-d[r0])*th-(beta[kk]-beta[r0])
                if abs(cmath.exp(1j*e)-1)>1e-6: ok=False; break
            if ok:
                a=rho*cmath.exp(1j*th)
                if all(abs(a-b)>1e-5 for b in sols): sols.append(a)
        out[name]=sols
    return out

def classify(st):
    r,u,v,h=len(st['rot']),len(st['U']),len(st['refl']),len(st['inv'])
    sig_h=any(abs(a.imag)<1e-5 and a.real>0 for a in st['inv'])
    if u==0 and v==0 and h==0: return ('C',r)
    if u==0 and h==0: return ('Cv',r)
    if u==0 and v==0: return (('Ch',r) if sig_h else ('S',r))
    if v==0 and h==0: return ('D',r)
    return (('Dh',r) if sig_h else ('Dd',r))

ORDER={'C':1,'Cv':2,'Ch':2,'S':2,'D':2,'Dd':4,'Dh':4}
def run_case(family, N, n, signs, seed=0, tries=4):
    uf, roots = system(family, N, n, signs)
    dim=len(roots)
    if dim==0: return dict(dim=0, status='empty')
    rng=random.Random(zlib.crc32(repr((family,N,n,sorted(signs.items()),seed)).encode()))
    exact=False; cert=False; seen=[]
    for t in range(tries):
        Ar,Ai=member(uf,roots,n,rng)
        if not exact_degree(Ar,Ai,n): continue
        exact=True
        if certificate(Ar,Ai,n,rng):
            cert=True
            A=np.array(Ar,dtype=float)+1j*np.array(Ai,dtype=float)
            got=classify(stabilizer(A,n)); seen.append(got)
            if got==(family,N): return dict(dim=dim, status='full')
    if not exact: return dict(dim=dim, status='no exact degree')
    if not cert: return dict(dim=dim, status='no certificate')
    seen.sort(key=lambda g: ORDER[g[0]]*g[1])
    return dict(dim=dim, status='bigger', got=seen[0])

def label(signs): return ''.join(k+('+' if v==1 else '-') for k,v in sorted(signs.items()))
def census(nmax, nmin=2):
    rows=[]
    for n in range(nmin, nmax+1):
        for family in ORDER:
            for N in range(1, 2*n+1):
                for signs in char_list(family,N):
                    r=run_case(family,N,n,signs)
                    rows.append(dict(n=n,family=family,N=N,chi=label(signs),**r))
    return rows
