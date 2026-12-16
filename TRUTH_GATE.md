# TRUTH GATE: read this first

Author: Benjamin Stanley Frohman. This file is the root instruction for every person and every
automated agent (every bot and every chat) that touches this repository. Load it before any other
file. The Truth Gate is the highest and final gate: only true, honestly proved theorems pass it.
**Nothing from this repository is published, released, deposited on Zenodo, cited or claimed
unless the `truth-gate` check is green on the exact commit being cited.**

## The vacuity trap

A paper states its claim in English. Lean can check `formal_claim ↔ paper_claim` only once
`paper_claim` is itself written in Lean. If `paper_claim` were defined to be `formal_claim`, or
unfolded to it, or aliased it, `intended_correspondence` would be `Iff.rfl`: it would prove
nothing, and the gate would pass anything. That is forbidden.

## The lock

* `NS_Millennium_Proof/Semantics.lean` holds, per lock, `formal_claim` (what Lean proves),
  `paper_claim` (an independent transcription of a verbatim quote, whose doc comment carries the
  quote, the paper path, its sha256 and the section) and
  `intended_correspondence : formal_claim ↔ paper_claim`, proved by real reasoning.
* Every public theorem that a paper cites is proved only as
  `intended_correspondence.mp <formal proof>` and has type exactly `paper_claim`.
* Conditional results keep every hypothesis explicit on both sides. The envelope and periodic
  reductions are implications from named hypotheses that remain **open** (the uniform vorticity
  envelope or periodic closing bound, and periodic BKM continuation). Theorem 1.1 assumes the
  cubic differential inequality on one classical periodic smooth solution. The zero-field
  proposition is one such solution, not a solution from every datum. No Clay or Millennium
  problem is claimed solved. The kernel certifies only that a proof inhabits the locked proposition.
* `truth-gate.lock.json` records, per lock, the paper path/sha256/section/quote, the sha256 of
  both canonical statements, the formal proof, the public theorems and the shared vocabulary.
  Changing a locked statement needs the author's explicit approval and a new lock.
* **Approval status, per lock.** A transcription is PENDING AUTHOR APPROVAL until the author signs
  off in his own words. Current status:
  * `EnvelopeReduction`, `DirectionCurvatureReduction`, `PeriodicTetherReduction`,
    `ConditionalGlobalRegularity`, `TetherTheorem` (`truth-gate.lock.json`): APPROVED, recorded
    under the author's standing rule of 2026-11-17 00:55 CT on certifying commit `b8d0c6a`
    (the `approver` block of `truth-gate.lock.json`).
  * `FormBStrainReductionAbstract` (`truth-gate.lock.json`): added on 2026-12-09, after the
    certifying commit `b8d0c6a`; no sign-off specific to this lock is recorded.
  * `FormBStrainReduction`, `FormBPerSolutionEquivalence`, `FormBUniformReduction`
    (`truth-gate-formb.lock.json`): APPROVED UNDER STANDING RULE OF 2026-12-15. The quote of `FormBStrainReduction`
    was reworded on 2026-12-10 (`C_*` may be chosen after `(u, p)`); the earlier approval of the
    earlier wording does not carry over.

## The locked claims

Primary paper: PAPER_PATH `main.tex`, PAPER_SHA256 `53d52618b0f01c1dc37a885d763cd40a3e4a7c9b1e45627b20e2b8d5c79e0408`.

### `EnvelopeReduction` (LOCKED)

* paper: `docs/VorticityEnvelopeCorrection.tex`, sha256 `e35cbb8274d914297828e67fd748968cb4ef56a22bd8bd4a482e7d7f0cb633a7`
* section: §2 The checked conditional consequences
* public theorem(s): `FrohmanianTether.HighSetDepletionAndBKM.clay_reduces_to_uniform_vorticity_envelope`

Verbatim quote:

```
conditional reduction: the uniform envelope for every positive viscosity,
\emph{and} the separately assumed periodic BKM continuation principle, imply
\lean{Clay_B_exact}.
```

### `DirectionCurvatureReduction` (LOCKED)

* paper: `main.tex`, sha256 `53d52618b0f01c1dc37a885d763cd40a3e4a7c9b1e45627b20e2b8d5c79e0408`
* section: Abstract
* public theorem(s): `FrohmanianTether.HighSetDepletionAndBKM.clay_reduces_to_direction_curvature_bound`

