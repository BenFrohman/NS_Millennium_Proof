/-
Copyright (c) 2026 Benjamin Stanley Frohman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Benjamin Stanley Frohman
-/

module

public import Mathlib.Topology.MetricSpace.Contracting
public import Mathlib.Tactic

/-!
# Small-data Fujita–Kato: the abstract fixed point

The Fujita–Kato small-data theorem for the incompressible Navier–Stokes equations writes a
mild solution as a fixed point of `u = a + B(u, u)`. Here `a = e^{tνΔ} u₀` is the free
(heat-semigroup) evolution of the datum and `B` is the Duhamel bilinear term
`B(u, v)(t) = -∫₀ᵗ e^{(t-s)νΔ} ℙ ∇·(u ⊗ v)(s) ds`. The scheme has two parts.

1. **Abstract lemma (proved here, unconditionally).** Let `X` be a Banach space and let
   `B : X → X → X` be bilinear with `‖B u v‖ ≤ η ‖u‖ ‖v‖`. If `4 η ‖a‖ < 1`, then
   `x = a + B x x` has a solution with `‖x‖ ≤ 2 ‖a‖`, and it is the only solution in that
   ball. This is `small_data_fixed_point`. The proof is the Banach fixed-point theorem on
   the closed ball of radius `2 ‖a‖`.
2. **The two analytic estimates (named hypotheses here, not proved).**
   `HeatSemigroupEstimate` is `‖e^{tνΔ} u₀‖_X ≤ C₀ ‖u₀‖`, and `DuhamelBilinearEstimate` is
   the bilinear bound `‖B(u, v)‖_X ≤ η ‖u‖_X ‖v‖_X`, both in the Fujita–Kato / Kato
   solution space `X`. Neither is formalized for the Navier–Stokes semigroup in this
   library. They are structure hypotheses, not axioms and not `sorry`.

`fujita_kato_small_data` combines the two. Under the two named estimates and
`4 η C₀ ‖u₀‖ < 1`, there is exactly one mild solution in the ball of radius
`2 ‖e^{tνΔ} u₀‖`. Nothing here is a global-regularity statement for large data, and the
Clay problem stays open.

## References

* [H. Fujita and T. Kato, *On the Navier–Stokes initial value problem I*, ARMA 16 (1964)].
* [P. G. Lemarié-Rieusset, *Recent developments in the Navier–Stokes problem*, 2002],
  Lemma 5.5 (the abstract bilinear fixed-point lemma).
-/

@[expose] public section

noncomputable section

namespace NavierStokes.FujitaKato

open Metric Set Function

variable {X : Type*} [NormedAddCommGroup X]

/-- `B x x - B z z = B (x - z) x + B z (x - z)` for a map that is additive in each
argument (stated through subtraction). -/
theorem bilinear_sub_sub (B : X → X → X)
    (hsubL : ∀ u u' v, B (u - u') v = B u v - B u' v)
    (hsubR : ∀ u v v', B u (v - v') = B u v - B u v') (x z : X) :
    B x x - B z z = B (x - z) x + B z (x - z) := by
  rw [hsubL, hsubR]
  abel

/-- On the ball of radius `2 ‖a‖`, the map `x ↦ a + B x x` is Lipschitz with constant
`4 η ‖a‖`. -/
theorem norm_sub_le_of_mem_ball (B : X → X → X) (η : ℝ) (hη : 0 ≤ η)
    (hB : ∀ u v, ‖B u v‖ ≤ η * ‖u‖ * ‖v‖)
    (hsubL : ∀ u u' v, B (u - u') v = B u v - B u' v)
    (hsubR : ∀ u v v', B u (v - v') = B u v - B u v') (a x z : X)
    (hx : ‖x‖ ≤ 2 * ‖a‖) (hz : ‖z‖ ≤ 2 * ‖a‖) :
    ‖(a + B x x) - (a + B z z)‖ ≤ (4 * η * ‖a‖) * ‖x - z‖ := by
  rw [add_sub_add_left_eq_sub, bilinear_sub_sub B hsubL hsubR]
  have h1 := hB (x - z) x
  have h2 := hB z (x - z)
  have h3 : η * ‖x - z‖ * ‖x‖ ≤ η * ‖x - z‖ * (2 * ‖a‖) :=
    mul_le_mul_of_nonneg_left hx (mul_nonneg hη (norm_nonneg _))
  have h4 : η * ‖z‖ * ‖x - z‖ ≤ η * (2 * ‖a‖) * ‖x - z‖ :=
    mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hz hη) (norm_nonneg _)
  calc ‖B (x - z) x + B z (x - z)‖ ≤ ‖B (x - z) x‖ + ‖B z (x - z)‖ := norm_add_le _ _
    _ ≤ (4 * η * ‖a‖) * ‖x - z‖ := by nlinarith

