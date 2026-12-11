
# classification_checks.py -- reproduces every computational claim of the section "Which groups occur".
# Needs group_dims.py, overgroups.py, axial_census.py (same folder), numpy, pandas, sympy, python-flint.
import math, random, zlib, time, numpy as np, pandas as pd, sympy as sp
from functools import lru_cache
exec(open('group_dims.py').read()); exec(open('overgroups.py').read()); exec(open('axial_census.py').read())
KINDS=['C','Cv','Ch','S','D','Dd','Dh']; KMAX=78
def rotorder(kind,k): return {'T':3,'Td':3,'Th':3,'O':4,'Oh':4,'I':5,'Ih':5}[kind] if kind in POLY else k
Hchar=[]
for kind in KINDS:
    for k in range(1,KMAX+1):
        G=Group(kind+str(k),[m for _,m in axial_gens(kind,k)]); Hchar.append((kind,k,G,[(cv,classes(G,cv)) for _,cv in G.characters()]))
for nm,g in POLY.items():
    G=Group(nm,g); Hchar.append((nm,None,G,[(cv,classes(G,cv)) for _,cv in G.characters()]))
Hidx={(hk,k):(H,ws) for hk,k,H,ws in Hchar}
@lru_cache(maxsize=None)
def Hdim(hk,k,n,gkey):
    H,ws=Hidx[(hk,k)]; best=-1
    if gkey is None: return max(dim_from(w,H.n,n) for cv,w in ws)
    gens,vals=gkey; pos=[H.idx.get(g) for g in gens]
    for cv,w in ws:
        if all(p is not None for p in pos) and any(cv[p]!=v for p,v in zip(pos,vals)): continue
        best=max(best,dim_from(w,H.n,n))
    return best
