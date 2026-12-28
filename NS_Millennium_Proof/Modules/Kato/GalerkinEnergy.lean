/-
Copyright (c) 2026 Benjamin Stanley Frohman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Benjamin Stanley Frohman
-/

module

public import NS_Millennium_Proof.Modules.Kato.Galerkin

/-!
# Exact energy cancellation, dissipation identity, and Poincaré decay for Galerkin Navier–Stokes

This module proves the fundamental a priori energy theory for the finite-mode Galerkin
truncation of the incompressible Navier–Stokes equations on `𝕋ᵈ` defined in
`NS_Millennium_Proof.Modules.Kato.Galerkin`.

## Main definitions

* `NavierStokes.Galerkin.modeNormSq`: squared Euclidean norm `∑ i, ‖v i‖²` of a Fourier mode.
* `NavierStokes.Galerkin.galerkinEnergy`: kinetic energy `E(a) = (1 / 2) ∑ n ∈ K, ‖a n‖²`.
* `NavierStokes.Galerkin.galerkinEnstrophy`: scaled enstrophy `Ω(a) = ∑ n ∈ K, |n|² ‖a n‖²`.
* `NavierStokes.Galerkin.IsDivFree`: spectral incompressibility `n · a n = 0` for all `n ∈ K`.
* `NavierStokes.Galerkin.IsSymmetricModes`: `K = -K`.
* `NavierStokes.Galerkin.IsHermitian`: reality condition `a (-n) = conj (a n)`.

## Main statements

* `NavierStokes.Galerkin.lerayProj_idem`, `lerayProj_neg`, `lerayProj_conj`:
  algebraic properties of the Leray–Helmholtz symbol `P(n)`.
* `NavierStokes.Galerkin.modeInner_lerayProj_of_divFree`: orthogonality of `I - P(n)` to
  divergence-free modes.
* `NavierStokes.Galerkin.vectorField_divFree`, `vectorField_hermitian`:
  the Galerkin Navier–Stokes vector field preserves divergence-free and real-valued states.
* `NavierStokes.Galerkin.convection_energy_cancel`, `lerayProj_convection_energy_cancel`:
  exact nonlinear energy cancellation `Re ⟨(u · ∇)u, u⟩ = 0` for symmetric, Hermitian,
  divergence-free Galerkin states.
* `NavierStokes.Galerkin.hasDerivAt_galerkinEnergy`: exact energy dissipation identity
  `d/dt E(a(t)) = -4 π² ν Ω(a(t))`.
* `NavierStokes.Galerkin.galerkinEnergy_antitone`: monotone energy decay `E(a(t)) ≤ E(a(t₀))`
  for `ν ≥ 0`.
* `NavierStokes.Galerkin.galerkinEnergy_exp_decay`: exponential Poincaré decay
  `E(a(t)) ≤ E(a(t₀)) exp(-8 π² ν (t - t₀))` for mean-zero modes (`0 ∉ K`) and `ν ≥ 0`.
-/

@[expose] public section

noncomputable section

open Complex Set
open scoped Real

namespace NavierStokes.Galerkin

variable {d : Type*} [Fintype d]

/-- Squared Euclidean norm `∑ i, ‖v i‖²` of a complex Fourier mode `v : d → ℂ`. -/
def modeNormSq (v : d → ℂ) : ℝ := ∑ i, ‖v i‖ ^ 2

/-- Kinetic energy `E(a) = (1 / 2) ∑ n ∈ K, ‖a n‖²` of a Galerkin velocity field. -/
def galerkinEnergy (K : Finset (d → ℤ)) (a : K → d → ℂ) : ℝ :=
  (1 / 2 : ℝ) * ∑ n : K, modeNormSq (a n)

/-- Scaled enstrophy `Ω(a) = ∑ n ∈ K, |n|² ‖a n‖²` (so `‖∇u‖²_{L²} = 4 π² Ω(a)`). -/
def galerkinEnstrophy (K : Finset (d → ℤ)) (a : K → d → ℂ) : ℝ :=
  ∑ n : K, wavevectorNormSq (n : d → ℤ) * modeNormSq (a n)

/-- Spectral divergence-free condition: `n · a n = 0` for every `n ∈ K`. -/
def IsDivFree (K : Finset (d → ℤ)) (a : K → d → ℂ) : Prop :=
  ∀ n : K, ∑ j, ((n : d → ℤ) j : ℂ) * a n j = 0

/-- Symmetry of the mode set under negation: `n ∈ K → -n ∈ K`. -/
def IsSymmetricModes (K : Finset (d → ℤ)) : Prop :=
  ∀ n, n ∈ K → -n ∈ K

