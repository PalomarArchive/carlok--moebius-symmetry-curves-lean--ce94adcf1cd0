# Palomar readiness: findings and draft layout (2026-12-11)

**Update, 2026-12-12:** option A is done. curve-symmetry-lean is pinned at `ad8d394`, where its library
files are modules, and every Lean file here is a module (branch `lean-modules`). §1 and §2 record the
state before that. `Challenge.lean`, `Solution.lean`, `comparator.json` and `formalization.yaml` are
not started; they wait for Carlo's choice of the first submission.

This is a draft for Carlo's approval. The note and this
formalization are AI-assisted (Claude), and the note is not refereed. That disclosure
must appear in every submitted README and in `formalization.yaml`.

## 1. Findings (tested in Podman, toolchain `leanprover/lean4:v4.35.0`)

| Test | Result |
|---|---|
| `module` file with `import Mathlib.Order.Lattice.Nat` | builds: Mathlib at `56a0058` is already a module |
| `module` file with `import RotationSupport` (curve-symmetry-lean) | **error:** `cannot import non-module RotationSupport from module` |
| `module` file with `public import RotationSupport` | same error |
| `module` file with `import MoebiusSymmetry.TableStatements` (this repo) | same error |
| bundled judge tools in the toolchain | `lake comparator`, `leanexport`, `leanchecker`, `nanoda_bin`, `con-ron` are present |

So a `module` file **cannot** import curve-symmetry-lean at its current pin, nor any
non-module file of this repository. The chain `Solution` → `MoebiusSymmetry` → `curve_symmetry`
must be modules all the way down. Our toolchain v4.35.0 already meets Palomar's minimum
(v4.35.0-rc2) and ships the judge, so no Lean or Mathlib bump is needed.

curve-symmetry-lean's own `palomar/theorem1` package (Challenge, Solution, comparator.json,
formalization.yaml) predates the module system (`import Mathlib`, no `module` header). It
would need the same conversion.

### How much of curve-symmetry-lean is used

The import closure inside curve-symmetry-lean (109 files in all):

- **M1** (`Statements`, `M1Aux`) imports `RotationSupport`, `GeometricRotation` and
  `Irreducibility`. Its closure is 5 files and 745 lines: `RotationSupport`, `GeometricRotation`,
  `Elimination`, `Irreducibility`, `RealLocus`.
- **M3** (`SharpStatements`) also imports `RealLocus` and `FamilyDihedral`. Its closure is
  48 files and 5,728 lines.
- **M2** imports M3: `CountStatements` uses M3's `sphereConjPerm` in its definitions, so M2 brings
  the 48-file closure.
- **M4 and M6** import only M1 on `lean-integrate` (the imports were cut on 2026-12-11, with no
  statement change), so they need only the 5-file closure.
- **M5 and Theorem 21 arithmetic** (`TableStatements`, `DegreeStatements`) use only Mathlib.

## 2. Options for the dependency (Carlo to choose)

- **A. Convert curve-symmetry-lean upstream.** Add `module` headers and `public import` lines to
  at least the 48-file closure, in Carlo's repository, then re-pin this repository to the new
  commit. This changes the dependency pin, not Lean or Mathlib. It is the cleanest option and
  keeps one source of truth.
- **B. Vendor the closure into this repository as modules.** That is the 5 files without M3, or
  48 with it. curve-symmetry-lean is Apache-2.0 and this repository is MIT, so the vendored files
  must keep their Apache-2.0 header and a NOTICE. This duplicates code.
- **C. Submit a smaller challenge first.** Submit only what needs no curve-symmetry-lean
  (Theorem 10 from its cited inputs, the Theorem 21 arithmetic, and the group-theory parts of
  Corollary 6). Convert later. Little to judge, and Corollary 6 would need splitting out of
  `SmallStatements`, which imports `CountStatements`.

Carlo chose A on 2026-12-11. Original recommendation: A, if Carlo is willing to touch curve-symmetry-lean. Otherwise B with the 5-file
closure. That also means cutting the imports through M3 (§1) and keeping M3, and possibly M2,
out of the first submission.

## 3. Draft layout of `lean/`

Modelled on `strong-six-exponentials-palomar` and `magma-1518-obstruction-lean`.

