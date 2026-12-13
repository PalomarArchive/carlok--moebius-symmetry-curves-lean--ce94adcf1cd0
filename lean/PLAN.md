# Plan for the Lean 4 formalization (written 2026-12-11)

## Base

- Dependency: `carlok/curve-symmetry-lean` at commit `dcc0b75bb1ad7be82f2bbdf02e91ef5072fffedd` (Lake package `curve_symmetry`), its move to Lean v4.36.0, since 2026-12-13. From 2026-12-12 the pin was `ad8d3945934cac8630ae5c7a1405dcdb0064ce64`, the module-system version. Before that, the pin was `18d3984fd32e7482b98bc0ac42753e8508d236dd`, which built in Podman with 3825 jobs and no errors.
- Toolchain `leanprover/lean4:v4.36.0`. Mathlib `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` (tag `v4.36.0`), taken transitively from that commit and recorded in `lake-manifest.json`.
- Build environment: `lean/Containerfile` (Debian plus elan). The build runs in Podman named volumes, so nothing is installed on the host.

## Polynomial model

We keep the dependency's model: `BPoly = MvPolynomial (Fin 2) ℂ`, with `X 0 = X` and `X 1 = Y`. The bidegree is `(degreeOf 0 P, degreeOf 1 P)`. Reasons:

