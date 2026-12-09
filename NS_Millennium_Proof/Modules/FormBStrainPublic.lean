/-
Copyright (c) 2026 Benjamin Stanley Frohman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Benjamin Stanley Frohman
-/

import NS_Millennium_Proof.Modules.FormBConditional
import NS_Millennium_Proof.Semantics

/-!
# Public theorem of the Truth Gate lock `FormBStrainReduction`

The official conditional theorem in the strain norm, in the exact form of
`docs/OFFICIAL_CONDITIONAL_THEOREM.md` (section "Lean-checked statement"). The log-maximum
inequality, the Sobolev bound on `M(0)`, Beale–Kato–Majda and Form B are explicit named
hypotheses. None is proved here. None is an axiom. This is not Clay (B).
-/

/-- **Official conditional theorem (strain form).** Type:
`NS_Millennium_Proof.Semantics.FormBStrainReduction.paper_claim`, by transport across the Truth
Gate lock `FormBStrainReduction`. -/
theorem NavierStokes.FormB.global_of_formB_strain_paper :
    NS_Millennium_Proof.Semantics.FormBStrainReduction.paper_claim :=
  NS_Millennium_Proof.Semantics.FormBStrainReduction.intended_correspondence.mp
    NavierStokes.FormB.global_of_formB_strain

#print axioms NavierStokes.FormB.global_of_formB_strain_paper
