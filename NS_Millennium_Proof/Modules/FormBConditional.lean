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

**Which "Form B"?** The two forms above (`FormB`, `FormBSup`) bound the *vorticity* integral
`∫₀ᵀ ‖ω‖` in the Besov or the `L^∞` norm. They are not the Form B of
`docs/OFFICIAL_CONDITIONAL_THEOREM.md`, which bounds the *strain* integral `∫₀ᵀ ‖S(t)‖_{L^∞} dt`
by a constant that depends only on the data, the viscosity and `T`. The last section of this
module (`StrainInterface`, `LogMaxIdentity`, `FormBStrain`, `global_of_formB_strain`) states that
strain form. It goes through the log-maximum inequality
`M(T) ≤ M(0) · exp ∫₀ᵀ ‖S(t)‖_{L^∞} dt`, an explicit named hypothesis here, and `H1Realization`
records the three conditions of Definition 1 (H1) of the log-maximum note, revision of
18 September 2026, 14:44 CDT: `‖S(t)‖ ≤ C_*(data, ν) ‖ω(t)‖_X`, with `C_*` a function of the data
and `ν` only (so it cannot contain `M(t)`), and `∫₀ᵀ ‖ω‖_X ≤ D(data, ν, T)`.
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

/-! ## Form B in the strain norm (the Form B of `docs/OFFICIAL_CONDITIONAL_THEOREM.md`) -/

/-- Abstract record extending `ClassicalSolutionInterface` with the strain profile
`strainSup u t`, standing for `‖S(t)‖_{L^∞}`, and the two facts that both profiles are norms
(nonnegative). Nothing here ties the fields to the Navier–Stokes equations. -/
structure StrainInterface extends ClassicalSolutionInterface where
  strainSup : Sol → ℝ → ℝ
  supVorticity_nonneg : ∀ u t, 0 ≤ supVorticity u t
  strainSup_nonneg : ∀ u t, 0 ≤ strainSup u t

/-- **Named hypothesis (log-maximum inequality, integrated).** On the classical interval,
`M(T) ≤ M(0) · exp ∫₀ᵀ ‖S(t)‖_{L^∞} dt`, where `M(t) = ‖ω(t)‖_{L^∞}`. This is inequality (2) of
the log-maximum note, `log (M(T)/M(0)) ≤ ∫₀ᵀ ‖S‖_{L^∞}`, written in exponentiated form so that
it also covers `M(T) = 0`. `exp_form_of_log_form` shows that (2) implies it. Not proved here for
Navier–Stokes. -/
def LogMaxIdentity (I : StrainInterface) : Prop :=
  ∀ u : I.Sol, ∀ T : ℝ, 0 ≤ T → ENNReal.ofReal T < I.Tstar u →
    I.supVorticity u T ≤ I.supVorticity u 0 * Real.exp (∫ t in (0 : ℝ)..T, I.strainSup u t)

/-- **Named hypothesis (Sobolev bound on the initial vorticity).** `M(0) = ‖ω(0)‖_{L^∞}` is
bounded by a function `K` of the data norm alone (`H^s ⊂ W^{1,∞}` for `s > 5/2`). -/
def InitialVorticityControlled (I : StrainInterface) (K : ℝ → ℝ) : Prop :=
  ∀ u : I.Sol, I.supVorticity u 0 ≤ K (I.dataNorm u)

/-- **Form B in the strain norm (named OPEN hypothesis).** For every solution and every
`T < T*`, `‖S(·)‖_{L^∞}` is integrable on `[0,T]` and
`∫₀ᵀ ‖S(t)‖_{L^∞} dt ≤ C(‖u₀‖_{H^s}, ν, T)`. The constant `C` is applied to the data norm and
the viscosity of the solution and to `T`, so it depends on nothing else. In particular it
cannot contain `M(t)`. `C` is nondecreasing in `T`. This is open. It is not proved and not an
axiom. -/
def FormBStrain (I : StrainInterface) (C : ℝ → ℝ → ℝ → ℝ) : Prop :=
  ∀ u : I.Sol,
    DataControlledBound (I.Tstar u) (I.strainSup u) (C (I.dataNorm u) (I.viscosity u)) ∧
      ∀ T : ℝ, 0 ≤ T → ENNReal.ofReal T < I.Tstar u →
        IntervalIntegrable (I.strainSup u) MeasureTheory.volume 0 T

