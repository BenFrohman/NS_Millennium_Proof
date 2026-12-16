/-
Copyright (c) 2026 Benjamin Stanley Frohman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Benjamin Stanley Frohman
-/

import PeriodicNSContinuation.BKMFinal
import PeriodicNSContinuation.BKMPieces
import PeriodicNSContinuation.IntegrabilityAttack

/-!
# Form B in the strain norm, for the real periodic Navier–Stokes solution

This module states the official conditional theorem of `docs/OFFICIAL_CONDITIONAL_THEOREM.md`
for the actual maximal smooth periodic solution of the **unmodified, unforced** incompressible
Navier–Stokes equations on `ℝ³ / ℤ³`, not for an abstract record.

The solution class, the maximal time and the classical results it uses come from the companion
library `periodic-ns-classical-continuation` (`PeriodicNSContinuation`, pinned in `lakefile.lean`)
and its dependency `FeffermanClayNS`:

* `IsPeriodicSmoothSolutionOn ν u₀ 0 T u p`: `(u, p)` is `C^∞` on `[0, T] × ℝ³`, `ℤ³`-periodic,
  solves `∂ₜu + (u·∇)u = νΔu − ∇p`, `div u = 0`, `u(0) = u₀`;
* `periodicTstar ν u₀ : EReal`: the supremum of the `T` with such a solution on `[0, T]`;
* `IsPeriodicMaximalSolution ν u₀ u p`: `(u, p)` is a solution on `[0, T]` for every
  `0 < T < T*`;
* `periodicLocalExistence_of_nonneg` (proved): `T* > 0`;
* `periodicBKMCriterion` (proved, Beale–Kato–Majda): if `T* = T` is finite, then
  `t ↦ ‖ω(t)‖_{L^∞}` is not integrable on `[0, T]` along the maximal solution;
* `periodicSupNormContinuity` (proved): `t ↦ ‖ω(t)‖_{L^∞}` is continuous on each `[0, T]`;
* `isPeriodicSmoothSolution_of_forall_horizon` (proved): a solution on every `[0, T]` is a
  `C^∞` solution on `[0, ∞) × ℝ³` in the sense of Fefferman's Statement (B).

**What is proved here.** `global_of_formB_strain_kato`: along the maximal solution, the
log-maximum inequality (named hypothesis `LogMaximumInequalityAlong`) and Form B in the strain
norm (named **open** hypothesis `FormBAlong`, with a constant `C*(‖u₀‖_{H^s}, ν, T)` that is finite
and bounded on bounded time intervals, `ConstantLocallyBounded`) give `T* = ∞` and that `(u, p)` is
a `C^∞` periodic solution on `[0, ∞) × ℝ³`.

* The bound on `M(0)` by the data is **not** a hypothesis: `M(0)` is the finite number
  `‖ω(0)‖_{L^∞}` of the solution, and the proof only uses that it is a real number `≥ 0`.
* Beale–Kato–Majda is **not** a hypothesis: it is the proved `periodicBKMCriterion`.
* `C*` is **not** required to be nondecreasing, and integrability of `‖S‖_{L^∞}` is **not**
  assumed. `C*` must be bounded on bounded time intervals: without that, Form B gives no bound
  near a finite `T*` (the bound `C*(T)` could tend to `∞` as `T → T*`), and the argument of the
  paper (finiteness of `M` on `[0, T*)` and Beale–Kato–Majda) needs a bound up to `T*`.
* The `C^∞` conclusion is proved (`isPeriodicSmoothSolution_of_forall_horizon`).

**Named hypotheses that remain.** `LogMaximumInequalityAlong` (classical maximum-principle
estimate for the vorticity equation, not yet formalized here) and `FormBAlong` (open). Neither is
an axiom. Form B is open, so this is a conditional theorem. It does not solve Clay (B).

**Data class.** The data are `C^∞`, divergence-free and `ℤ³`-periodic
(`IsPeriodicSmoothInitialData`), so they lie in `H^s` for every `s`. Rough `H^s` data with
`s > 5/2` are not covered: the library has no `H^s` mild-solution theory.
-/

open Set MeasureTheory Filter Topology FeffermanClayNS NavierStokes3D PeriodicNSContinuation
open scoped ContDiff

namespace NSFormB

/-- The strain tensor `S = ½(∇u + (∇u)ᵀ)` of `v` at `x`, as a linear map (the transpose is the
adjoint for the Euclidean inner product). -/
noncomputable def strainTensor (v : VelocityField) (x : T3) : T3 →L[ℝ] T3 :=
  (1 / 2 : ℝ) • (fderiv ℝ v x + ContinuousLinearMap.adjoint (fderiv ℝ v x))

/-- `‖S‖_{L^∞} = sup_x ‖S(x)‖`, with the operator norm of the matrix `S(x)`. -/
noncomputable def strainLinf (v : VelocityField) : ℝ :=
  ⨆ x, ‖strainTensor v x‖

