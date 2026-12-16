/-
Copyright (c) 2026 Benjamin Stanley Frohman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Benjamin Stanley Frohman
-/

import NSFormB.LogMax
import NSFormB.Semantics

/-!
# Public theorems of the Truth Gate locks of `truth-gate-formb.lock.json`

The official conditional theorem in the strain norm, for the real maximal smooth periodic
solution of the unmodified Navier–Stokes equations, in the exact form of
`docs/FORMB_READINGS.md` (section 1), and the two readings of Form B (sections 2 and 3). Form B is the only
open named hypothesis. The log-maximum inequality, Beale–Kato–Majda, local existence and the `C^∞`
conclusion are proved. This is not Clay (B).
-/

/-- **Official conditional theorem (strain form, real solutions).** Type:
`NSFormB.Semantics.FormBStrainReduction.paper_claim`, by transport across the Truth Gate lock
`FormBStrainReduction`. -/
theorem NSFormB.global_of_formB_strain_kato_paper :
    NSFormB.Semantics.FormBStrainReduction.paper_claim :=
  NSFormB.Semantics.FormBStrainReduction.intended_correspondence.mp
    @NSFormB.global_of_formB_strain_real

#print axioms NSFormB.global_of_formB_strain_kato_paper

/-- **Per-solution reading.** For one maximal solution, with `C*` chosen after the solution, Form B
(with a locally bounded `C*`, or up to every horizon) holds if and only if `T* = ∞`. Type:
`NSFormB.Semantics.FormBPerSolutionEquivalence.paper_claim`, by transport across the Truth Gate lock
`FormBPerSolutionEquivalence`. -/
theorem NSFormB.formB_perSolution_equivalence_paper :
    NSFormB.Semantics.FormBPerSolutionEquivalence.paper_claim :=
  NSFormB.Semantics.FormBPerSolutionEquivalence.intended_correspondence.mp
    @NSFormB.formB_perSolution_equivalence

#print axioms NSFormB.formB_perSolution_equivalence_paper

/-- **Uniform reading.** One `C*` fixed before the data: uniform Form B gives `T* = ∞` and a global
`C^∞` solution for every smooth periodic datum. Form B is open, so this is conditional. Type:
`NSFormB.Semantics.FormBUniformReduction.paper_claim`, by transport across the Truth Gate lock
`FormBUniformReduction`. -/
theorem NSFormB.formB_uniform_reduction_paper :
    NSFormB.Semantics.FormBUniformReduction.paper_claim :=
  NSFormB.Semantics.FormBUniformReduction.intended_correspondence.mp
    @NSFormB.formB_uniform_reduction

#print axioms NSFormB.formB_uniform_reduction_paper