```
lean/
  lean-toolchain            leanprover/lean4:v4.35.0 (unchanged)
  lakefile.toml             adds lean_lib targets Challenge and Solution, defaultTargets
                            ["MoebiusSymmetry", "Challenge", "Solution"]
  Challenge.lean            module; public import Mathlib (plus the defs, see below);
                            every compared statement with `:= by sorry`
  Solution.lean             module; public import Mathlib, public import MoebiusSymmetry;
                            each statement re-proved by `exact <library theorem> ...`
  comparator.json           see §4
  formalization.yaml        see §5
  MoebiusSymmetry/*.lean    converted: `module`, `public import`, `public section`
  scripts/verify-comparator.sh
                            runs `lake comparator comparator.json` with the bundled kernels
```

The statements use project definitions: `BPoly`, `exponent`, `rotate` and `conjugateSwap`
from curve-symmetry-lean, and `Standing`, `antiSwap`, `ofXY`, `invAct`, `hAct`, `PolyType`,
`InS`, `tableE`, `TableHyp`, `maxOrder`, the sphere maps of M2/M3, and `sharpPoly` from this
repository. Proposal: define them in `Challenge.lean` verbatim and list them in
`definition_names`, so the comparator checks that `Solution` uses the same bodies. A first
`lake comparator` dry run must confirm that the comparator accepts definitions that come
through an import chain. **Not tested yet.**

## 4. Draft `comparator.json`

```json
{
  "challenge_module": "Challenge",
  "solution_module": "Solution",
  "theorem_names": [
    "MoebiusSymmetry.support_symm_of_dagger", "MoebiusSymmetry.lemma1_supp",
    "MoebiusSymmetry.lemma2_long", "MoebiusSymmetry.lemma3_norefl",
    "MoebiusSymmetry.theorem4_short", "MoebiusSymmetry.theorem4_long",
    "MoebiusSymmetry.cor6_no_odd_rotation", "MoebiusSymmetry.cor6_odd_order_holomorphic",
    "MoebiusSymmetry.cor6_no_polyhedral", "MoebiusSymmetry.cor6_bound",
    "MoebiusSymmetry.sharp_standing", "MoebiusSymmetry.sharp_dagger",
    "MoebiusSymmetry.sharp_realLocus_infinite", "MoebiusSymmetry.sharp_rotate",
    "MoebiusSymmetry.sharp_antiSwap", "MoebiusSymmetry.sharp_group_card",
    "MoebiusSymmetry.sharp_group_preserves", "MoebiusSymmetry.sharp_group_holomorphic",
    "MoebiusSymmetry.thm10_table",
    "MoebiusSymmetry.lemma14_3", "MoebiusSymmetry.lemma14_4",
    "MoebiusSymmetry.lemma15_phase", "MoebiusSymmetry.lemma16_swap",
    "MoebiusSymmetry.thm17_CN", "MoebiusSymmetry.thm17_DN", "MoebiusSymmetry.thm17_reflections",
    "MoebiusSymmetry.thm17_CNh", "MoebiusSymmetry.thm17_S2N", "MoebiusSymmetry.thm17_DNh_parity",
    "MoebiusSymmetry.thm20_S4", "MoebiusSymmetry.thm20_D2h",
    "MoebiusSymmetry.thm21_deg34", "MoebiusSymmetry.thm21_I_list", "MoebiusSymmetry.thm21_Ih_list"
  ],
  "definition_names": ["(every project definition listed in §3)"],
  "permitted_axioms": ["propext", "Quot.sound", "Classical.choice"],
  "enable_nanoda": true
}
```

That is 34 theorems. The axiom audit of every one, on its branch, is in `LOG.md`. `lemma14_3`
uses only `propext` and `Classical.choice`.

## 5. Hypotheses that must be disclosed

Every one of these is a theorem argument, not an `axiom` or a `variable`. They are listed by
what they stand for. The reviewer and `formalization.yaml` must state them.

