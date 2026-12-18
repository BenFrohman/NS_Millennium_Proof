/-
Copyright (c) 2026 Benjamin Stanley Frohman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Benjamin Stanley Frohman
-/

import NSFormB.LogMax
import NSFormB.Uniform
import PeriodicNSContinuation.Semantics

/-!
# Semantics lock (Truth Gate) for `FormBStrainReduction`

PAPER_PATH: docs/FORMB_READINGS.md
PAPER_SHA256: c409a0f055e45e28067550bd75649ba7e31658d00912ff7cbeb38af37113578e
PAPER_SECTION: "1. Per-solution statement (lock `FormBStrainReduction`)"

PAPER_QUOTE_BEGIN
Let \(\nu > 0\) and \(s > 5/2\). Let \(u_0\) be a smooth, divergence-free, \(\mathbb{Z}^3\)-periodic velocity field (so \(u_0 \in H^s(\mathbb{T}^3)\)). Let \(T_*\) be the supremum of the times \(T\) for which a smooth \(\mathbb{Z}^3\)-periodic solution of the unmodified, unforced incompressible Navier–Stokes equations with datum \(u_0\) exists on \([0, T]\), and let \((u, p)\) be such a solution on \([0, T]\) for every \(0 < T < T_*\). Write \(\|S(t)\|_{L^\infty} = \sup_x \|S(t,x)\|\) with \(S = \tfrac12(\nabla u + (\nabla u)^\top)\) and \(\|\cdot\|\) the operator norm. Suppose that Form B holds: \(\int_0^T \|S(t)\|_{L^\infty}\,dt \le C_*(\|u_0\|_{H^s}, \nu, T)\) for every \(0 \le T < T_*\), where \(C_*\) is a real function of three real variables, evaluated at \((\|u_0\|_{H^s}, \nu, T)\), that may be chosen after \((u, p)\) and is bounded in \(T\) on every bounded time interval. Then \(T_* = \infty\), \(u\) and \(p\) are \(C^\infty\) on \([0, \infty) \times \mathbb{R}^3\), and \((u, p)\) is a \(\mathbb{Z}^3\)-periodic solution of the Navier–Stokes equations with datum \(u_0\) on \([0, \infty)\).
PAPER_QUOTE_END

**Transcription status: APPROVED UNDER STANDING RULE OF 2026-12-15.** The quote was reworded on 2026-12-10 to say
that `C*` may be chosen after `(u, p)`, which is what the Lean statement (unchanged) says; the
earlier wording ("a real function of ‖u₀‖_{H^s}, ν and T only") read as a uniform constant. The
earlier approval covered the earlier wording and does not carry over. The statement hashes are
unchanged.

The same file holds two further locks, `FormBPerSolutionEquivalence` and `FormBUniformReduction`,
with their own quotes from `docs/FORMB_READINGS.md` (sections 2 and 3), also APPROVED UNDER
STANDING RULE OF 2026-12-15.

`paper_claim` is written from the quote above with Mathlib notions only, plus the paper-side
transcriptions `TruthGate.paperSolOn` (smooth periodic solution on `[0, T]`), `TruthGate.paperTstar`
(the supremum `T*`) and `TruthGate.paperCurl` (`∇ × v`) of the companion library's own Truth
Gate (`PeriodicNSContinuation/Semantics.lean`), which are written with Mathlib only. It never
mentions `formal_claim`, the formal proof, or any `NSFormB` definition.

Scope: CONDITIONAL. Form B is the only open named hypothesis (with local boundedness of `C*`);
the log-maximum inequality is proved (`NSFormB.LogMax.logMaximumInequalityAlong_of_maximal`). Nothing here is a proof of the Navier–Stokes Millennium problem.
-/

open Set MeasureTheory FeffermanClayNS NavierStokes3D PeriodicNSContinuation
open scoped ContDiff Gradient

namespace NSFormB.Semantics

namespace FormBStrainReduction

-- TRUTH-GATE LOCK BEGIN
/-- Paper: `‖S(t)‖_{L^∞} = sup_x ‖S(t,x)‖` with `S = ½(∇u + (∇u)ᵀ)` and the operator norm
(the transpose of `∇u(x)` is its adjoint for the Euclidean inner product). -/
noncomputable def paperStrainLinf
    (v : EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3)) : ℝ :=
  ⨆ x, ‖(1 / 2 : ℝ) • (fderiv ℝ v x + ContinuousLinearMap.adjoint (fderiv ℝ v x))‖

