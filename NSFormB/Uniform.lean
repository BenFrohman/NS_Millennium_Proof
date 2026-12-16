/-
Copyright (c) 2026 Benjamin Stanley Frohman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Benjamin Stanley Frohman
-/

import NSFormB.LogMax

/-!
# Form B: the uniform reading, the per-solution reading, and Form B up to every horizon

`NSFormB.global_of_formB_strain_real` quantifies the constant `C*` **after** the datum and the
solution: for one maximal solution `(u, p)` and one function `Cstar`, Form B along `u`
(`FormBAlong`) and local boundedness of `Cstar` (`ConstantLocallyBounded`) give `T* = ∞`. This
module records what that reading amounts to and adds the uniform reading.

* `FormBUpTo ν s u₀ u Cstar` (named **open** hypothesis): for every horizon `T` and every `t` with
  `0 ≤ t ≤ T` and `t < T*`, `∫₀ᵗ ‖S‖_{L^∞} ≤ C*(‖u₀‖_{H^s}, ν, T)`. Equivalently the integral over
  `[0, min(T, T*))` is at most `C*(‖u₀‖_{H^s}, ν, T)`. It is stated with `t ≤ T` rather than with an
  integral up to `min(T, T*)` because a Bochner integral of a non-integrable function is `0` in Lean,
  which would make an endpoint form vacuous exactly in the blow-up case.
* `global_of_formBUpTo` (**proved**): `FormBUpTo` alone gives `T* = ∞` and a `C^∞` global solution.
  No local boundedness of `C*` is assumed: at a finite `T*` the single real number `C*(‖u₀‖, ν, T*)`
  bounds the integral on `[0, T*)`. `FormBUpTo` asks for more than `FormBAlong` at the same `C*`
  (it includes horizons `T ≥ T*`), so this does not weaken any hypothesis silently.
* `formB_iff_tstar_eq_top` (**proved**, the per-solution reading): for one maximal solution,
  `(∃ C*, FormBAlong ∧ ConstantLocallyBounded) ↔ T* = ∞` and `(∃ C*, FormBUpTo) ↔ T* = ∞`. So with
  `C*` chosen after the solution, Form B says exactly that this one solution is global; the
  reverse direction takes `C*(·, ·, T) := ∫₀ᵀ ‖S‖_{L^∞}`, which depends on the solution.
* `FormBUniform ν s Cstar` (named **open** hypothesis) fixes `C*` **before** the data: `FormBUpTo`
  holds with this one `C*` for every smooth datum and every maximal solution.
  `FormBUniformAlong ν s Cstar` is the same with `FormBAlong`.
* `global_of_formBUniform` (**proved**, the uniform reading): `FormBUniform ν s Cstar` gives, for
  every smooth datum, `T* = ∞` and a global `C^∞` solution; and `FormBUniformAlong ν s Cstar`
  together with the named hypothesis `∀ d, ConstantLocallyBounded Cstar d ν` gives the same.

The restriction `5/2 < s` is not needed by any theorem here: the data are smooth, and `s` only
selects the norm at which `C*` is evaluated. Form B is open, so none of this solves Clay (B).
-/

open Set MeasureTheory Filter Topology FeffermanClayNS NavierStokes3D PeriodicNSContinuation
open scoped ContDiff

namespace NSFormB

/-- `‖S‖_{L^∞} ≥ 0` (a supremum of norms). -/
lemma strainLinf_nonneg (v : VelocityField) : 0 ≤ strainLinf v :=
  Real.iSup_nonneg fun _ => norm_nonneg _

/-- **Form B up to every horizon (named OPEN hypothesis).** For every `T` and every `t` with
`0 ≤ t ≤ T` and `t < T*`: `∫₀ᵗ ‖S(τ)‖_{L^∞} dτ ≤ C*(‖u₀‖_{H^s}, ν, T)`, i.e. the strain integral over
`[0, min(T, T*))` is at most `C*(‖u₀‖_{H^s}, ν, T)`. Open. -/
def FormBUpTo (ν s : ℝ) (u₀ : VelocityField) (u : TimeDependentVelocity)
    (Cstar : ℝ → ℝ → ℝ → ℝ) : Prop :=
  ∀ T t : ℝ, 0 ≤ t → t ≤ T → (t : EReal) < periodicTstar ν u₀ →
    ∫ τ in (0 : ℝ)..t, strainLinf (u τ) ≤ Cstar (hsNorm s u₀) ν T

