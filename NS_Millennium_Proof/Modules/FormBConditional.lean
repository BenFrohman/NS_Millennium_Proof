/-
Copyright (c) 2026 Benjamin Stanley Frohman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Benjamin Stanley Frohman
-/

module

public import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic
public import Mathlib.Data.ENNReal.Real
public import Mathlib.Tactic

/-!
# The official conditional theorem: Form B implies `T* = ∞`

This module states the official proposed theorem of the programme
(`docs/OFFICIAL_CONDITIONAL_THEOREM.md`) as a Lean implication between named hypotheses.

**Form B (named open hypothesis).** For every classical solution with datum `u₀` and
viscosity `ν`, and every time `T` below its maximal existence time `T*`,
`∫₀ᵀ ‖ω(t)‖_{Ḃ⁰_{∞,∞}} dt ≤ C(‖u₀‖_{H^s}, ν, T)`, with `C` nondecreasing in `T`.
Form B is **open**. It is not proved here and not assumed as an axiom. It enters every
theorem below as an explicit hypothesis `FormB I C`.

**Continuation criteria (named hypotheses).** The Kozono–Taniuchi criterion says that if
`T* < ∞` then `∫₀^{T*} ‖ω‖_{Ḃ⁰_{∞,∞}} dt = ∞`. The Beale–Kato–Majda (BKM) criterion is the
same statement with `‖ω‖_{L^∞}`. Neither is formalized for Navier–Stokes in this library.
Both are explicit hypotheses (`KozonoTaniuchiCriterion`, `BKMCriterion`), never axioms.

**What is proved.** `eq_top_of_blowupCriterion_of_bound` is the one-line real-analysis step:
a blow-up criterion and a data-controlled bound on the same integral force `T* = ∞`.
`global_of_formB` applies it with Kozono–Taniuchi, and `global_of_formB_sup` with BKM.

**Scope.** `ClassicalSolutionInterface` is an abstract record: a type of solutions with a
maximal time, a data norm, a viscosity and two vorticity-norm profiles. It is **not** linked
here to the Navier–Stokes equations, to `IsPeriodicSmoothSolution`, or to Besov spaces. The
analytic content sits entirely in the named hypotheses. Clay Millennium Problem
Statement (B) stays open.
-/

@[expose] public section

noncomputable section

namespace NavierStokes.FormB

open scoped ENNReal

/-- Abstract record of a family of classical solutions. `Tstar u` is the maximal existence
time, `dataNorm u` stands for `‖u₀‖_{H^s}`, `viscosity u` for `ν`, `besovVorticity u t` for
`‖ω(t)‖_{Ḃ⁰_{∞,∞}}`, and `supVorticity u t` for `‖ω(t)‖_{L^∞}`. The fields carry no PDE
content: nothing here ties them to the Navier–Stokes equations. -/
structure ClassicalSolutionInterface where
  Sol : Type
  Tstar : Sol → ℝ≥0∞
  dataNorm : Sol → ℝ
  viscosity : Sol → ℝ
  besovVorticity : Sol → ℝ → ℝ
  supVorticity : Sol → ℝ → ℝ

/-- A blow-up criterion for `rate`: if `T* < ∞`, then `∫₀ᵀ rate` is unbounded for
`T < T*`. -/
def BlowupCriterion (Tstar : ℝ≥0∞) (rate : ℝ → ℝ) : Prop :=
  Tstar ≠ ⊤ → ∀ M : ℝ, ∃ T : ℝ, 0 ≤ T ∧ ENNReal.ofReal T < Tstar ∧
    M < ∫ t in (0 : ℝ)..T, rate t

/-- A data-controlled bound: `C` is nondecreasing and `∫₀ᵀ rate ≤ C T` for every `T < T*`. -/
def DataControlledBound (Tstar : ℝ≥0∞) (rate : ℝ → ℝ) (C : ℝ → ℝ) : Prop :=
  Monotone C ∧ ∀ T : ℝ, 0 ≤ T → ENNReal.ofReal T < Tstar → ∫ t in (0 : ℝ)..T, rate t ≤ C T