/-- Paper: `‖u₀‖_{H^s} = (Σ_{k ∈ ℤ³, i} (1 + |k|²)^s |û_{0,k,i}|²)^{1/2}` with
`û_{k,i} = ∫_{[0,1]³} u_i(x) e^{-2πi k·x} dx`. -/
noncomputable def paperHsNorm (s : ℝ)
    (v : EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3)) : ℝ :=
  Real.sqrt (∑' q : (Fin 3 → ℤ) × Fin 3,
    (1 + ∑ j : Fin 3, ((q.1 j : ℝ)) ^ 2) ^ s *
      ‖∫ x in Set.Icc (0 : Fin 3 → ℝ) 1,
        ((v ((EuclideanSpace.equiv (Fin 3) ℝ).symm x) q.2 : ℝ) : ℂ) *
          Complex.exp (-(2 * Real.pi * Complex.I) *
            ∑ j : Fin 3, ((q.1 j : ℝ) : ℂ) * (x j : ℂ))‖ ^ 2)

/-- Paper, section 1 of `docs/FORMB_READINGS.md` (the quote above), transcribed literally. `C*` is
quantified after the datum and the solution. -/
def paper_claim : Prop :=
  ∀ ν s : ℝ, 0 < ν → 5 / 2 < s →
  ∀ u₀ : EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3),
    ContDiff ℝ (⊤ : ℕ∞) u₀ →
    (∀ x, ∑ i : Fin 3, fderiv ℝ (fun y => u₀ y i) x (EuclideanSpace.single i 1) = 0) →
    (∀ x (j : Fin 3), u₀ (x + EuclideanSpace.single j 1) = u₀ x) →
  ∀ (u : ℝ → EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3))
    (p : ℝ → EuclideanSpace ℝ (Fin 3) → ℝ),
    (∀ T : ℝ, 0 < T → (T : EReal) < TruthGate.paperTstar ν u₀ →
      TruthGate.paperSolOn ν u₀ T u p) →
  ∀ Cstar : ℝ → ℝ → ℝ → ℝ,
    (∀ T : ℝ, 0 ≤ T → (T : EReal) < TruthGate.paperTstar ν u₀ →
      ∫ t in (0 : ℝ)..T, paperStrainLinf (u t) ≤ Cstar (paperHsNorm s u₀) ν T) →
    (∀ T₀ : ℝ, ∃ B : ℝ, ∀ T ∈ Set.Icc (0 : ℝ) T₀, Cstar (paperHsNorm s u₀) ν T ≤ B) →
    TruthGate.paperTstar ν u₀ = ⊤ ∧
    ContDiffOn ℝ ∞ (fun q : ℝ × EuclideanSpace ℝ (Fin 3) => u q.1 q.2)
      (Set.Ici (0 : ℝ) ×ˢ Set.univ) ∧
    ContDiffOn ℝ ∞ (fun q : ℝ × EuclideanSpace ℝ (Fin 3) => p q.1 q.2)
      (Set.Ici (0 : ℝ) ×ˢ Set.univ) ∧
    (∀ t ≥ (0 : ℝ), ∀ x,
      derivWithin (fun s => u s x) (Set.Ici (0 : ℝ)) t + fderiv ℝ (u t) x (u t x) =
        ν • ∑ i : Fin 3, fderiv ℝ (fun y => fderiv ℝ (u t) y (EuclideanSpace.single i 1)) x
            (EuclideanSpace.single i 1) - ∇ (p t) x) ∧
    (∀ t ≥ (0 : ℝ), ∀ x,
      ∑ i : Fin 3, fderiv ℝ (fun y => u t y i) x (EuclideanSpace.single i 1) = 0) ∧
    (∀ x, u 0 x = u₀ x) ∧
    (∀ t ≥ (0 : ℝ), ∀ x (j : Fin 3),
      u t (x + EuclideanSpace.single j 1) = u t x ∧ p t (x + EuclideanSpace.single j 1) = p t x)

/-- What Lean proves (`NSFormB.global_of_formB_strain_real`). -/
def formal_claim : Prop :=
  ∀ ν s : ℝ, 0 < ν → 5 / 2 < s →
  ∀ u₀ : VelocityField, IsPeriodicSmoothInitialData u₀ →
  ∀ (u : TimeDependentVelocity) (p : TimeDependentPressure),
    IsPeriodicMaximalSolution ν u₀ u p →
  ∀ Cstar : ℝ → ℝ → ℝ → ℝ,
    NSFormB.FormBAlong ν s u₀ u Cstar →
    NSFormB.ConstantLocallyBounded Cstar (NSFormB.hsNorm s u₀) ν →
    periodicTstar ν u₀ = ⊤ ∧ IsPeriodicSmoothSolution ν u₀ (fun _ _ => 0) u p

