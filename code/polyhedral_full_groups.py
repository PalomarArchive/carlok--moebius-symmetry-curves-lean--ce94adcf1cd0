# polyhedral_full_groups.py -- floating-point check of Theorem 21 (polyhedral full groups) for n <= 20.
# For each polyhedral type and degree, a random member of the linear system of Theorem 21 is tested for
# exact degree, for absolute irreducibility (certificate modulo 1009), and for invariance up to sign
# under every overgroup containing the type (evaluation at 40 random points of the sphere).
import sys, os, math, random, zlib
sys.path.insert(0, os.getcwd())
import numpy as np, sympy as sp, pandas as pd
exec(open('polyhedral_census.py').read())
exec(open('group_dims.py').read())
pts = np.random.default_rng(1).normal(size=(40, 3)); pts /= np.linalg.norm(pts, axis=1)[:, None]
phi = (1 + 5 ** .5) / 2
Iz = [rot([0, 1, phi], 2 * math.pi / 5), rot([1, 1, 1], 2 * math.pi / 3)]
R90 = rot([0, 0, 1], math.pi / 2); Iz2 = [R90 @ g @ R90.T for g in Iz]
OVER = {'T': {'Td': POLY['Td'], 'Th': POLY['Th'], 'O': POLY['O'], 'I': Iz, "I'": Iz2},
        'Td': {'Oh': POLY['Oh']}, 'Th': {'Oh': POLY['Oh'], 'Ih': Iz + [-np.eye(3)], "Ih'": Iz2 + [-np.eye(3)]},
        'O+': {'Oh': POLY['Oh']}, 'O-': {'Oh': POLY['Oh']}, 'Oh': {}}
def symmetric_under(fl, gens):
    v = fl(pts.T); s = np.abs(v).max()
    return all(np.allclose(fl((pts @ g.T).T), v, atol=1e-8 * s) or np.allclose(fl((pts @ g.T).T), -v, atol=1e-8 * s) for g in gens)
rows = []
for kind in ['T', 'Td', 'Th', 'O+', 'O-', 'Oh']:
    for n in range(2, 21):
        B = basis(kind, n)
        if not B: rows.append((kind, n, 'empty', None)); continue
        rng = random.Random(zlib.crc32(repr((kind, n)).encode()))
        f = sum(rng.choice([-1, 1]) * rng.randint(1, 97) * b for d, b in B)
        Ar, Ai = to_matrix(f, n)
        if not exact_degree(Ar, Ai, n): rows.append((kind, n, 'no exact degree', None)); continue
        irr = any(certificate(Ar, Ai, n, rng) for _ in range(4))
        fl = sp.lambdify((x, y, z), f, 'numpy'); fl2 = lambda P, fl=fl: fl(P[0], P[1], P[2])
        extra = [K for K, g in OVER[kind].items() if symmetric_under(fl2, g)]
        rows.append((kind, n, 'irreducible' if irr else 'not certified', extra))
pc = pd.DataFrame(rows, columns=['G', 'n', 'status', 'extra_symmetry']); pc.to_csv('polyhedral_full_groups.csv', index=False)
for kind, g in pc.groupby('G', sort=False):
    full = [r.n for r in g.itertuples() if r.status == 'irreducible' and r.extra_symmetry == []]
    print(f'{kind:3s} full group for n = {full}', flush=True)