Verbatim quote:

```
assuming \lean{PeriodicBKMContinuation}~$\nu$ for every $\nu>0$, the hypothesis \lean{DirectionCurvatureBound}~$\nu$ for every $\nu>0$ implies \lean{Clay_B_exact}. Here \lean{DirectionCurvatureBound} is an abbreviation for \lean{UniformVorticityEnvelopeBound}, an \emph{assumed} uniform ceiling on $\|\omega(t)\|_\infty$ along periodic smooth solutions (not a differential inequality)
```

### `PeriodicTetherReduction` (LOCKED)

* paper: `main.tex`, sha256 `53d52618b0f01c1dc37a885d763cd40a3e4a7c9b1e45627b20e2b8d5c79e0408`
* section: §The Periodic Clay (B) Statement and Scaling Analysis (sec:clay)
* public theorem(s): `FrohmanianTether.ClayStatements.clay_B_exact_of_periodic_tether_bound`

Verbatim quote:

```
The reduction from \lean{Clay_B_exact} to the periodic closing bound \lean{PeriodicTetherClosingBound} and classical periodic BKM continuation \lean{PeriodicBKMContinuation} is proved axiom-clean
```

### `ConditionalGlobalRegularity` (LOCKED)

* paper: `main.tex`, sha256 `53d52618b0f01c1dc37a885d763cd40a3e4a7c9b1e45627b20e2b8d5c79e0408`
* section: §1 Introduction, Theorem 1.1 (thm:main)
* formal proof: `CeilingFromRate.classical_vorticity_ceiling`
* public theorem(s): `CeilingFromRate.theorem_1_1`
* scope: the comparison ceiling along one classical periodic smooth solution of the unforced
  equations, assuming the cubic differential inequality. Not existence. Not Clay (B) or (D).

Verbatim quote:

```
Along every classical periodic smooth solution of the unforced equations, if $M(s)$ is differentiable for every $s\ge0$ and $M'(s)\le C\,M(s)^2-\kappa''\,M(s)^3$ for constants $C>0$ and $\kappa''>0$, then $M(t)\le\max\bigl(M(0),C/\kappa''\bigr)$ for every $t\ge0$.
```

### `TetherTheorem` (LOCKED)

* paper: `main.tex`, sha256 `53d52618b0f01c1dc37a885d763cd40a3e4a7c9b1e45627b20e2b8d5c79e0408`
* section: §1 Introduction, Proposition prop:classical-zero
* formal proof: `NavierStokes3D.zero_isPeriodicSmoothSolution`
* public theorem(s): `TetherRateCounterexample.zero_classical_periodic_solution`
* scope: the zero velocity and zero pressure are one classical periodic smooth solution of the
  unforced equations. Not `FrohmanianTetherRate 0 ν`. Not Clay (B) or (D).

Verbatim quote:

```
For every real viscosity $\nu$, the zero velocity and the zero pressure form a classical periodic smooth solution of the unforced equations with zero initial velocity.
```

### `FormBStrainReductionAbstract` (LOCKED; Lean namespace `NS_Millennium_Proof.Semantics.FormBStrainReduction`)

Kept as a separate, weaker theorem. The headline lock is `FormBStrainReduction` of the `NSFormB` library below.

* paper: `docs/OFFICIAL_CONDITIONAL_THEOREM.md`, sha256 `2b731da00b886eb915397faa0b7bb75e3cdc91cb6f1136b4acd79d021d0d5813`
* section: Lean-checked statement, subsection "Earlier abstract version (kept as a separate, weaker theorem)"
* formal proof: `NavierStokes.FormB.global_of_formB_strain`
* public theorem(s): `NavierStokes.FormB.global_of_formB_strain_paper`
* scope: Form B in the strain norm, `∫₀ᵀ ‖S(t)‖_{L^∞} dt ≤ C_*(‖u₀‖_{H^s}, ν, T)` with a data-only,
  nondecreasing constant. The log-maximum inequality, the Sobolev bound on `M(0)`,
  Beale–Kato–Majda and Form B itself are explicit named hypotheses. Form B is open. The solutions
  are an abstract record, not tied to the Navier–Stokes equations. Not Clay (B). The older
  `FormB` / `FormBSup` in `FormBConditional.lean` bound the vorticity integral and are not locked.