/-- The formal strain norm is the paper's. -/
theorem strain_eq (v : VelocityField) : NSFormB.strainLinf v = paperStrainLinf v := by
  unfold NSFormB.strainLinf NSFormB.strainTensor paperStrainLinf
  rfl

/-- The formal `H^s` norm is the paper's. -/
theorem hs_eq (s : ℝ) (v : VelocityField) : NSFormB.hsNorm s v = paperHsNorm s v := by
  unfold NSFormB.hsNorm NSFormB.cellFourierCoeff paperHsNorm
  rfl

/-- The formal maximal-solution predicate is the paper's. -/
theorem maximal_iff (ν : ℝ) (u₀ : VelocityField) (u : TimeDependentVelocity)
    (p : TimeDependentPressure) :
    IsPeriodicMaximalSolution ν u₀ u p ↔
      ∀ T : ℝ, 0 < T → (T : EReal) < TruthGate.paperTstar ν u₀ →
        TruthGate.paperSolOn ν u₀ T u p := by
  unfold IsPeriodicMaximalSolution
  constructor
  · intro h T hT hlt
    exact (TruthGate.solOn_iff ν u₀ T u p).1
      (h T hT (lt_of_lt_of_eq hlt (TruthGate.tstar_eq ν u₀).symm))
  · intro h T hT hlt
    exact (TruthGate.solOn_iff ν u₀ T u p).2
      (h T hT (lt_of_lt_of_eq hlt (TruthGate.tstar_eq ν u₀)))

/-- The formal global smooth-solution predicate is the paper's conclusion. -/
theorem global_iff (ν : ℝ) (u₀ : VelocityField) (u : TimeDependentVelocity)
    (p : TimeDependentPressure) :
    IsPeriodicSmoothSolution ν u₀ (fun _ _ => 0) u p ↔
      (ContDiffOn ℝ ∞ (fun q : ℝ × EuclideanSpace ℝ (Fin 3) => u q.1 q.2)
          (Set.Ici (0 : ℝ) ×ˢ Set.univ) ∧
        ContDiffOn ℝ ∞ (fun q : ℝ × EuclideanSpace ℝ (Fin 3) => p q.1 q.2)
          (Set.Ici (0 : ℝ) ×ˢ Set.univ) ∧
        (∀ t ≥ (0 : ℝ), ∀ x,
          derivWithin (fun s => u s x) (Set.Ici (0 : ℝ)) t + fderiv ℝ (u t) x (u t x) =
            ν • ∑ i : Fin 3, fderiv ℝ (fun y => fderiv ℝ (u t) y (EuclideanSpace.single i 1)) x
                (EuclideanSpace.single i 1) - ∇ (p t) x) ∧
        (∀ t ≥ (0 : ℝ), ∀ x,
          ∑ i : Fin 3, fderiv ℝ (fun y => u t y i) x (EuclideanSpace.single i 1) = 0) ∧
        (∀ x, u 0 x = u₀ x) ∧
        (∀ t ≥ (0 : ℝ), ∀ x (j : Fin 3),
          u t (x + EuclideanSpace.single j 1) = u t x ∧
            p t (x + EuclideanSpace.single j 1) = p t x)) := by
  constructor
  · rintro ⟨hpu, hpp, hsu, hsp, hns, hdiv, h0⟩
    refine ⟨hsu, hsp, ?_, hdiv, h0, ?_⟩
    · intro t ht x
      have := hns t ht x
      simp only [convective, laplacian, pressureGradient, add_zero] at this
      exact this
    · intro t ht x j
      exact ⟨(TruthGate.periodic_iff (u t)).1 (hpu t ht) x j,
        (TruthGate.periodic_iff (p t)).1 (hpp t ht) x j⟩
  · rintro ⟨hsu, hsp, hns, hdiv, h0, hper⟩
    refine ⟨fun t ht => (TruthGate.periodic_iff (u t)).2 fun x j => (hper t ht x j).1,
      fun t ht => (TruthGate.periodic_iff (p t)).2 fun x j => (hper t ht x j).2, hsu, hsp, ?_,
      hdiv, h0⟩
    intro t ht x
    simp only [convective, laplacian, pressureGradient, add_zero]
    exact hns t ht x

