module

public import Mathlib.Algebra.MvPolynomial.Degrees
public import Mathlib.Algebra.MvPolynomial.Rename
public import Mathlib.Analysis.Complex.Basic
public import Mathlib.GroupTheory.SpecificGroups.Dihedral
public import Mathlib.Topology.Compactification.OnePoint.ProjectiveLine

@[expose] public section

/-!
# The sharp `4n` bound for Möbius symmetries of real curves of bidegree `(n, n)`

This file states one theorem, `MoebiusSymmetry.Main.sharp_four_n_bound`, and the eleven definitions
it needs. It imports Mathlib only. The proof is in `Solution.lean`.

## The result in words

Take an irreducible curve `C` of bidegree `(n, n)`, `n ≥ 2`, in `P¹ × P¹` over `ℂ`, real for the
structure `τ(x, y) = (ȳ, x̄)`. The fixed points of `τ` are the pairs `(z, z̄)`; they form a sphere,
the Riemann sphere `ℂ ∪ {∞}`. Möbius maps `z ↦ g(z)` and anti-Möbius maps `z ↦ g(z̄)` of the sphere
act on `P¹ × P¹` by `(x, y) ↦ (g x, ḡ y)` and `(x, y) ↦ (g y, ḡ x)`. Let `F` be a finite group of such
maps preserving `C`, and `H` its subgroup of Möbius maps.

* If `H` is cyclic or dihedral, then `|F| ≤ 4n`. In terms of the largest order `N` of an element of
  `H`: if `N ≤ n` then `|F| ≤ 4N`, and if `N > n` then `N` is even, `N ≤ 2n - 2` and `|F| ≤ 2N`.
* The bound is sharp in every degree: for every `n ≥ 2` there exist such a curve, with infinitely many
  real points, and such a group, with Möbius part dihedral of order `2n`, for which `|F| = 4n`.

## How to read the statement

* The curve is given by its affine equation `P ∈ ℂ[X, Y]`, with `X = X 0` and `Y = X 1`.
  `IsRealCurve n P` says that `P` is irreducible, has degree `n` in each variable, and is
  proportional to `P† = dagger P`, the equation of `τ(C)`.
* **Preserving the curve is a condition on the equation.** `IsSymmetry n P f` says that `f` is the
  (anti-)Möbius map of some matrix `g`, and that substituting the action of `g` in `P` and clearing
  denominators gives a nonzero multiple of `P`. For an irreducible curve this is the same as
  preserving the set of points of `C` in `P¹ × P¹`, by the Nullstellensatz. That equivalence is not
  formalized.
* `F` is a subgroup of the permutations of `OnePoint ℂ`, so `Nat.card F` counts maps, not matrices.
  `F` is assumed finite. It need not be the full symmetry group.
* `DihedralGroup k` has order `2k`. The hypothesis allows every `k`. For `k = 1` the group is cyclic
  of order 2, and `k = 0` is the infinite dihedral group, which a finite `F` excludes.
* Infinitely many real points are not assumed in the bound. The sharpness part provides them.
* **Sharpness is an existence statement.** It does not say which curve attains the bound. Theorem 8 of
  the note names one, `XⁿYⁿ - 2(Xⁿ + Yⁿ) + 1 = 0`; that this family attains the bound is a separate
  result of the library, used in the proof, and cannot be read off this theorem.
* Polyhedral `H` (tetrahedral, octahedral, icosahedral) is outside this theorem.

The result is Theorem 4 and the existential consequence of Theorem 8 of the draft note
`paper/moebius_symmetry_bound.tex` in this repository. The note and this formalization were prepared
with AI assistance, and the note is not refereed.
-/

namespace MoebiusSymmetry.Main

set_option autoImplicit false

open MvPolynomial Matrix

/-- The Möbius map `z ↦ (a z + b) / (c z + d)` of the matrix `g = !![a, b; c, d]`, as a permutation
of the Riemann sphere. -/
noncomputable def mobius (g : GL (Fin 2) ℂ) : Equiv.Perm (OnePoint ℂ) :=
  MulAction.toPermHom (GL (Fin 2) ℂ) (OnePoint ℂ) g

/-- Complex conjugation `z ↦ z̄` on the Riemann sphere, fixing `∞`. -/
noncomputable def conj : Equiv.Perm (OnePoint ℂ) :=
  Function.Involutive.toPerm (OnePoint.map (star : ℂ → ℂ))
    (fun p => by cases p using OnePoint.rec <;> simp)

/-- The anti-Möbius map `z ↦ (a z̄ + b) / (c z̄ + d)` of the matrix `g = !![a, b; c, d]`. -/
noncomputable def antiMobius (g : GL (Fin 2) ℂ) : Equiv.Perm (OnePoint ℂ) :=
  mobius g * conj

/-- `P((a U + b) / (c U + d), (ā V + b̄) / (c̄ V + d̄)) · (c U + d)ⁿ (c̄ V + d̄)ⁿ`, with denominators
cleared, for `P` of bidegree at most `(n, n)` and `g = !![a, b; c, d]`. -/
noncomputable def substitute (n : ℕ) (g : GL (Fin 2) ℂ) (U V P : MvPolynomial (Fin 2) ℂ) :
    MvPolynomial (Fin 2) ℂ :=
  ∑ s ∈ P.support, C (P.coeff s) *
    ((C (g 0 0) * U + C (g 0 1)) ^ s 0 * (C (g 1 0) * U + C (g 1 1)) ^ (n - s 0)) *
    ((C (star (g 0 0)) * V + C (star (g 0 1))) ^ s 1 *
      (C (star (g 1 0)) * V + C (star (g 1 1))) ^ (n - s 1))