| Hypothesis (argument) | Stands for | Theorems |
|---|---|---|
| `rotate ζ P = C μ * P`, `antiSwap a P = C κ * P`, `invAct`/`hAct … = C ε * P` | **geometry-to-algebra step**: a map preserving the curve sends `P` to a multiple of `P`; not formalized | M1, M2, M4, M6 throughout |
| `conjugateSwap P = P` (`hdag`) | real normalization `P† = P` (Section 1) | M6 |
| `hforms` (normal forms) | Klein's classification, conjugation to `z ↦ ζz`, normality of `⟨z ↦ ζz⟩` | `theorem4_long` |
| `hklein`, `hthm4` | Klein's classification; Theorem 4 bound in group form | `cor6_bound` |
| `antiSwap ω P = P`, `hAct 1 n P = P` | Lemma 14 (1): a reflection has character `1` | `lemma14_4`, `thm17_reflections`, `thm17_CNh`, `thm17_DNh_parity`, `thm20_D2h` |
| `hminus` | Lemma 14 (2): `χ(-1) = (-1)^n` | `thm17_CNh`, `thm17_DNh_parity`, `thm20_D2h` |
| `hε : ε = 1 ∨ ε = -1` | character values are `±1` (Section 5) | `thm17_S2N`, `thm20_S4` |
| `hnoRefl`, `hnoInv` | "G is the **full** group": no further reflection / inversion | `thm17_CN`, `thm17_DN`, `thm17_CNh`, `thm17_S2N`, `thm20_S4` |
| `TableHyp.reduction` | Klein's classification + Theorem 4 | `thm10_table` |
| `TableHyp.sharp` | Theorem 8 (proved in M3, but not linked formally) | `thm10_table` |
| `TableHyp.odd_order` | Corollary 6 (proved in M4 in coefficient form) | `thm10_table` |
| `TableHyp.obs1`–`obs4` | Lemma 11, polyhedral invariant theory (Klein, Goursat, Molien) | `thm10_table` |
| `TableHyp.exist_*` | Lemma 12: Gröbner certificates and Bertini (Jouanolou Th. 6.3) | `thm10_table` |

Not in the challenge at all:
- the sufficiency halves of Theorems 17, 20 and 21;
- the three explicit curves;
- Lemma 19 and the dimension counts;
- the Python certificates;
- the degree-two case of Theorem 20;
- the polyhedral-group invariant theory behind Theorem 21's necessity. Only its arithmetic is
  compared.

## 6. Draft `formalization.yaml` (v0.4, abridged)

```yaml
version: "v0.4"
project:
  name: "Möbius symmetries of real curves on the sphere: bounds, sharpness and the axial classification (necessity), in Lean 4"
  description: >-
    Lean 4 formalization of parts of the note paper/moebius_symmetry_bound.tex
    (AI-assisted, not refereed). Proved in coefficient form, with the
    geometry-to-algebra step and the cited classical inputs as explicit
    theorem hypotheses (listed in README): Lemmas 1-3, Theorem 4, Corollary 6,
    Theorem 8, Theorem 10 from its inputs, Lemmas 14(3)(4), 15, 16, the
    necessity half of Theorem 17 and parts of Theorems 20 and 21.
  authors: ["Carlo Perassi"]
  license: "MIT"            # this repository's LICENSE; the paper has LICENSE-paper
  responsible_maintainers: ["Carlo Perassi"]
classification:
  arxiv: ["math.AG", "math.CV", "cs.LO"]
  msc2020: ["14H37", "14H50", "30F10", "68V20"]   # to be confirmed by Carlo
sources:
  - title: "paper/moebius_symmetry_bound.tex (this repository)"
    type: original-proof
    relationship: formalizes
    note: "AI-assisted (Claude); not refereed."
related_formalizations:
  - "https://github.com/carlok/curve-symmetry-lean (dependency, pinned ad8d394)"
```

## 7. Decisions needed from Carlo before conversion

1. Option A, B or C for curve-symmetry-lean (§2).
2. Whether M3 goes into the first submission, since it brings the 48-file closure.
3. Whether to merge `lean-m4-m6`, `lean-m6b` and `lean-m5` into `main` first. The conflicts are
   additive, in `Axioms.lean`, `MoebiusSymmetry.lean`, `README.md`, `PLAN.md` and `LOG.md`.
4. The MSC and arXiv classification, and the license line.