/-- **Fixed once.** The correspondence: unpack the data predicate, translate the solution class
and `T*` (`TruthGate.solOn_iff`, `TruthGate.tstar_eq`), and identify the norms. -/
theorem intended_correspondence : formal_claim ↔ paper_claim := by
  constructor
  · intro h ν s hν hs u₀ hsm hd hp u p hmax Cstar hB hC
    have hdata : IsPeriodicSmoothInitialData u₀ := (TruthGate.data_iff u₀).2 ⟨hsm, hd, hp⟩
    have hm : IsPeriodicMaximalSolution ν u₀ u p := (maximal_iff ν u₀ u p).2 hmax
    have hB' : NSFormB.FormBAlong ν s u₀ u Cstar := by
      intro T hT hlt
      have := hB T hT (lt_of_lt_of_eq hlt (TruthGate.tstar_eq ν u₀))
      simpa only [strain_eq, hs_eq] using this
    have hC' : NSFormB.ConstantLocallyBounded Cstar (NSFormB.hsNorm s u₀) ν := by
      intro T₀
      simpa only [hs_eq] using hC T₀
    obtain ⟨htop, hsol⟩ := h ν s hν hs u₀ hdata u p hm Cstar hB' hC'
    exact ⟨(TruthGate.tstar_eq ν u₀).symm.trans htop, (global_iff ν u₀ u p).1 hsol⟩
  · intro h ν s hν hs u₀ hdata u p hmax Cstar hB hC
    obtain ⟨hsm, hd, hp⟩ := (TruthGate.data_iff u₀).1 hdata
    obtain ⟨htop, hsol⟩ := h ν s hν hs u₀ hsm hd hp u p ((maximal_iff ν u₀ u p).1 hmax) Cstar
      (by
        intro T hT hlt
        have := hB T hT (lt_of_lt_of_eq hlt (TruthGate.tstar_eq ν u₀).symm)
        simpa only [strain_eq, hs_eq] using this)
      (by
        intro T₀
        simpa only [hs_eq] using hC T₀)
    exact ⟨(TruthGate.tstar_eq ν u₀).trans htop, (global_iff ν u₀ u p).2 hsol⟩
-- TRUTH-GATE LOCK END

end FormBStrainReduction

/-! ## Paper-side vocabulary for the locks `FormBPerSolutionEquivalence` and `FormBUniformReduction`

Written from `docs/FORMB_READINGS.md` with Mathlib notions, the companion library's paper-side
`TruthGate.paperSolOn` / `TruthGate.paperTstar`, and the paper-side norms
`FormBStrainReduction.paperStrainLinf` / `FormBStrainReduction.paperHsNorm` above. Nothing here
mentions an `NSFormB` definition. -/

namespace FormBReadingsPaper

/-- Paper: `u₀` is smooth, divergence-free and `ℤ³`-periodic (unit shifts). -/
def paperData (u₀ : EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3)) : Prop :=
  ContDiff ℝ (⊤ : ℕ∞) u₀ ∧
    (∀ x, ∑ i : Fin 3, fderiv ℝ (fun y => u₀ y i) x (EuclideanSpace.single i 1) = 0) ∧
    (∀ x (j : Fin 3), u₀ (x + EuclideanSpace.single j 1) = u₀ x)

/-- Paper: `(u, p)` is a maximal solution from `u₀`: a smooth periodic solution on `[0, T]` for
every `0 < T < T*(u₀)`. -/
def paperMaximal (ν : ℝ) (u₀ : EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3)) (u : ℝ → EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3))
    (p : ℝ → EuclideanSpace ℝ (Fin 3) → ℝ) : Prop :=
  ∀ T : ℝ, 0 < T → (T : EReal) < TruthGate.paperTstar ν u₀ → TruthGate.paperSolOn ν u₀ T u p

/-- Paper: `(u, p)` is `C^∞` on `[0, ∞) × ℝ³` and a `ℤ³`-periodic solution with datum `u₀` on
`[0, ∞)`. -/
def paperGlobal (ν : ℝ) (u₀ : EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3)) (u : ℝ → EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3))
    (p : ℝ → EuclideanSpace ℝ (Fin 3) → ℝ) : Prop :=
    ContDiffOn ℝ ∞ (fun q : ℝ × EuclideanSpace ℝ (Fin 3) => u q.1 q.2)
      (Set.Ici (0 : ℝ) ×ˢ Set.univ) ∧
    ContDiffOn ℝ ∞ (fun q : ℝ × EuclideanSpace ℝ (Fin 3) => p q.1 q.2)
      (Set.Ici (0 : ℝ) ×ˢ Set.univ) ∧
    (∀ t ≥ (0 : ℝ), ∀ x,
      derivWithin (fun s => u s x) (Set.Ici (0 : ℝ)) t + fderiv ℝ (u t) x (u t x) =
        ν • ∑ i : Fin 3, fderiv ℝ (fun y => fderiv ℝ (u t) y (EuclideanSpace.single i 1)) x
            (EuclideanSpace.single i 1) - ∇ (p t) x) ∧
    (∀ t ≥ (0 : ℝ), ∀ x,
      ∑ i : Fin 3, fderiv ℝ (fun y => u t y i) x (EuclideanSpace.single i 1) = 0) ∧
    (∀ x, u 0 x = u₀ x) ∧
    (∀ t ≥ (0 : ℝ), ∀ x (j : Fin 3),
      u t (x + EuclideanSpace.single j 1) = u t x ∧ p t (x + EuclideanSpace.single j 1) = p t x)