/-- Hermitian reality condition `a (-n) = conj (a n)` ensuring `velocity K a` is real-valued. -/
def IsHermitian (K : Finset (d → ℤ)) (hK : IsSymmetricModes K) (a : K → d → ℂ) : Prop :=
  ∀ n : K, ∀ i : d, a ⟨-(n : d → ℤ), hK n n.2⟩ i = starRingEnd ℂ (a n i)

lemma modeNormSq_nonneg (v : d → ℂ) : 0 ≤ modeNormSq v :=
  Finset.sum_nonneg fun _ _ ↦ sq_nonneg _

lemma galerkinEnergy_nonneg (K : Finset (d → ℤ)) (a : K → d → ℂ) :
    0 ≤ galerkinEnergy K a :=
  mul_nonneg (by norm_num) (Finset.sum_nonneg fun _ _ ↦ modeNormSq_nonneg _)

lemma galerkinEnstrophy_nonneg (K : Finset (d → ℤ)) (a : K → d → ℂ) :
    0 ≤ galerkinEnstrophy K a :=
  Finset.sum_nonneg fun _ _ ↦ mul_nonneg (wavevectorNormSq_nonneg _) (modeNormSq_nonneg _)

lemma wavevectorNormSq_neg (n : d → ℤ) : wavevectorNormSq (-n) = wavevectorNormSq n := by
  simp [wavevectorNormSq]

/-- Idempotence of the Leray–Helmholtz projector: `P(n) (P(n) v) = P(n) v`. -/
theorem lerayProj_idem (n : d → ℤ) (v : d → ℂ) :
    lerayProj n (lerayProj n v) = lerayProj n v :=
  lerayProj_of_dotProduct_eq_zero (dotProduct_lerayProj n v)

/-- Evenness of the Leray–Helmholtz projector: `P(-n) v = P(n) v`. -/
theorem lerayProj_neg (n : d → ℤ) (v : d → ℂ) :
    lerayProj (-n) v = lerayProj n v := by
  ext i
  simp only [lerayProj, wavevectorNormSq_neg, Pi.neg_apply, Int.cast_neg, neg_mul,
    Finset.sum_neg_distrib, neg_div, mul_neg, neg_neg]

/-- Reality of the Leray–Helmholtz projector: `P(n) (conj v) = conj (P(n) v)`. -/
theorem lerayProj_conj (n : d → ℤ) (v : d → ℂ) (i : d) :
    lerayProj n (fun j ↦ starRingEnd ℂ (v j)) i = starRingEnd ℂ (lerayProj n v i) := by
  simp [lerayProj, map_sub, map_mul, map_div₀, map_sum, Complex.conj_ofReal]

/-- Orthogonality of `I - P(n)` to divergence-free modes:
if `n · u = 0`, then `∑ i, conj (u i) * P(n) v i = ∑ i, conj (u i) * v i`. -/
theorem modeInner_lerayProj_of_divFree {n : d → ℤ} {u v : d → ℂ}
    (hu : ∑ j, (n j : ℂ) * u j = 0) :
    ∑ i, starRingEnd ℂ (u i) * lerayProj n v i = ∑ i, starRingEnd ℂ (u i) * v i := by
  have hconj : ∑ i, starRingEnd ℂ (u i) * (n i : ℂ) = 0 := by
    have h0 : starRingEnd ℂ (∑ j, (n j : ℂ) * u j) = 0 := by rw [hu, map_zero]
    rw [map_sum] at h0
    refine Eq.trans ?_ h0
    refine Finset.sum_congr rfl fun i _ ↦ ?_
    simp [map_mul, mul_comm]
  simp only [lerayProj, mul_sub, Finset.sum_sub_distrib]
  have hdrop : ∑ i, starRingEnd ℂ (u i) *
      ((∑ j, (n j : ℂ) * v j) / (wavevectorNormSq n : ℂ) * (n i : ℂ)) = 0 := by
    calc ∑ i, starRingEnd ℂ (u i) *
          ((∑ j, (n j : ℂ) * v j) / (wavevectorNormSq n : ℂ) * (n i : ℂ))
        = ((∑ j, (n j : ℂ) * v j) / (wavevectorNormSq n : ℂ)) *
          ∑ i, starRingEnd ℂ (u i) * (n i : ℂ) := by
            rw [Finset.mul_sum]
            refine Finset.sum_congr rfl fun i _ ↦ by ring
      _ = 0 := by rw [hconj, mul_zero]
  rw [hdrop, sub_zero]