Verbatim quote:

```
Suppose that along every solution the log-maximum inequality holds in the exponentiated form \(M(T) \le M(0)\exp\int_0^T \|S(t)\|_{L^\infty}\,dt\), that \(M(0)\) is bounded by a function of the initial datum, that the Beale–Kato–Majda criterion holds, and that Form B holds with a nondecreasing constant \(C_*(\|u_0\|_{H^s}, \nu, T)\) that depends on nothing else and with \(\|S(t)\|_{L^\infty}\) integrable on \([0,T]\) for every \(T < T_*\). Then \(T_* = \infty\) for every solution.
```

### `FormBStrainReduction` (LOCKED; library `NSFormB`, lock file `truth-gate-formb.lock.json`)

* paper: `docs/FORMB_READINGS.md`, sha256 `02943bcd3a5a38cfc4b21e8ece3f48117dff3d33fdac5f7815fe8017662ce68c`
* section: 1. Per-solution statement (lock `FormBStrainReduction`)
* formal proof: `NSFormB.global_of_formB_strain_real` (`NSFormB/LogMax.lean`)
* public theorem(s): `NSFormB.global_of_formB_strain_kato_paper` (`NSFormB/Public.lean`)
* semantics: `NSFormB/Semantics.lean`, checked in-build by `NSFormB.lean`
  (`#eval TruthGate.runTruthGate "truth-gate-formb.lock.json"`). `NSFormB` is a separate library
  because it imports `PeriodicNSContinuation` (pinned), whose `NavierStokes3D` names clash with
  `NS_Millennium_Proof/Modules`.
* scope: the real maximal smooth periodic solution of the unmodified, unforced Navier–Stokes
  equations (smooth divergence-free periodic data). Proved, not assumed: Beale–Kato–Majda, local
  existence, the log-maximum inequality (`NSFormB.LogMax.logMaximumInequalityAlong_of_maximal`),
  the `C^∞` conclusion; no bound on `M(0)`, no monotonicity of `C_*`, no integrability of
  `‖S‖_{L^∞}` is assumed. Named hypotheses: `FormBAlong`, with `C_*` bounded on bounded time
  intervals. `C_*` is quantified after the solution, so by `FormBPerSolutionEquivalence` the two
  hypotheses hold for some `C_*` exactly when `T* = ∞`. Not Clay (B).
* transcription: APPROVED UNDER STANDING RULE OF 2026-12-15 (quote reworded on 2026-12-10; Lean statements and
  statement hashes unchanged; previously paper `docs/OFFICIAL_CONDITIONAL_THEOREM.md`, section
  "Lean-checked statement").

Verbatim quote:

```
Let \(\nu > 0\) and \(s > 5/2\). Let \(u_0\) be a smooth, divergence-free, \(\mathbb{Z}^3\)-periodic velocity field (so \(u_0 \in H^s(\mathbb{T}^3)\)). Let \(T_*\) be the supremum of the times \(T\) for which a smooth \(\mathbb{Z}^3\)-periodic solution of the unmodified, unforced incompressible Navier–Stokes equations with datum \(u_0\) exists on \([0, T]\), and let \((u, p)\) be such a solution on \([0, T]\) for every \(0 < T < T_*\). Write \(\|S(t)\|_{L^\infty} = \sup_x \|S(t,x)\|\) with \(S = \tfrac12(\nabla u + (\nabla u)^\top)\) and \(\|\cdot\|\) the operator norm. Suppose that Form B holds: \(\int_0^T \|S(t)\|_{L^\infty}\,dt \le C_*(\|u_0\|_{H^s}, \nu, T)\) for every \(0 \le T < T_*\), where \(C_*\) is a real function of three real variables, evaluated at \((\|u_0\|_{H^s}, \nu, T)\), that may be chosen after \((u, p)\) and is bounded in \(T\) on every bounded time interval. Then \(T_* = \infty\), \(u\) and \(p\) are \(C^\infty\) on \([0, \infty) \times \mathbb{R}^3\), and \((u, p)\) is a \(\mathbb{Z}^3\)-periodic solution of the Navier–Stokes equations with datum \(u_0\) on \([0, \infty)\).
```

### `FormBPerSolutionEquivalence` (LOCKED; library `NSFormB`, lock file `truth-gate-formb.lock.json`)

