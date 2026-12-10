/-
Copyright (c) 2026 Benjamin Stanley Frohman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Benjamin Stanley Frohman
-/

import NSFormB.LogMax
import NSFormB.Semantics

/-!
# Public theorem of the Truth Gate lock `FormBStrainReduction`

The official conditional theorem in the strain norm, for the real maximal smooth periodic
solution of the unmodified Navier–Stokes equations, in the exact form of
`docs/OFFICIAL_CONDITIONAL_THEOREM.md` (section "Lean-checked statement"). Form B is the only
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