/-- The Galerkin Navier–Stokes vector field preserves spectral incompressibility. -/
theorem vectorField_divFree (ν : ℝ) (K : Finset (d → ℤ)) {a : K → d → ℂ}
    (hdiv : IsDivFree K a) : IsDivFree K (vectorField ν K a) := by
  intro n
  simp only [vectorField, mul_sub, Finset.sum_sub_distrib]
  have h1 : ∑ j, ((n : d → ℤ) j : ℂ) *
      (-((4 * π ^ 2 * ν * wavevectorNormSq (n : d → ℤ) : ℝ) : ℂ) * a n j) = 0 := by
    calc ∑ j, ((n : d → ℤ) j : ℂ) *
          (-((4 * π ^ 2 * ν * wavevectorNormSq (n : d → ℤ) : ℝ) : ℂ) * a n j)
        = -((4 * π ^ 2 * ν * wavevectorNormSq (n : d → ℤ) : ℝ) : ℂ) *
          ∑ j, ((n : d → ℤ) j : ℂ) * a n j := by
            rw [Finset.mul_sum]
            refine Finset.sum_congr rfl fun j _ ↦ by ring
      _ = 0 := by rw [hdiv n, mul_zero]
  rw [h1, dotProduct_lerayProj, sub_zero]

/-- Negation involution on a symmetric finite mode set `K`. -/
def negMode {K : Finset (d → ℤ)} (hK : IsSymmetricModes K) : K ≃ K where
  toFun n := ⟨-(n : d → ℤ), hK n n.2⟩
  invFun n := ⟨-(n : d → ℤ), hK n n.2⟩
  left_inv n := Subtype.ext (neg_neg (n : d → ℤ))
  right_inv n := Subtype.ext (neg_neg (n : d → ℤ))

/-- The convection term preserves the Hermitian reality condition. -/
theorem convection_hermitian {K : Finset (d → ℤ)} (hK : IsSymmetricModes K)
    {a : K → d → ℂ} (hH : IsHermitian K hK a) (n : d → ℤ) (i : d) :
    convection K a (-n) i = starRingEnd ℂ (convection K a n i) := by
  unfold convection
  rw [map_sum]
  rw [← Equiv.sum_comp (negMode hK)]
  refine Finset.sum_congr rfl fun m _ ↦ ?_
  rw [map_sum, ← Equiv.sum_comp (negMode hK)]
  refine Finset.sum_congr rfl fun l _ ↦ ?_
  have hcond : (-(m : d → ℤ) + -(l : d → ℤ) = -n) ↔ ((m : d → ℤ) + (l : d → ℤ) = n) := by
    constructor <;> intro h
    · have : -((m : d → ℤ) + (l : d → ℤ)) = -n := by rw [neg_add]; exact h
      exact neg_injective this
    · rw [← neg_add, h]
  simp only [negMode, Equiv.coe_fn_mk, hcond]
  by_cases hml : (m : d → ℤ) + (l : d → ℤ) = n
  · simp only [hml, ↓reduceIte, one_mul, map_mul, map_sum, map_ofNat, map_intCast,
      Complex.conj_ofReal, Complex.conj_I, hH m, hH l]
    have hsum : ∑ j, starRingEnd ℂ (a m j) * ((-(l : d → ℤ)) j : ℂ) =
        -(∑ j, starRingEnd ℂ (a m j) * ((l : d → ℤ) j : ℂ)) := by
      rw [← Finset.sum_neg_distrib]
      refine Finset.sum_congr rfl fun j _ ↦ by simp
    rw [hsum]
    ring
  · simp [hml]

/-- The Galerkin Navier–Stokes vector field preserves the Hermitian reality condition. -/
theorem vectorField_hermitian (ν : ℝ) {K : Finset (d → ℤ)} (hK : IsSymmetricModes K)
    {a : K → d → ℂ} (hH : IsHermitian K hK a) :
    IsHermitian K hK (vectorField ν K a) := by
  intro n i
  simp only [vectorField, wavevectorNormSq_neg, hH n i, lerayProj_neg]
  have hconv : convection K a (-(n : d → ℤ)) =
      fun j ↦ starRingEnd ℂ (convection K a (n : d → ℤ) j) := by
    ext j
    exact convection_hermitian hK hH n j
  rw [hconv, lerayProj_conj]
  simp [map_sub, map_mul, map_neg, map_ofNat, Complex.conj_ofReal]

