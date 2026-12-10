/-
Copyright (c) 2026 Benjamin Stanley Frohman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Benjamin Stanley Frohman
-/

import NSFormB.Basic
import PeriodicNSContinuation.Semantics

/-!
# Semantics lock (Truth Gate) for `FormBStrainReduction`

PAPER_PATH: docs/OFFICIAL_CONDITIONAL_THEOREM.md
PAPER_SHA256: e2a95661c81de0af1d3445c4edcf846f8f7f28171ff39aebd01f6f8d8756be3c
PAPER_SECTION: "Lean-checked statement"

PAPER_QUOTE_BEGIN
Let \(\nu > 0\) and \(s > 5/2\). Let \(u_0\) be a smooth, divergence-free, \(\mathbb{Z}^3\)-periodic velocity field (so \(u_0 \in H^s(\mathbb{T}^3)\)). Let \(T_*\) be the supremum of the times \(T\) for which a smooth \(\mathbb{Z}^3\)-periodic solution of the unmodified, unforced incompressible Navier–Stokes equations with datum \(u_0\) exists on \([0, T]\), and let \((u, p)\) be such a solution on \([0, T]\) for every \(0 < T < T_*\). Write \(M(t) = \sup_x |\omega(t,x)|\) with \(\omega = \nabla \times u\), and \(\|S(t)\|_{L^\infty} = \sup_x \|S(t,x)\|\) with \(S = \tfrac12(\nabla u + (\nabla u)^\top)\) and \(\|\cdot\|\) the operator norm. Suppose that the log-maximum inequality \(M(T) \le M(0)\exp\int_0^T \|S(t)\|_{L^\infty}\,dt\) holds for every \(0 \le T < T_*\), and that Form B holds: \(\int_0^T \|S(t)\|_{L^\infty}\,dt \le C_*(\|u_0\|_{H^s}, \nu, T)\) for every \(0 \le T < T_*\), where \(C_*\) is a real function of \(\|u_0\|_{H^s}\), \(\nu\) and \(T\) only that is bounded on every bounded time interval. Then \(T_* = \infty\), \(u\) and \(p\) are \(C^\infty\) on \([0, \infty) \times \mathbb{R}^3\), and \((u, p)\) is a \(\mathbb{Z}^3\)-periodic solution of the Navier–Stokes equations with datum \(u_0\) on \([0, \infty)\).
PAPER_QUOTE_END

**Transcription status: PENDING AUTHOR APPROVAL** (Frohman, Benjamin Stanley). Until the author
approves it in writing, a green gate certifies only that the public theorem inhabits the
transcription as written, not that the transcription is the reading the author intends.

`paper_claim` is written from the quote above with Mathlib notions only, plus the paper-side
transcriptions `TruthGate.paperSolOn` (smooth periodic solution on `[0, T]`), `TruthGate.paperTstar`
(the supremum `T*`) and `TruthGate.paperCurl` (`∇ × v`) of the companion library's own Truth
Gate (`PeriodicNSContinuation/Semantics.lean`), which are written with Mathlib only. It never
mentions `formal_claim`, the formal proof, or any `NSFormB` definition.

Scope: CONDITIONAL. The log-maximum inequality is a named hypothesis, Form B is an open named
hypothesis. Nothing here is a proof of the Navier–Stokes Millennium problem.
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

/-- Paper, section "Lean-checked statement" of `docs/OFFICIAL_CONDITIONAL_THEOREM.md`
(sha256 `e2a95661c81de0af1d3445c4edcf846f8f7f28171ff39aebd01f6f8d8756be3c`), transcribed literally. -/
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
      (⨆ x, ‖TruthGate.paperCurl (u T) x‖) ≤
        (⨆ x, ‖TruthGate.paperCurl (u 0) x‖) *
          Real.exp (∫ t in (0 : ℝ)..T, paperStrainLinf (u t))) →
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

/-- What Lean proves (`NSFormB.global_of_formB_strain_kato`). -/
def formal_claim : Prop :=
  ∀ ν s : ℝ, 0 < ν → 5 / 2 < s →
  ∀ u₀ : VelocityField, IsPeriodicSmoothInitialData u₀ →
  ∀ (u : TimeDependentVelocity) (p : TimeDependentPressure),
    IsPeriodicMaximalSolution ν u₀ u p →
  ∀ Cstar : ℝ → ℝ → ℝ → ℝ,
    NSFormB.LogMaximumInequalityAlong ν u₀ u →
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
  · intro h ν s hν hs u₀ hsm hd hp u p hmax Cstar hlog hB hC
    have hdata : IsPeriodicSmoothInitialData u₀ := (TruthGate.data_iff u₀).2 ⟨hsm, hd, hp⟩
    have hm : IsPeriodicMaximalSolution ν u₀ u p := (maximal_iff ν u₀ u p).2 hmax
    have hlog' : NSFormB.LogMaximumInequalityAlong ν u₀ u := by
      intro T hT hlt
      have := hlog T hT (lt_of_lt_of_eq hlt (TruthGate.tstar_eq ν u₀))
      rw [TruthGate.supNorm_eq, TruthGate.supNorm_eq]
      simpa only [strain_eq] using this
    have hB' : NSFormB.FormBAlong ν s u₀ u Cstar := by
      intro T hT hlt
      have := hB T hT (lt_of_lt_of_eq hlt (TruthGate.tstar_eq ν u₀))
      simpa only [strain_eq, hs_eq] using this
    have hC' : NSFormB.ConstantLocallyBounded Cstar (NSFormB.hsNorm s u₀) ν := by
      intro T₀
      simpa only [hs_eq] using hC T₀
    obtain ⟨htop, hsol⟩ := h ν s hν hs u₀ hdata u p hm Cstar hlog' hB' hC'
    exact ⟨(TruthGate.tstar_eq ν u₀).symm.trans htop, (global_iff ν u₀ u p).1 hsol⟩
  · intro h ν s hν hs u₀ hdata u p hmax Cstar hlog hB hC
    obtain ⟨hsm, hd, hp⟩ := (TruthGate.data_iff u₀).1 hdata
    obtain ⟨htop, hsol⟩ := h ν s hν hs u₀ hsm hd hp u p ((maximal_iff ν u₀ u p).1 hmax) Cstar
      (by
        intro T hT hlt
        have := hlog T hT (lt_of_lt_of_eq hlt (TruthGate.tstar_eq ν u₀).symm)
        rw [TruthGate.supNorm_eq, TruthGate.supNorm_eq] at this
        simpa only [strain_eq] using this)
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

end NSFormB.Semantics
