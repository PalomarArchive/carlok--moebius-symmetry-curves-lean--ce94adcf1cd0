# Palomar readiness: findings and draft layout (2026-12-11)

**Update, 2026-12-12:** option A is done. curve-symmetry-lean is pinned at `ad8d394`, where its library
files are modules, and every Lean file here is a module (branch `lean-modules`). §1 and §2 record the
state before that. The package files (`Challenge.lean`, `Solution.lean`, `comparator.json`,
`formalization.yaml`) are written and checked locally; §8 has the decisions and the open points.
Where §3 to §6 differ from the files, the files are right.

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

The compared statement uses only the eleven definitions of `MoebiusSymmetry/MainDefs.lean`, which imports
Mathlib only, so `Challenge.lean` can repeat them verbatim. A first `lake comparator` dry run must still
confirm how the comparator treats them (§4).

## 4. The compared statement (2026-12-12; replaces the earlier list of 34 theorems)

One theorem is compared: `MoebiusSymmetry.Main.sharp_four_n_bound`, in `MoebiusSymmetry/MainTheorem.lean`,
with its definitions in `MoebiusSymmetry/MainDefs.lean` (Mathlib only). Both were frozen in commit
`8329af0`, before the proof. The theorem is proved since 2026-12-12 (commit `55e1549`), with no `sorry`
and the three standard axioms; the definitions and the statement are unchanged since the freeze. M4, M5 and M6 stay in the library and the README, outside the entry.

**How it differs from the paper**

- Theorem 4 and the existential consequence of Theorem 8 are one statement, a conjunction: the bound with parts (1) and (2), and sharpness.
- `G_C` is defined by polynomials, not by point sets. `f` is a symmetry when it is the map of some
  matrix `g` and the pulled-back equation is a nonzero multiple of `P`. The paper says "the action of
  the map on `P¹ × P¹` preserves `C`". For irreducible `C` the two agree by the Nullstellensatz; that
  equivalence is not formalized.
- The curve is given by its affine equation: irreducible, of degree `n` in `X` and in `Y`. That an
  irreducible curve of bidegree `(n, n)` contains no fibre, and so has such an equation, is the
  paper's remark and is not formalized.
- The bound does not assume infinitely many real points (the paper's remark after Corollary 6 says
  they are not needed). The sharpness half provides them.
- `N ≤ 2n - 2` is written `N + 2 ≤ 2n`. The intermediate `4N ≤ 4n` and `2N ≤ 4n - 4` are left to
  arithmetic.
- "Dihedral" allows `DihedralGroup k` for every `k`. This only weakens a hypothesis: `k = 1` is cyclic
  of order 2 and `k = 0` is infinite. Sharpness gives `DihedralGroup n` exactly.
- The paper's `P_n` appears only in the proof of the sharpness half, not in the statement.

**Checks already proved** (`MoebiusSymmetry/MainChecks.lean`, no `sorry`, standard axioms)

- The maps have the expected formulas, also at poles and at `∞`.
- The action composes correctly in the four holomorphic/anti-holomorphic cases, so the symmetries of
  `P` form a group.
- On the normal forms the action is `rotate`, `antiSwap`, `invAct` and `hAct` of M1 and M6 (for
  `rotate` and `hAct` when the parameter has modulus 1, as in their uses).
- A symmetry preserves the real points on the whole sphere, where `∞` is on the curve exactly when the
  coefficient of `XⁿYⁿ` is zero. The converse is not proved.
- `sharpness`: `sharpPoly` with `sharpGroup` proves the sharpness half exactly as frozen. So the
  hypotheses of the bound are satisfiable for every `n ≥ 2`.

**The proof of the bound** (804 lines in three files). Nothing is assumed; Klein's classification is not
used, because "cyclic or dihedral" is a hypothesis.

| File | Content |
|---|---|
| `MainTransport.lean` | `pullback` preserves `IsRealCurve` (irreducibility, exact degrees, reality) and conjugates symmetries |
| `MainNormal.lean` | a Möbius map of finite order is conjugate to `z ↦ ζz`; matrices of the same map give proportional pullbacks; the four normal forms |
| `MainBound.lean` | index at most 2; the cyclic group of an element of largest order `N ≥ 3` is normal in `F`; then `theorem4_short` and `theorem4_long` |

**Alternative considered: point sets.** `G_C` could be the maps preserving the real points on the sphere.
That needs no polynomial action in the statement, so there is less to audit. It is equivalent only when
there are infinitely many real points, which would then have to be a hypothesis of the bound. The missing
direction can build on `dvd_of_realLocus_subset` of curve-symmetry-lean, at an estimated extra 100 lines.