/-- **Exact nonlinear convection energy cancellation** (skew-symmetry of `⟨(u · ∇)u, u⟩`):
for a symmetric mode set `K` and any Hermitian, divergence-free Galerkin state `a`,
the real part of `∑ n ∈ K, ⟨a n, convection K a n⟩` vanishes identically. -/
theorem convection_energy_cancel {K : Finset (d → ℤ)} (hK : IsSymmetricModes K)
    {a : K → d → ℂ} (hdiv : IsDivFree K a) (hH : IsHermitian K hK a) :
    (∑ n : K, ∑ i : d, starRingEnd ℂ (a n i) * convection K a n i).re = 0 := by
  set S : ℂ := ∑ n : K, ∑ i : d, starRingEnd ℂ (a n i) * convection K a n i
  -- Rewrite S as a triple sum over (n, m, l) ∈ K³.
  have hS_triple : S = ∑ n : K, ∑ m : K, ∑ l : K,
      (if (m : d → ℤ) + l = n then (1 : ℂ) else 0) *
        (2 * π * I * (∑ j, a m j * ((l : d → ℤ) j : ℂ)) *
          (∑ i, starRingEnd ℂ (a n i) * a l i)) := by
    refine Finset.sum_congr rfl fun n _ ↦ ?_
    unfold convection
    trans ∑ i : d, ∑ m : K, ∑ l : K,
        starRingEnd ℂ (a n i) *
          ((if (m : d → ℤ) + l = n then (1 : ℂ) else 0) *
            (2 * π * I * (∑ j, a m j * ((l : d → ℤ) j : ℂ)) * a l i))
    · refine Finset.sum_congr rfl fun i _ ↦ ?_
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun m _ ↦ Finset.mul_sum _ _ _
    · rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun m _ ↦ ?_
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun l _ ↦ ?_
      symm
      rw [Finset.mul_sum (s := Finset.univ) (f := fun i ↦ starRingEnd ℂ (a n i) * a l i),
        Finset.mul_sum]
      refine Finset.sum_congr rfl fun i _ ↦ by ring
  -- Show starRingEnd ℂ S = -S via the involution (n, m, l) ↦ (l, -m, n).
  have hconj : starRingEnd ℂ S = -S := by
    rw [hS_triple, map_sum]
    -- Reindex: swap outer n and inner l, and negate m.
    trans ∑ l : K, ∑ m : K, ∑ n : K,
        -((if (m : d → ℤ) + n = l then (1 : ℂ) else 0) *
          (2 * π * I * (∑ j, a m j * ((n : d → ℤ) j : ℂ)) *
            (∑ i, starRingEnd ℂ (a l i) * a n i)))
    · -- First rewrite each summand's conjugate using hH and hdiv, then reindex.
      have hterm : ∀ n m l : K,
          starRingEnd ℂ ((if (m : d → ℤ) + l = n then (1 : ℂ) else 0) *
            (2 * π * I * (∑ j, a m j * ((l : d → ℤ) j : ℂ)) *
              (∑ i, starRingEnd ℂ (a n i) * a l i))) =
          -((if (negMode hK m : d → ℤ) + n = l then (1 : ℂ) else 0) *
            (2 * π * I * (∑ j, a (negMode hK m) j * ((n : d → ℤ) j : ℂ)) *
              (∑ i, starRingEnd ℂ (a l i) * a n i))) := by
        intro n m l
        have hcond : (-(m : d → ℤ) + (n : d → ℤ) = (l : d → ℤ)) ↔
            ((m : d → ℤ) + (l : d → ℤ) = (n : d → ℤ)) := by
          constructor <;> intro h
          · rw [← h]; abel
          · rw [← h]; abel
        simp only [negMode, Equiv.coe_fn_mk, hcond]
        by_cases hml : (m : d → ℤ) + (l : d → ℤ) = (n : d → ℤ)
        · simp only [hml, ↓reduceIte, one_mul, map_mul, map_sum, map_ofNat, map_intCast,
            Complex.conj_ofReal, Complex.conj_I, starRingEnd_self_apply]
          have hdot : ∑ j, a ⟨-(m : d → ℤ), hK m m.2⟩ j * ((n : d → ℤ) j : ℂ) =
              ∑ j, starRingEnd ℂ (a m j) * ((l : d → ℤ) j : ℂ) := by
            have hdiv_neg : ∑ j, a ⟨-(m : d → ℤ), hK m m.2⟩ j * ((m : d → ℤ) j : ℂ) = 0 := by
              have h0 := hdiv ⟨-(m : d → ℤ), hK m m.2⟩
              have hneg : ∑ j, ((-(m : d → ℤ)) j : ℂ) * a ⟨-(m : d → ℤ), hK m m.2⟩ j =
                  -(∑ j, a ⟨-(m : d → ℤ), hK m m.2⟩ j * ((m : d → ℤ) j : ℂ)) := by
                rw [← Finset.sum_neg_distrib]
                refine Finset.sum_congr rfl fun j _ ↦ by simp [mul_comm]
              rw [hneg] at h0
              exact neg_eq_zero.mp h0
            have hsplit : ∑ j, a ⟨-(m : d → ℤ), hK m m.2⟩ j * ((n : d → ℤ) j : ℂ) =
                (∑ j, a ⟨-(m : d → ℤ), hK m m.2⟩ j * ((m : d → ℤ) j : ℂ)) +
                (∑ j, a ⟨-(m : d → ℤ), hK m m.2⟩ j * ((l : d → ℤ) j : ℂ)) := by
              rw [← Finset.sum_add_distrib]
              refine Finset.sum_congr rfl fun j _ ↦ ?_
              have hj : (n : d → ℤ) j = (m : d → ℤ) j + (l : d → ℤ) j := by
                rw [← hml]; rfl
              rw [hj, Int.cast_add, mul_add]
            rw [hsplit, hdiv_neg, zero_add]
            refine Finset.sum_congr rfl fun j _ ↦ by rw [hH m j]
          have hinner : ∑ i, a n i * starRingEnd ℂ (a l i) =
              ∑ i, starRingEnd ℂ (a l i) * a n i :=
            Finset.sum_congr rfl fun i _ ↦ mul_comm _ _
          rw [hdot, hinner]
          ring
        · simp [hml]
      -- Apply hterm inside the triple sum and reindex (n, m, l) ↦ (l, negMode hK m, n).
      trans ∑ n : K, ∑ m : K, ∑ l : K,
          -((if (negMode hK m : d → ℤ) + n = l then (1 : ℂ) else 0) *
            (2 * π * I * (∑ j, a (negMode hK m) j * ((n : d → ℤ) j : ℂ)) *
              (∑ i, starRingEnd ℂ (a l i) * a n i)))
      · refine Finset.sum_congr rfl fun n _ ↦ ?_
        rw [map_sum]
        refine Finset.sum_congr rfl fun m _ ↦ ?_
        rw [map_sum]
        refine Finset.sum_congr rfl fun l _ ↦ hterm n m l
      · -- First swap m and l, then swap n and l, then reindex m via negMode hK.
        trans ∑ n : K, ∑ l : K, ∑ m : K,
            -((if (negMode hK m : d → ℤ) + n = l then (1 : ℂ) else 0) *
              (2 * π * I * (∑ j, a (negMode hK m) j * ((n : d → ℤ) j : ℂ)) *
                (∑ i, starRingEnd ℂ (a l i) * a n i)))
        · exact Finset.sum_congr rfl fun n _ ↦ Finset.sum_comm
        · rw [Finset.sum_comm]
          refine Finset.sum_congr rfl fun l _ ↦ ?_
          rw [Finset.sum_comm]
          exact Equiv.sum_comp (negMode hK) (fun m : K ↦ ∑ n : K,
            -((if (m : d → ℤ) + n = l then (1 : ℂ) else 0) *
              (2 * π * I * (∑ j, a m j * ((n : d → ℤ) j : ℂ)) *
                (∑ i, starRingEnd ℂ (a l i) * a n i))))
    · simp only [Finset.sum_neg_distrib]
  have hre : (starRingEnd ℂ S).re = (-S).re := congrArg Complex.re hconj
  simp only [Complex.conj_re, Complex.neg_re] at hre
  linarith