/-- Inequality (2) of the log-maximum note implies its exponentiated form. -/
theorem exp_form_of_log_form {M0 MT I : ℝ} (hM0 : 0 < M0) (hMT : 0 ≤ MT)
    (h : Real.log (MT / M0) ≤ I) : MT ≤ M0 * Real.exp I := by
  rcases hMT.eq_or_lt with h0 | hpos
  · rw [← h0]
    exact (mul_pos hM0 (Real.exp_pos _)).le
  · have h1 : MT / M0 ≤ Real.exp I := (Real.log_le_iff_le_exp (div_pos hpos hM0)).1 h
    rw [div_le_iff₀ hM0] at h1
    linarith

/-- **Official conditional theorem, strain form.** The log-maximum inequality, a Sobolev bound
on `M(0)`, Beale–Kato–Majda (all named hypotheses) and Form B in the strain norm (named open
hypothesis, with a data-only constant) give `T* = ∞` for every solution in the interface.
Nothing is assumed about `C` beyond `FormBStrain`. This does not solve Clay (B). -/
theorem global_of_formB_strain (I : StrainInterface) (C : ℝ → ℝ → ℝ → ℝ) (K : ℝ → ℝ)
    (hlog : LogMaxIdentity I) (hK : InitialVorticityControlled I K)
    (hBKM : BKMCriterion I.toClassicalSolutionInterface) (hB : FormBStrain I C) :
    ∀ u : I.Sol, I.Tstar u = ⊤ := by
  intro u
  obtain ⟨⟨hmono, hbd⟩, _hint⟩ := hB u
  have hKp : 0 ≤ max (K (I.dataNorm u)) 0 := le_max_right _ _
  refine eq_top_of_blowupCriterion_of_bound (hBKM u)
    (C := fun T => max T 0 *
      (max (K (I.dataNorm u)) 0 * Real.exp (C (I.dataNorm u) (I.viscosity u) T)))
    (And.intro ?_ ?_)
  · intro a b hab
    have h1 : max a 0 ≤ max b 0 := max_le_max hab le_rfl
    have h2 : max (K (I.dataNorm u)) 0 * Real.exp (C (I.dataNorm u) (I.viscosity u) a) ≤
        max (K (I.dataNorm u)) 0 * Real.exp (C (I.dataNorm u) (I.viscosity u) b) :=
      mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr (hmono hab)) hKp
    exact mul_le_mul h1 h2 (mul_nonneg hKp (Real.exp_pos _).le) (le_max_right _ _)
  · intro T hT hTlt
    have hM : ∀ t ∈ Set.Icc (0 : ℝ) T, I.supVorticity u t ≤
        max (K (I.dataNorm u)) 0 * Real.exp (C (I.dataNorm u) (I.viscosity u) T) := by
      intro t ht
      have htlt : ENNReal.ofReal t < I.Tstar u :=
        lt_of_le_of_lt (ENNReal.ofReal_le_ofReal ht.2) hTlt
      have h1 := hlog u t ht.1 htlt
      have h2 : ∫ s in (0 : ℝ)..t, I.strainSup u s ≤ C (I.dataNorm u) (I.viscosity u) T :=
        le_trans (hbd t ht.1 htlt) (hmono ht.2)
      have h3 : I.supVorticity u 0 ≤ max (K (I.dataNorm u)) 0 :=
        le_trans (hK u) (le_max_left _ _)
      exact le_trans h1 (mul_le_mul h3 (Real.exp_le_exp.mpr h2) (Real.exp_pos _).le hKp)
    have hnorm : ‖∫ t in (0 : ℝ)..T, I.supVorticity u t‖ ≤
        (max (K (I.dataNorm u)) 0 * Real.exp (C (I.dataNorm u) (I.viscosity u) T)) * |T - 0| := by
      apply intervalIntegral.norm_integral_le_of_norm_le_const
      intro x hx
      rw [Set.uIoc_of_le hT] at hx
      rw [Real.norm_of_nonneg (I.supVorticity_nonneg u x)]
      exact hM x ⟨hx.1.le, hx.2⟩
    calc ∫ t in (0 : ℝ)..T, I.supVorticity u t
        ≤ ‖∫ t in (0 : ℝ)..T, I.supVorticity u t‖ := Real.le_norm_self _
      _ ≤ (max (K (I.dataNorm u)) 0 * Real.exp (C (I.dataNorm u) (I.viscosity u) T)) * |T - 0| :=
          hnorm
      _ = max T 0 *
            (max (K (I.dataNorm u)) 0 * Real.exp (C (I.dataNorm u) (I.viscosity u) T)) := by
          rw [sub_zero, abs_of_nonneg hT, max_eq_left hT]
          ring

