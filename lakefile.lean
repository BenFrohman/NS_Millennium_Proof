/-
Copyright (c) 2026 Benjamin Stanley Frohman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Benjamin Stanley Frohman
-/

import Lake

/-!
# lakefile

Machine-checked Lean 4 module.
-/

open Lake DSL

package NS_Millennium_Proof where
  leanOptions := #[
    ⟨`pp.unicode.fun, true⟩,
    ⟨`autoImplicit, false⟩,
    ⟨`relaxedAutoImplicit, false⟩
  ]

-- Current stable pin for Clay submission (reproducible, kernel-clean):
-- Lean 4.30.0-rc1 + Mathlib @ v4.30.0-rc1 (official tag).
-- Novel core must remain free of `Lean.trustCompiler`.
require mathlib from git "https://github.com/leanprover-community/mathlib4.git" @ "v4.30.0-rc1"

-- Real periodic Navier–Stokes solution class, maximal time, local existence, uniqueness and the
-- proved Beale–Kato–Majda criterion (same Lean and Mathlib pin). Used only by the `NSFormB`
-- library below: its `NavierStokes3D` names clash with `NS_Millennium_Proof/Modules`, so it is
-- never imported into the `NS_Millennium_Proof` library.
require PeriodicNSContinuation from git
  "https://github.com/BenFrohman/periodic-ns-classical-continuation.git" @ "f2efd9370ce77e599426b11b63ba8b06779989b6"

-- Reusable, Mathlib-oriented lemmas as a standalone target so downstream
-- projects can depend on just the general results without the novel core:
--   lake build ForMathlib
lean_lib ForMathlib where
  roots := #[`ForMathlib]
  globs := #[.one `ForMathlib, .submodules `ForMathlib]

@[default_target]
lean_lib NS_Millennium_Proof where
  roots := #[`NS_Millennium_Proof]
  -- Restored proof modules (Benjamin Stanley Frohman, 2026-08-26).
  -- Top-level `Modules/` copies match `NS_Millennium_Proof/Modules/` (CI structure check).
  -- Skeleton (`import Mathlib`) and Widgets (ProofWidgets) stay in-tree but out of
  -- the default target so `lake build` remains kernel-passable.
  globs := #[
    .one `NS_Millennium_Proof,
    .submodules `NS_Millennium_Proof.Modules,
    .submodules `NS_Millennium_Proof.Definitions
  ]
  -- The library uses Lean's module system (§5 of the Language Reference).
  -- Individual .lean files are prefixed with `module` and use `public import` / `public meta import`
  -- to control public API vs private implementation and meta-phase code (widgets, tactics).
  -- This enables faster incremental builds and clearer separation of the novel geometric core
  -- (public theorems) from classical black boxes (implementation details).
set_option linter.unusedVariables false
set_option linter.unusedVariables false

-- Form B in the strain norm for the real maximal periodic solution (Truth Gate lock
-- `FormBStrainReduction`, `truth-gate-formb.lock.json`, checked in-build by `NSFormB.lean`).
@[default_target]
lean_lib NSFormB where
  roots := #[`NSFormB]
  globs := #[.andSubmodules `NSFormB]
