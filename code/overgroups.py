
# overgroups.py -- containment of point-group types and the dimension test for "general member has exactly group G".
import math, numpy as np
def close(a,b,t=1e-5): return abs(a-b)<t
def perp(u,w): return abs(float(np.dot(u,w)))<1e-5
def para(u,w): return abs(abs(float(np.dot(u,w)))-1)<1e-5
def contains(H, kind, N):
    info=H.info
    refl=[ax for d,a,ax in info if d==-1 and close(a,math.pi)]
    half=[ax for d,a,ax in info if d==1 and close(a,math.pi)]
    hasmI=any(d==-1 and a<1e-6 for d,a,ax in info)
    if N==1:
        if kind=='C': return True
        if kind in ('Cv','Ch'): return len(refl)>0
        if kind=='S': return hasmI
        if kind=='D': return len(half)>0
        if kind=='Dd': return hasmI and len(half)>0
        if kind=='Dh': return any(perp(r1,r2) for r1 in refl for r2 in refl)
    if kind in ('S','Dd'):
        axes=[ax for d,a,ax in info if d==-1 and close(a,math.pi-math.pi/N)]
    else:
        axes=[ax for d,a,ax in info if d==1 and close(a,2*math.pi/N)]
    for u in axes:
        okv=any(perp(r,u) for r in refl); okh=any(para(r,u) for r in refl); oku=any(perp(h,u) for h in half)
        need={'C':True,'Cv':okv,'Ch':okh,'S':True,'D':oku,'Dd':oku,'Dh':okh and oku}[kind]
        if need: return True
    return False
def dimN(kind,N):
    if kind in POLY: return 0
    if N==1: return {'C':6,'Cv':3,'Ch':3,'S':3,'D':2,'Dd':1,'Dh':1}[kind]
    return {'C':2,'Cv':1,'Ch':1,'S':1,'D':0,'Dd':0,'Dh':0}[kind]
