import MoebiusSymmetry.SharpStatements

/-!
# Frozen statements, milestone M2 (Theorem 4 of the note, `main`)

Frozen on 2026-12-11, before any proof. Rule 5 of `ONBOARDING_PROMPT.md`: a
frozen statement that turns out false is dropped and reported, never silently
edited.

What is cited, not formalized: the reduction of the note's proof to normal forms.
That is, Klein's classification of finite Möbius groups, the conjugation of an
element of order `N` to `z ↦ ζ z`, and the normality of `⟨z ↦ ζ z⟩` in `F`,
which together give that every element of `F` has one of the four forms
`z ↦ a z`, `a / z`, `a z̄`, `a / z̄`. Here this is the hypothesis `hforms`.

As in M1, the step "a map preserving the curve transforms `P` into a multiple
of itself" is a hypothesis (`hrot`, `hanti`), not a theorem.

* `theorem4_short` (Theorem 4(1), group-theoretic part): if the holomorphic part
  `H` has index at most `2` in the finite group `F` and is cyclic or dihedral with
  all element orders at most `N`, then `|F| ≤ 4N`.
* `theorem4_long` (Theorem 4(2)): for a finite set `F` of normal-form maps of the
  sphere, closed under composition, containing `z ↦ ζ z` with `ζ` primitive of
  order `N > n`, and whose rotations have order at most `N`: `N` is even,
  `N ≤ 2n - 2` and `|F| ≤ 2N ≤ 4n - 4`.
-/

namespace MoebiusSymmetry

set_option autoImplicit false

open MvPolynomial
open CurveSymmetry (BPoly rotate Sphere sphereDilationPerm sphereInversionPerm)

/-- `z ↦ a z` on the sphere. -/
noncomputable def rotMap (a : ℂˣ) : Equiv.Perm Sphere :=
  sphereDilationPerm a a.ne_zero

/-- `z ↦ a / z` on the sphere. -/
noncomputable def invMap (a : ℂˣ) : Equiv.Perm Sphere :=
  sphereInversionPerm a a.ne_zero

/-- `z ↦ a z̄` on the sphere. -/
noncomputable def conjRotMap (a : ℂˣ) : Equiv.Perm Sphere :=
  rotMap a * sphereConjPerm

/-- `z ↦ a / z̄` on the sphere. -/
noncomputable def conjInvMap (a : ℂˣ) : Equiv.Perm Sphere :=
  invMap a * sphereConjPerm

/-- The four normal forms `a z`, `a / z`, `a z̄`, `a / z̄` with `a ≠ 0`. -/
def IsNormalForm (f : Equiv.Perm Sphere) : Prop :=
  ∃ a : ℂˣ, f = rotMap a ∨ f = invMap a ∨ f = conjRotMap a ∨ f = conjInvMap a

/-- Theorem 4(1), group-theoretic part: `|H| ≤ 2N` and `|F| ≤ 2|H|`.
With `N ≤ n` this gives `|F| ≤ 4N ≤ 4n`. -/
theorem theorem4_short {F : Type*} [Group F] [Finite F] (H : Subgroup F)
    (hidx : H.index ≤ 2)
    (hH : IsCyclic H ∨ ∃ k : ℕ, Nonempty (H ≃* DihedralGroup k))
    {N : ℕ} (hN : ∀ h : H, orderOf h ≤ N) :
    Nat.card F ≤ 4 * N := by
  sorry

/-- Theorem 4(2). -/
theorem theorem4_long {n N : ℕ} {P : BPoly} (hP : Standing n P) (hNn : n < N)
    {ζ : ℂˣ} (hζ : IsPrimitiveRoot ζ N)
    (F : Set (Equiv.Perm Sphere)) (hfin : F.Finite)
    (hmul : ∀ f ∈ F, ∀ g ∈ F, f * g ∈ F)
    (hforms : ∀ f ∈ F, IsNormalForm f)
    (hζF : rotMap ζ ∈ F)
    (hmax : ∀ a : ℂˣ, rotMap a ∈ F → orderOf a ≤ N)
    (hrot : ∃ μ : ℂ, rotate (ζ : ℂ) P = C μ * P)
    (hanti : ∀ a : ℂˣ, conjRotMap a ∈ F → ∃ κ : ℂ, antiSwap (a : ℂ) P = C κ * P) :
    Even N ∧ N ≤ 2 * n - 2 ∧ F.ncard ≤ 2 * N ∧ 2 * N ≤ 4 * n - 4 := by
  sorry

end MoebiusSymmetry