## 5. Hypotheses of the library theorems

The compared theorem of §4 has no cited input as a hypothesis. This table concerns the other theorems
of the library, which are described in the README and are not part of the entry.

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

## 6. Metadata for `formalization.yaml` (v0.4)

Checked on 2026-12-12 against the v0.4 schema, the official MSC2020 list (`msc2020.org/MSC_2020.csv`) and
the arXiv category list.

| Field | Value |
|---|---|
| `classification.arxiv` | `["math.AG", "math.GR"]`, primary first |
| `classification.msc2020` | `["14H37", "14P05", "51B10"]`, primary first |
| 14H37 | Automorphisms of curves |
| 14P05 | Real algebraic sets |
| 51B10 | Möbius geometries |
| `project.license` | `MIT`; the dependency curve-symmetry-lean is Apache-2.0 (say so in `project.description`) |
| `project.authors`, `responsible_maintainers` | `["Carlo Perassi"]` only |
| AI use | `automation.methods` (`method: agent`, `framework: "Claude Code"`, models) |

The schema has no field for a primary category, so the order of the lists carries it. It requires
`project`, `sources`, `automation` and `review`; the `review` block still has to be written. The source
entry must say that the note is AI-assisted and not refereed.

## 7. Decisions

Decided by Carlo: option A (2026-12-11, done), and a single main result with its dependencies, with M3
included if it contributes to it (2026-12-12). The coordinating Claude session then chose the sharp `4n`
bound, with M3 as its sharpness half, and Carlo was told.

The frozen statement of §4 was reviewed by the coordinating session, which asked for the proof. It
then read `MainBound.lean`, `MainChecks.lean`, `MainTheorem.lean` and the statement files, but not
`MainTransport.lean` or `MainNormal.lean` line by line, and asked for the package files (§8).

## 8. The package (2026-12-12)

Palomar's requirements were read again on 2026-12-12 (PalomarPolicy `CONTRIBUTING.md`, PalomarSubmission at
`e54accd`, PalomarTemplate at `2891de4`).

**Decisions**

- **`definition_names` is empty.** A name listed there is a deliberate hole: the comparator checks its type
  and lets its body differ. With an empty list the comparator follows the theorem to every definition it
  uses and requires identical bodies. Listing the eleven definitions would have weakened the check.
- **`Solution.lean` imports the definitions** from `MainDefs.lean` and does not repeat them.
- **`Solution.lean` restates the theorem** instead of importing `MainTheorem.lean`. Both modules declare the
  same name, so they cannot be loaded together.
- **Default target: the library only.** `lake check` and the environment audit therefore cover the whole
  library and never meet the `sorry` of `Challenge.lean`. The comparator builds and judges `Challenge` and
  `Solution`.
- **Kernels.** Since 2026-12-05 Palomar's mandatory second kernel is con-ron, with con-leche when con-ron
  cannot decide. nanoda is advisory there: running out of time, memory or stack is a warning, not a
  rejection. `enable_nanoda` is accepted and ignored. The guard here runs nanoda and con-ron.
- **Project path.** The package is in `lean/`, so a submission must name `lean` as the project path and
  `lean/comparator.json` as the configuration. The licence file is read from the repository root.

**Needs Carlo before a submission**

1. **Done (2026-12-12): `LICENSE` is recognised.** The sentence about `paper/` had brought the similarity to
   MIT down to 82% (98% is needed). Carlo approved its removal, made in 9abc67a, and the file is now the plain
   MIT text. Palomar's `detect_license.rb` (PalomarSubmission `e54accd`, licensee 10.0.0), run on the new
   file, reports `MIT`, an exact match. The scope of the two licences is stated in the root `README.md` and
   in `LICENSE-paper`, a name that Palomar does not count as a licence file.
2. **Done (2026-12-12): `cs.LO` and `68V20` are dropped.** Palomar asks to classify the mathematics, not the
   use of Lean. Carlo left the choice of categories to the coordinating session.
3. **Done (2026-12-12): `review`.** It says `agent-reviewed`, by a second Claude session, with the limits of
   that check and with no human review recorded. The version at e85e410 said `unchecked`, which left out a
   check that these notes document.
4. **`spend_usd`** is left out, because it is optional and not known here.
5. The relationship `formalizes` and the endorsement `participated` state that the note came first and that
   its author directed the formalization.