/-- Paper: `∫₀ᵀ ‖S(t)‖_{L^∞} dt ≤ C*(‖u₀‖_{H^s}, ν, T)` for every `0 ≤ T < T*`. -/
def paperBoundBelowTstar (ν s : ℝ) (u₀ : EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3)) (u : ℝ → EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3))
    (Cstar : ℝ → ℝ → ℝ → ℝ) : Prop :=
  ∀ T : ℝ, 0 ≤ T → (T : EReal) < TruthGate.paperTstar ν u₀ →
    ∫ t in (0 : ℝ)..T, FormBStrainReduction.paperStrainLinf (u t) ≤
      Cstar (FormBStrainReduction.paperHsNorm s u₀) ν T

/-- Paper: `∫₀ᵗ ‖S(τ)‖_{L^∞} dτ ≤ C*(‖u₀‖_{H^s}, ν, T)` for every real `T` and every `t` with
`0 ≤ t ≤ T` and `t < T*`. -/
def paperBoundEveryHorizon (ν s : ℝ) (u₀ : EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3)) (u : ℝ → EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3))
    (Cstar : ℝ → ℝ → ℝ → ℝ) : Prop :=
  ∀ T t : ℝ, 0 ≤ t → t ≤ T → (t : EReal) < TruthGate.paperTstar ν u₀ →
    ∫ τ in (0 : ℝ)..t, FormBStrainReduction.paperStrainLinf (u τ) ≤
      Cstar (FormBStrainReduction.paperHsNorm s u₀) ν T

/-- Paper: `T ↦ C*(d, ν, T)` is bounded on every interval `[0, T₀]`. -/
def paperBoundedOnIntervals (Cstar : ℝ → ℝ → ℝ → ℝ) (d ν : ℝ) : Prop :=
  ∀ T₀ : ℝ, ∃ B : ℝ, ∀ T ∈ Set.Icc (0 : ℝ) T₀, Cstar d ν T ≤ B

end FormBReadingsPaper

/-! Translation lemmas between the formal and the paper vocabulary (used by the correspondences
below; they are not lock statements). -/

namespace FormBReadingsBridge

open FormBReadingsPaper

theorem data_iff (u₀ : VelocityField) : IsPeriodicSmoothInitialData u₀ ↔ paperData u₀ := by
  unfold paperData
  exact TruthGate.data_iff u₀

theorem maximal_iff (ν : ℝ) (u₀ : VelocityField) (u : TimeDependentVelocity)
    (p : TimeDependentPressure) : IsPeriodicMaximalSolution ν u₀ u p ↔ paperMaximal ν u₀ u p := by
  unfold paperMaximal
  exact FormBStrainReduction.maximal_iff ν u₀ u p

theorem global_iff (ν : ℝ) (u₀ : VelocityField) (u : TimeDependentVelocity)
    (p : TimeDependentPressure) :
    IsPeriodicSmoothSolution ν u₀ (fun _ _ => 0) u p ↔ paperGlobal ν u₀ u p := by
  unfold paperGlobal
  exact FormBStrainReduction.global_iff ν u₀ u p

theorem along_iff (ν s : ℝ) (u₀ : VelocityField) (u : TimeDependentVelocity)
    (Cstar : ℝ → ℝ → ℝ → ℝ) : NSFormB.FormBAlong ν s u₀ u Cstar ↔ paperBoundBelowTstar ν s u₀ u Cstar := by
  unfold NSFormB.FormBAlong paperBoundBelowTstar
  simp only [FormBStrainReduction.strain_eq, FormBStrainReduction.hs_eq, TruthGate.tstar_eq,
    iff_self]

theorem upTo_iff (ν s : ℝ) (u₀ : VelocityField) (u : TimeDependentVelocity)
    (Cstar : ℝ → ℝ → ℝ → ℝ) : NSFormB.FormBUpTo ν s u₀ u Cstar ↔ paperBoundEveryHorizon ν s u₀ u Cstar := by
  unfold NSFormB.FormBUpTo paperBoundEveryHorizon
  simp only [FormBStrainReduction.strain_eq, FormBStrainReduction.hs_eq, TruthGate.tstar_eq,
    iff_self]