/-- Fourier coefficient on the unit cell:
`v̂_{k,i} = ∫_{[0,1]³} v_i(x) e^{-2πi k·x} dx`. -/
noncomputable def cellFourierCoeff (v : VelocityField) (k : Fin 3 → ℤ) (i : Fin 3) : ℂ :=
  ∫ x in Set.Icc (0 : Fin 3 → ℝ) 1,
    ((v ((EuclideanSpace.equiv (Fin 3) ℝ).symm x) i : ℝ) : ℂ) *
      Complex.exp (-(2 * Real.pi * Complex.I) * ∑ j : Fin 3, ((k j : ℝ) : ℂ) * (x j : ℂ))

/-- `‖v‖_{H^s} = (Σ_{k ∈ ℤ³, i} (1 + |k|²)^s |v̂_{k,i}|²)^{1/2}`. -/
noncomputable def hsNorm (s : ℝ) (v : VelocityField) : ℝ :=
  Real.sqrt (∑' q : (Fin 3 → ℤ) × Fin 3,
    (1 + ∑ j : Fin 3, ((q.1 j : ℝ)) ^ 2) ^ s * ‖cellFourierCoeff v q.1 q.2‖ ^ 2)

/-- **Named hypothesis (log-maximum inequality along `u`).** For every `0 ≤ T < T*`,
`M(T) ≤ M(0) · exp ∫₀ᵀ ‖S(t)‖_{L^∞} dt`, with `M(t) = ‖ω(t)‖_{L^∞}`. This is the integrated form
of `d/dt log M ≤ ‖S‖_{L^∞}`. It is classical (maximum principle for the vorticity equation) and is
not proved here. Not an axiom. -/
def LogMaximumInequalityAlong (ν : ℝ) (u₀ : VelocityField) (u : TimeDependentVelocity) : Prop :=
  ∀ T : ℝ, 0 ≤ T → (T : EReal) < periodicTstar ν u₀ →
    vorticity_sup_norm (vorticity (u T)) ≤
      vorticity_sup_norm (vorticity (u 0)) * Real.exp (∫ t in (0 : ℝ)..T, strainLinf (u t))

/-- **Form B along `u` (named OPEN hypothesis).** For every finite `T` with `0 ≤ T < T*`,
`∫₀ᵀ ‖S(t)‖_{L^∞} dt ≤ C*(‖u₀‖_{H^s}, ν, T)`. `C*` is applied to the data norm, the viscosity and
`T` only. Note: this predicate is stated for one datum and one solution, so when `C*` is
quantified after `u₀` and `(u, p)` (as in `global_of_formB_strain_real`) it may depend on the
solution; then Form B for that solution is equivalent to `T* = ∞`
(`NSFormB.formB_iff_tstar_eq_top`). The reading with `C*` fixed before the data is
`NSFormB.FormBUniformAlong` in `NSFormB/Uniform.lean`. Open. -/
def FormBAlong (ν s : ℝ) (u₀ : VelocityField) (u : TimeDependentVelocity)
    (Cstar : ℝ → ℝ → ℝ → ℝ) : Prop :=
  ∀ T : ℝ, 0 ≤ T → (T : EReal) < periodicTstar ν u₀ →
    ∫ t in (0 : ℝ)..T, strainLinf (u t) ≤ Cstar (hsNorm s u₀) ν T

/-- `C*(d, ν, ·)` is bounded on every bounded time interval `[0, T₀]`. (Weaker than being
nondecreasing, and weaker than being continuous in `T`.) -/
def ConstantLocallyBounded (Cstar : ℝ → ℝ → ℝ → ℝ) (d ν : ℝ) : Prop :=
  ∀ T₀ : ℝ, ∃ B : ℝ, ∀ T ∈ Set.Icc (0 : ℝ) T₀, Cstar d ν T ≤ B

/-- **Proved.** `t ↦ ‖ω(t)‖_{L^∞}` is continuous on `[0, T*)` (for real `T* = T`) along the
maximal solution. -/
theorem continuousOn_vorticity_Ico {ν : ℝ} (hν : 0 < ν) {u₀ : VelocityField}
    {u : TimeDependentVelocity} {p : TimeDependentPressure}
    (hmax : IsPeriodicMaximalSolution ν u₀ u p) {T : ℝ} (hTeq : periodicTstar ν u₀ = (T : EReal)) :
    ContinuousOn (fun t => vorticity_sup_norm (vorticity (u t))) (Ico 0 T) := by
  intro t ht
  set T' := (t + T) / 2 with hT'
  have h1 : t < T' := by rw [hT']; linarith [ht.2]
  have h2 : T' < T := by rw [hT']; linarith [ht.2]
  have hT'pos : 0 < T' := lt_of_le_of_lt ht.1 h1
  have hT'lt : (T' : EReal) < periodicTstar ν u₀ := by
    rw [hTeq]; exact_mod_cast h2
  have hc := (periodicSupNormContinuity ν hν u₀ u p T' (hmax T' hT'pos hT'lt)).2
  refine (hc t ⟨ht.1, h1.le⟩).mono_of_mem_nhdsWithin ?_
  exact mem_nhdsWithin.2 ⟨Iio T', isOpen_Iio, h1, fun x hx => ⟨hx.2.1, le_of_lt hx.1⟩⟩