/-- **Abstract small-data fixed point** (Fujita–Kato / Cannone / Lemarié-Rieusset lemma).
Let `X` be complete and `B : X → X → X` additive in each argument with
`‖B u v‖ ≤ η ‖u‖ ‖v‖`. If `4 η ‖a‖ < 1`, then `x = a + B x x` has a solution with
`‖x‖ ≤ 2 ‖a‖`, and every solution `z` with `‖z‖ ≤ 2 ‖a‖` equals it. -/
theorem small_data_fixed_point [CompleteSpace X] (B : X → X → X) (η : ℝ) (hη : 0 ≤ η)
    (hB : ∀ u v, ‖B u v‖ ≤ η * ‖u‖ * ‖v‖)
    (hsubL : ∀ u u' v, B (u - u') v = B u v - B u' v)
    (hsubR : ∀ u v v', B u (v - v') = B u v - B u v') (a : X)
    (hsmall : 4 * η * ‖a‖ < 1) :
    ∃ x : X, ‖x‖ ≤ 2 * ‖a‖ ∧ x = a + B x x ∧
      ∀ z : X, ‖z‖ ≤ 2 * ‖a‖ → z = a + B z z → z = x := by
  have hball : ∀ y : X, y ∈ closedBall (0 : X) (2 * ‖a‖) ↔ ‖y‖ ≤ 2 * ‖a‖ := by
    intro y
    rw [Metric.mem_closedBall, dist_zero_right]
  have hmaps : MapsTo (fun x => a + B x x) (closedBall (0 : X) (2 * ‖a‖))
      (closedBall (0 : X) (2 * ‖a‖)) := by
    intro x hx
    rw [hball] at hx
    show a + B x x ∈ closedBall (0 : X) (2 * ‖a‖)
    rw [hball]
    have h1 := hB x x
    have hxx : ‖x‖ * ‖x‖ ≤ (2 * ‖a‖) * (2 * ‖a‖) := mul_self_le_mul_self (norm_nonneg x) hx
    have h2 : η * (‖x‖ * ‖x‖) ≤ η * ((2 * ‖a‖) * (2 * ‖a‖)) := mul_le_mul_of_nonneg_left hxx hη
    have h3 : ‖a‖ * (4 * η * ‖a‖) ≤ ‖a‖ * 1 :=
      mul_le_mul_of_nonneg_left hsmall.le (norm_nonneg a)
    calc ‖a + B x x‖ ≤ ‖a‖ + ‖B x x‖ := norm_add_le _ _
      _ ≤ 2 * ‖a‖ := by nlinarith
  have hK0 : 0 ≤ 4 * η * ‖a‖ := mul_nonneg (mul_nonneg (by norm_num) hη) (norm_nonneg a)
  have hK : ContractingWith (⟨4 * η * ‖a‖, hK0⟩ : NNReal) (hmaps.restrict _ _ _) := by
    refine ⟨?_, LipschitzWith.of_dist_le_mul fun x z => ?_⟩
    · rw [← NNReal.coe_lt_coe, NNReal.coe_one]
      exact hsmall
    · rw [Subtype.dist_eq, Subtype.dist_eq, MapsTo.val_restrict_apply,
        MapsTo.val_restrict_apply, dist_eq_norm, dist_eq_norm]
      exact norm_sub_le_of_mem_ball B η hη hB hsubL hsubR a x z ((hball x).mp x.2)
        ((hball z).mp z.2)
  have h0 : (0 : X) ∈ closedBall (0 : X) (2 * ‖a‖) :=
    Metric.mem_closedBall_self (mul_nonneg zero_le_two (norm_nonneg a))
  obtain ⟨x, hxs, hfix, -, -⟩ :=
    ContractingWith.exists_fixedPoint' Metric.isClosed_closedBall.isComplete hmaps hK h0
      (edist_ne_top _ _)
  have hxb : ‖x‖ ≤ 2 * ‖a‖ := (hball x).mp hxs
  have hxeq : x = a + B x x := hfix.eq.symm
  refine ⟨x, hxb, hxeq, fun z hz hzeq => ?_⟩
  have h := norm_sub_le_of_mem_ball B η hη hB hsubL hsubR a z x hz hxb
  rw [← hzeq, ← hxeq] at h
  have hn := norm_nonneg (z - x)
  have hle : ‖z - x‖ ≤ 0 := by nlinarith
  exact sub_eq_zero.mp (norm_eq_zero.mp (le_antisymm hle hn))

