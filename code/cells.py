# cells.py -- smoothness of the curves of Lemma 12 (n = 3, 4, 6) and of the prism curves, tested modulo p = 29 with i = 12 and sqrt5 = 11. Good reduction plus smoothness mod p gives smoothness in characteristic 0.
# A curve smooth mod p (good reduction of the equation) is smooth in characteristic 0.
from sympy import symbols, Poly, expand, groebner, I, sqrt, Rational, together, numer, denom, simplify, GF, QQ, cancel
X,Y = symbols('X Y'); X0,X1,Y0,Y1 = symbols('X0 X1 Y0 Y1')
x,y,z = symbols('x y z')
def toP(f, n):
    """(1+XY)^n * f(x,y,z) with x=(X+Y)/(1+XY), y=-i(X-Y)/(1+XY), z=(XY-1)/(XY+1)."""
    e = f.subs({x:(X+Y)/(1+X*Y), y:-I*(X-Y)/(1+X*Y), z:(X*Y-1)/(X*Y+1)}, simultaneous=True)
    return expand(cancel(together(e*(1+X*Y)**n)))
def bihom(P, n):
    p = Poly(P, X, Y); out = 0
    for (i,j),c in p.terms(): out += c*X0**i*X1**(n-i)*Y0**j*Y1**(n-j)
    return expand(out)
def smooth_mod(P, n, p=29, subs_mod=None):
    from sympy import ilcm, fraction, nsimplify
    F = expand(bihom(P, n).subs({I:12, sqrt(5):11}))
    den = 1
    for c in Poly(F, X0,X1,Y0,Y1).coeffs(): den = ilcm(den, fraction(c)[1])
    assert den % p != 0
    F = expand(F*den)
    ok = True
    for a in (X0, X1):
        for b in (Y0, Y1):
            Fa = F.subs({a:1, b:1})
            vs = [v for v in (X0,X1,Y0,Y1) if v not in (a,b)]
            eqs = [Fa] + [bihom_d.subs({a:1,b:1}) for bihom_d in [F.diff(v) for v in (X0,X1,Y0,Y1)]]
            G = groebner(eqs, *vs, modulus=p, order='grevlex')
            if not (len(G.exprs)==1 and G.exprs[0]==1): ok = False
    return ok
def dagger_ok(P):
    p = Poly(P, X, Y)
    Q = sum(c.conjugate()*X**j*Y**i for (i,j),c in p.terms())
    r = cancel(expand(Q)/expand(P)) if expand(P)!=0 else None
    return simplify(r).is_number
def show(name, P, n, subs_mod=None, p=29):
    p_ = Poly(P, X, Y)
    print(f"{name}: bidegree ({p_.degree(X)},{p_.degree(Y)}), terms {len(p_.terms())}, dagger-symmetric up to scalar: {dagger_ok(P)}, smooth mod {p}: {smooth_mod(P,n,p,subs_mod)}")
# n=3 tetrahedral: xyz = c
P3 = toP(x*y*z - Rational(1,10), 3); 
show("n=3  xyz = 1/10 (T_d)", P3, 3)
# n=4 octahedral: x^4+y^4+z^4 = c  (c between 1/3 and 1 for real points)
P4 = toP(x**4+y**4+z**4 - Rational(3,5), 4)
show("n=4  x^4+y^4+z^4 = 3/5 (O_h)", P4, 4)
# prism curves n=2..6: |z|^(2n) - 2c Re z^n + 1, c=2
for n in range(2,7):
    Pn = X**n*Y**n - 2*(X**n+Y**n) + 1
    show(f"n={n}  X^nY^n - 2(X^n+Y^n) + 1 (D_nh, order 4n={4*n})", Pn, n)

phi=(1+sqrt(5))/2
I6=(phi**2*x**2-y**2)*(phi**2*y**2-z**2)*(phi**2*z**2-x**2)
P6 = toP(expand(I6) - Rational(1,7), 6)
show("n=6  I6 = 1/7 (I_h)", P6, 6)