theorem bdd_iff (Cstar : ℝ → ℝ → ℝ → ℝ) (d ν : ℝ) :
    NSFormB.ConstantLocallyBounded Cstar d ν ↔ paperBoundedOnIntervals Cstar d ν := by
  unfold NSFormB.ConstantLocallyBounded paperBoundedOnIntervals
  exact Iff.rfl

theorem uniform_iff (ν s : ℝ) (Cstar : ℝ → ℝ → ℝ → ℝ) :
    NSFormB.FormBUniform ν s Cstar ↔
      ∀ u₀ : EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3), paperData u₀ →
        ∀ (u : ℝ → EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3)) (p : ℝ → EuclideanSpace ℝ (Fin 3) → ℝ),
          paperMaximal ν u₀ u p → paperBoundEveryHorizon ν s u₀ u Cstar := by
  unfold NSFormB.FormBUniform
  simp only [FormBReadingsBridge.data_iff, FormBReadingsBridge.maximal_iff,
    FormBReadingsBridge.upTo_iff, iff_self]

theorem uniformAlong_iff (ν s : ℝ) (Cstar : ℝ → ℝ → ℝ → ℝ) :
    NSFormB.FormBUniformAlong ν s Cstar ↔
      ∀ u₀ : EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3), paperData u₀ →
        ∀ (u : ℝ → EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3)) (p : ℝ → EuclideanSpace ℝ (Fin 3) → ℝ),
          paperMaximal ν u₀ u p → paperBoundBelowTstar ν s u₀ u Cstar := by
  unfold NSFormB.FormBUniformAlong
  simp only [FormBReadingsBridge.data_iff, FormBReadingsBridge.maximal_iff,
    FormBReadingsBridge.along_iff, iff_self]

end FormBReadingsBridge

/-!
# Semantics lock (Truth Gate) for `FormBPerSolutionEquivalence`

PAPER_PATH: docs/FORMB_READINGS.md
PAPER_SECTION: "2. Per-solution reading: Form B for one solution is equivalent to \(T_* = \infty\) (lock `FormBPerSolutionEquivalence`)"

PAPER_QUOTE_BEGIN FormBPerSolutionEquivalence
Let \(\nu > 0\) and \(s \in \mathbb{R}\). Let \(u_0\) be a smooth, divergence-free, \(\mathbb{Z}^3\)-periodic velocity field, let \(T_*\) be the supremum of the times \(T\) for which a smooth \(\mathbb{Z}^3\)-periodic solution of the unmodified, unforced incompressible Navier–Stokes equations with datum \(u_0\) exists on \([0, T]\), and let \((u, p)\) be such a solution on \([0, T]\) for every \(0 < T < T_*\). Write \(\|S(t)\|_{L^\infty} = \sup_x \|S(t,x)\|\) with \(S = \tfrac12(\nabla u + (\nabla u)^\top)\) and \(\|\cdot\|\) the operator norm. Then (b) holds if and only if (a) holds, and (c) holds if and only if (a) holds, where: (a) \(T_* = \infty\); (b) there is a real function \(C_*\) of three real variables such that \(\int_0^T \|S(t)\|_{L^\infty}\,dt \le C_*(\|u_0\|_{H^s}, \nu, T)\) for every \(0 \le T < T_*\) and \(T \mapsto C_*(\|u_0\|_{H^s}, \nu, T)\) is bounded on every interval \([0, T_0]\); (c) there is a real function \(C_*\) of three real variables such that \(\int_0^t \|S(\tau)\|_{L^\infty}\,d\tau \le C_*(\|u_0\|_{H^s}, \nu, T)\) for every real \(T\) and every \(t\) with \(0 \le t \le T\) and \(t < T_*\). In (b) and (c), \(C_*\) may be chosen after \((u, p)\).
PAPER_QUOTE_END FormBPerSolutionEquivalence

**Transcription status: APPROVED UNDER STANDING RULE OF 2026-12-15.**
-/

namespace FormBPerSolutionEquivalence

-- TRUTH-GATE LOCK BEGIN
/-- Paper, section 2 of `docs/FORMB_READINGS.md`, transcribed literally. `C*` is quantified after
the datum and the solution. -/
def paper_claim : Prop :=
  ∀ ν s : ℝ, 0 < ν → ∀ u₀ : EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3), FormBReadingsPaper.paperData u₀ →
  ∀ (u : ℝ → EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3)) (p : ℝ → EuclideanSpace ℝ (Fin 3) → ℝ), FormBReadingsPaper.paperMaximal ν u₀ u p →
    ((∃ Cstar : ℝ → ℝ → ℝ → ℝ, FormBReadingsPaper.paperBoundBelowTstar ν s u₀ u Cstar ∧
        FormBReadingsPaper.paperBoundedOnIntervals Cstar (FormBStrainReduction.paperHsNorm s u₀) ν) ↔
      TruthGate.paperTstar ν u₀ = ⊤) ∧
    ((∃ Cstar : ℝ → ℝ → ℝ → ℝ, FormBReadingsPaper.paperBoundEveryHorizon ν s u₀ u Cstar) ↔
      TruthGate.paperTstar ν u₀ = ⊤)

