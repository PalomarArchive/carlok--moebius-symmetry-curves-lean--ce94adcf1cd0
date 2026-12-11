import MoebiusSymmetry.CountStatements
import Mathlib.GroupTheory.SpecificGroups.Alternating

/-!
# Frozen statements, milestone M4 (Corollary 6 of the note, `small`)

Frozen on 2026-12-11, before any proof. Rule 5 of `ONBOARDING_PROMPT.md`: a
frozen statement that turns out false is dropped and reported, never silently
edited.

Corollary 6: a finite subgroup of `G_C` contains no element of odd order `N > n`;
for `n = 2` the holomorphic part is never `A₄`, `S₄`, `A₅` and `|F| ≤ 8`; for
`n = 3, 4` it is never `A₅` and `|F| ≤ 48`.

What is cited, not formalized (as in M2): Klein's classification of finite Möbius
groups (hypothesis `hklein`), the conjugation of a holomorphic element of order `N`
to `z ↦ ζ z` (which turns `cor6_no_odd_rotation` into a statement about group
elements), and the geometric form of Theorem 4 (hypothesis `hthm4`, whose
algebraic core is `theorem4_long` and `theorem4_short`).

* `cor6_no_odd_rotation`: a rotation `z ↦ ζ z` of odd order `N` preserving the
  curve has `N ≤ n`.
* `cor6_odd_order_holomorphic`: an element of odd order lies in the kernel of any
  parity character `G →* ℤˣ`, so it is holomorphic.
* `cor6_no_polyhedral`: if every element of odd order of `H` has order at most
  `n`, then `H` is not `A₄` or `S₄` when `n ≤ 2`, and not `A₅` when `n ≤ 4`.
* `cor6_bound`: the resulting order bounds `8` (`n = 2`) and `48` (`n ≤ 4`).
-/

namespace MoebiusSymmetry

set_option autoImplicit false

open MvPolynomial
open CurveSymmetry (BPoly rotate)

/-- Corollary 6, first claim, algebraic form: no rotation of odd order `N > n`. -/
theorem cor6_no_odd_rotation {n N : ℕ} {P : BPoly} (hP : Standing n P)
    {ζ μ : ℂ} (hζ : IsPrimitiveRoot ζ N) (hrot : rotate ζ P = C μ * P)
    (hodd : Odd N) : N ≤ n := by
  sorry

/-- Corollary 6: an element of odd order is holomorphic (it lies in the kernel of
the parity character). -/
theorem cor6_odd_order_holomorphic {G : Type*} [Group G] (φ : G →* ℤˣ) {g : G}
    (hg : Odd (orderOf g)) : φ g = 1 := by
  sorry

/-- Corollary 6: exclusion of the polyhedral holomorphic parts. -/
theorem cor6_no_polyhedral {H : Type*} [Group H] {n : ℕ}
    (hodd : ∀ h : H, Odd (orderOf h) → orderOf h ≤ n) :
    (n ≤ 2 → IsEmpty (H ≃* alternatingGroup (Fin 4)) ∧ IsEmpty (H ≃* Equiv.Perm (Fin 4))) ∧
      (n ≤ 4 → IsEmpty (H ≃* alternatingGroup (Fin 5))) := by
  sorry

/-- Corollary 6: `|F| ≤ 8` for `n = 2` and `|F| ≤ 48` for `n ≤ 4`. -/
theorem cor6_bound {F : Type*} [Group F] [Finite F] (H : Subgroup F) (hidx : H.index ≤ 2)
    {n : ℕ}
    (hklein : IsCyclic H ∨ (∃ k : ℕ, Nonempty (H ≃* DihedralGroup k)) ∨
      Nonempty (H ≃* alternatingGroup (Fin 4)) ∨ Nonempty (H ≃* Equiv.Perm (Fin 4)) ∨
      Nonempty (H ≃* alternatingGroup (Fin 5)))
    (hthm4 : (IsCyclic H ∨ ∃ k : ℕ, Nonempty (H ≃* DihedralGroup k)) → Nat.card F ≤ 4 * n)
    (hodd : ∀ h : H, Odd (orderOf h) → orderOf h ≤ n) :
    (n = 2 → Nat.card F ≤ 8) ∧ (n ≤ 4 → Nat.card F ≤ 48) := by
  sorry

end MoebiusSymmetry