* paper: `docs/FORMB_READINGS.md`, sha256 `02943bcd3a5a38cfc4b21e8ece3f48117dff3d33fdac5f7815fe8017662ce68c`
* section: 2. Per-solution reading
* formal proof: `NSFormB.formB_perSolution_equivalence` (`NSFormB/Uniform.lean`)
* public theorem(s): `NSFormB.formB_perSolution_equivalence_paper` (`NSFormB/Public.lean`)
* scope: unconditional. For one maximal solution, with `C_*` chosen after the solution, Form B
  with a locally bounded `C_*`, and Form B up to every horizon (`FormBUpTo`), each hold for some
  `C_*` if and only if `T* = ∞`. Not a regularity result.
* transcription: APPROVED UNDER STANDING RULE OF 2026-12-15.

Verbatim quote:

```
Let \(\nu > 0\) and \(s \in \mathbb{R}\). Let \(u_0\) be a smooth, divergence-free, \(\mathbb{Z}^3\)-periodic velocity field, let \(T_*\) be the supremum of the times \(T\) for which a smooth \(\mathbb{Z}^3\)-periodic solution of the unmodified, unforced incompressible Navier–Stokes equations with datum \(u_0\) exists on \([0, T]\), and let \((u, p)\) be such a solution on \([0, T]\) for every \(0 < T < T_*\). Write \(\|S(t)\|_{L^\infty} = \sup_x \|S(t,x)\|\) with \(S = \tfrac12(\nabla u + (\nabla u)^\top)\) and \(\|\cdot\|\) the operator norm. Then (b) holds if and only if (a) holds, and (c) holds if and only if (a) holds, where: (a) \(T_* = \infty\); (b) there is a real function \(C_*\) of three real variables such that \(\int_0^T \|S(t)\|_{L^\infty}\,dt \le C_*(\|u_0\|_{H^s}, \nu, T)\) for every \(0 \le T < T_*\) and \(T \mapsto C_*(\|u_0\|_{H^s}, \nu, T)\) is bounded on every interval \([0, T_0]\); (c) there is a real function \(C_*\) of three real variables such that \(\int_0^t \|S(\tau)\|_{L^\infty}\,d\tau \le C_*(\|u_0\|_{H^s}, \nu, T)\) for every real \(T\) and every \(t\) with \(0 \le t \le T\) and \(t < T_*\). In (b) and (c), \(C_*\) may be chosen after \((u, p)\).
```

### `FormBUniformReduction` (LOCKED; library `NSFormB`, lock file `truth-gate-formb.lock.json`)

* paper: `docs/FORMB_READINGS.md`, sha256 `02943bcd3a5a38cfc4b21e8ece3f48117dff3d33fdac5f7815fe8017662ce68c`
* section: 3. Uniform reading
* formal proof: `NSFormB.formB_uniform_reduction` (`NSFormB/Uniform.lean`)
* public theorem(s): `NSFormB.formB_uniform_reduction_paper` (`NSFormB/Public.lean`)
* scope: conditional. One `C_*` fixed before the data. (i) Uniform Form B up to every horizon
  (`FormBUniform`, OPEN) gives `T* = ∞` and global `C^∞` solutions for all smooth periodic data,
  with no condition on `C_*`. (ii) The same from uniform Form B (`FormBUniformAlong`, OPEN) with
  the named hypothesis that `C_*(d, ν, ·)` is bounded on bounded intervals for every `d`. Not
  Clay (B).
* transcription: APPROVED UNDER STANDING RULE OF 2026-12-15.

Verbatim quote:

