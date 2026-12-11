import MoebiusSymmetry.TableStatements
import Mathlib.Data.Finset.Insert
import Mathlib.Algebra.Ring.Parity

/-!
# Frozen statements, Theorem 21 (polyhedral groups), the degree arithmetic

Frozen on 2026-12-11, before any proof. Rule 5 of `ONBOARDING_PROMPT.md`: a
frozen statement that turns out false is dropped and reported, never silently
edited.

The necessity argument of Theorem 21 works with the invariant monomials
`a₃^α b₄^β D₆^ε` (`T`) and `I₆^a I₁₀^b I₁₅^e` (`I`), using facts 1 to 3 of Section 5
(invariant theory, cited, not formalized). What is formalized here is the
arithmetic that turns those facts into the degree lists of the table:

* `thm21_deg34`: the degrees `3α + 4β` are all `n` except `1, 2, 5`.
* `thm21_I_list`: `n ≥ 15` with `n ∈ S` (`n` even) or `n ∈ 15 + S` (`n` odd) is
  exactly the list of type `I`.
* `thm21_Ih_list`: `n ∈ S`, `n ≥ 6`, is exactly `{6, 10, 12}` and the even `n ≥ 16`.
-/

namespace MoebiusSymmetry

set_option autoImplicit false

/-- The degrees `3α + 4β` of the monomials `a₃^α b₄^β` are all integers except `1, 2, 5`. -/
theorem thm21_deg34 (n : ℕ) : (∃ α β : ℕ, n = 3 * α + 4 * β) ↔ n ≠ 1 ∧ n ≠ 2 ∧ n ≠ 5 := by
  sorry

/-- Type `I`: the exact degree is in `S` if even and in `15 + S` if odd, with `n ≥ 15`;
this is `n ∈ {15, 16, 18, 20, 21, 22, 24, 25, 26, 27, 28}` or `n ≥ 30`. -/
theorem thm21_I_list (n : ℕ) :
    (15 ≤ n ∧ ((Even n ∧ InS n) ∨ (Odd n ∧ InS (n - 15)))) ↔
      (n ∈ ({15, 16, 18, 20, 21, 22, 24, 25, 26, 27, 28} : Finset ℕ) ∨ 30 ≤ n) := by
  sorry

/-- Type `I_h`: `n ∈ S`, `n ≥ 6`, that is `n ∈ {6, 10, 12}` or `n` even and `n ≥ 16`. -/
theorem thm21_Ih_list (n : ℕ) :
    (6 ≤ n ∧ InS n) ↔ (n = 6 ∨ n = 10 ∨ n = 12 ∨ (Even n ∧ 16 ≤ n)) := by
  sorry

end MoebiusSymmetry