/-- **Uniform Form B (named OPEN hypothesis).** One function `C*`, fixed before the data: for
every smooth, divergence-free, `ℤ³`-periodic datum `u₀` and every maximal solution `(u, p)` from it,
`FormBUpTo ν s u₀ u Cstar`. Open. -/
def FormBUniform (ν s : ℝ) (Cstar : ℝ → ℝ → ℝ → ℝ) : Prop :=
  ∀ u₀ : VelocityField, IsPeriodicSmoothInitialData u₀ →
    ∀ (u : TimeDependentVelocity) (p : TimeDependentPressure),
      IsPeriodicMaximalSolution ν u₀ u p → FormBUpTo ν s u₀ u Cstar

/-- **Uniform Form B, original form (named OPEN hypothesis).** One function `C*`, fixed before the
data, with `FormBAlong ν s u₀ u Cstar` for every smooth datum and every maximal solution. Open. -/
def FormBUniformAlong (ν s : ℝ) (Cstar : ℝ → ℝ → ℝ → ℝ) : Prop :=
  ∀ u₀ : VelocityField, IsPeriodicSmoothInitialData u₀ →
    ∀ (u : TimeDependentVelocity) (p : TimeDependentPressure),
      IsPeriodicMaximalSolution ν u₀ u p → FormBAlong ν s u₀ u Cstar

section

variable {ν : ℝ} {u₀ : VelocityField} {u : TimeDependentVelocity} {p : TimeDependentPressure}

/-- **Proved.** Global time of a maximal solution with `T* = ∞`. -/
lemma smooth_of_tstar_eq_top (hmax : IsPeriodicMaximalSolution ν u₀ u p)
    (htop : periodicTstar ν u₀ = ⊤) : IsPeriodicSmoothSolution ν u₀ (fun _ _ => 0) u p :=
  isPeriodicSmoothSolution_of_forall_horizon
    (fun T hT => hmax T hT (by rw [htop]; exact EReal.coe_lt_top T))

/-- **Proved.** The `s`-free form of the official theorem: Form B along `u` at any `s`, with `C*`
bounded on bounded time intervals, gives `T* = ∞`. (`C*` is re-indexed at `s = 3`, where it ignores
its first argument.) -/
theorem global_of_formB_any_s (hν : 0 < ν) {s : ℝ} (hu₀ : IsPeriodicSmoothInitialData u₀)
    (hmax : IsPeriodicMaximalSolution ν u₀ u p) {Cstar : ℝ → ℝ → ℝ → ℝ}
    (hB : FormBAlong ν s u₀ u Cstar) (hC : ConstantLocallyBounded Cstar (hsNorm s u₀) ν) :
    periodicTstar ν u₀ = ⊤ ∧ IsPeriodicSmoothSolution ν u₀ (fun _ _ => 0) u p :=
  global_of_formB_strain_real (s := 3) (Cstar := fun _ ν' T => Cstar (hsNorm s u₀) ν' T) hν
    (by norm_num) hu₀ hmax (by intro T hT hlt; exact hB T hT hlt) (by intro T₀; exact hC T₀)

/-- **Proved.** Form B up to every horizon gives `T* = ∞` and a global `C^∞` solution, with no
assumption on `C*` beyond `FormBUpTo`. -/
theorem global_of_formBUpTo (hν : 0 < ν) {s : ℝ} (hu₀ : IsPeriodicSmoothInitialData u₀)
    (hmax : IsPeriodicMaximalSolution ν u₀ u p) {Cstar : ℝ → ℝ → ℝ → ℝ}
    (hB : FormBUpTo ν s u₀ u Cstar) :
    periodicTstar ν u₀ = ⊤ ∧ IsPeriodicSmoothSolution ν u₀ (fun _ _ => 0) u p := by
  by_cases htop : periodicTstar ν u₀ = ⊤
  · exact ⟨htop, smooth_of_tstar_eq_top hmax htop⟩
  have hpos : (0 : EReal) < periodicTstar ν u₀ :=
    periodicLocalExistence_of_nonneg hν.le hν u₀ hu₀
  have hbot : periodicTstar ν u₀ ≠ ⊥ := ne_bot_of_gt hpos
  set T₁ : ℝ := (periodicTstar ν u₀).toReal with hT₁
  have hTeq : periodicTstar ν u₀ = (T₁ : EReal) := (EReal.coe_toReal htop hbot).symm
  refine global_of_formB_any_s (s := s) (Cstar := fun _ _ _ => Cstar (hsNorm s u₀) ν T₁) hν hu₀
    hmax ?_ ?_
  · intro T hT hlt
    have hTT : T ≤ T₁ := by
      have : (T : EReal) < (T₁ : EReal) := lt_of_lt_of_eq hlt hTeq
      exact (EReal.coe_lt_coe_iff.mp this).le
    exact hB T₁ T hT hTT hlt
  · intro T₀
    exact ⟨Cstar (hsNorm s u₀) ν T₁, fun _ _ => le_rfl⟩

