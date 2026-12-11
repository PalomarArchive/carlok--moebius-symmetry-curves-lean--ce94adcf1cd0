# Log

## 2026-12-11: session 1 (inventory, no proofs)

- Cloned and built `carlok/curve-symmetry-lean` at `18d3984fd32e7482b98bc0ac42753e8508d236dd` in Podman (`lean/Containerfile`). The build finished with 3825 jobs and no errors. Toolchain `v4.35.0`, Mathlib `56a00585…`.
- Listed the reusable declarations and checked the Mathlib APIs; results are in `PLAN.md`.
- Froze the M1 statements in `MoebiusSymmetry/Statements.lean`. They elaborate against the pinned dependency (`lake build` passes, with 4 `sorry` warnings).
- I found no frozen statement that looks false.
- Proofs: none. Axioms: not applicable yet.
- Mathlib has no general Vahlen–Capelli theorem. The plan uses Eisenstein for M3 instead, pending Carlo's approval.

## 2026-12-11: session 2 (M1 proofs)

- Carlo approved the frozen M1 statements and the Eisenstein route for M3.
- Proved all four M1 statements; the frozen signatures are byte-identical to commit 5ae5593. Helper lemmas are in `MoebiusSymmetry/M1Aux.lean`.
  - `support_symm_of_dagger`, `lemma1_supp`, `lemma2_long`, `lemma3_norefl`.
- `#print axioms` for all four: `[propext, Classical.choice, Quot.sound]`.
- Build: `lake build` passes in Podman from a clean `.lake/build`, with no warnings in our files and no `sorry`.
- Proof routes, compared with the note (statements unchanged):
  - Lemma 2: same argument. The case `c ≡ 0` uses `irreducible_radial_form` from the dependency and a total-degree count. The case `m = n` shows `A`, `B` constant, so `P` is a sum of pure powers.
  - Lemma 3: after `B = κA`, `P = A(XY)(X^m + κY^m)`. If `A(XY)` is a unit, `P` is a sum of pure powers of degree `m ≥ 2` (`m ≥ 2` because `N` is even and `N > n ≥ 2`). The note instead argues that `A` constant forces `m = n`. Both are valid; this one avoids the bidegree computation.
- Nothing failed. No statement of the note was found false.