/-- **Official conditional theorem, strain form, for the real maximal solution.**
Let `ν > 0`, `s > 5/2`, `u₀` smooth, divergence-free and `ℤ³`-periodic, and `(u, p)` the maximal
smooth periodic solution of the unmodified, unforced Navier–Stokes equations from `u₀`. If the
log-maximum inequality holds along `u` (named hypothesis) and Form B holds along `u` (named open
hypothesis) with a constant `C*(‖u₀‖_{H^s}, ν, T)` bounded on bounded time intervals, then
`T* = ∞` and `(u, p)` is a `C^∞` periodic solution on `[0, ∞) × ℝ³`. Beale–Kato–Majda, local
existence and the `C^∞` step are proved (`periodicBKMCriterion`, `periodicLocalExistence_of_nonneg`,
`isPeriodicSmoothSolution_of_forall_horizon`). This does not solve Clay (B). -/
theorem global_of_formB_strain_kato {ν s : ℝ} (hν : 0 < ν) (_hs : 5 / 2 < s)
    {u₀ : VelocityField} (hu₀ : IsPeriodicSmoothInitialData u₀)
    {u : TimeDependentVelocity} {p : TimeDependentPressure}
    (hmax : IsPeriodicMaximalSolution ν u₀ u p) {Cstar : ℝ → ℝ → ℝ → ℝ}
    (hlog : LogMaximumInequalityAlong ν u₀ u) (hB : FormBAlong ν s u₀ u Cstar)
    (hC : ConstantLocallyBounded Cstar (hsNorm s u₀) ν) :
    periodicTstar ν u₀ = ⊤ ∧ IsPeriodicSmoothSolution ν u₀ (fun _ _ => 0) u p := by
  have htop : periodicTstar ν u₀ = ⊤ := by
    by_contra hne
    have hpos : (0 : EReal) < periodicTstar ν u₀ :=
      periodicLocalExistence_of_nonneg hν.le hν u₀ hu₀
    have hbot : periodicTstar ν u₀ ≠ ⊥ := ne_bot_of_gt hpos
    have hTeq : periodicTstar ν u₀ = (((periodicTstar ν u₀).toReal : ℝ) : EReal) :=
      (EReal.coe_toReal hne hbot).symm
    set T : ℝ := (periodicTstar ν u₀).toReal with hTdef
    apply periodicBKMCriterion ν hν u₀ hu₀ u p hmax T hTeq
    obtain ⟨B, hBub⟩ := hC T
    have hM0 : 0 ≤ vorticity_sup_norm (vorticity (u 0)) := vorticity_sup_norm_nonneg _
    have hbound : ∀ t ∈ Ico (0 : ℝ) T,
        ‖vorticity_sup_norm (vorticity (u t))‖ ≤
          vorticity_sup_norm (vorticity (u 0)) * Real.exp B := by
      intro t ht
      have htlt : (t : EReal) < periodicTstar ν u₀ := by
        rw [hTeq]; exact_mod_cast ht.2
      rw [Real.norm_of_nonneg (vorticity_sup_norm_nonneg _)]
      refine (hlog t ht.1 htlt).trans (mul_le_mul_of_nonneg_left ?_ hM0)
      exact Real.exp_le_exp.mpr ((hB t ht.1 htlt).trans (hBub t ⟨ht.1, ht.2.le⟩))
    have hIco : IntegrableOn (fun t => vorticity_sup_norm (vorticity (u t))) (Ico 0 T) :=
      ⟨(continuousOn_vorticity_Ico hν hmax hTeq).aestronglyMeasurable measurableSet_Ico,
        HasFiniteIntegral.restrict_of_bounded _ measure_Ico_lt_top
          (ae_restrict_of_forall_mem measurableSet_Ico hbound)⟩
    exact (integrableOn_Icc_iff_integrableOn_Ico (μ := volume)
      (f := fun t => vorticity_sup_norm (vorticity (u t))) (hb := enorm_ne_top)).mpr hIco
  exact ⟨htop, isPeriodicSmoothSolution_of_forall_horizon
    (fun T hT => hmax T hT (by rw [htop]; exact EReal.coe_lt_top T))⟩

/-- **Proved.** For `ν > 0` and smooth periodic divergence-free data, a maximal solution exists
(local existence, uniqueness and gluing, all proved in `PeriodicNSContinuation`). So the theorem
above is about a solution that exists. -/
theorem exists_maximal_solution {ν : ℝ} (hν : 0 < ν) {u₀ : VelocityField}
    (hu₀ : IsPeriodicSmoothInitialData u₀) :
    ∃ (u : TimeDependentVelocity) (p : TimeDependentPressure),
      IsPeriodicMaximalSolution ν u₀ u p :=
  Corrected.periodicMaximalSolution_of_uniqueness
    (Corrected.periodicVelocityUniqueness_of_energy ν
      (Corrected.periodicEnergyDifferenceEstimate hν.le)) hν u₀ hu₀

end NSFormB