def in_range(kind,N,n):
    return {'C':N<=n-1 or (N%2==0 and N<=2*n-4),'Cv':N<=n,
            'Ch':(N<=n-2 and (N%2==1 or n%2==0)) or (N%2==0 and N//2<=n-2 and (N//2-n)%2==0),
            'S':N<=n-2,'D':N<=n-1 or (N%2==0 and N<=2*n-2),'Dd':N<=n,'Dh':N<=n and (N%2==1 or n%2==0)}[kind]
def rule(kind,N,n):
    if kind=='C':  return {'R':1 if N<=n-1 else -1}
    if kind=='Cv': return {'R':1,'v':1}
    if kind=='Ch': return {'R':1 if (N<=n-2 and (N%2==1 or n%2==0)) else -1,'h':1}
    if kind=='S':  return {'s':(-1)**n if N%2 else -1}
    if kind=='D':  return {'R':1 if N<=n-1 else -1,'u':1}
    if kind=='Dd': s=(-1)**n if N%2 else -1; return {'s':s,'u':s}
    if kind=='Dh': return {'R':1,'h':1,'u':1}
SMALL={'C1':('C',1,lambda n:{'R':1}),'C2':('C',2,lambda n:{'R':1}),'Cs':('Cv',1,lambda n:{'R':1,'v':1}),
       'Ci':('S',1,lambda n:{'s':(-1)**n}),'C2v':('Cv',2,lambda n:{'R':1,'v':1}),
       'C2h':('Ch',2,lambda n:{'R':(-1)**n,'h':1}),'D2':('D',2,lambda n:{'R':1,'u':1}),
       'S4':('S',2,lambda n:{'s':1}),'D2d':('Dd',2,lambda n:{'s':1,'u':1}),'D2h':('Dh',2,lambda n:{'R':1,'h':1,'u':1})}
def certify(kind,N,n,signs,tries=6):
    uf,roots=system(kind,N,n,signs)
    if not roots: return False
    rng=random.Random(zlib.crc32(repr((kind,N,n,sorted(signs.items()))).encode()))
    for t in range(tries):
        Ar,Ai=member(uf,roots,n,rng)
        if exact_degree(Ar,Ai,n) and certificate(Ar,Ai,n,rng): return True
    return False
def dimtest(kind,N,n,signs,literal):
    G=Group(kind+str(N),[m for _,m in axial_gens(kind,N)]); gl=[nm for nm,_ in axial_gens(kind,N)]
    vals=tuple(signs[nm] for nm in gl)
    cv=[c for v,c in G.characters() if tuple(v)==vals][0]
    dG=dim_from(classes(G,cv),G.n,n); best=-1; arg=None
    gkey=(tuple(key(m) for _,m in axial_gens(kind,N)),vals) if literal else None
    for hk,k,H,ws in Hchar:
        if H.n<=G.n or rotorder(hk,k)>2*n-2: continue
        if N>=3 and ((hk in POLY and N>5) or (hk not in POLY and k%N)): continue
        if not contains(H,kind,N): continue
        m=Hdim(hk,k,n,gkey)
        if m<0: continue
        m+=dimN(kind,N)-dimN(hk,k if k else 0)
        if m>best: best,arg=m,f'{hk}{k if k else ""}'
    return dG,best,arg
t0=time.time()
# 1. character formula versus the union-find census
cen=pd.read_csv('axial_census.csv'); ck=bad=0
for kind in KINDS:
    for N in range(1,9):
        g=axial_gens(kind,N); G=Group(kind+str(N),[m for _,m in g])
        for vals,cv in G.characters():
            lab=''.join(sorted(nm+('+' if v==1 else '-') for (nm,_),v in zip(g,vals))); w=classes(G,cv)
            sub=cen[(cen.family==kind)&(cen.N==N)]
            sub=sub[sub.chi.apply(lambda s:''.join(sorted([s[i:i+2] for i in range(0,len(s),2)])))==lab]
            for r in sub.itertuples():
                ck+=1; bad+=dim_from(w,G.n,r.n)!=r.dim
print(f'[1] dimension formula vs census: {ck} cases, {bad} mismatches')
# 2. N>=3: dimension test (all overgroups, compatible characters) for n<=40, certificates n<=20
rows=[]
for kind in KINDS:
    for N in range(3,79):
        for n in range(2,41):
            if not in_range(kind,N,n): continue
            sg=rule(kind,N,n); dG,best,arg=dimtest(kind,N,n,sg,True)
            rows.append(dict(kind=kind,N=N,n=n,dimG=dG,worst=best,worstH=arg,dim_ok=dG>best,cert=certify(kind,N,n,sg) if n<=20 else None))
A=pd.DataFrame(rows); A.to_csv('check_axial_N3plus.csv',index=False)
print(f'[2] N>=3: {len(A)} in-range cases with n<=40; dimension failures {int((~A.dim_ok).sum())}; certificate failures (n<=20) {int((A.cert==False).sum())}')
# 3. ten small types, n<=40, all overgroups, max over all characters of the overgroup
rows=[]
for ty,(kind,N,ch) in SMALL.items():
    for n in range(3,41):
        if ty=='S4' and n<4: continue
        if ty=='D2h' and n%2: continue
        dG,best,arg=dimtest(kind,N,n,ch(n),False)
        rows.append(dict(type=ty,n=n,dimG=dG,worst=best,worstH=arg,dim_ok=dG>best,cert=certify(kind,N,n,ch(n)) if n<=20 else None))
B=pd.DataFrame(rows); B.to_csv('check_small_types.csv',index=False)
print(f'[3] small types: {len(B)} cases; dimension failures {int((~B.dim_ok).sum())}; certificate failures (n<=20) {int((B.cert==False).sum())}')
# 4. explicit bounds for large n
def ab(G):
    a=0; b=0.0
    for d,aa,ax in G.info:
        aa=snap(aa)
        if d==1 and aa<1e-6: continue
        if d==-1 and (aa<1e-6 or abs(aa-math.pi)<1e-6): a+=1; continue
        b+= 1/math.sin(aa/2)**2 if d==1 else 2/abs(math.sin(aa))
    return a,b
def thr(al,be,ga): return (be+math.sqrt(be*be+4*al*ga))/(2*al)-1
w1=[]
for kind in KINDS:
    for N in (3,4,5):
        G=Group(kind+str(N),[m for _,m in axial_gens(kind,N)]); aG,bG=ab(G)
        for hk,k,H,ws in Hchar:
            if hk in POLY and H.n>G.n and contains(H,kind,N):
                aH,bH=ab(H); w1.append(thr(1/G.n-1/H.n,aG/G.n+aH/H.n,bG/G.n+bH/H.n+dimN(kind,N)))
w2=[]
for ty,(kind,N,ch) in SMALL.items():
    G=Group(kind+str(N),[m for _,m in axial_gens(kind,N)]); aG,bG=ab(G)
    for hk,k,H,ws in Hchar:
        if (hk in POLY or k<=15) and H.n>G.n and contains(H,kind,N):
            aH,bH=ab(H); w2.append(thr(1/G.n-1/H.n,aG/G.n+aH/H.n,bG/G.n+bH/H.n+dimN(kind,N)-dimN(hk,k if k else 0)))
    w2.append(thr(1/G.n-1/16,aG/G.n+1,bG/G.n+dimN(kind,N)))
print(f'[4] bound: N in 3..5 vs polyhedral holds for n > {max(w1):.2f}; small types vs all overgroups holds for n > {max(w2):.2f}')
# 5. degree-two examples
X,Y,x,y,z=sp.symbols('X Y x y z'); eta=sp.diag(1,1,1,-1)
ex={'D2h':sp.diag(2,4,6,-5),   # x^2+2y^2+3z^2=5/2, scaled to integer coefficients
    'D2d':sp.Matrix([[1,0,0,0],[0,3,0,0],[0,0,2,1],[0,0,1,-2]]),
    'C2v':sp.Matrix([[1,0,0,0],[0,4,0,0],[0,0,2,1],[0,0,1,-2]]),
    'Cs':sp.Matrix([1,0,0,1])*sp.Matrix([0,1,0,0]).T+sp.Matrix([0,1,0,0])*sp.Matrix([1,0,0,1]).T+5*sp.Matrix([0,0,1,0])*sp.Matrix([0,0,1,0]).T}
for nm,Q in ex.items():
    T=eta.inv()*Q; v=sp.Matrix([x,y,z,1]); f=sp.expand((v.T*Q*v)[0])
    Pf=sp.Poly(sp.cancel((1+X*Y)**2*f.subs({x:(X+Y)/(1+X*Y),y:(X-Y)/(sp.I*(1+X*Y)),z:(X*Y-1)/(X*Y+1)})),X,Y)
    Ar=np.zeros((3,3),dtype=object); Ai=np.zeros((3,3),dtype=object)
    for (i,j),c in Pf.terms():
        assert sp.re(c).is_integer and sp.im(c).is_integer, c
        Ar[i,j]=int(sp.re(c)); Ai[i,j]=int(sp.im(c))
    rng=random.Random(3); jf=T.jordan_form()[1] if nm=='Cs' else None
    print(f'[5] {nm}: f={f}, spectrum {T.eigenvals()}, exact degree {exact_degree(Ar,Ai,2)}, irreducible {any(certificate(Ar,Ai,2,rng) for _ in range(5))}'+(f', Jordan blocks {[b for b in jf.diagonal()]}' if jf is not None else ''))
print(f'total {time.time()-t0:.0f} s')
