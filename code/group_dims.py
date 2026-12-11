
# group_dims.py -- finite subgroups of O(3), their +-1 characters, and the real dimension of
# L_{G,chi}(n) = {f of degree <= n on the sphere : f o g = chi(g) f}, by the character formula.
import numpy as np, math, itertools
def rot(u, a):
    u=np.asarray(u,float); u=u/np.linalg.norm(u); K=np.array([[0,-u[2],u[1]],[u[2],0,-u[0]],[-u[1],u[0],0]])
    return np.eye(3)+math.sin(a)*K+(1-math.cos(a))*K@K
def key(M): return tuple((np.round(M,7)+0.0).flatten())
def closure(gens):
    els={key(np.eye(3)):np.eye(3)}; frontier=[np.eye(3)]
    while frontier:
        new=[]
        for A in frontier:
            for g in gens:
                B=A@g; k=key(B)
                if k not in els: els[k]=B; new.append(B)
        frontier=new
        if len(els)>2000: raise ValueError('too big')
    return list(els.values())
ez=np.array([0,0,1.]); ex=np.array([1,0,0.])
Vm=np.diag([1.,-1,1]); Hm=np.diag([1.,1,-1]); Um=np.diag([1.,-1,-1]); mI=-np.eye(3)
def R(N): return rot(ez,2*math.pi/N)
def sig(N): return rot(ez,math.pi/N)@Hm
def axial_gens(kind,N):
    return {'C':[('R',R(N))],'Cv':[('R',R(N)),('v',Vm)],'Ch':[('R',R(N)),('h',Hm)],'S':[('s',sig(N))],
            'D':[('R',R(N)),('u',Um)],'Dd':[('s',sig(N)),('u',Um)],'Dh':[('R',R(N)),('h',Hm),('u',Um)]}[kind]
phi=(1+5**.5)/2
POLY={'T':[rot(ez,math.pi),rot([1,1,1],2*math.pi/3)],
      'Td':[rot(ez,math.pi),rot([1,1,1],2*math.pi/3),np.eye(3)-2*np.outer([1,-1,0],[1,-1,0])/2],
      'Th':[rot(ez,math.pi),rot([1,1,1],2*math.pi/3),mI],
      'O':[rot(ez,math.pi/2),rot([1,1,1],2*math.pi/3)],
      'Oh':[rot(ez,math.pi/2),rot([1,1,1],2*math.pi/3),mI],
      'I':[rot([0,1,phi],2*math.pi/5),rot([1,1,1],2*math.pi/3)],
      'Ih':[rot([0,1,phi],2*math.pi/5),rot([1,1,1],2*math.pi/3),mI]}
def classify_el(M):
    d=1 if np.linalg.det(M)>0 else -1; P=d*M
    c=max(-1,min(1,(np.trace(P)-1)/2)); a=math.acos(c)
    if a<1e-6: ax=None
    elif abs(a-math.pi)<1e-6:
        S=P+np.eye(3); j=np.argmax(np.linalg.norm(S,axis=0)); ax=S[:,j]/np.linalg.norm(S[:,j])
    else:
        ax=np.array([P[2,1]-P[1,2],P[0,2]-P[2,0],P[1,0]-P[0,1]]); ax=ax/np.linalg.norm(ax)
    return d,round(a,7),ax
class Group:
    def __init__(s,name,gens):
        s.name=name; s.gens=gens; s.els=closure([g for g in gens]); s.n=len(s.els)
        s.info=[classify_el(M) for M in s.els]
        s.idx={key(M):i for i,M in enumerate(s.els)}
    def characters(s):
        out=[]
        for vals in itertools.product([1,-1],repeat=len(s.gens)):
            chi={key(np.eye(3)):1}; frontier=[np.eye(3)]; ok=True
            while frontier and ok:
                new=[]
                for A in frontier:
                    for g,v in zip(s.gens,vals):
                        B=A@g; k=key(B); val=chi[key(A)]*v
                        if k in chi:
                            if chi[k]!=val: ok=False; break
                        else: chi[k]=val; new.append(B)
                    if not ok: break
                frontier=new
            if ok: out.append((vals,[chi[key(M)] for M in s.els]))
        return out
def tr_n(d,a,n):
    if d==1:
        if a<1e-9: return (n+1)**2
        return math.sin((n+1)*a/2)**2/math.sin(a/2)**2
    tot=0.0
    for k in range(n+1):
        Sk=(2*k+1) if a<1e-9 else math.sin((2*k+1)*a/2)/math.sin(a/2)
        tot+=(-1)**k*Sk
    return tot
from fractions import Fraction
def snap(a):
    f=Fraction(a/math.pi).limit_denominator(400); return float(f)*math.pi
def classes(G,chivals):
    w={}
    for (d,a,ax),c in zip(G.info,chivals):
        k=(d,snap(a)); w[k]=w.get(k,0)+c
    return w
def dim_from(w,order,n):
    v=sum(c*tr_n(d,a,n) for (d,a),c in w.items())/order
    r=round(v); assert abs(v-r)<1e-6,(v); return r