/-- Exact nonlinear energy cancellation after applying the Leray–Helmholtz projector:
`Re (∑ n ∈ K, ⟨a n, P(n) (convection K a n)⟩) = 0`. -/
theorem lerayProj_convection_energy_cancel {K : Finset (d → ℤ)} (hK : IsSymmetricModes K)
    {a : K → d → ℂ} (hdiv : IsDivFree K a) (hH : IsHermitian K hK a) :
    (∑ n : K, ∑ i : d, starRingEnd ℂ (a n i) * lerayProj n (convection K a n) i).re = 0 := by
  have heq : (∑ n : K, ∑ i : d, starRingEnd ℂ (a n i) * lerayProj n (convection K a n) i) =
      ∑ n : K, ∑ i : d, starRingEnd ℂ (a n i) * convection K a n i :=
    Finset.sum_congr rfl fun n _ ↦ modeInner_lerayProj_of_divFree (hdiv n)
  rw [heq]
  exact convection_energy_cancel hK hdiv hH

/-- Derivative of `(1 / 2) ‖z(t)‖²` for a differentiable curve `z : ℝ → ℂ`. -/
lemma hasDerivAt_half_norm_sq {z : ℝ → ℂ} {z' : ℂ} {t : ℝ} (hz : HasDerivAt z z' t) :
    HasDerivAt (fun s ↦ (1 / 2 : ℝ) * ‖z s‖ ^ 2) ((starRingEnd ℂ (z t) * z').re) t := by
  have hre : HasDerivAt (fun s ↦ (z s).re) z'.re t :=
    Complex.reCLM.hasFDerivAt.comp_hasDerivAt t hz
  have him : HasDerivAt (fun s ↦ (z s).im) z'.im t :=
    Complex.imCLM.hasFDerivAt.comp_hasDerivAt t hz
  have hsq : HasDerivAt (fun s ↦ (z s).re ^ 2 + (z s).im ^ 2)
      (2 * (z t).re * z'.re + 2 * (z t).im * z'.im) t := by
    have h1 := hre.pow 2
    have h2 := him.pow 2
    convert h1.add h2 using 1
    ring
  have hhalf := hsq.const_mul (1 / 2 : ℝ)
  have hfun : (fun s ↦ (1 / 2 : ℝ) * ((z s).re ^ 2 + (z s).im ^ 2)) =
      (fun s ↦ (1 / 2 : ℝ) * ‖z s‖ ^ 2) := by
    ext s
    rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]
    ring
  rw [hfun] at hhalf
  convert hhalf using 1
  simp [Complex.mul_re]
  ring

/-- **Exact Galerkin energy dissipation identity**: along any differentiable curve solving
`da/dt = vectorField ν K (a t)` at time `t` with divergence-free, Hermitian state `a t`,
`d/dt E(a(t)) = -4 π² ν Ω(a(t))`. -/
theorem hasDerivAt_galerkinEnergy {ν : ℝ} {K : Finset (d → ℤ)} (hK : IsSymmetricModes K)
    {a : ℝ → K → d → ℂ} {t : ℝ}
    (ha : HasDerivAt a (vectorField ν K (a t)) t)
    (hdiv : IsDivFree K (a t)) (hH : IsHermitian K hK (a t)) :
    HasDerivAt (fun s ↦ galerkinEnergy K (a s))
      (-4 * π ^ 2 * ν * galerkinEnstrophy K (a t)) t := by
  have hmode : ∀ (n : K) (i : d),
      HasDerivAt (fun s ↦ (1 / 2 : ℝ) * ‖a s n i‖ ^ 2)
        ((starRingEnd ℂ (a t n i) * vectorField ν K (a t) n i).re) t := by
    intro n i
    have hcomp : HasDerivAt (fun s ↦ a s n i) (vectorField ν K (a t) n i) t :=
      (hasDerivAt_pi.mp ((hasDerivAt_pi.mp ha) n)) i
    exact hasDerivAt_half_norm_sq hcomp
  have hsum : HasDerivAt (fun s ↦ ∑ n : K, ∑ i : d, (1 / 2 : ℝ) * ‖a s n i‖ ^ 2)
      (∑ n : K, ∑ i : d, (starRingEnd ℂ (a t n i) * vectorField ν K (a t) n i).re) t :=
    HasDerivAt.fun_sum fun n _ ↦ HasDerivAt.fun_sum fun i _ ↦ hmode n i
  have hfun : (fun s ↦ ∑ n : K, ∑ i : d, (1 / 2 : ℝ) * ‖a s n i‖ ^ 2) =
      (fun s ↦ galerkinEnergy K (a s)) := by
    ext s
    unfold galerkinEnergy modeNormSq
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun n _ ↦ (Finset.mul_sum _ _ _).symm
  rw [hfun] at hsum
  convert hsum using 1
  have hcancel := lerayProj_convection_energy_cancel hK hdiv hH
  have hre_sum : (∑ n : K, ∑ i : d, (starRingEnd ℂ (a t n i) * vectorField ν K (a t) n i).re) =
      (∑ n : K, ∑ i : d, starRingEnd ℂ (a t n i) * vectorField ν K (a t) n i).re := by
    simp [Complex.re_sum]
  rw [hre_sum]
  have hsplit : (∑ n : K, ∑ i : d, starRingEnd ℂ (a t n i) * vectorField ν K (a t) n i) =
      (∑ n : K, ∑ i : d, starRingEnd ℂ (a t n i) *
        (-((4 * π ^ 2 * ν * wavevectorNormSq (n : d → ℤ) : ℝ) : ℂ) * a t n i)) -
      (∑ n : K, ∑ i : d, starRingEnd ℂ (a t n i) *
        lerayProj n (convection K (a t) n) i) := by
    simp only [vectorField, mul_sub, Finset.sum_sub_distrib]
  rw [hsplit, Complex.sub_re, hcancel, sub_zero]
  unfold galerkinEnstrophy modeNormSq
  rw [Finset.mul_sum, Complex.re_sum]
  refine Finset.sum_congr rfl fun n _ ↦ ?_
  rw [Finset.mul_sum, Finset.mul_sum, Complex.re_sum]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  have hnorm : (starRingEnd ℂ (a t n i) * a t n i) = ((‖a t n i‖ ^ 2 : ℝ) : ℂ) := by
    rw [mul_comm, Complex.mul_conj, Complex.normSq_eq_norm_sq]
  have hrew : starRingEnd ℂ (a t n i) *
      (-((4 * π ^ 2 * ν * wavevectorNormSq (n : d → ℤ) : ℝ) : ℂ) * a t n i) =
      ((-(4 * π ^ 2 * ν * wavevectorNormSq (n : d → ℤ)) * ‖a t n i‖ ^ 2 : ℝ) : ℂ) := by
    calc starRingEnd ℂ (a t n i) *
          (-((4 * π ^ 2 * ν * wavevectorNormSq (n : d → ℤ) : ℝ) : ℂ) * a t n i)
        = -((4 * π ^ 2 * ν * wavevectorNormSq (n : d → ℤ) : ℝ) : ℂ) *
          (starRingEnd ℂ (a t n i) * a t n i) := by ring
      _ = -((4 * π ^ 2 * ν * wavevectorNormSq (n : d → ℤ) : ℝ) : ℂ) *
          ((‖a t n i‖ ^ 2 : ℝ) : ℂ) := by rw [hnorm]
      _ = (( -(4 * π ^ 2 * ν * wavevectorNormSq (n : d → ℤ)) * ‖a t n i‖ ^ 2 : ℝ) : ℂ) := by
          push_cast; ring
  rw [hrew, Complex.ofReal_re]
  ring

/-- **Monotone energy decay for Galerkin Navier–Stokes (`ν ≥ 0`)**:
along any divergence-free, Hermitian solution on `[t₀, T]`, `E(a(t)) ≤ E(a(t₀))`. -/
theorem galerkinEnergy_antitone {ν : ℝ} (hν : 0 ≤ ν) {K : Finset (d → ℤ)}
    (hK : IsSymmetricModes K) {t₀ T : ℝ} {a : ℝ → K → d → ℂ}
    (hcont : ContinuousOn a (Icc t₀ T))
    (hderiv : ∀ t ∈ Ioo t₀ T, HasDerivAt a (vectorField ν K (a t)) t)
    (hdiv : ∀ t ∈ Ioo t₀ T, IsDivFree K (a t))
    (hH : ∀ t ∈ Ioo t₀ T, IsHermitian K hK (a t)) :
    AntitoneOn (fun t ↦ galerkinEnergy K (a t)) (Icc t₀ T) := by
  refine antitoneOn_of_deriv_nonpos (convex_Icc t₀ T) ?_ ?_ ?_
  · unfold galerkinEnergy modeNormSq
    refine ContinuousOn.mul continuousOn_const (continuousOn_finset_sum _ fun n _ ↦
      continuousOn_finset_sum _ fun i _ ↦ ?_)
    have hci : ContinuousOn (fun t ↦ a t n i) (Icc t₀ T) :=
      (continuous_apply i).comp_continuousOn ((continuous_apply n).comp_continuousOn hcont)
    exact (continuous_norm.comp_continuousOn hci).pow 2
  · intro t ht
    rw [interior_Icc] at ht
    exact (hasDerivAt_galerkinEnergy hK (hderiv t ht) (hdiv t ht) (hH t ht)).differentiableAt.differentiableWithinAt
  · intro t ht
    rw [interior_Icc] at ht
    rw [(hasDerivAt_galerkinEnergy hK (hderiv t ht) (hdiv t ht) (hH t ht)).deriv]
    have hΩ : 0 ≤ galerkinEnstrophy K (a t) := galerkinEnstrophy_nonneg K (a t)
    have h4 : 0 ≤ 4 * π ^ 2 * ν := by positivity
    nlinarith

/-- Discrete Poincaré inequality on mean-zero Galerkin modes (`0 ∉ K`):
`2 * E(a) ≤ Ω(a)`. -/
theorem two_mul_galerkinEnergy_le_enstrophy {K : Finset (d → ℤ)} (h0 : (0 : d → ℤ) ∉ K)
    (a : K → d → ℂ) :
    2 * galerkinEnergy K a ≤ galerkinEnstrophy K a := by
  unfold galerkinEnergy galerkinEnstrophy
  have h1 : 2 * ((1 / 2 : ℝ) * ∑ n : K, modeNormSq (a n)) = ∑ n : K, modeNormSq (a n) := by ring
  rw [h1]
  refine Finset.sum_le_sum fun n _ ↦ ?_
  have hne : (n : d → ℤ) ≠ 0 := fun h ↦ h0 (h ▸ n.2)
  have hex : ∃ i, (n : d → ℤ) i ≠ 0 := by
    by_contra h
    push Not at h
    exact hne (funext h)
  obtain ⟨i, hi⟩ := hex
  have hsq : (1 : ℝ) ≤ wavevectorNormSq (n : d → ℤ) := by
    have habs : (1 : ℤ) ≤ |(n : d → ℤ) i| := Int.one_le_abs hi
    have habsR : (1 : ℝ) ≤ |((n : d → ℤ) i : ℝ)| := by exact_mod_cast habs
    have h1i : (1 : ℝ) ≤ ((n : d → ℤ) i : ℝ) ^ 2 := by nlinarith [sq_abs ((n : d → ℤ) i : ℝ)]
    exact h1i.trans (Finset.single_le_sum (fun j _ ↦ sq_nonneg ((n : d → ℤ) j : ℝ)) (Finset.mem_univ i))
  calc modeNormSq (a n) = 1 * modeNormSq (a n) := (one_mul _).symm
    _ ≤ wavevectorNormSq (n : d → ℤ) * modeNormSq (a n) :=
        mul_le_mul_of_nonneg_right hsq (modeNormSq_nonneg _)

/-- **Exponential Poincaré energy decay for mean-zero Galerkin Navier–Stokes (`0 ∉ K, ν ≥ 0`)**:
for every `t ∈ [t₀, T]`, `E(a(t)) ≤ E(a(t₀)) * exp (-8 π² ν (t - t₀))`. -/
theorem galerkinEnergy_exp_decay {ν : ℝ} (hν : 0 ≤ ν) {K : Finset (d → ℤ)}
    (hK : IsSymmetricModes K) (h0 : (0 : d → ℤ) ∉ K) {t₀ T : ℝ} {a : ℝ → K → d → ℂ}
    (hcont : ContinuousOn a (Icc t₀ T))
    (hderiv : ∀ t ∈ Ioo t₀ T, HasDerivAt a (vectorField ν K (a t)) t)
    (hdiv : ∀ t ∈ Ioo t₀ T, IsDivFree K (a t))
    (hH : ∀ t ∈ Ioo t₀ T, IsHermitian K hK (a t))
    {t : ℝ} (ht : t ∈ Icc t₀ T) :
    galerkinEnergy K (a t) ≤ galerkinEnergy K (a t₀) * Real.exp (-8 * π ^ 2 * ν * (t - t₀)) := by
  set c : ℝ := 8 * π ^ 2 * ν
  set g : ℝ → ℝ := fun s ↦ Real.exp (c * (s - t₀)) * galerkinEnergy K (a s)
  have hEcont : ContinuousOn (fun s ↦ galerkinEnergy K (a s)) (Icc t₀ T) := by
    unfold galerkinEnergy modeNormSq
    refine ContinuousOn.mul continuousOn_const (continuousOn_finset_sum _ fun n _ ↦
      continuousOn_finset_sum _ fun i _ ↦ ?_)
    have hci : ContinuousOn (fun s ↦ a s n i) (Icc t₀ T) :=
      (continuous_apply i).comp_continuousOn ((continuous_apply n).comp_continuousOn hcont)
    exact (continuous_norm.comp_continuousOn hci).pow 2
  have hg_deriv : ∀ s ∈ Ioo t₀ T, HasDerivAt g
      (Real.exp (c * (s - t₀)) * (4 * π ^ 2 * ν * (2 * galerkinEnergy K (a s) - galerkinEnstrophy K (a s)))) s := by
    intro s hs
    have hexp : HasDerivAt (fun r ↦ Real.exp (c * (r - t₀))) (Real.exp (c * (s - t₀)) * c) s := by
      have hlin : HasDerivAt (fun r ↦ c * (r - t₀)) c s := by
        simpa using ((hasDerivAt_id s).sub_const t₀).const_mul c
      exact hlin.exp
    have hE := hasDerivAt_galerkinEnergy hK (hderiv s hs) (hdiv s hs) (hH s hs)
    convert hexp.mul hE using 1
    simp only [c]
    ring
  have hg_anti : AntitoneOn g (Icc t₀ T) := by
    refine antitoneOn_of_deriv_nonpos (convex_Icc t₀ T) ?_ ?_ ?_
    · exact (Real.continuous_exp.comp ((continuous_id.sub continuous_const).const_mul c)).continuousOn.mul hEcont
    · intro s hs
      rw [interior_Icc] at hs
      exact (hg_deriv s hs).differentiableAt.differentiableWithinAt
    · intro s hs
      rw [interior_Icc] at hs
      rw [(hg_deriv s hs).deriv]
      have hpoin := two_mul_galerkinEnergy_le_enstrophy h0 (a s)
      have h4 : 0 ≤ 4 * π ^ 2 * ν := by positivity
      have hexp_pos : 0 ≤ Real.exp (c * (s - t₀)) := (Real.exp_pos _).le
      exact mul_nonpos_of_nonneg_of_nonpos hexp_pos (mul_nonpos_of_nonneg_of_nonpos h4 (sub_nonpos.mpr hpoin))
  have ht0 : t₀ ∈ Icc t₀ T := ⟨le_rfl, ht.1.trans ht.2⟩
  have hgle : g t ≤ g t₀ := hg_anti ht0 ht ht.1
  simp only [g, sub_self, mul_zero, Real.exp_zero, one_mul] at hgle
  have hexp_pos : 0 < Real.exp (c * (t - t₀)) := Real.exp_pos _
  have hmul := mul_le_mul_of_nonneg_right hgle (Real.exp_pos (-(c * (t - t₀)))).le
  rw [mul_comm (Real.exp (c * (t - t₀))), mul_assoc, ← Real.exp_add, add_neg_cancel,
    Real.exp_zero, mul_one] at hmul
  have hexp_eq : Real.exp (-(c * (t - t₀))) = Real.exp (-8 * π ^ 2 * ν * (t - t₀)) := by
    congr 1; simp only [c]; ring
  rwa [hexp_eq] at hmul

end NavierStokes.Galerkin