/-- What Lean proves (`NSFormB.formB_perSolution_equivalence`). -/
def formal_claim : Prop :=
  ∀ ν s : ℝ, 0 < ν → ∀ u₀ : VelocityField, IsPeriodicSmoothInitialData u₀ →
  ∀ (u : TimeDependentVelocity) (p : TimeDependentPressure), IsPeriodicMaximalSolution ν u₀ u p →
    ((∃ Cstar : ℝ → ℝ → ℝ → ℝ, NSFormB.FormBAlong ν s u₀ u Cstar ∧
        NSFormB.ConstantLocallyBounded Cstar (NSFormB.hsNorm s u₀) ν) ↔
      periodicTstar ν u₀ = ⊤) ∧
    ((∃ Cstar : ℝ → ℝ → ℝ → ℝ, NSFormB.FormBUpTo ν s u₀ u Cstar) ↔ periodicTstar ν u₀ = ⊤)

/-- **Fixed once.** The correspondence: translate the data and maximal-solution predicates, `T*`,
the two forms of Form B, the `H^s` norm and local boundedness. -/
theorem intended_correspondence : formal_claim ↔ paper_claim := by
  unfold formal_claim paper_claim
  simp only [FormBReadingsBridge.data_iff, FormBReadingsBridge.maximal_iff,
    FormBReadingsBridge.along_iff, FormBReadingsBridge.upTo_iff, FormBReadingsBridge.bdd_iff,
    FormBStrainReduction.hs_eq, TruthGate.tstar_eq, iff_self]
-- TRUTH-GATE LOCK END

end FormBPerSolutionEquivalence

/-!
# Semantics lock (Truth Gate) for `FormBUniformReduction`

PAPER_PATH: docs/FORMB_READINGS.md
PAPER_SECTION: "3. Uniform reading: one \(C_*\) fixed before the data (lock `FormBUniformReduction`)"

PAPER_QUOTE_BEGIN FormBUniformReduction
Let \(\nu > 0\) and \(s \in \mathbb{R}\), and let \(C_*\) be one real function of three real variables, fixed before the data. For a smooth, divergence-free, \(\mathbb{Z}^3\)-periodic velocity field \(u_0\), let \(T_*(u_0)\) be the supremum of the times \(T\) for which a smooth \(\mathbb{Z}^3\)-periodic solution of the unmodified, unforced incompressible Navier–Stokes equations with datum \(u_0\) exists on \([0, T]\), and call \((u, p)\) a maximal solution from \(u_0\) if it is such a solution on \([0, T]\) for every \(0 < T < T_*(u_0)\). Write \(\|S(t)\|_{L^\infty} = \sup_x \|S(t,x)\|\) with \(S = \tfrac12(\nabla u + (\nabla u)^\top)\) and \(\|\cdot\|\) the operator norm. (i) Suppose that uniform Form B holds: for every such \(u_0\), every maximal solution \((u, p)\) from \(u_0\), every real \(T\) and every \(t\) with \(0 \le t \le T\) and \(t < T_*(u_0)\), \(\int_0^t \|S(\tau)\|_{L^\infty}\,d\tau \le C_*(\|u_0\|_{H^s}, \nu, T)\). Then for every such \(u_0\): \(T_*(u_0) = \infty\), a maximal solution from \(u_0\) exists, and every maximal solution \((u, p)\) from \(u_0\) is \(C^\infty\) on \([0, \infty) \times \mathbb{R}^3\) and is a \(\mathbb{Z}^3\)-periodic solution of the Navier–Stokes equations with datum \(u_0\) on \([0, \infty)\). (ii) The same conclusion holds if instead, for every such \(u_0\), every maximal solution \((u, p)\) from \(u_0\) and every \(0 \le T < T_*(u_0)\), \(\int_0^T \|S(t)\|_{L^\infty}\,dt \le C_*(\|u_0\|_{H^s}, \nu, T)\), and for every real \(d\) the function \(T \mapsto C_*(d, \nu, T)\) is bounded on every interval \([0, T_0]\).
PAPER_QUOTE_END FormBUniformReduction

**Transcription status: APPROVED UNDER STANDING RULE OF 2026-12-15.**
-/

namespace FormBUniformReduction