/-- **Proved.** Along a global solution, `T ↦ ∫₀ᵀ ‖S‖_{L^∞}` is monotone on `[0, ∞)`. -/
lemma integral_strain_mono (hmax : IsPeriodicMaximalSolution ν u₀ u p)
    (htop : periodicTstar ν u₀ = ⊤) {t T : ℝ} (ht : 0 ≤ t) (htT : t ≤ T) (hT : 0 < T) :
    ∫ τ in (0 : ℝ)..t, strainLinf (u τ) ≤ ∫ τ in (0 : ℝ)..T, strainLinf (u τ) := by
  have hsol := hmax T hT (by rw [htop]; exact EReal.coe_lt_top T)
  have hint : IntervalIntegrable (fun τ => strainLinf (u τ)) volume 0 T :=
    (LogMax.strainLinf_continuousOn hsol).intervalIntegrable_of_Icc hT.le
  exact intervalIntegral.integral_mono_interval le_rfl ht htT
    (ae_of_all _ fun τ => strainLinf_nonneg (u τ)) hint

/-- **Proved (the per-solution reading).** For one maximal solution, with `C*` chosen after the
solution: Form B with a locally bounded `C*` holds if and only if `T* = ∞`, and Form B up to every
horizon holds for some `C*` if and only if `T* = ∞`. -/
theorem formB_iff_tstar_eq_top (hν : 0 < ν) (s : ℝ) (hu₀ : IsPeriodicSmoothInitialData u₀)
    (hmax : IsPeriodicMaximalSolution ν u₀ u p) :
    ((∃ Cstar : ℝ → ℝ → ℝ → ℝ,
        FormBAlong ν s u₀ u Cstar ∧ ConstantLocallyBounded Cstar (hsNorm s u₀) ν) ↔
      periodicTstar ν u₀ = ⊤) ∧
    ((∃ Cstar : ℝ → ℝ → ℝ → ℝ, FormBUpTo ν s u₀ u Cstar) ↔ periodicTstar ν u₀ = ⊤) := by
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩⟩
  · rintro ⟨Cstar, hB, hC⟩
    exact (global_of_formB_any_s hν hu₀ hmax hB hC).1
  · intro htop
    refine ⟨fun _ _ T => ∫ τ in (0 : ℝ)..T, strainLinf (u τ), ?_, ?_⟩
    · intro T _ _
      exact le_rfl
    · intro T₀
      refine ⟨∫ τ in (0 : ℝ)..(max T₀ 1), strainLinf (u τ), ?_⟩
      intro T hT
      exact integral_strain_mono hmax htop hT.1 (hT.2.trans (le_max_left _ _))
        (lt_of_lt_of_le one_pos (le_max_right _ _))
  · rintro ⟨Cstar, hB⟩
    exact (global_of_formBUpTo hν hu₀ hmax hB).1
  · intro htop
    refine ⟨fun _ _ T => ∫ τ in (0 : ℝ)..(max T 1), strainLinf (u τ), ?_⟩
    intro T t ht htT _
    exact integral_strain_mono hmax htop ht (htT.trans (le_max_left _ _))
      (lt_of_lt_of_le one_pos (le_max_right _ _))

end

