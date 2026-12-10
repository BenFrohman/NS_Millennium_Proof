# Official Conditional Theorem (Form B of H1) — November 2026

**Author:** Benjamin Stanley Frohman
**ORCID:** [0009-0006-7068-3718](https://orcid.org/0009-0006-7068-3718)
**Status:** Conditional. Form B / H1 is an **open** hypothesis. This document does **not** claim a solution of the Clay Navier–Stokes problem.
**Companion notes:** [STATUS-FORM-B-2026-11-23.md](../STATUS-FORM-B-2026-11-23.md), [LYAPUNOV_CUBIC_SINK_STATUS.md](LYAPUNOV_CUBIC_SINK_STATUS.md), [TETHER_CONDITIONAL_SPINE.md](TETHER_CONDITIONAL_SPINE.md), [HISTORY.md](../HISTORY.md).

This is the official proposed theorem for unmodified 3D incompressible Navier–Stokes on \(\mathbb{T}^3\), recorded so that the statement, the Lean names, and the open status stay aligned.

## The theorem (Form B \(\Rightarrow\) global regularity)

The theorem of this note is the statement locked as `FormBStrainReduction` in the section "Lean-checked statement" below, which is reproduced there verbatim. In short: let \(\nu > 0\) and \(s > 5/2\), let \(u_0\) be smooth, divergence-free and \(\mathbb{Z}^3\)-periodic, and let \((u, p)\) be the maximal smooth \(\mathbb{Z}^3\)-periodic solution of the unmodified, unforced incompressible Navier–Stokes equations with datum \(u_0\) on \([0, T_*)\). If Form B holds, \(\int_0^T \|S(t)\|_{L^\infty}\, dt \le C_*(\|u_0\|_{H^s}, \nu, T)\) for every \(0 \le T < T_*\), with \(C_*\) a real function of \(\|u_0\|_{H^s}\), \(\nu\) and \(T\) only that is bounded on every bounded time interval, then \(T_* = \infty\) and \((u, p)\) is a \(\mathbb{Z}^3\)-periodic solution that is \(C^\infty\) on \([0, \infty) \times \mathbb{R}^3\).

Form B is an **open** hypothesis, so this is a conditional theorem. It is not a solution of the Clay Navier–Stokes problem. The log-maximum inequality, Beale–Kato–Majda, local existence and the \(C^\infty\) conclusion are proved in Lean. The data are smooth; rough \(H^s\) data are not covered.

### Definition 1 (H1), final form

This is Definition 1 of the note "The log-maximum identity and the type of H1", revision of 18 September 2026, 14:44 CDT. It replaces the 14:25 CDT wording "H1 is any of the following three estimates", which listed Forms A, B and C without the three conditions below.

H1 is a bound on the scalar function \(t \mapsto \|S(t)\|_{L^\infty}\) that the integrated log-maximum inequality can use. When the bound is written through a space \(X\), three conditions hold at once:

1. \(\|S(t)\|_{L^\infty} \le C_*(\|u_0\|_{H^s}, \nu)\, \|\omega(t)\|_X\);
2. \(C_*\) does not contain \(M(t)\);
3. \(\int_0^T \|\omega\|_X\, dt\) is already controlled by energy or by the data, so the right-hand side of the log-maximum inequality is data-only.

Form B (the integral of \(\|S\|_{L^\infty}\), above), Form C (\(\|S(t)\|_{L^\infty} \le C_*(\|u_0\|_{H^s}, \nu)\) for all \(t\)) and Form A (a factorization through \(X\) with conditions 1 to 3) are realizations of the same type. The bound \(\|S\|_{L^\infty} \le C M\) is not a realization that helps: with \(X = L^\infty\), condition 3 asks for a data-only bound on \(\int_0^T M\, dt\), which is what Beale–Kato–Majda needs and is the estimate to be proved, so using it would be circular. Condition 2 excludes constants that carry \(M(t)\).

### Lean-checked statement

Let \(\nu > 0\) and \(s > 5/2\). Let \(u_0\) be a smooth, divergence-free, \(\mathbb{Z}^3\)-periodic velocity field (so \(u_0 \in H^s(\mathbb{T}^3)\)). Let \(T_*\) be the supremum of the times \(T\) for which a smooth \(\mathbb{Z}^3\)-periodic solution of the unmodified, unforced incompressible Navier–Stokes equations with datum \(u_0\) exists on \([0, T]\), and let \((u, p)\) be such a solution on \([0, T]\) for every \(0 < T < T_*\). Write \(\|S(t)\|_{L^\infty} = \sup_x \|S(t,x)\|\) with \(S = \tfrac12(\nabla u + (\nabla u)^\top)\) and \(\|\cdot\|\) the operator norm. Suppose that Form B holds: \(\int_0^T \|S(t)\|_{L^\infty}\,dt \le C_*(\|u_0\|_{H^s}, \nu, T)\) for every \(0 \le T < T_*\), where \(C_*\) is a real function of \(\|u_0\|_{H^s}\), \(\nu\) and \(T\) only that is bounded on every bounded time interval. Then \(T_* = \infty\), \(u\) and \(p\) are \(C^\infty\) on \([0, \infty) \times \mathbb{R}^3\), and \((u, p)\) is a \(\mathbb{Z}^3\)-periodic solution of the Navier–Stokes equations with datum \(u_0\) on \([0, \infty)\).

Lean: `NSFormB.global_of_formB_strain_real` in `NSFormB/LogMax.lean`, locked as `FormBStrainReduction` in `NSFormB/Semantics.lean` and `truth-gate-formb.lock.json` (public theorem `NSFormB.global_of_formB_strain_kato_paper`). The solutions are the real smooth periodic solutions of the unmodified Navier–Stokes equations from the companion library [periodic-ns-classical-continuation](https://github.com/BenFrohman/periodic-ns-classical-continuation) (`IsPeriodicSmoothSolutionOn`, `periodicTstar`, `IsPeriodicMaximalSolution`), which Lean pins at commit `f2efd9370ce77e599426b11b63ba8b06779989b6`. A maximal solution exists (`NSFormB.exists_maximal_solution`).

What is proved, and what is still assumed:

- **Proved, no longer a hypothesis.** The log-maximum inequality \(M(T) \le M(0)\exp\int_0^T \|S(t)\|_{L^\infty}\,dt\) for every \(0 \le T < T_*\), with \(M(t) = \sup_x |\omega(t,x)|\) and \(\omega = \nabla \times u\) (`NSFormB.LogMax.logMaximumInequalityAlong_of_maximal`): a first-touching argument for \(M^2\) against \((M(0)^2+\varepsilon)\exp(2\int_0^t \|S\|_{L^\infty} + \varepsilon t)\), using the vorticity equation at a spatial maximum of \(|\omega|\), where \(\nabla|\omega|^2 = 0\), \(\langle \omega, \Delta\omega\rangle \le 0\) and \(\langle \omega, (\nabla u)\omega\rangle = \langle \omega, S\omega\rangle \le \|S\|\,|\omega|^2\). Beale–Kato–Majda: if \(T_*\) is finite, \(\int_0^{T_*} M\,dt = \infty\) along the maximal solution (`periodicBKMCriterion`). Local existence, \(T_* > 0\) (`periodicLocalExistence_of_nonneg`). Continuity of \(M\) on \([0, T_*)\) (`periodicSupNormContinuity`). The \(C^\infty\) conclusion on \([0,\infty) \times \mathbb{R}^3\) (`isPeriodicSmoothSolution_of_forall_horizon`).
- **Removed, not needed.** The bound on \(M(0)\) by a function of the data: \(M(0)\) is a finite number for each solution, and that is all the argument uses. The requirement that \(C_*\) be nondecreasing in \(T\), and the integrability of \(\|S(t)\|_{L^\infty}\).
- **Still a named hypothesis.** Only Form B itself (`FormBAlong`), which is open. The earlier form of this theorem with the log-maximum inequality as a named hypothesis (`LogMaximumInequalityAlong`) is kept as `NSFormB.global_of_formB_strain_kato` in `NSFormB/Basic.lean`; it is weaker and is not locked.
- **Condition on \(C_*\).** \(C_*\) must be bounded on every bounded time interval (`ConstantLocallyBounded`). Without it Form B gives no bound near a finite \(T_*\), because \(C_*(\cdot, \cdot, T)\) could tend to \(\infty\) as \(T \to T_*\). The argument in "Why this implication is classical" below needs a bound up to \(T_*\).
- **Data class.** The data are smooth, divergence-free and \(\mathbb{Z}^3\)-periodic, so they lie in \(H^s\) for every \(s\). Rough \(H^s\) data with \(s > 5/2\) that are not smooth are not covered, since the library has no \(H^s\) mild-solution theory. \(\|u_0\|_{H^s}\) is the Fourier norm \(\bigl(\sum_{k,i} (1+|k|^2)^s |\hat u_{0,k,i}|^2\bigr)^{1/2}\) on the unit cell.

Form B is open, so this is a conditional theorem. It is not a solution of the Clay problem.

#### Earlier abstract version (kept as a separate, weaker theorem)

Suppose that along every solution the log-maximum inequality holds in the exponentiated form \(M(T) \le M(0)\exp\int_0^T \|S(t)\|_{L^\infty}\,dt\), that \(M(0)\) is bounded by a function of the initial datum, that the Beale–Kato–Majda criterion holds, and that Form B holds with a nondecreasing constant \(C_*(\|u_0\|_{H^s}, \nu, T)\) that depends on nothing else and with \(\|S(t)\|_{L^\infty}\) integrable on \([0,T]\) for every \(T < T_*\). Then \(T_* = \infty\) for every solution.

Lean: `NavierStokes.FormB.global_of_formB_strain` in `NS_Millennium_Proof/Modules/FormBConditional.lean`, lock `FormBStrainReductionAbstract` (Lean namespace `NS_Millennium_Proof.Semantics.FormBStrainReduction`) in `NS_Millennium_Proof/Semantics.lean`. Here the log-maximum inequality, the Sobolev bound on \(M(0)\), Beale–Kato–Majda and Form B are all explicit hypotheses, and the solutions are an abstract record (`StrainInterface`), not tied to the Navier–Stokes equations. It is kept for the record and is weaker than the statement above. Condition 1 to 3 of Definition 1 are the structure `H1Realization`, with `strain_integral_le_of_h1Realization` showing that they bound \(\int_0^T \|S\|_{L^\infty}\) by a data-only constant. The earlier Lean names `FormB` and `FormBSup` in the same file bound the vorticity integral \(\int_0^T \|\omega\|\, dt\) (Besov and \(L^\infty\) norm). They are a different quantity from Form B above.

### Why this implication is classical

The vorticity of the unmodified equations satisfies the transport-diffusion equation, and stretching reduces to \(S\omega\). The log-maximum identity is

\[
\frac{d}{dt}\log M(t) \le \|S(t)\|_{L^\infty}.
\]

Integration and Form B keep \(M(t)\) finite on every compact subinterval of \([0,T_*)\). One-directional Beale–Kato–Majda then forces \(T_* = \infty\). Parabolic regularity bootstraps to \(C^\infty\).

Form B is an explicit hypothesis and is **not proved**. It remains open.

### Known regimes, and what is still open

- Fujita–Kato small data in \(\dot H^{1/2}\) satisfy Form B.
- Short-time local existence is controlled by \(\|u_0\|_{H^s}\), so Form B holds on a short interval.
- Unconditional Form B for arbitrary large data on arbitrary finite intervals is **open**.

The integral \(\int_0^T \|S(t)\|_{L^\infty}\,dt\) is finite on compact subintervals of the existence interval by continuity of the Kato solution, but that finiteness is solution-dependent and does not supply a data-only constant \(C_*\).

## Geometric layer: recovers the unmodified vorticity equation, does not imply Form B

The Frohmanian tether is the bilinear correction

\[
B(F,G) = -\kappa \int_{\mathbb{T}^3} |\omega|^2 \Bigl( \Pi_u \frac{\delta F}{\delta\omega} \cdot \Pi_u \frac{\delta G}{\delta\omega} \Bigr)\, dV
\]

with \(\kappa = C_{\mathrm{CZ}}(3) = 3/2\), and with \(\Pi_u\) the projector appearing in the velocity slot (C2). The geometric package — degeneracy \(B(F,H)\equiv 0\) on the kinetic-energy Hamiltonian, coadjoint invariance, the metriplectic/MWR reduction, and the 5-step canonicity of the lowest-degree polynomial-in-\(\omega\) correction — is intended to recover the unmodified vorticity equation. That geometric layer **does not currently imply Form B non-circularly**. The critical analytic estimates remain named open hypotheses (or, in older archived modules only, `sorry`).

Live Lean names for the \(\kappa = 3/2\) algebra, in `ForMathlib/NS/Tether.lean` (namespace `NS.FrohmanianTether`):

- `CalderonZygmundConstant3D` (definition: prefactor times area of \(S^2\))
- `CalderonZygmundConstant3D_eq_three_halves` : `CalderonZygmundConstant3D = 3/2`
- `CalderonZygmundConstant3D_ne_one`, `CalderonZygmundConstant3D_pos`
- `kappa` (notation `κ`), `kappa_eq_three_halves`, `kappa_ne_one`, `kappa_pos`

The kernel \(A(\theta,\omega)\) identification of the Biot–Savart strain kernel is recorded in that same file as `biotSavartStrainKernelPrefactor` (the Constantin–Fefferman / Majda–Bertozzi prefactor \(3/(8\pi)\)). The Iteration 11 \(\kappa=3/2\) ledger PDF named in the handoff was **not found** (see [official-conditional-theorem/PROVENANCE.md](official-conditional-theorem/PROVENANCE.md)).

Degeneracy on the kinetic-energy Hamiltonian is the live theorem `tetherKernel_degenerates_on_kinetic_energy` in `Modules/SymplecticTether.lean`. The name `tether_preserves_casimir`, which appears in the README scope list, **is not a Lean declaration** in this repository. Closest live names include `tetherKernel_nondegenerate_on_casimir_defect`, `casimir_const_on_orbit`, `casimir_invariant`, and `HelicityCasimir`.

## Lean scaffolding (checked on `origin/main` at the start of this note)

`Modules/ClayStatements.lean`:

- `FrohmanianTetherClosingBound` and `BKMClosingCriterion` are `def … : Prop` (open targets, not theorems).
- `frohmanian_global_regularity_of_closing_bound` and `bkm_of_closing_bound` take the closing bound as an explicit hypothesis.
- `Clay_A` and `Clay_B_exact` are likewise open `def … : Prop`.

`Modules/MainTheorem.lean` / `NS_Millennium_Proof/Modules/HighSetDepletionAndBKM.lean`:

- `UniformVorticityEnvelopeBound` is an `abbrev` for an assumed uniform ceiling (not a differential inequality).
- `DirectionCurvatureBound` is a historical alias of that envelope.
- `CubicVorticityDifferentialBound` is the actual cubic-rate predicate on \(M(t)\); it is assumed, not derived from the unforced PDE.
- `clay_reduces_to_uniform_vorticity_envelope` is the proved reduction: if the envelope and `PeriodicBKMContinuation` hold for every \(\nu > 0\), then `Clay_B_exact` holds. Both premises stay open.

`FrohmanianTetherRate` and `FrohmanianTetherBound` exist as `abbrev`/`def` of `Prop` in `Modules/SymplecticTether.lean` (and related modules). `frohmanian_tether_theorem` takes such hypotheses; it is not an unconditional regularity theorem.

`IsPeriodicSmoothSolution` is defined in `Modules/ClayStatements.lean` (and `Modules/NS_Equations.lean`).

### Uniqueness-binder issue (does not fill Form B)

`Modules/ClayStatements.lean` records that the library's uniqueness binder, as originally written, is unsatisfiable at \(u_0 = 0\): a spatially smooth step field can meet an unpatched `NS_PDE` predicate because Mathlib `deriv` is \(0\) off the differentiability set. That is a formalization issue. It does **not** prove or discharge the strain-integral bound. See `library_huniq_unsatisfiable_at_zero` and the surrounding audit section. The Clay-facing class is `IsPeriodicSmoothSolution`.

### Named remainders (stay open; never fake-closed)

Hypothesis binders, not standalone declarations: `hIdent`, `hRiccati`. Classical local-theory binders used by `global_regularity_for_NS` include `KatoLocalWitness` / `hKato`, `PhysicalBKMContinuationCriterionFor` / `hcrit`, and uniqueness `huniq`. `PeriodicBKMContinuation` is a named open `Prop`.

`tethered_jacobi_identity` is a two-line implication: if `hident` and `hvanish` hold, the Jacobiator is zero. It does not by itself prove that the cyclic integrand vanishes. The name `h_cyclic_integrand_zero` appears in comments and in older notes; it is **not** a Lean declaration.

## April 2026 manuscript

The April 2026 manuscript's claim of (unconditional) global regularity is **superseded** and is corrected to this conditional statement. The manuscript itself is not deleted; it remains in the historical record and in companion repositories. See the 2026-11-23 entry in [HISTORY.md](../HISTORY.md).

## Artifacts

The cover PDF is archived at [official-conditional-theorem/00_COVER_Official_Proposed_Theorem.pdf](official-conditional-theorem/00_COVER_Official_Proposed_Theorem.pdf). The Iteration 11 tex/PDF pack, the H1-trials PDF, and the \(\kappa=3/2\) stretching-remainders ledger were not found on this computer, on Google Drive (exact filename search), or in GitHub code search. They are listed in the provenance file rather than reconstructed.

Update, 9 December 2026: the author has since supplied the 12 September 2026 H1 trials notes (v0.2), the Iteration 11 κ = 32 ledger and the other files of the 18 September 2026 bundle. They are background documents, not kernel-checked results. Only the "Kappa32 Stretching Remainders" tex/PDF is still missing.

No Clay solution is claimed.
