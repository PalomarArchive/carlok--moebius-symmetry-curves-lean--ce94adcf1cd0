
# polyhedral_census.py -- generic semi-invariants of T, Td, Th, O, Oh on the sphere, converted to bidegree (n,n).
import sympy as sp, random, zlib
from axial_census import exact_degree, certificate
x,y,z,X,Y=sp.symbols('x y z X Y')
O4=x**4+y**4+z**4; O6=x**6+y**6+z**6; XYZ=x*y*z; D6=(x**2-y**2)*(y**2-z**2)*(z**2-x**2)
def basis(kind, n):
    out=[]
    R=range(n+1)
    if kind in ('T','Td','Th'):
        for a in R:
            for b in R:
                for e in (0,1):
                    if 3*a+4*b+6*e<=n:
                        if kind=='Td' and e: continue
                        if kind=='Th' and a%2: continue
                        out.append((3*a+4*b+6*e, XYZ**a*O4**b*D6**e))
    if kind in ('Oh','O+'):
        for b in R:
            for c in R:
                for e in ((0,1) if kind=='O+' else (0,)):
                    if 4*b+6*c+9*e<=n: out.append((4*b+6*c+9*e, O4**b*O6**c*(XYZ*D6)**e))
    if kind=='O-':
        for b in R:
            for c in R:
                for lead,dg in ((XYZ,3),(D6,6)):
                    if 4*b+6*c+dg<=n: out.append((4*b+6*c+dg, lead*O4**b*O6**c))
    return out
def to_matrix(f, n):
    """A with P = (1+XY)^n f(x,y,z) = sum A_ij X^i Y^j; returns integer real and imaginary parts."""
    P=0
    for (a,b,c),co in sp.Poly(f,x,y,z).terms():
        P+=co*(X+Y)**a*(-sp.I*(X-Y))**b*(X*Y-1)**c*(1+X*Y)**(n-a-b-c)
    P=sp.Poly(sp.expand(P),X,Y)
    import numpy as np
    Ar=np.zeros((n+1,n+1),dtype=object); Ai=np.zeros((n+1,n+1),dtype=object)
    for (i,j),co in P.terms():
        re,im=sp.re(co),sp.im(co); Ar[i,j]=int(re); Ai[i,j]=int(im)
    return Ar,Ai
def poly_case(kind, n, seed=1, tries=3):
    B=basis(kind,n)
    if not B: return 'empty'
    rng=random.Random(zlib.crc32(repr((kind,n,seed)).encode()))
    ex=False
    for t in range(tries):
        f=sum(rng.choice([-1,1])*rng.randint(1,9)*b for d,b in B)
        Ar,Ai=to_matrix(f,n)
        if not exact_degree(Ar,Ai,n): continue
        ex=True
        if certificate(Ar,Ai,n,rng): return 'irreducible'
    return 'no certificate' if ex else 'no exact degree'