/-- **Proved (the uniform reading).** Let `ν > 0` and let `C*` be one function, fixed before the
data. (i) If `FormBUniform ν s Cstar`, then every smooth, divergence-free, `ℤ³`-periodic datum has
`T* = ∞`, and every maximal solution from it is a global `C^∞` periodic solution (one exists).
(ii) The same holds under `FormBUniformAlong ν s Cstar` and the named hypothesis that `C*(d, ν, ·)`
is bounded on bounded time intervals for every `d`. -/
theorem global_of_formBUniform {ν s : ℝ} (hν : 0 < ν) {Cstar : ℝ → ℝ → ℝ → ℝ} :
    (FormBUniform ν s Cstar →
      ∀ u₀ : VelocityField, IsPeriodicSmoothInitialData u₀ →
        periodicTstar ν u₀ = ⊤ ∧
        (∃ (u : TimeDependentVelocity) (p : TimeDependentPressure),
          IsPeriodicMaximalSolution ν u₀ u p) ∧
        ∀ (u : TimeDependentVelocity) (p : TimeDependentPressure),
          IsPeriodicMaximalSolution ν u₀ u p → IsPeriodicSmoothSolution ν u₀ (fun _ _ => 0) u p) ∧
    (FormBUniformAlong ν s Cstar → (∀ d : ℝ, ConstantLocallyBounded Cstar d ν) →
      ∀ u₀ : VelocityField, IsPeriodicSmoothInitialData u₀ →
        periodicTstar ν u₀ = ⊤ ∧
        (∃ (u : TimeDependentVelocity) (p : TimeDependentPressure),
          IsPeriodicMaximalSolution ν u₀ u p) ∧
        ∀ (u : TimeDependentVelocity) (p : TimeDependentPressure),
          IsPeriodicMaximalSolution ν u₀ u p → IsPeriodicSmoothSolution ν u₀ (fun _ _ => 0) u p) := by
  constructor
  · intro hB u₀ hu₀
    obtain ⟨u, p, hmax⟩ := exists_maximal_solution hν hu₀
    have htop := (global_of_formBUpTo hν hu₀ hmax (hB u₀ hu₀ u p hmax)).1
    exact ⟨htop, ⟨u, p, hmax⟩, fun u' p' hm => smooth_of_tstar_eq_top hm htop⟩
  · intro hB hC u₀ hu₀
    obtain ⟨u, p, hmax⟩ := exists_maximal_solution hν hu₀
    have htop := (global_of_formB_any_s hν hu₀ hmax (hB u₀ hu₀ u p hmax) (hC _)).1
    exact ⟨htop, ⟨u, p, hmax⟩, fun u' p' hm => smooth_of_tstar_eq_top hm htop⟩

/-- **Formal proof of the Truth Gate lock `FormBUniformReduction`** (the uniform reading, with `C*`
fixed before the data). -/
theorem formB_uniform_reduction : ∀ ν s : ℝ, 0 < ν → ∀ Cstar : ℝ → ℝ → ℝ → ℝ,
    (FormBUniform ν s Cstar →
      ∀ u₀ : VelocityField, IsPeriodicSmoothInitialData u₀ →
        periodicTstar ν u₀ = ⊤ ∧
        (∃ (u : TimeDependentVelocity) (p : TimeDependentPressure),
          IsPeriodicMaximalSolution ν u₀ u p) ∧
        ∀ (u : TimeDependentVelocity) (p : TimeDependentPressure),
          IsPeriodicMaximalSolution ν u₀ u p → IsPeriodicSmoothSolution ν u₀ (fun _ _ => 0) u p) ∧
    (FormBUniformAlong ν s Cstar → (∀ d : ℝ, ConstantLocallyBounded Cstar d ν) →
      ∀ u₀ : VelocityField, IsPeriodicSmoothInitialData u₀ →
        periodicTstar ν u₀ = ⊤ ∧
        (∃ (u : TimeDependentVelocity) (p : TimeDependentPressure),
          IsPeriodicMaximalSolution ν u₀ u p) ∧
        ∀ (u : TimeDependentVelocity) (p : TimeDependentPressure),
          IsPeriodicMaximalSolution ν u₀ u p → IsPeriodicSmoothSolution ν u₀ (fun _ _ => 0) u p) :=
  fun _ _ hν _ => global_of_formBUniform hν

/-- **Formal proof of the Truth Gate lock `FormBPerSolutionEquivalence`** (the per-solution
reading, with `C*` chosen after the solution). -/
theorem formB_perSolution_equivalence : ∀ ν s : ℝ, 0 < ν →
    ∀ u₀ : VelocityField, IsPeriodicSmoothInitialData u₀ →
    ∀ (u : TimeDependentVelocity) (p : TimeDependentPressure), IsPeriodicMaximalSolution ν u₀ u p →
      ((∃ Cstar : ℝ → ℝ → ℝ → ℝ,
          FormBAlong ν s u₀ u Cstar ∧ ConstantLocallyBounded Cstar (hsNorm s u₀) ν) ↔
        periodicTstar ν u₀ = ⊤) ∧
      ((∃ Cstar : ℝ → ℝ → ℝ → ℝ, FormBUpTo ν s u₀ u Cstar) ↔ periodicTstar ν u₀ = ⊤) :=
  fun _ s hν _ hu₀ _ _ hmax => formB_iff_tstar_eq_top hν s hu₀ hmax

end NSFormB