1. `rotate ζ` in the dependency is exactly `P(ζX, ζ⁻¹Y)`, and `conjugateSwap` is exactly `P†`. `coeff_rotate`, `exponent` and `coeff_conjugateSwap` give the coefficient formulas that Lemmas 1–3 compare.
2. `irreducible_radial_form` (irreducible with `i = j` on the support gives `a(XY − r)`) and `not_irreducible_pure_powers` (`aX^m + bY^m` is reducible for `m ≥ 2`) are the two reducibility steps of Lemma 2. `radial_representation` gives the `Q(XY)` form.
3. When we need a one-variable view (Gauss's lemma, Eisenstein for M3), `CurveSymmetry.toNested : BPoly ≃ₐ[ℂ] Polynomial (Polynomial ℂ)` and Mathlib's `MvPolynomial.finSuccEquiv` with `natDegree_finSuccEquiv` (`= degreeOf 0`) convert between the two models. We do not switch models globally.

The dependency's degree hypotheses use `totalDegree`, where ours use `degreeOf`. Its support lemmas (`fixed_support`, `anti_support`, `anti_weight`) assume `totalDegree < N`, which our bidegree hypothesis does not give (`totalDegree ≤ 2n`). So for M1 we reuse the coefficient and reducibility lemmas and reprove the support step with `|i − j| ≤ n < N`, which comes from `degreeOf_le_iff`.

## Reusable declarations (namespace `CurveSymmetry`)

| Need | Declaration | File |
|---|---|---|
| polynomial type, exponents | `BPoly`, `Exponent`, `exponent`, `exponent_eq_iff` | `RotationSupport` |
| rotation action | `rotate`, `coeff_rotate`, `rotate_monomial`, `primitive_half_turn`, `anti_even_order` | `RotationSupport` |
| `P†` | `conjugateSwap`, `coeff_conjugateSwap` | `GeometricRotation` |
| real locus | `realLocus`, `realLocus_support_symmetric` | `RealLocus`, `GeometricRotation` |
| reducibility | `irreducible_radial_form`, `radial_representation`, `not_irreducible_pure_powers` | `Irreducibility` |
| nested model | `UPoly`, `NPoly`, `toNested` | `Elimination` |
| sphere, Möbius | `Sphere`, `MobiusMatrix`, `sphereDilation`, `sphereInversion`, `mobius_forms_of_preserves_pair` | `SphereGeometry`, `MobiusPair` |
| P¹ × P¹ action | `complexifiedMobius`, `complexifiedAntiMobius`, `sphereRealDiagonal` | `FamilyProjective` |
| extremal family (4n − 4) | `familyPolynomial`, `familyPolynomial_irreducible`, `familyAmbientGroup_card`, `familyAmbientGroup_dihedral` | `FamilyIrreducibility`, `FamilyDihedral` |
| Eisenstein template | `fermatNested_irreducible` | `Fermat` |

Caveat: the dependency uses flat module names (`import RotationSupport`), so our modules live under `MoebiusSymmetry.*` to avoid clashes.

## Mathlib at this revision

- Kummer: `X_pow_sub_C_irreducible_of_prime`, `_of_odd`, `_iff_forall_prime_of_odd`, `_of_prime_pow_of_ne_two`. There is **no** general Vahlen–Capelli theorem covering even `n` or the `−4K⁴` case. For M3 we will use Eisenstein instead (`irreducible_of_eisenstein_criterion`) at the prime `Y − ρ`, `ρⁿ = 1/2`, as `fermatNested_irreducible` does. Then Gauss's lemma via `IsPrimitive.irreducible_iff_irreducible_map_fraction_map`. This is a different proof of the same statement, not a change to the statement. Carlo should approve it.
- `MvPolynomial`/`Polynomial`: `finSuccEquiv`, `optionEquivLeft`, `degreeOf_eq_natDegree`, `degreeOf_le_iff`, `degreeOf_lt_iff`, `coeff_rename_mapDomain`.
- Groups: `DihedralGroup` (`card = 2n`, `orderOf_r_one`), `IsCyclic`, `rootsOfUnity.isCyclic`, `isCyclic_of_subgroup_isDomain`, `IsPrimitiveRoot.zpow_eq_one_iff_dvd`. Klein's classification of finite subgroups of PGL₂(ℂ) is not in Mathlib, which matches the M2 plan of citing it.

## M1 frozen statements (`MoebiusSymmetry/Statements.lean`)

- `Standing n P`: `2 ≤ n`, `degreeOf 0 P = n`, `degreeOf 1 P = n`, `Irreducible P`, and symmetric support.
- `support_symm_of_dagger`: `P† = λP` implies symmetric support (Section 1).
- `lemma1_supp`: given `rotate ζ P = C μ * P` with `ζ` a primitive `N`-th root of unity, there is `c : ZMod N` with `i − j = c` on the support and `2c = 0`.
- `lemma2_long`: if also `n < N`, then `Even N`, `N ≤ 2n − 2`, and `P = X^m A(XY) + Y^m B(XY)` with `m = N/2` and `natDegree A, natDegree B ≤ n − m`.
- `lemma3_norefl`: under the hypotheses of Lemma 2, if `‖a‖ = 1` then `P(aY, āX) ≠ κP` for every `κ`.

The step from geometry to algebra ("the map preserves C, so the transformed polynomial is μP") is a hypothesis in M1, as the onboarding prompt specifies. I checked every statement against the note's proofs and found none false.

## Status

Since 2026-12-12 every Lean file here is a module (branch `lean-modules`). The main statement for Palomar, `sharp_four_n_bound`, is frozen and proved on `lean-palomar` (see `PALOMAR_DRAFT.md` §4). M1, M2, M3, M4, M5 (Theorem 10 from cited inputs), M6 necessity (Lemmas 14(3),(4), 15, 16; Theorem 17 necessity for every axial type, with Lemma 14 (1), (2) as hypotheses; Theorem 20 for S_4 and D_2h) and the degree arithmetic of Theorem 21 are proved on `lean-integrate` (2026-12-11); see `LOG.md`. The sufficiency halves of Theorems 17, 20 and 21 are not attempted (see `README.md`). Carlo's approval of the Eisenstein route was relayed on 2026-12-11 together with the push of M1 to `main`. The Eisenstein route for M3 was approved by Carlo on 2026-12-11 and is the one used.

## Order of work after approval

M1 proofs, then M3 (Eisenstein, symmetries), M2, M4, M6 algebra (Lemmas 15, 16). M5 waits for Carlo's decision. Adding a Lean job to CI also waits for his approval.
