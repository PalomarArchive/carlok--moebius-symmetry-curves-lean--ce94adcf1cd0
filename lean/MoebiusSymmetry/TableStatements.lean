import Mathlib.Order.Lattice.Nat
import Mathlib.Algebra.Group.Nat.Even

/-!
# Frozen statements, milestone M5 (Section 5 of the note, Theorem 10)

Frozen on 2026-12-11, before any proof. Rule 5 of `ONBOARDING_PROMPT.md`: a
frozen statement that turns out false is dropped and reported, never silently
edited.

What is formalized is the proof of Theorem 10 given its inputs: from the facts
below, the table of `M(n)` follows. The inputs are hypotheses (fields of
`TableHyp`), each cited:

* `reduction`: Klein's classification of finite Möbius groups together with
  Theorem 4 (cyclic or dihedral holomorphic part gives order at most `4n`;
  otherwise the group is conjugate to one of the seven polyhedral groups). The
  bound itself is proved in M2 (`theorem4_long`, `theorem4_short`) for normal forms.
* `sharp`: Theorem 8, proved in M3 (`sharp_group_card`, `sharp_group_preserves`).
* `odd_order`: Corollary 6, proved in M4 (`cor6_no_odd_rotation`): an element of odd
  order `k` gives `k ≤ n`; the tetrahedral and octahedral types contain elements of
  order 3, the icosahedral ones elements of order 5.
* `obs1` to `obs4`: Lemma 11 (1)-(4), which uses the invariant theory of the
  polyhedral groups (Klein, Goursat, Molien). Not in Mathlib; cited.
* `exist_Td`, `exist_Oh`, `exist_Ih`: Lemma 12. Its proof uses Gröbner basis
  computations (the three explicit curves) and Bertini's theorem (Jouanolou,
  Th. 6.3) for the linear systems. Not in Mathlib; cited.

`Occ n k` reads "some curve as in Section 1, of bidegree `(n, n)`, has a finite
subgroup of `G_C` of order `k`", and `Poly n t` reads "some such curve has a
finite subgroup of `G_C` conjugate to the polyhedral group of type `t`".
`M(n)` is `maxOrder Occ n`, the supremum of the occurring orders.
-/

namespace MoebiusSymmetry

set_option autoImplicit false

/-- The seven finite subgroups of `O(3)` with polyhedral rotation part. -/
inductive PolyType
  | T | Th | Td | O | Oh | I | Ih
  deriving DecidableEq

namespace PolyType

/-- Group orders `12, 24, 24, 24, 48, 60, 120`. -/
def order : PolyType → ℕ
  | T => 12 | Th => 24 | Td => 24 | O => 24 | Oh => 48 | I => 60 | Ih => 120

/-- An odd element order present in the group: `3` (tetrahedral and octahedral types,
rotation part `A₄` or `S₄`) or `5` (icosahedral types, rotation part `A₅`). -/
def oddOrder : PolyType → ℕ
  | I => 5 | Ih => 5 | _ => 3

/-- The type contains a conjugate of the icosahedral rotation group `I`. -/
def hasI : PolyType → Bool
  | I => true | Ih => true | _ => false

end PolyType

/-- `S = {6a + 10b : a, b ≥ 0}`. -/
def InS (n : ℕ) : Prop := ∃ a b : ℕ, n = 6 * a + 10 * b

/-- `E = {6, 10, 12, 16, 18, 20, 22, 24, 26, 28}`. -/
def tableE : Finset ℕ := {6, 10, 12, 16, 18, 20, 22, 24, 26, 28}

/-- The cited inputs of the proof of Theorem 10. -/
structure TableHyp (Occ : ℕ → ℕ → Prop) (Poly : ℕ → PolyType → Prop) : Prop where
  /-- Klein's classification and Theorem 4. -/
  reduction : ∀ n k : ℕ, 2 ≤ n → Occ n k → k ≤ 4 * n ∨ ∃ t, Poly n t ∧ k = t.order
  /-- A polyhedral subgroup is a finite subgroup of its order. -/
  poly_occ : ∀ n t, Poly n t → Occ n t.order
  /-- Theorem 8. -/
  sharp : ∀ n : ℕ, 2 ≤ n → Occ n (4 * n)
  /-- Corollary 6 (an element of odd order `k` forces `k ≤ n`). -/
  odd_order : ∀ n t, Poly n t → t.oddOrder ≤ n
  /-- Lemma 11 (1): each of the seven types contains a conjugate of `T`, so `n ≠ 5`. -/
  obs1 : ∀ t, ¬ Poly 5 t
  /-- Lemma 11 (2). -/
  obs2 : ∀ n t, Poly n t → t.hasI = true → InS n ∨ (15 ≤ n ∧ InS (n - 15))
  /-- Lemma 11 (3). -/
  obs3 : ∀ n, Poly n .Ih → Even n ∧ InS n
  /-- Lemma 11 (4). -/
  obs4 : ∀ n, Poly n .Oh → Even n
  /-- Lemma 12, `n = 3`. -/
  exist_Td : Poly 3 .Td
  /-- Lemma 12, `O_h` for every even `n ≥ 4`. -/
  exist_Oh : ∀ n : ℕ, 4 ≤ n → Even n → Poly n .Oh
  /-- Lemma 12, `I_h` for every `n ∈ S`, `n ≥ 6`. -/
  exist_Ih : ∀ n : ℕ, 6 ≤ n → InS n → Poly n .Ih

/-- `M(n)`: the largest order of a finite subgroup of `G_C`, over all curves of
bidegree `(n, n)`. -/
noncomputable def maxOrder (Occ : ℕ → ℕ → Prop) (n : ℕ) : ℕ := sSup {k | Occ n k}

/-- Theorem 10: `M(2) = 8`, `M(3) = 24`, `M(4) = M(8) = 48`, `M(n) = 120` for
`n ∈ E`, and `M(n) = 4n` for every other `n ≥ 5`. -/
theorem thm10_table {Occ : ℕ → ℕ → Prop} {Poly : ℕ → PolyType → Prop}
    (hyp : TableHyp Occ Poly) :
    maxOrder Occ 2 = 8 ∧ maxOrder Occ 3 = 24 ∧ maxOrder Occ 4 = 48 ∧ maxOrder Occ 8 = 48 ∧
      (∀ n ∈ tableE, maxOrder Occ n = 120) ∧
      (∀ n : ℕ, 5 ≤ n → n ∉ tableE → n ≠ 8 → maxOrder Occ n = 4 * n) := by
  sorry

end MoebiusSymmetry
