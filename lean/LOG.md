# Log

## 2026-12-11: session 1 (inventory, no proofs)

- Cloned and built `carlok/curve-symmetry-lean` at `18d3984fd32e7482b98bc0ac42753e8508d236dd` in Podman (`lean/Containerfile`). The build finished with 3825 jobs and no errors. Toolchain `v4.35.0`, Mathlib `56a00585…`.
- Listed the reusable declarations and checked the Mathlib APIs; results are in `PLAN.md`.
- Froze the M1 statements in `MoebiusSymmetry/Statements.lean`. They elaborate against the pinned dependency (`lake build` passes, with 4 `sorry` warnings).
- I found no frozen statement that looks false.
- Proofs: none. Axioms: not applicable yet.
- Mathlib has no general Vahlen–Capelli theorem. The plan uses Eisenstein for M3 instead, pending Carlo's approval.
