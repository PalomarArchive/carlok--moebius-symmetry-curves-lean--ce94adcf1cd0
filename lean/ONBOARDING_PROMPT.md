# Onboarding prompt: Lean 4 formalization of the Möbius symmetry bound

You are starting a new Lean 4 project for Carlo Perassi. Read this whole prompt before acting. Write everything in English.

## What exists

- This repository: the draft note `paper/moebius_symmetry_bound.tex` (and its PDF) and the scripts in `code/`. The note is not refereed by humans. Two AI referees found no error in Sections 1 to 4; Section 5 (the table of the maximal order M(n)) had one AI referee; Section 6 (which groups occur as the full group, Theorems 17, 20, 21) has had none.
- Carlo's repository `github.com/carlok/curve-symmetry-lean` (Lean 4 + Mathlib). It already contains the real locus of a bidegree polynomial, the ambient Möbius and anti-Möbius action on P¹ × P¹, a support method for rotations, and the extremal family with 4n − 4 Möbius symmetries.
- Python scripts in `code/` (see the README), used as checks and as certificates for finitely many cases.

## Goal

A Lean 4 project in the `lean/` folder of this repository that formalizes the note, in the order below, and builds in CI with no `sorry` and no axioms beyond `propext`, `Classical.choice`, `Quot.sound`.

## Hard rules

1. Work only inside Podman containers on the Mac. Do not install packages on the host and do not modify the host.
2. Free software only.
3. Work in the `lean/` folder of this repository, not in a branch of `curve-symmetry-lean`. Depend on `curve-symmetry-lean` through Lake, pinned to an explicit commit hash that you record in `lean/README.md`. Use the Lean toolchain and Mathlib revision that this commit uses.
4. Do not push, publish, tag, register or email anything. Carlo does that. Commit locally and report.
5. Statements are frozen before proofs. Create `Statements.lean` (or a `FROZEN.md` list mirroring it) first and show it to Carlo. A frozen statement that turns out false is dropped and reported, never silently edited.
6. If a lemma of the note is false or its proof does not formalize, stop and report the exact step. Do not repair the mathematics on your own.
7. The README states plainly what is proved, what is only stated, what is not attempted, and that the work is AI-assisted.

## First session: inventory, no proofs

1. Clone `curve-symmetry-lean` in a container, build it, and record the commit, toolchain and Mathlib revision.
2. List the modules and declarations that can be reused: the bidegree polynomial type, the real locus, the Möbius and anti-Möbius action on pairs, the support and weight lemmas for rotations, the extremal family.
3. Check Mathlib for: irreducibility of `X ^ n - C a` (Kummer or Vahlen–Capelli style results, for example in `Mathlib/FieldTheory/KummerPolynomial`), Gauss's lemma for primitive polynomials, `MvPolynomial` versus `Polynomial (Polynomial ℂ)` support and degree API, finite subgroups and dihedral groups.
4. Write a one-page plan with the chosen polynomial model and the frozen statements for milestone M1. Stop there and report.

## Milestones

**M1. The algebraic core (Lemmas 1 to 3 of the note).** Pure statements about a bivariate polynomial P over ℂ with degree n in each variable, irreducible, with symmetric support:

- if `P(ζX, ζ⁻¹Y) = μ P` for a primitive N-th root of unity ζ, all monomials have `i − j ≡ c (mod N)` and `2c ≡ 0`;
- if moreover `N > n`, then N is even, `N ≤ 2n − 2`, and `P = X^m A(XY) + Y^m B(XY)` with `m = N/2`;
- in that case `P(aY, āX) = μ P` with `|a| = 1` is impossible.

No geometry and no groups are needed here.

**M2. The counting step (Theorem 4).** Avoid Klein's classification. State the theorem for a finite set F of maps of the four forms `z ↦ az`, `a/z`, `a z̄`, `a/z̄` that is closed under composition and contains `z ↦ ζz` of order `N > n`: then F has at most 2N elements. State the case `N ≤ n` separately with its group-theoretic hypothesis made explicit. Record clearly in the README that the reduction to these normal forms (normality of the rotation subgroup, Klein's classification) is cited, not formalized, unless you can do it cheaply.

**M3. Sharpness (Theorem 8).** `P_n = X^n Y^n − 2(X^n + Y^n) + 1` is irreducible for every `n ≥ 2`, has symmetric real coefficients, has infinitely many real points, and is preserved by the 4n maps `ζ^k z`, `ζ^k / z`, `ζ^k z̄`, `ζ^k / z̄`.

**M4. Small cases.** Corollary 6, excluding elements of odd order above n, with the consequences for n = 2, 3, 4.

**M5. Section 5 (the table, Theorem 10).** Stated only at first. It needs the invariant theory of the polyhedral groups and Bertini's theorem, neither of which is in Mathlib. Do not attempt it without a separate decision from Carlo. The three explicit curves (xyz = 1/10, x⁴ + y⁴ + z⁴ = 3/5, I₆ = 1/7) may be formalized as irreducibility statements if cheap.

**M6. Section 6, necessity half (Lemmas 14 to 16 and the necessity part of Theorem 17).** These are statements about the coefficients of P under the four normal-form maps `ωz`, `ωz̄`, `ω/z`, `ω/z̄` (|ω| = 1), whose action on coefficients is displayed at the start of Section 6. Formalize first: Lemma 15 (one common phase gives a reflection) and Lemma 16 (the band m = n − 1 gives a map z ↦ κ/z), which are pure algebra. Lemma 14 (1) and (2) need the dictionary with functions on the sphere; state them as hypotheses if they are costly. Then the case analysis of Theorem 17. The sufficiency halves (Bertini's theorem, dimension counts) are out of scope unless Carlo decides otherwise.

## Reporting

After each session report: what was proved (declaration names), what was frozen, what failed and at which step, the build status, and the axioms printed by `#print axioms` for the main theorems. Keep a dated log in the repository.
