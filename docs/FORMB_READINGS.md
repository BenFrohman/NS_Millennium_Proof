# Form B: the corrected statements (per-solution reading, uniform reading)

**Author:** Benjamin Stanley Frohman
**ORCID:** [0009-0006-7068-3718](https://orcid.org/0009-0006-7068-3718)
**Status:** Conditional. Form B is an **open** hypothesis. This document does **not** claim a solution of the Clay Navier–Stokes problem.
**Date:** 10 December 2026 (America/Chicago).

This document is the paper of record for the three Truth Gate locks of the `NSFormB` library
(`truth-gate-formb.lock.json`). It corrects the wording of the earlier statement in
[OFFICIAL_CONDITIONAL_THEOREM.md](OFFICIAL_CONDITIONAL_THEOREM.md), section "Lean-checked statement".
That wording said that \(C_*\) is "a real function of \(\|u_0\|_{H^s}\), \(\nu\) and \(T\) only". The Lean
theorem fixes one datum and one solution first and only then quantifies over \(C_*\), so \(C_*\) may
depend on the solution. Read that way, Form B for one solution is equivalent to \(T_* = \infty\) for
that solution (statement 2 below). The reading in which one \(C_*\) is fixed before all data is
statement 3. Each statement is reproduced verbatim from its lock.

## 1. Per-solution statement (lock `FormBStrainReduction`)

Let \(\nu > 0\) and \(s > 5/2\). Let \(u_0\) be a smooth, divergence-free, \(\mathbb{Z}^3\)-periodic velocity field (so \(u_0 \in H^s(\mathbb{T}^3)\)). Let \(T_*\) be the supremum of the times \(T\) for which a smooth \(\mathbb{Z}^3\)-periodic solution of the unmodified, unforced incompressible Navier–Stokes equations with datum \(u_0\) exists on \([0, T]\), and let \((u, p)\) be such a solution on \([0, T]\) for every \(0 < T < T_*\). Write \(\|S(t)\|_{L^\infty} = \sup_x \|S(t,x)\|\) with \(S = \tfrac12(\nabla u + (\nabla u)^\top)\) and \(\|\cdot\|\) the operator norm. Suppose that Form B holds: \(\int_0^T \|S(t)\|_{L^\infty}\,dt \le C_*(\|u_0\|_{H^s}, \nu, T)\) for every \(0 \le T < T_*\), where \(C_*\) is a real function of three real variables, evaluated at \((\|u_0\|_{H^s}, \nu, T)\), that may be chosen after \((u, p)\) and is bounded in \(T\) on every bounded time interval. Then \(T_* = \infty\), \(u\) and \(p\) are \(C^\infty\) on \([0, \infty) \times \mathbb{R}^3\), and \((u, p)\) is a \(\mathbb{Z}^3\)-periodic solution of the Navier–Stokes equations with datum \(u_0\) on \([0, \infty)\).

Lean: `NSFormB.global_of_formB_strain_real` (`NSFormB/LogMax.lean`); public theorem
`NSFormB.global_of_formB_strain_kato_paper`.

## 2. Per-solution reading: Form B for one solution is equivalent to \(T_* = \infty\) (lock `FormBPerSolutionEquivalence`)

Let \(\nu > 0\) and \(s \in \mathbb{R}\). Let \(u_0\) be a smooth, divergence-free, \(\mathbb{Z}^3\)-periodic velocity field, let \(T_*\) be the supremum of the times \(T\) for which a smooth \(\mathbb{Z}^3\)-periodic solution of the unmodified, unforced incompressible Navier–Stokes equations with datum \(u_0\) exists on \([0, T]\), and let \((u, p)\) be such a solution on \([0, T]\) for every \(0 < T < T_*\). Write \(\|S(t)\|_{L^\infty} = \sup_x \|S(t,x)\|\) with \(S = \tfrac12(\nabla u + (\nabla u)^\top)\) and \(\|\cdot\|\) the operator norm. Then (b) holds if and only if (a) holds, and (c) holds if and only if (a) holds, where: (a) \(T_* = \infty\); (b) there is a real function \(C_*\) of three real variables such that \(\int_0^T \|S(t)\|_{L^\infty}\,dt \le C_*(\|u_0\|_{H^s}, \nu, T)\) for every \(0 \le T < T_*\) and \(T \mapsto C_*(\|u_0\|_{H^s}, \nu, T)\) is bounded on every interval \([0, T_0]\); (c) there is a real function \(C_*\) of three real variables such that \(\int_0^t \|S(\tau)\|_{L^\infty}\,d\tau \le C_*(\|u_0\|_{H^s}, \nu, T)\) for every real \(T\) and every \(t\) with \(0 \le t \le T\) and \(t < T_*\). In (b) and (c), \(C_*\) may be chosen after \((u, p)\).

Lean: `NSFormB.formB_perSolution_equivalence` (`NSFormB/Uniform.lean`); public theorem
`NSFormB.formB_perSolution_equivalence_paper`. In the direction (a) to (b) and (a) to (c) the function
\(C_*\) is built from the solution, \(C_*(\cdot, \cdot, T) = \int_0^T \|S(t)\|_{L^\infty}\,dt\) (or its value
at \(\max(T, 1)\)), so it is not a function of the data norm alone.

## 3. Uniform reading: one \(C_*\) fixed before the data (lock `FormBUniformReduction`)

Let \(\nu > 0\) and \(s \in \mathbb{R}\), and let \(C_*\) be one real function of three real variables, fixed before the data. For a smooth, divergence-free, \(\mathbb{Z}^3\)-periodic velocity field \(u_0\), let \(T_*(u_0)\) be the supremum of the times \(T\) for which a smooth \(\mathbb{Z}^3\)-periodic solution of the unmodified, unforced incompressible Navier–Stokes equations with datum \(u_0\) exists on \([0, T]\), and call \((u, p)\) a maximal solution from \(u_0\) if it is such a solution on \([0, T]\) for every \(0 < T < T_*(u_0)\). Write \(\|S(t)\|_{L^\infty} = \sup_x \|S(t,x)\|\) with \(S = \tfrac12(\nabla u + (\nabla u)^\top)\) and \(\|\cdot\|\) the operator norm. (i) Suppose that uniform Form B holds: for every such \(u_0\), every maximal solution \((u, p)\) from \(u_0\), every real \(T\) and every \(t\) with \(0 \le t \le T\) and \(t < T_*(u_0)\), \(\int_0^t \|S(\tau)\|_{L^\infty}\,d\tau \le C_*(\|u_0\|_{H^s}, \nu, T)\). Then for every such \(u_0\): \(T_*(u_0) = \infty\), a maximal solution from \(u_0\) exists, and every maximal solution \((u, p)\) from \(u_0\) is \(C^\infty\) on \([0, \infty) \times \mathbb{R}^3\) and is a \(\mathbb{Z}^3\)-periodic solution of the Navier–Stokes equations with datum \(u_0\) on \([0, \infty)\). (ii) The same conclusion holds if instead, for every such \(u_0\), every maximal solution \((u, p)\) from \(u_0\) and every \(0 \le T < T_*(u_0)\), \(\int_0^T \|S(t)\|_{L^\infty}\,dt \le C_*(\|u_0\|_{H^s}, \nu, T)\), and for every real \(d\) the function \(T \mapsto C_*(d, \nu, T)\) is bounded on every interval \([0, T_0]\).

Lean: `NSFormB.formB_uniform_reduction` (`NSFormB/Uniform.lean`); public theorem
`NSFormB.formB_uniform_reduction_paper`.

## Local boundedness of \(C_*\)

Part (i) of statement 3 and part (c) of statement 2 use no boundedness hypothesis on \(C_*\). The
integral bound is asked for every horizon \(T\), including \(T \ge T_*\), over the times
\(t \le T\) with \(t < T_*\); at a finite \(T_*\) the single real number \(C_*(\|u_0\|_{H^s}, \nu, T_*)\)
then bounds \(\int_0^t \|S\|_{L^\infty}\) for all \(t < T_*\). This is not a weaker hypothesis at the same
\(C_*\): it adds the horizons \(T \ge T_*\). As existence statements for one solution, (b) and (c) are
both equivalent to (a), so neither is stronger than the other there. The bound is stated for
\(t \le T\) and not as an integral up to \(\min(T, T_*)\) because in Lean the integral of a function
that is not integrable is \(0\), which would make an endpoint form hold trivially in exactly the
blow-up case. Statement 1 and part (ii) of statement 3 keep the boundedness of \(C_*\) as an explicit
hypothesis.

## Scope

- Form B, in either reading, is **open** for arbitrary large data. Nothing here solves Clay Statement (B).
- The data are smooth, divergence-free and \(\mathbb{Z}^3\)-periodic. Rough \(H^s\) data are not covered.
- Statements 2 and 3 hold for every real \(s\): the data are smooth, and \(s\) only selects the norm at
  which \(C_*\) is evaluated. Statement 1 keeps \(s > 5/2\) as in its original form.
- \(\|u_0\|_{H^s}\) is the Fourier norm \(\bigl(\sum_{k,i} (1+|k|^2)^s |\hat u_{0,k,i}|^2\bigr)^{1/2}\) on the unit
  cell.
