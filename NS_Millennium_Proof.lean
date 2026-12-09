/-
Copyright (c) 2026 Benjamin Stanley Frohman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Benjamin Stanley Frohman
-/

import Lean
import NS_Millennium_Proof.Semantics
import NS_Millennium_Proof.TruthGate
import NS_Millennium_Proof.Definitions.FrohmanianTether
import NS_Millennium_Proof.Modules.AnalyticPipeline
import NS_Millennium_Proof.Modules.Stage6Calculus
import NS_Millennium_Proof.Modules.MainTheorem
import NS_Millennium_Proof.Modules.ArnoldGeometric
import NS_Millennium_Proof.Modules.AssemblyGap
import NS_Millennium_Proof.Modules.Assumptions
import NS_Millennium_Proof.Modules.ClayStatements
import NS_Millennium_Proof.Modules.ClosureBlueprint
import NS_Millennium_Proof.Modules.CubicSourceCertificate
import NS_Millennium_Proof.Modules.ForMathlib.Projection
import NS_Millennium_Proof.Modules.ConditionalRegularity
import NS_Millennium_Proof.Modules.IndependentMajorant
import NS_Millennium_Proof.Modules.NS_Equations
import NS_Millennium_Proof.Modules.SymplecticTether
import NS_Millennium_Proof.Modules.SymplecticConstraint
import NS_Millennium_Proof.Modules.TetheredLyapunov
import NS_Millennium_Proof.Modules.TetherRateCounterexample
import NS_Millennium_Proof.Modules.HighSetDepletionAndBKM
import NS_Millennium_Proof.Modules.ShearSolution
import NS_Millennium_Proof.Modules.TorusStrainExclusion
import NS_Millennium_Proof.Modules.Uniqueness
import NS_Millennium_Proof.Modules.PlanSteps
import NS_Millennium_Proof.Modules.Combined
import NS_Millennium_Proof.Modules.ConcreteSDiff
import NS_Millennium_Proof.Modules.ScalingIdentities
import NS_Millennium_Proof.Modules.CeilingFromRate
import NS_Millennium_Proof.Modules.LyapunovDIStatus
import NS_Millennium_Proof.Modules.TracelessFourierSymbol
import NS_Millennium_Proof.Modules.Kato.SmallData
import NS_Millennium_Proof.Modules.FormBConditional
import NS_Millennium_Proof.Modules.FormBStrainPublic

/-!
# NS Millennium Proof — Frohmanian Symplectic Tether (Main Entry & Kernel Axiom Audit)

**Copyright (c) 2026 Benjamin Stanley Frohman. All rights reserved.**

Original work by Benjamin Stanley Frohman.

Lean 4 encoding of the Frohmanian Symplectic Tether conditional reduction for 3D
incompressible Navier–Stokes global regularity (`kappa`, `TetherKernel` / 𝔉𝕋, BKM,
`IsPhysicalNSSolution` non-vacuity, and uniqueness).

Compiling this root target (`lake build`) automatically executes the kernel-level
axiom and zero-`sorry` audit across all modules and fails the build if any
theorem depends on `sorryAx` or any axiom outside `[propext, Classical.choice, Quot.sound]`.
-/

export FrohmanianTether (TetheredBracket TetherKernel kappa)
export ConditionalRegularity (frohmanian_tether_theorem)

open Lean Elab Command in
#eval show CommandElabM Unit from do
  let env ← getEnv
  let mut stats : Std.HashMap Name (Nat × Nat) := {}
  let mut bad : Array String := #[]
  for (n, ci) in env.constants.toList do
    if n.isInternal then continue
    let some idx := env.getModuleIdxFor? n | continue
    let mod := env.header.moduleNames[idx.toNat]!
    unless (`NS_Millennium_Proof).isPrefixOf mod do continue
    unless ci matches .thmInfo _ do continue
    let axs ← liftCoreM <| Lean.collectAxioms n
    let nonstd := axs.filter (fun a => a ∉ [``propext, ``Classical.choice, ``Quot.sound])
    let (c, b) := stats.getD mod (0,0)
    stats := stats.insert mod (c+1, if nonstd.isEmpty then b else b+1)
    unless nonstd.isEmpty do bad := bad.push s!"{n} : {nonstd}"
  for (m,(c,b)) in stats.toList do logInfo s!"{m}: theorems={c} nonstandard={b}"
  for s in bad do logInfo s
  let total := stats.fold (fun acc _ (c, _) => acc + c) 0
  logInfo s!"TOTAL theorems={total} nonstandard={bad.size}"
  unless bad.isEmpty do throwError "axiom audit FAILED: {bad.size} theorem(s) use non-standard axioms"

/-! ## Truth Gate (semantics lock)

Fails the default `lake build` unless `NS_Millennium_Proof.Semantics` is imported, every public
theorem listed in `truth-gate.lock.json` has type exactly its lock's `paper_claim` and is proved
as `intended_correspondence.mp <formal proof>`, no paper side aliases its formal side, no
correspondence is `rfl`/`Iff.rfl` or definitional, the locked statement and paper hashes match,
no lock declaration uses `sorryAx`, `Lean.ofReduceBool` or a non-standard axiom, and no
unregistered theorem concludes a headline Clay proposition or a locked claim. A lock with
status `drift` keeps the build red until the author decides. -/
#eval TruthGate.runTruthGate "truth-gate.lock.json"

#print axioms ConditionalRegularity.frohmanian_tether_theorem
#print axioms ConditionalRegularity.conditional_regularity_of_open_hyps
#print axioms CeilingFromRate.classical_vorticity_ceiling
#print axioms CeilingFromRate.theorem_1_1
#print axioms TetherRateCounterexample.zero_classical_periodic_solution
#print axioms LyapunovDIStatus.key_di_h1_hypothesis_unsatisfiable
#print axioms FrohmanianTether.ClayStatements.conditional_regularity_nonvacuous_at_zero
#print axioms NavierStokes3D.zero_isPeriodicSmoothSolution
#print axioms FrohmanianTether.ClayStatements.frohmanianTetherBound_zero
#print axioms FrohmanianTether.uniqueness_of_minimal_tether
#print axioms FrohmanianTether.uniqueness_of_minimal_symmetric_tether
#print axioms TetheredLyapunov.riccati_ceiling_of_vorticity_di
#print axioms NavierStokes.FujitaKato.small_data_fixed_point
#print axioms NavierStokes.FujitaKato.fujita_kato_small_data
#print axioms NavierStokes.FormB.global_of_formB
#print axioms NavierStokes.FormB.global_of_formB_sup
#print axioms NavierStokes.FormB.global_of_formB_strain
#print axioms NavierStokes.FormB.global_of_formB_strain_paper
#print axioms NavierStokes.FormB.strain_integral_le_of_h1Realization
