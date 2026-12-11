# Characteristic-zero check that the level curve I6 = 1/7 on the complex quadric is smooth,
# including at infinity. phi is a variable with phi^2 - phi - 1 = 0, so both conjugates are covered.
from sympy import symbols, groebner, expand, Rational, Poly, resultant, discriminant, factor, gcd
x,y,z,p,t,s = symbols('x y z p t s')
I6 = expand((p**2*x**2-y**2)*(p**2*y**2-z**2)*(p**2*z**2-x**2))
g = [I6.diff(v) for v in (x,y,z)]
minors = [expand(g[0]*y-g[1]*x), expand(g[1]*z-g[2]*y), expand(g[0]*z-g[2]*x)]
eqs = minors + [x**2+y**2+z**2-1, p**2-p-1, I6 - Rational(1,7)]
G = groebner(eqs, x,y,z,p, order='grevlex')
print("affine singular points of I6=1/7 on the quadric: ideal is (1):", G.exprs==[1])
# points at infinity: conic x^2+y^2+z^2=0 parametrized by (1-s^2, i(1+s^2), 2s); use i as variable j with j^2+1
j = symbols('j')
h = expand(I6.subs({x:1-s**2, y:j*(1+s**2), z:2*s}))
# reduce modulo j^2+1 and p^2-p-1, then test squarefreeness in s by gcd with derivative via Groebner
from sympy import rem
G2 = groebner([h, h.diff(s), j**2+1, p**2-p-1], s, j, p, order='grevlex')
print("degree in s of restriction to the conic at infinity:", Poly(h, s).degree(), " ; repeated root ideal is (1):", G2.exprs==[1])