/-- The equation of the preimage of the curve `P = 0` under the action `(x, y) ↦ (g x, ḡ y)` of
the Möbius map of `g` on `P¹ × P¹`. -/
noncomputable def pullback (n : ℕ) (g : GL (Fin 2) ℂ) (P : MvPolynomial (Fin 2) ℂ) :
    MvPolynomial (Fin 2) ℂ :=
  substitute n g (X 0) (X 1) P

/-- The equation of the preimage of the curve `P = 0` under the action `(x, y) ↦ (g y, ḡ x)` of
the anti-Möbius map `z ↦ g(z̄)` on `P¹ × P¹`. -/
noncomputable def antiPullback (n : ℕ) (g : GL (Fin 2) ℂ) (P : MvPolynomial (Fin 2) ℂ) :
    MvPolynomial (Fin 2) ℂ :=
  substitute n g (X 1) (X 0) P

/-- `P† = ∑ conj(p_ij) X^j Y^i`, the equation of the image of the curve under `τ`. -/
noncomputable def dagger (P : MvPolynomial (Fin 2) ℂ) : MvPolynomial (Fin 2) ℂ :=
  rename (Equiv.swap (0 : Fin 2) 1) (map (starRingEnd ℂ) P)

/-- `P` is the affine equation of an irreducible curve of bidegree `(n, n)`, `n ≥ 2`, that is real
for `τ`. -/
structure IsRealCurve (n : ℕ) (P : MvPolynomial (Fin 2) ℂ) : Prop where
  two_le : 2 ≤ n
  degreeOf_X : P.degreeOf 0 = n
  degreeOf_Y : P.degreeOf 1 = n
  irreducible : Irreducible P
  real : ∃ lam : ℂ, lam ≠ 0 ∧ dagger P = C lam * P

/-- The real points of the curve in the finite chart: the `z` with `P(z, z̄) = 0`. -/
def realPoints (P : MvPolynomial (Fin 2) ℂ) : Set ℂ :=
  {z | eval ![z, star z] P = 0}

/-- `f ∈ G_C`: `f` is a Möbius or anti-Möbius map whose action on `P¹ × P¹` preserves the curve
`P = 0` of bidegree `(n, n)`, that is, sends its equation to a nonzero multiple of itself. -/
def IsSymmetry (n : ℕ) (P : MvPolynomial (Fin 2) ℂ) (f : Equiv.Perm (OnePoint ℂ)) : Prop :=
  (∃ g : GL (Fin 2) ℂ, f = mobius g ∧ ∃ μ : ℂ, μ ≠ 0 ∧ pullback n g P = C μ * P) ∨
  (∃ g : GL (Fin 2) ℂ, f = antiMobius g ∧ ∃ μ : ℂ, μ ≠ 0 ∧ antiPullback n g P = C μ * P)

/-- The holomorphic part `H = F ∩ Möb` of a group of permutations of the sphere. -/
noncomputable def holomorphicPart (F : Subgroup (Equiv.Perm (OnePoint ℂ))) :
    Subgroup (Equiv.Perm (OnePoint ℂ)) :=
  F ⊓ (MulAction.toPermHom (GL (Fin 2) ℂ) (OnePoint ℂ)).range

/-- **The sharp `4n` bound.**

*Bound.* Let `P` be the equation of an irreducible curve of bidegree `(n, n)`, `n ≥ 2`, real for
`τ`, and let `F` be a finite group of Möbius and anti-Möbius maps preserving it, whose holomorphic
part `H` is cyclic or dihedral. Then `|F| ≤ 4n`. More precisely, if `N` is the largest order of an
element of `H`, then `|F| ≤ 4N` when `N ≤ n`, and when `N > n` the number `N` is even,
`N ≤ 2n - 2` and `|F| ≤ 2N`.

*Sharpness.* For every `n ≥ 2` there are such a curve, with infinitely many real points, and such a
group, with holomorphic part dihedral of order `2n`, for which `|F| = 4n`. -/
theorem sharp_four_n_bound :
    (∀ (n : ℕ) (P : MvPolynomial (Fin 2) ℂ), IsRealCurve n P →
      ∀ F : Subgroup (Equiv.Perm (OnePoint ℂ)), Finite F → (∀ f ∈ F, IsSymmetry n P f) →
        (IsCyclic (holomorphicPart F) ∨
          ∃ k : ℕ, Nonempty (holomorphicPart F ≃* DihedralGroup k)) →
        Nat.card F ≤ 4 * n ∧
        ∀ N : ℕ, IsGreatest {m | ∃ h ∈ holomorphicPart F, orderOf h = m} N →
          (N ≤ n → Nat.card F ≤ 4 * N) ∧
          (n < N → Even N ∧ N + 2 ≤ 2 * n ∧ Nat.card F ≤ 2 * N)) ∧
    (∀ n : ℕ, 2 ≤ n →
      ∃ P : MvPolynomial (Fin 2) ℂ, IsRealCurve n P ∧ (realPoints P).Infinite ∧
        ∃ F : Subgroup (Equiv.Perm (OnePoint ℂ)), Finite F ∧ (∀ f ∈ F, IsSymmetry n P f) ∧
          Nonempty (holomorphicPart F ≃* DihedralGroup n) ∧ Nat.card F = 4 * n) := by
  sorry

end MoebiusSymmetry.Main