/-- A blow-up criterion and a data-controlled bound on the same integral give `T* = ∞`. -/
theorem eq_top_of_blowupCriterion_of_bound {Tstar : ℝ≥0∞} {rate : ℝ → ℝ} {C : ℝ → ℝ}
    (hcrit : BlowupCriterion Tstar rate) (hbound : DataControlledBound Tstar rate C) :
    Tstar = ⊤ := by
  by_contra hfin
  obtain ⟨T, hT0, hTlt, hM⟩ := hcrit hfin (C Tstar.toReal)
  have hTle : T ≤ Tstar.toReal := ((ENNReal.ofReal_lt_iff_lt_toReal hT0 hfin).mp hTlt).le
  have h1 := hbound.2 T hT0 hTlt
  have h2 := hbound.1 hTle
  linarith

/-- **Named hypothesis (Kozono–Taniuchi criterion).** For every solution, if `T* < ∞` then
`∫₀^{T*} ‖ω‖_{Ḃ⁰_{∞,∞}} dt = ∞`. Not proved here. -/
def KozonoTaniuchiCriterion (I : ClassicalSolutionInterface) : Prop :=
  ∀ u : I.Sol, BlowupCriterion (I.Tstar u) (I.besovVorticity u)

/-- **Named hypothesis (Beale–Kato–Majda criterion).** For every solution, if `T* < ∞` then
`∫₀^{T*} ‖ω‖_{L^∞} dt = ∞`. Not proved here. -/
def BKMCriterion (I : ClassicalSolutionInterface) : Prop :=
  ∀ u : I.Sol, BlowupCriterion (I.Tstar u) (I.supVorticity u)

/-- **Form B (named OPEN hypothesis).** For every solution and every `T < T*`,
`∫₀ᵀ ‖ω‖_{Ḃ⁰_{∞,∞}} dt ≤ C(‖u₀‖_{H^s}, ν, T)`, with `C` nondecreasing in `T`.
This is open. It is not proved and not an axiom. -/
def FormB (I : ClassicalSolutionInterface) (C : ℝ → ℝ → ℝ → ℝ) : Prop :=
  ∀ u : I.Sol, DataControlledBound (I.Tstar u) (I.besovVorticity u)
    (C (I.dataNorm u) (I.viscosity u))

/-- The `L^∞` variant of Form B, used with BKM. Also open. -/
def FormBSup (I : ClassicalSolutionInterface) (C : ℝ → ℝ → ℝ → ℝ) : Prop :=
  ∀ u : I.Sol, DataControlledBound (I.Tstar u) (I.supVorticity u)
    (C (I.dataNorm u) (I.viscosity u))

/-- **Official conditional theorem.** Kozono–Taniuchi (named hypothesis) and Form B (named
open hypothesis) give `T* = ∞` for every solution in the interface. Both hypotheses stay
explicit. This does not solve Clay (B). -/
theorem global_of_formB (I : ClassicalSolutionInterface) (C : ℝ → ℝ → ℝ → ℝ)
    (hKT : KozonoTaniuchiCriterion I) (hB : FormB I C) : ∀ u : I.Sol, I.Tstar u = ⊤ :=
  fun u => eq_top_of_blowupCriterion_of_bound (hKT u) (hB u)

/-- The BKM version: BKM (named hypothesis) and the `L^∞` Form B (open) give `T* = ∞`. -/
theorem global_of_formB_sup (I : ClassicalSolutionInterface) (C : ℝ → ℝ → ℝ → ℝ)
    (hBKM : BKMCriterion I) (hB : FormBSup I C) : ∀ u : I.Sol, I.Tstar u = ⊤ :=
  fun u => eq_top_of_blowupCriterion_of_bound (hBKM u) (hB u)

end NavierStokes.FormB