```
Let \(\nu > 0\) and \(s \in \mathbb{R}\), and let \(C_*\) be one real function of three real variables, fixed before the data. For a smooth, divergence-free, \(\mathbb{Z}^3\)-periodic velocity field \(u_0\), let \(T_*(u_0)\) be the supremum of the times \(T\) for which a smooth \(\mathbb{Z}^3\)-periodic solution of the unmodified, unforced incompressible Navier–Stokes equations with datum \(u_0\) exists on \([0, T]\), and call \((u, p)\) a maximal solution from \(u_0\) if it is such a solution on \([0, T]\) for every \(0 < T < T_*(u_0)\). Write \(\|S(t)\|_{L^\infty} = \sup_x \|S(t,x)\|\) with \(S = \tfrac12(\nabla u + (\nabla u)^\top)\) and \(\|\cdot\|\) the operator norm. (i) Suppose that uniform Form B holds: for every such \(u_0\), every maximal solution \((u, p)\) from \(u_0\), every real \(T\) and every \(t\) with \(0 \le t \le T\) and \(t < T_*(u_0)\), \(\int_0^t \|S(\tau)\|_{L^\infty}\,d\tau \le C_*(\|u_0\|_{H^s}, \nu, T)\). Then for every such \(u_0\): \(T_*(u_0) = \infty\), a maximal solution from \(u_0\) exists, and every maximal solution \((u, p)\) from \(u_0\) is \(C^\infty\) on \([0, \infty) \times \mathbb{R}^3\) and is a \(\mathbb{Z}^3\)-periodic solution of the Navier–Stokes equations with datum \(u_0\) on \([0, \infty)\). (ii) The same conclusion holds if instead, for every such \(u_0\), every maximal solution \((u, p)\) from \(u_0\) and every \(0 \le T < T_*(u_0)\), \(\int_0^T \|S(t)\|_{L^\infty}\,dt \le C_*(\|u_0\|_{H^s}, \nu, T)\), and for every real \(d\) the function \(T \mapsto C_*(d, \nu, T)\) is bounded on every interval \([0, T_0]\).
```

## What fails the gate (and therefore `lake build`)

`NS_Millennium_Proof.lean` runs `#eval TruthGate.runTruthGate "truth-gate.lock.json"` during
`lake build`, next to the kernel axiom audit. The build fails on any of:

| code | meaning |
|---|---|
| `NO_SEMANTICS_IMPORT` | the Semantics module is not imported by the root, or not directly by a module declaring a public theorem |
| `MISSING` / `SHAPE` | a lock declaration is missing, or the correspondence is not `formal_claim ↔ paper_claim` |
| `ALIAS` | `paper_claim` reaches a formal-side constant, or shares a project constant with it outside the declared vocabulary |
| `RFL` / `TRIVIAL` | the correspondence is `rfl`/`Iff.rfl`, or the two claims are definitionally equal |
| `SORRY` / `NATIVE_DECIDE` / `AXIOM` | `sorry`/`admit`, `native_decide`, or any axiom beyond `propext`, `Classical.choice`, `Quot.sound` |
| `HASH` / `PAPER_SHA` / `QUOTE` | a locked statement changed, the paper changed, or the quote is not in the paper |
| `UNTRANSPORTED` | a public theorem is not `intended_correspondence.mp <formal proof>` with type `paper_claim` |
| `UNREGISTERED` | some other theorem concludes a headline Clay proposition or a locked claim |
| `DRIFT` | the paper's English claim is not what Lean proves; red until the author decides |

Not a failure: `TODO` (status `unformalized`). A paper claim whose Lean formalization has not been written yet is work to do, not DRIFT: formalize it and rerun `lake build`. It never reports PASS, certifies nothing, and may not export a public theorem or name a formal proof (that is a `SHAPE` failure). DRIFT is for a claim the kernel shows Lean does not prove as stated.

A mismatch keeps the gate red and is reported. It is never patched: never weaken `paper_claim`,
drop a hypothesis, or redefine it to match the formal side.

## Running it

```
lake exe cache get                       # never rebuild Mathlib
lake env lean scripts/SemanticsLock.lean # observation pass + gate + axioms (uncached)
bash scripts/truth-gate-tests/run.sh     # negative fixtures: each broken lock must be red
bash scripts/verify-lock.sh              # everything, including lake build
```

Lake does not hash `truth-gate.lock.json` or the papers, so a locally cached root module can
keep a stale pass; `scripts/SemanticsLock.lean` always re-runs the gate, and CI builds from a
clean checkout.

## Observation first

Before any tactic on a public obligation, or any public text about one, run
`#check NS_Millennium_Proof.Semantics.<Lock>.intended_correspondence` and
`#print NS_Millennium_Proof.Semantics.<Lock>.paper_claim` (step 1 of
`scripts/SemanticsLock.lean`). Public text (titles, abstracts, READMEs, Zenodo records) states
exactly the locked `paper_claim`, the locked commit, the toolchain, the `#print axioms` output and
one rebuild command.