/-- **Definition 1 (H1), through a space `X`** (log-maximum note, revision of
18 September 2026, 14:44 CDT). Three conditions hold at once:

1. `‖S(t)‖_{L^∞} ≤ C_*(‖u₀‖_{H^s}, ν) ‖ω(t)‖_X` (`strain_le`);
2. `C_*` does not contain `M(t)`: `Cstar` is applied to the data norm and the viscosity only;
3. `∫₀ᵀ ‖ω‖_X dt` is already controlled by the data, so the right-hand side of the log-maximum
   inequality is data-only (`omegaX_controlled`, with the data-only bound `D`).

`Cstar_nonneg` records that `C_*` is a nonnegative constant. The bound `‖S‖_{L^∞} ≤ C M` is
**not** an instance that proves anything: with `X = L^∞` condition 3 becomes the data-only bound
on `∫₀ᵀ M dt`, which is the content of Beale–Kato–Majda and is the hypothesis to be proved. -/
structure H1Realization (I : StrainInterface) (omegaX : I.Sol → ℝ → ℝ)
    (Cstar : ℝ → ℝ → ℝ) (D : ℝ → ℝ → ℝ → ℝ) : Prop where
  Cstar_nonneg : ∀ d ν : ℝ, 0 ≤ Cstar d ν
  strain_le : ∀ u : I.Sol, ∀ t : ℝ, 0 ≤ t → ENNReal.ofReal t < I.Tstar u →
    I.strainSup u t ≤ Cstar (I.dataNorm u) (I.viscosity u) * omegaX u t
  omegaX_controlled : ∀ u : I.Sol, ∀ T : ℝ, 0 ≤ T → ENNReal.ofReal T < I.Tstar u →
    IntervalIntegrable (omegaX u) MeasureTheory.volume 0 T ∧
      ∫ t in (0 : ℝ)..T, omegaX u t ≤ D (I.dataNorm u) (I.viscosity u) T

/-- A realization of Definition 1 (H1) gives the strain integral bound of Form B, with the
data-only constant `C_* · D`. (Integrability of the strain profile is an explicit argument.) -/
theorem strain_integral_le_of_h1Realization {I : StrainInterface} {omegaX : I.Sol → ℝ → ℝ}
    {Cstar : ℝ → ℝ → ℝ} {D : ℝ → ℝ → ℝ → ℝ} (h : H1Realization I omegaX Cstar D)
    (u : I.Sol) {T : ℝ} (hT : 0 ≤ T) (hTlt : ENNReal.ofReal T < I.Tstar u)
    (hS : IntervalIntegrable (I.strainSup u) MeasureTheory.volume 0 T) :
    ∫ t in (0 : ℝ)..T, I.strainSup u t ≤
      Cstar (I.dataNorm u) (I.viscosity u) * D (I.dataNorm u) (I.viscosity u) T := by
  obtain ⟨hint, hD⟩ := h.omegaX_controlled u T hT hTlt
  calc ∫ t in (0 : ℝ)..T, I.strainSup u t
      ≤ ∫ t in (0 : ℝ)..T, Cstar (I.dataNorm u) (I.viscosity u) * omegaX u t :=
        intervalIntegral.integral_mono_on hT hS (hint.const_mul _)
          (fun x hx => h.strain_le u x hx.1
            (lt_of_le_of_lt (ENNReal.ofReal_le_ofReal hx.2) hTlt))
    _ = Cstar (I.dataNorm u) (I.viscosity u) * ∫ t in (0 : ℝ)..T, omegaX u t :=
        intervalIntegral.integral_const_mul _ _
    _ ≤ Cstar (I.dataNorm u) (I.viscosity u) * D (I.dataNorm u) (I.viscosity u) T :=
        mul_le_mul_of_nonneg_left hD (h.Cstar_nonneg _ _)

end NavierStokes.FormB
