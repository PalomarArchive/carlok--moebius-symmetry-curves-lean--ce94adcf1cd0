# Lean 4 formalization (in progress)

This folder holds the Lean 4 formalization of the note `paper/moebius_symmetry_bound.tex`. The note and this formalization are AI-assisted (Claude) and the note is not refereed.

## Status (2026-12-11)

- **Proved (M1, no `sorry`):** Lemmas 1–3 of the note and the symmetric-support remark of Section 1, in their algebraic form: `support_symm_of_dagger`, `lemma1_supp`, `lemma2_long`, `lemma3_norefl` in `MoebiusSymmetry/Statements.lean`. Axioms: `propext`, `Classical.choice`, `Quot.sound` only (printed by `MoebiusSymmetry/Axioms.lean` at build time).
- **Assumed, not proved:** the step from geometry to algebra. M1 takes "the map transforms `P` into `μP`" as a hypothesis; that a map preserving the curve does this is not formalized.
- **Not attempted:** M2–M6.

See `PLAN.md` for the plan and `LOG.md` for the dated log.

## Pinned versions

- Dependency: `github.com/carlok/curve-symmetry-lean` at commit `18d3984fd32e7482b98bc0ac42753e8508d236dd`
- Lean toolchain: `leanprover/lean4:v4.35.0`
- Mathlib: `56a005855ea17e0b0958f73ec801ae140b0a1679` (transitive, see `lake-manifest.json`)

## Build (Podman only)

```bash
podman build -t msc-lean -f lean/Containerfile lean
```

```bash
podman volume create msc-lean-work
```

```bash
COPYFILE_DISABLE=1 tar -C lean --exclude .lake -cf - . | podman run --rm -i -v msc-lean-work:/home/lean/work msc-lean bash -lc 'mkdir -p work/msl && cd work/msl && tar -xf - && lake exe cache get && lake build'
```
