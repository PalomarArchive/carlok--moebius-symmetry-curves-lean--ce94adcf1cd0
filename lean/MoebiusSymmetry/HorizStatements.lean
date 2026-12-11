import MoebiusSymmetry.AxialStatements

/-!
# Frozen statements, milestone M6, second part (Theorem 17 for `C_Nh`, `S_2N`,
`D_Nh`; Theorem 20 for `S_4`, `D_2h`; necessity)

Frozen on 2026-12-11, before any proof. Rule 5 of `ONBOARDING_PROMPT.md`: a
frozen statement that turns out false is dropped and reported, never silently
edited.

Coefficient model as in the first part (`AxialStatements.lean`). New here is
`hAct ω n P`, the action of `h_θ : z ↦ ω / z̄` (`ω = e^{iθ}`): its coefficient at
`(i, j)` is `ω^i ω̄^j p_{n-j, n-i}`, which is `ω^{i-j} p_{n-j, n-i}` for `|ω| = 1`.
So `h_0` (`ω = 1`) is the reflection in the equator and `h_π = -1` (`ω = -1`).

Hypotheses taken from the note without proof:

* Lemma 14 (1) for `h_0`: `hAct 1 n P = P` (a reflection in `G` has character `1`),
  and, as in the first part, `antiSwap ω P = P` for the vertical reflections.
* Lemma 14 (2): `hminus`, if `-1` sends `P` to `ε P` then `ε = (-1)^n`. It needs
  the dictionary between `P` and functions on the sphere.
* For `S_2N`: the character value `ε` of `h_{π/N}` is `±1` (Section 5).
* "`G` is the full group": no reflection `z ↦ ω z̄` sends `P` to a multiple of `P`
  (`hnoRefl`), for `C_Nh` and `S_2N`.
-/

namespace MoebiusSymmetry

set_option autoImplicit false

open MvPolynomial
open CurveSymmetry (BPoly rotate exponent conjugateSwap)

/-- `XⁿYⁿ P̄(ω/Y, ω/X)`-type action of `h : z ↦ ω / z̄` on coefficients, for `P` of
bidegree at most `(n, n)`: `p_kl` moves to `(n - l, n - k)` with factor
`ω^{n-l} ω̄^{n-k}`. -/
noncomputable def hAct (ω : ℂ) (n : ℕ) (P : BPoly) : BPoly :=
  ∑ s ∈ P.support, monomial (exponent (n - s 1) (n - s 0))
    (ω ^ (n - s 1) * star ω ^ (n - s 0) * P.coeff s)

/-- Theorem 17, necessity, type `C_Nh = ⟨r, h_0⟩`, `N ≥ 3`: `N ≤ n - 2` with `N` odd
or `n` even (`c = 0`), or `N = 2m` with `m ≤ n - 2` and `m ≡ n (mod 2)` (`c = m`). -/
theorem thm17_CNh {n N : ℕ} {P : BPoly} (hP : Standing n P) (hdag : conjugateSwap P = P)
    (hN : 3 ≤ N) {ζ μ : ℂ} (hζ : IsPrimitiveRoot ζ N) (hrot : rotate ζ P = C μ * P)
    (hh : hAct 1 n P = P)
    (hminus : ∀ ε : ℂ, hAct (-1) n P = C ε * P → ε = (-1) ^ n)
    (hnoRefl : ∀ ω : ℂ, ‖ω‖ = 1 → ∀ lam : ℂ, antiSwap ω P ≠ C lam * P) :
    (N ≤ n - 2 ∧ (Odd N ∨ Even n)) ∨ (∃ m : ℕ, N = 2 * m ∧ m ≤ n - 2 ∧ m % 2 = n % 2) := by
  sorry

/-- Theorem 17, necessity, type `S_2N = ⟨h_{π/N}⟩`, stated for `N ≥ 2` (so it also
covers `S_4`, `N = 2`): `N ≤ n - 2`. Here `η = e^{iπ/N}`. -/
theorem thm17_S2N {n N : ℕ} {P : BPoly} (hP : Standing n P) (hdag : conjugateSwap P = P)
    (hN : 2 ≤ N) {η ε : ℂ} (hη : IsPrimitiveRoot η (2 * N)) (hε : ε = 1 ∨ ε = -1)
    (hS : hAct η n P = C ε * P)
    (hnoRefl : ∀ ω : ℂ, ‖ω‖ = 1 → ∀ lam : ℂ, antiSwap ω P ≠ C lam * P) :
    N ≤ n - 2 := by
  sorry

/-- Theorem 17, necessity, type `D_Nh`, the parity condition: if `N` is even, then
`-1 = r^{N/2} h_0 ∈ G` has character `1`, so `n` is even. Stated for `N ≥ 1`, so it
also covers `D_2h` (`N = 2`). -/
theorem thm17_DNh_parity {n N : ℕ} {P : BPoly} (hP : Standing n P) (hN : 0 < N)
    {ζ ω : ℂ} (hζ : IsPrimitiveRoot ζ N) (hω : ‖ω‖ = 1)
    (hv : antiSwap ω P = P) (hv' : antiSwap (ζ * ω) P = P) (hh : hAct 1 n P = P)
    (hminus : ∀ ε : ℂ, hAct (-1) n P = C ε * P → ε = (-1) ^ n) (hev : Even N) :
    Even n := by
  sorry

/-- Theorem 20, necessity, `S_4` (`= S_2N` with `N = 2`): `n ≥ 4`. -/
theorem thm20_S4 {n : ℕ} {P : BPoly} (hP : Standing n P) (hdag : conjugateSwap P = P)
    {η ε : ℂ} (hη : IsPrimitiveRoot η 4) (hε : ε = 1 ∨ ε = -1)
    (hS : hAct η n P = C ε * P)
    (hnoRefl : ∀ ω : ℂ, ‖ω‖ = 1 → ∀ lam : ℂ, antiSwap ω P ≠ C lam * P) :
    4 ≤ n := by
  sorry

/-- Theorem 20, necessity, `D_2h`: three reflections `v_θ`, `v_{θ+π}`, `h_0` with
character `1`, and `-1` their product, force `n` even. -/
theorem thm20_D2h {n : ℕ} {P : BPoly} (hP : Standing n P) {ω : ℂ} (hω : ‖ω‖ = 1)
    (hv : antiSwap ω P = P) (hv' : antiSwap (-ω) P = P) (hh : hAct 1 n P = P)
    (hminus : ∀ ε : ℂ, hAct (-1) n P = C ε * P → ε = (-1) ^ n) :
    Even n := by
  sorry

end MoebiusSymmetry
