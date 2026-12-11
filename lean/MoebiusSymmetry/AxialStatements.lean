import MoebiusSymmetry.SmallStatements

/-!
# Frozen statements, milestone M6, first part (Section 6 of the note, necessity)

Frozen on 2026-12-11, before any proof. Rule 5 of `ONBOARDING_PROMPT.md`: a
frozen statement that turns out false is dropped and reported, never silently
edited.

Coefficient model, as in M1: `P` is real-normalized (`P† = P`, hypothesis
`hdag`), `rotate ω P` is the action of `r_θ : z ↦ ω z` and `antiSwap ω P` that of
`v_θ : z ↦ ω z̄` (`|ω| = 1`), and `invAct κ n P = XⁿYⁿ P(κ/X, κ̄/Y)` that of
`z ↦ κ / z`. "`g` preserves `C`" is, as in M1, "`g` sends `P` to a multiple of
`P`"; "`g ∉ G_C`" is "`g` sends `P` to no multiple of `P`".

Assumed (not formalized): Lemma 14 (1) and (2) of the note, which need the
dictionary between `P` and functions on the sphere. Lemma 14 (1) (a reflection in
`G` has character `1`) enters as hypotheses of the form `antiSwap ω P = P`.

* `lemma14_3`: a character with values `±1` is trivial on squares
  (`h_{π/N}² = r_{2π/N}` gives `χ(r) = 1`).
* `lemma14_4`: two reflections `v_θ`, `v_{θ+2π/N}` with character `1` force
  `c = 0`, that is `N ∣ i - j` on the support.
* `lemma15_phase`: a common phase of the off-diagonal coefficients gives a
  reflection fixing `P`.
* `lemma16_swap`: in the band `m = n - 1` there is a map `z ↦ κ/z` preserving `C`.
* Theorem 17, necessity: `thm17_CN` (type `C_N`), `thm17_DN` (type `D_N`), and
  `thm17_reflections` (the bound `N ≤ n` for `C_Nv`, `D_Nd`, `D_Nh`).
-/

namespace MoebiusSymmetry

set_option autoImplicit false

open MvPolynomial
open CurveSymmetry (BPoly rotate exponent conjugateSwap)

/-- `XⁿYⁿ P(κ/X, κ̄/Y)` for `P` of bidegree at most `(n, n)`: the action of
`z ↦ κ / z` on coefficients, `p_ij ↦ κ^{n-i} κ̄^{n-j} p_{n-i,n-j}`. -/
noncomputable def invAct (κ : ℂ) (n : ℕ) (P : BPoly) : BPoly :=
  ∑ s ∈ P.support, monomial (exponent (n - s 0) (n - s 1)) (κ ^ s 0 * star κ ^ s 1 * P.coeff s)

/-- Lemma 14 (3), character part: `χ(h²) = χ(h)² = 1`. -/
theorem lemma14_3 {G : Type*} [Group G] (χ : G →* ℤˣ) (h : G) : χ (h ^ 2) = 1 := by
  sorry

/-- Lemma 14 (4), coefficient form: if `v_θ` and `r ∘ v_θ = v_{θ+2π/N}` both fix
`P`, then `c = 0`. -/
theorem lemma14_4 {P : BPoly} {N : ℕ} (hN : 0 < N) {ζ ω : ℂ} (hζ : IsPrimitiveRoot ζ N)
    (hω : ‖ω‖ = 1) (hv : antiSwap ω P = P) (hv' : antiSwap (ζ * ω) P = P) :
    ∀ s ∈ P.support, (N : ℤ) ∣ (s 0 : ℤ) - s 1 := by
  sorry

/-- Lemma 15 (`phase`): if `p_ij ū^i u^j` is real for every off-diagonal coefficient
(`u = e^{iφ}`), then `v_{-2φ} : z ↦ ū² z̄` fixes `P`. -/
theorem lemma15_phase {P : BPoly} (hdag : conjugateSwap P = P) {u : ℂ} (hu : ‖u‖ = 1)
    (hreal : ∀ i j : ℕ, i ≠ j → (P.coeff (exponent i j) * (star u ^ i * u ^ j)).im = 0) :
    antiSwap (star u ^ 2) P = P := by
  sorry

/-- Lemma 16 (`swap`): if `r_{2π/N}` preserves `C` with `c = m = n - 1`, then some
`z ↦ κ / z` preserves `C`. -/
theorem lemma16_swap {n N : ℕ} {P : BPoly} (hP : Standing n P) (hdag : conjugateSwap P = P)
    {ζ μ : ℂ} (hζ : IsPrimitiveRoot ζ N) (hrot : rotate ζ P = C μ * P) (hNn : n < N)
    (hm : N / 2 = n - 1) :
    ∃ κ : ℂ, κ ≠ 0 ∧ ∃ lam : ℂ, lam ≠ 0 ∧ invAct κ n P = C lam * P := by
  sorry

/-- Theorem 17, necessity, type `C_N` (`N ≥ 3`): if `G_C` contains `r_{2π/N}` but no
reflection `z ↦ ω z̄` and no map `z ↦ κ / z`, then `N ≤ n - 1`, or `N` is even and
`N ≤ 2n - 4`. -/
theorem thm17_CN {n N : ℕ} {P : BPoly} (hP : Standing n P) (hdag : conjugateSwap P = P)
    (hN : 3 ≤ N) {ζ μ : ℂ} (hζ : IsPrimitiveRoot ζ N) (hrot : rotate ζ P = C μ * P)
    (hnoRefl : ∀ ω : ℂ, ‖ω‖ = 1 → ∀ lam : ℂ, antiSwap ω P ≠ C lam * P)
    (hnoInv : ∀ κ : ℂ, κ ≠ 0 → ∀ lam : ℂ, invAct κ n P ≠ C lam * P) :
    N ≤ n - 1 ∨ (Even N ∧ N ≤ 2 * n - 4) := by
  sorry

/-- Theorem 17, necessity, type `D_N` (`N ≥ 3`): if `G_C` contains `r_{2π/N}` but no
reflection `z ↦ ω z̄`, then `N ≤ n - 1`, or `N` is even and `N ≤ 2n - 2`.
(The half-turn `u₀ ∈ D_N` is not needed for this half.) -/
theorem thm17_DN {n N : ℕ} {P : BPoly} (hP : Standing n P) (hdag : conjugateSwap P = P)
    (hN : 3 ≤ N) {ζ μ : ℂ} (hζ : IsPrimitiveRoot ζ N) (hrot : rotate ζ P = C μ * P)
    (hnoRefl : ∀ ω : ℂ, ‖ω‖ = 1 → ∀ lam : ℂ, antiSwap ω P ≠ C lam * P) :
    N ≤ n - 1 ∨ (Even N ∧ N ≤ 2 * n - 2) := by
  sorry

/-- Theorem 17, necessity, types `C_Nv`, `D_Nd`, `D_Nh`: these contain reflections
`v_θ` and `v_{θ+2π/N}`, which have character `1` by Lemma 14 (1) (assumed); then
`N ≤ n`. -/
theorem thm17_reflections {n N : ℕ} {P : BPoly} (hP : Standing n P) (hN : 0 < N)
    {ζ ω : ℂ} (hζ : IsPrimitiveRoot ζ N) (hω : ‖ω‖ = 1)
    (hv : antiSwap ω P = P) (hv' : antiSwap (ζ * ω) P = P) :
    N ≤ n := by
  sorry

end MoebiusSymmetry
