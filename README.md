# Möbius symmetry groups of real curves of bidegree (n,n) on the ellipsoid

Draft note and scripts by Carlo Perassi. Not refereed by humans. Prepared with AI assistance (Claude); every statement is to be checked.

Repository: https://github.com/carlok/moebius-symmetry-curves-lean

## Formalized in Lean

The bound |F| ≤ 4n for cyclic or dihedral holomorphic part, and its sharpness, in the sense that for every n ≥ 2 some curve and group attain 4n (Theorem 4 and the existential consequence of Theorem 8 below), are proved in Lean 4 as one theorem, `sharp_four_n_bound`, with no cited result assumed. The statement is in `lean/Challenge.lean`; see `lean/README.md`. "Preserves the curve" is defined there through the equation of the curve, and its equivalence with the point-set version is not formalized. The Lean code was also written with AI assistance (Claude), and no human review of it is recorded.

## The question

A real curve of bidegree (n,n) on the quadric ellipsoid, equivalently an algebraic curve on the Riemann sphere given by a real polynomial in z and z̄, can be preserved by Möbius and anti-Möbius maps. Which finite groups occur as its **full** symmetry group, and how large can they be?

## Results (paper/moebius_symmetry_bound.pdf)

| | Statement | Proof |
|---|---|---|
| Theorem 4 | If the holomorphic part is cyclic or dihedral, the group has order at most 4n, and at most 4n−4 if it has an element of order above n. | by hand |
| Theorem 8 | 4n is attained in every degree, by \|z\|^{2n} − 4 Re zⁿ + 1 = 0. | by hand |
| Theorem 10 | The largest order M(n) in every degree: M(2)=8, M(3)=24, M(4)=M(8)=48, M(n)=120 for n ∈ {6,10,12,16,…,28}, M(n)=4n otherwise. | by hand + three certified curves |
| Theorem 17 | Which groups with an axis of order N ≥ 3 occur, for every n (seven families, linear conditions with parity). | by hand + dimension counts |
| Theorem 20 | The ten groups with N ≤ 2 (C₁, C₂, C_s, C_i, C₂v, C₂h, D₂, S₄, D₂d, D₂h), for every n. | by hand + dimension counts; n = 2 via Segre types |
| Theorem 21 | The seven polyhedral groups, for every n. | by hand, one certified pencil |

Together, Theorems 17, 20 and 21 list every full symmetry group in every degree. No smoothness is assumed.

What is computer-assisted: irreducibility certificates (factorization modulo 1009 plus a smooth point), Gröbner-basis smoothness checks of three curves, and dimension counts of linear systems for n ≤ 40 (an explicit bound covers larger n). The dimensions are integers obtained from the character formula in floating point with a rounding check, and agree with an exact count of support classes in all 2565 cases with n ≤ 16. Random members and floating-point symmetry tests are used only in independent cross-checks.

## Neighbours in the literature

- Hayashi and Shimahara, arXiv:2512.14948 (orders of single automorphisms of smooth curves in P¹ × P¹ over ℂ).
- Takahashi, J. Pure Appl. Algebra 216 (2012) (automorphisms of smooth curves on Hirzebruch surfaces extend).

A web search (summaries only) found no printed statement of the bound, of M(n) or of the classification; that is weak evidence, not a proof of novelty.

## Layout

```
paper/   moebius_symmetry_bound.tex, .pdf
code/    scripts (Python 3, free software only) and their outputs
lean/    Lean 4 formalization; start from lean/README.md
```

## Reproducing the computations

Everything runs in a container; nothing is installed on the host.

```
podman build -t msc -f Containerfile .
podman run --rm -v "$PWD/code":/work:Z -w /work msc python3 classification_checks.py   # about 1-2 minutes
podman run --rm -v "$PWD/code":/work:Z -w /work msc python3 polyhedral_full_groups.py  # about 1-2 minutes
podman run --rm -v "$PWD/code":/work:Z -w /work msc python3 make_axial_census.py       # regenerates axial_census.csv
podman run --rm -v "$PWD/code":/work:Z -w /work msc python3 cells.py                   # Lemma 12, curves for n = 3, 4, 6 (mod 29)
podman run --rm -v "$PWD/code":/work:Z -w /work msc python3 n6_char0.py                # Lemma 12, n = 6 in characteristic zero
```

| Script | Checks |
|---|---|
| `classification_checks.py` | Lemma 19 and Theorems 17, 20: dimension formula against the census (2565 cases), dimension tests for all in-range cases with n ≤ 40 (5668 + 360), certificates for n ≤ 20, the explicit bounds for large n, the four degree-2 examples. Output: `classification_checks.log`. |
| `polyhedral_full_groups.py` | Theorem 21 for T, T_d, T_h, O, O_h and n ≤ 20 (random members: exact degree, certificate, extra symmetries), including the certified pencil for O at n = 6. Output: `polyhedral_full_groups.log`. |
| `axial_census.py`, `make_axial_census.py` | Independent census of groups with an axis, n ≤ 16. |
| `group_dims.py`, `overgroups.py` | Finite subgroups of O(3), their characters, dimensions of semi-invariant systems, containment. |
| `polyhedral_census.py` | Polyhedral semi-invariant systems and their conversion to bidegree (n,n). |
| `cells.py`, `n6_char0.py`, `molien.py` | Smoothness of the curves of Lemma 12; invariant dimensions. |

## Status

- Sections 1–4: two AI referees found no error. Section 5: one AI referee, five small gaps repaired. Section 6: no referee yet.
- Lean 4: not started; see `lean/ONBOARDING_PROMPT.md`. Depends on `github.com/carlok/curve-symmetry-lean`.
- Licence: code and everything outside `paper/` under MIT (`LICENSE`); the paper under CC BY 4.0 (`LICENSE-paper`).

## How to cite

Cite as: Carlo Perassi, *The largest Möbius symmetry group of a real curve of bidegree (n,n) on the ellipsoid*, version 0.1.0, 2026, https://github.com/carlok/moebius-symmetry-curves-lean (metadata in `CITATION.cff`).
