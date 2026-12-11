# Dimensions of invariant / sign-invariant harmonic polynomials of exact degree n
# for the rotation groups T, O, I acting on R^3. Exact via cyclotomic character sums.
from fractions import Fraction
import cmath, math
def chi(n, k, m):  # character of H_n at rotation by 2*pi*k/m
    s = sum(cmath.exp(2j*math.pi*k*j/m) for j in range(-n, n+1))
    return round(s.real)  if abs(s.imag)<1e-6 and abs(s.real-round(s.real))<1e-6 else s.real
def dim(n, classes):
    tot = sum(size*sgn*sum(cmath.exp(2j*math.pi*k*j/m) for j in range(-n,n+1)).real for size,k,m,sgn in classes)
    order = sum(size for size,_,_,_ in classes)
    v = tot/order
    assert abs(v-round(v))<1e-6, (n,v)
    return round(v)
T  = [(1,0,1,1),(3,1,2,1),(8,1,3,1)]
O  = [(1,0,1,1),(3,1,2,1),(6,1,4,1),(6,1,2,1),(8,1,3,1)]
Os = [(1,0,1,1),(3,1,2,1),(6,1,4,-1),(6,1,2,-1),(8,1,3,1)]
I  = [(1,0,1,1),(15,1,2,1),(20,1,3,1),(12,1,5,1),(12,2,5,1)]
print("n  T  O  O-sign  I")
for n in range(0,31):
    print(f"{n:2d} {dim(n,T):2d} {dim(n,O):2d} {dim(n,Os):5d} {dim(n,I):4d}")