/-- **Named hypothesis (not proved here).** The linear estimate of the Fujita–Kato scheme:
the free evolution `u₀ ↦ e^{tνΔ} u₀` maps the data space `D` into the solution space `X`
with `‖e^{tνΔ} u₀‖_X ≤ C₀ ‖u₀‖_D`. -/
structure HeatSemigroupEstimate {D : Type*} [NormedAddCommGroup D] (free : D → X) (C₀ : ℝ) :
    Prop where
  nonneg : 0 ≤ C₀
  bound : ∀ u₀ : D, ‖free u₀‖ ≤ C₀ * ‖u₀‖

/-- **Named hypothesis (not proved here).** The bilinear estimate of the Fujita–Kato scheme:
the Duhamel term `B` is additive in each argument and `‖B(u, v)‖_X ≤ η ‖u‖_X ‖v‖_X`. -/
structure DuhamelBilinearEstimate (B : X → X → X) (η : ℝ) : Prop where
  nonneg : 0 ≤ η
  bound : ∀ u v : X, ‖B u v‖ ≤ η * ‖u‖ * ‖v‖
  sub_left : ∀ u u' v : X, B (u - u') v = B u v - B u' v
  sub_right : ∀ u v v' : X, B u (v - v') = B u v - B u v'

/-- **Small-data Fujita–Kato, conditional on the two named estimates.** If the heat
estimate (constant `C₀`) and the Duhamel bilinear estimate (constant `η`) hold and
`4 η C₀ ‖u₀‖ < 1`, the mild equation `u = e^{tνΔ} u₀ + B(u, u)` has a solution with
`‖u‖_X ≤ 2 ‖e^{tνΔ} u₀‖_X`, and it is the only one in that ball. -/
theorem fujita_kato_small_data [CompleteSpace X] {D : Type*} [NormedAddCommGroup D]
    (free : D → X) (B : X → X → X) (C₀ η : ℝ)
    (hheat : HeatSemigroupEstimate free C₀) (hbil : DuhamelBilinearEstimate B η) (u₀ : D)
    (hsmall : 4 * η * C₀ * ‖u₀‖ < 1) :
    ∃ u : X, ‖u‖ ≤ 2 * ‖free u₀‖ ∧ u = free u₀ + B u u ∧
      ∀ v : X, ‖v‖ ≤ 2 * ‖free u₀‖ → v = free u₀ + B v v → v = u := by
  have h4 : 0 ≤ 4 * η := mul_nonneg (by norm_num) hbil.nonneg
  have h : 4 * η * ‖free u₀‖ < 1 :=
    calc 4 * η * ‖free u₀‖ ≤ 4 * η * (C₀ * ‖u₀‖) :=
          mul_le_mul_of_nonneg_left (hheat.bound u₀) h4
      _ = 4 * η * C₀ * ‖u₀‖ := by ring
      _ < 1 := hsmall
  exact small_data_fixed_point B η hbil.nonneg hbil.bound hbil.sub_left hbil.sub_right
    (free u₀) h

end NavierStokes.FujitaKato
