import RotationSupport
import GeometricRotation

/-!
# Frozen statements, milestone M1 (Lemmas 1 to 3 of the note)

Frozen on 2026-12-11. Every `sorry` below is a statement awaiting proof, not a
proof. Rule 5 of `ONBOARDING_PROMPT.md`: a frozen statement that turns out false
is dropped and reported, never silently edited.

Polynomial model, shared with `curve-symmetry-lean`:
`BPoly = MvPolynomial (Fin 2) ℂ`, with `X 0` the affine coordinate `X` on the
first factor of `P¹ × P¹` and `X 1` the coordinate `Y` on the second.
The bidegree is `(degreeOf 0 P, degreeOf 1 P)`.
`exponent a b` is the exponent of the monomial `X ^ a * Y ^ b`.
`rotate ζ P` is `P(ζ X, ζ⁻¹ Y)` (action of `z ↦ ζ z`).
`conjugateSwap P` is `P† = ∑ conj(p_ij) X^j Y^i`.

The geometric step "the map preserves `C`, hence the transformed polynomial is
`μ P`" is a hypothesis here, as in the M1 description of the onboarding prompt.
-/

namespace MoebiusSymmetry

set_option autoImplicit false

open MvPolynomial
open CurveSymmetry (BPoly rotate exponent conjugateSwap)

/-- Standing hypotheses of Section 1 of the note, in the algebraic form M1 uses:
`P` has bidegree `(n, n)` with `n ≥ 2`, is irreducible, and has symmetric support. -/
structure Standing (n : ℕ) (P : BPoly) : Prop where
  two_le : 2 ≤ n
  degreeOf_X : P.degreeOf 0 = n
  degreeOf_Y : P.degreeOf 1 = n
  irreducible : Irreducible P
  support_symm : ∀ a b : ℕ, P.coeff (exponent a b) ≠ 0 → P.coeff (exponent b a) ≠ 0

/-- `P(a Y, ā X)`: the action of the anti-Möbius map `z ↦ a z̄` on `P¹ × P¹`. -/
noncomputable def antiSwap (a : ℂ) : BPoly →+* BPoly :=
  eval₂Hom C (fun i => if i = 0 then C a * X 1 else C (star a) * X 0)

/-- `A(XY)` for a one-variable polynomial `A`. -/
noncomputable def ofXY (A : Polynomial ℂ) : BPoly :=
  Polynomial.aeval ((X 0 : BPoly) * X 1) A

/-- Section 1: `P† = λ P` forces symmetric support. -/
theorem support_symm_of_dagger {P : BPoly} {lam : ℂ}
    (hdag : conjugateSwap P = C lam * P) (a b : ℕ)
    (hab : P.coeff (exponent a b) ≠ 0) : P.coeff (exponent b a) ≠ 0 := by
  sorry

/-- Lemma 1 (`supp`). If `P(ζX, ζ⁻¹Y) = μ P` with `ζ` a primitive `N`-th root of
unity, then `i - j ≡ c (mod N)` on the support of `P`, and `2c ≡ 0 (mod N)`. -/
theorem lemma1_supp {n N : ℕ} {P : BPoly} (hP : Standing n P) (hN : 0 < N)
    {ζ μ : ℂ} (hζ : IsPrimitiveRoot ζ N) (hrot : rotate ζ P = C μ * P) :
    ∃ c : ZMod N, (∀ s ∈ P.support, ((s 0 : ZMod N) - (s 1 : ZMod N)) = c) ∧
      2 * c = 0 := by
  sorry

/-- Lemma 2 (`long`). If moreover `N > n`, then `N` is even, `N ≤ 2n - 2`, and with
`m = N / 2`, `P = X^m A(XY) + Y^m B(XY)` with `deg A, deg B ≤ n - m`. -/
theorem lemma2_long {n N : ℕ} {P : BPoly} (hP : Standing n P)
    {ζ μ : ℂ} (hζ : IsPrimitiveRoot ζ N) (hrot : rotate ζ P = C μ * P)
    (hNn : n < N) :
    Even N ∧ N ≤ 2 * n - 2 ∧
      ∃ A B : Polynomial ℂ, A.natDegree ≤ n - N / 2 ∧ B.natDegree ≤ n - N / 2 ∧
        P = X 0 ^ (N / 2) * ofXY A + X 1 ^ (N / 2) * ofXY B := by
  sorry

/-- Lemma 3 (`norefl`). In the situation of Lemma 2, `P(aY, āX) = κ P` is
impossible when `|a| = 1`: the map `z ↦ a z̄` does not preserve the curve. -/
theorem lemma3_norefl {n N : ℕ} {P : BPoly} (hP : Standing n P)
    {ζ μ : ℂ} (hζ : IsPrimitiveRoot ζ N) (hrot : rotate ζ P = C μ * P)
    (hNn : n < N) {a : ℂ} (ha : ‖a‖ = 1) (κ : ℂ) :
    antiSwap a P ≠ C κ * P := by
  sorry

end MoebiusSymmetry