-- TRUTH-GATE LOCK BEGIN
/-- Paper, section 3 of `docs/FORMB_READINGS.md`, transcribed literally. `C*` is quantified before
the data. -/
def paper_claim : Prop :=
  ∀ ν s : ℝ, 0 < ν → ∀ Cstar : ℝ → ℝ → ℝ → ℝ,
    ((∀ u₀ : EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3), FormBReadingsPaper.paperData u₀ →
        ∀ (u : ℝ → EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3)) (p : ℝ → EuclideanSpace ℝ (Fin 3) → ℝ),
          FormBReadingsPaper.paperMaximal ν u₀ u p →
            FormBReadingsPaper.paperBoundEveryHorizon ν s u₀ u Cstar) →
      ∀ u₀ : EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3), FormBReadingsPaper.paperData u₀ →
        TruthGate.paperTstar ν u₀ = ⊤ ∧
        (∃ (u : ℝ → EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3)) (p : ℝ → EuclideanSpace ℝ (Fin 3) → ℝ),
          FormBReadingsPaper.paperMaximal ν u₀ u p) ∧
        ∀ (u : ℝ → EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3)) (p : ℝ → EuclideanSpace ℝ (Fin 3) → ℝ),
          FormBReadingsPaper.paperMaximal ν u₀ u p → FormBReadingsPaper.paperGlobal ν u₀ u p) ∧
    ((∀ u₀ : EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3), FormBReadingsPaper.paperData u₀ →
        ∀ (u : ℝ → EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3)) (p : ℝ → EuclideanSpace ℝ (Fin 3) → ℝ),
          FormBReadingsPaper.paperMaximal ν u₀ u p →
            FormBReadingsPaper.paperBoundBelowTstar ν s u₀ u Cstar) →
      (∀ d : ℝ, FormBReadingsPaper.paperBoundedOnIntervals Cstar d ν) →
      ∀ u₀ : EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3), FormBReadingsPaper.paperData u₀ →
        TruthGate.paperTstar ν u₀ = ⊤ ∧
        (∃ (u : ℝ → EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3)) (p : ℝ → EuclideanSpace ℝ (Fin 3) → ℝ),
          FormBReadingsPaper.paperMaximal ν u₀ u p) ∧
        ∀ (u : ℝ → EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3)) (p : ℝ → EuclideanSpace ℝ (Fin 3) → ℝ),
          FormBReadingsPaper.paperMaximal ν u₀ u p → FormBReadingsPaper.paperGlobal ν u₀ u p)

/-- What Lean proves (`NSFormB.formB_uniform_reduction`). -/
def formal_claim : Prop :=
  ∀ ν s : ℝ, 0 < ν → ∀ Cstar : ℝ → ℝ → ℝ → ℝ,
    (NSFormB.FormBUniform ν s Cstar →
      ∀ u₀ : VelocityField, IsPeriodicSmoothInitialData u₀ →
        periodicTstar ν u₀ = ⊤ ∧
        (∃ (u : TimeDependentVelocity) (p : TimeDependentPressure),
          IsPeriodicMaximalSolution ν u₀ u p) ∧
        ∀ (u : TimeDependentVelocity) (p : TimeDependentPressure),
          IsPeriodicMaximalSolution ν u₀ u p → IsPeriodicSmoothSolution ν u₀ (fun _ _ => 0) u p) ∧
    (NSFormB.FormBUniformAlong ν s Cstar → (∀ d : ℝ, NSFormB.ConstantLocallyBounded Cstar d ν) →
      ∀ u₀ : VelocityField, IsPeriodicSmoothInitialData u₀ →
        periodicTstar ν u₀ = ⊤ ∧
        (∃ (u : TimeDependentVelocity) (p : TimeDependentPressure),
          IsPeriodicMaximalSolution ν u₀ u p) ∧
        ∀ (u : TimeDependentVelocity) (p : TimeDependentPressure),
          IsPeriodicMaximalSolution ν u₀ u p → IsPeriodicSmoothSolution ν u₀ (fun _ _ => 0) u p)

/-- **Fixed once.** The correspondence: translate uniform Form B, the data predicate, the
maximal-solution predicate, `T*`, local boundedness and the global conclusion. -/
theorem intended_correspondence : formal_claim ↔ paper_claim := by
  unfold formal_claim paper_claim
  simp only [FormBReadingsBridge.uniform_iff, FormBReadingsBridge.uniformAlong_iff,
    FormBReadingsBridge.data_iff, FormBReadingsBridge.maximal_iff, FormBReadingsBridge.global_iff,
    FormBReadingsBridge.bdd_iff, TruthGate.tstar_eq, iff_self]
-- TRUTH-GATE LOCK END

end FormBUniformReduction

end NSFormB.Semantics
