/-
Copyright (c) 2026 Benjamin Stanley Frohman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Benjamin Stanley Frohman
-/

module

public import ForMathlib.Analysis.Sobolev.Torus.Basic
public import Mathlib.Analysis.MeanInequalities

/-!
# Sobolev norms, Parseval identity, Poincaré inequality, and interpolation on `𝕋ᵈ`

This module equips the torus Sobolev submodules `UnitAddTorus.sobolev s` with their squared
Hilbert norm `sobolevNormSq s f = ∑' n, (sobolevWeight s n) ^ 2 * ‖mFourierCoeff f n‖ ^ 2`
and homogeneous `Ḣ¹` squared seminorm `sobolevSemiNormSq f = ∑' n, |n|² * ‖mFourierCoeff f n‖ ^ 2`.

## Main statements

* `UnitAddTorus.sobolevNormSq_zero_eq_norm_sq`: Parseval's identity `‖f‖²_{H⁰} = ‖f‖²_{L²}`.
* `UnitAddTorus.sobolevNormSq_mono`: monotonicity `‖f‖²_{Hᵗ} ≤ ‖f‖²_{Hˢ}` for `t ≤ s`.
* `UnitAddTorus.sobolevNormSq_one_eq_add_semiNormSq`: `‖f‖²_{H¹} = ‖f‖²_{L²} + ‖f‖²_{Ḣ¹}`.
* `UnitAddTorus.poincare_torus_semiNormSq`: mean-zero Poincaré inequality
  `‖f‖²_{L²} ≤ ‖f‖²_{Ḣ¹}` on `H¹(𝕋ᵈ)`.
* `UnitAddTorus.poincare_torus_sobolevNormSq`: `2 * ‖f‖²_{L²} ≤ ‖f‖²_{H¹}` for mean-zero
  `f ∈ H¹(𝕋ᵈ)`.
* `UnitAddTorus.sobolevNormSq_interp_le`: Sobolev interpolation inequality
  `‖f‖²_{H^{θ s + (1 - θ) t}} ≤ (‖f‖²_{Hˢ})^θ * (‖f‖²_{Hᵗ})^{1 - θ}` for `0 < θ < 1`.
-/

@[expose] public section

noncomputable section

open MeasureTheory
open scoped ENNReal

namespace UnitAddTorus

variable {d : Type*} [Fintype d]

local instance : MeasureSpace UnitAddCircle := ⟨AddCircle.haarAddCircle⟩

local notation "L²(" α ")" => Lp ℂ 2 (volume : Measure α)

/-- Squared Sobolev `Hˢ` norm on `𝕋ᵈ`: `∑' n, ⟨n⟩^{2s} |f̂(n)|²`. -/
def sobolevNormSq (s : ℝ) (f : L²(UnitAddTorus d)) : ℝ :=
  ∑' n : d → ℤ, (sobolevWeight s n) ^ 2 * ‖mFourierCoeff f n‖ ^ 2

/-- Homogeneous `Ḣ¹` squared seminorm on `𝕋ᵈ`: `∑' n, |n|² |f̂(n)|²`. -/
def sobolevSemiNormSq (f : L²(UnitAddTorus d)) : ℝ :=
  ∑' n : d → ℤ, (∑ i, (n i : ℝ) ^ 2) * ‖mFourierCoeff f n‖ ^ 2

lemma sobolevWeight_sq (s : ℝ) (n : d → ℤ) :
    (sobolevWeight s n) ^ 2 = (1 + ∑ i, (n i : ℝ) ^ 2) ^ s := by
  unfold sobolevWeight
  have hpos : 0 ≤ 1 + ∑ i, (n i : ℝ) ^ 2 := le_trans zero_le_one (one_le_one_add_sum_sq n)
  rw [← Real.rpow_natCast, ← Real.rpow_mul hpos]
  norm_num

lemma sobolevWeight_sq_one (n : d → ℤ) :
    (sobolevWeight 1 n) ^ 2 = 1 + ∑ i, (n i : ℝ) ^ 2 := by
  rw [sobolevWeight_sq, Real.rpow_one]

lemma summable_sobolevTerm_of_mem {s : ℝ} {f : L²(UnitAddTorus d)} (hf : f ∈ sobolev s) :
    Summable (fun n : d → ℤ ↦ (sobolevWeight s n) ^ 2 * ‖mFourierCoeff f n‖ ^ 2) := by
  rw [mem_sobolev_iff] at hf
  have hp : (0 : ℝ) < (2 : ℝ≥0∞).toReal := by norm_num
  rw [memℓp_gen_iff hp] at hf
  refine hf.congr fun n ↦ ?_
  simp only [ENNReal.toReal_ofNat, Real.rpow_two, norm_mul, Complex.norm_real,
    Real.norm_eq_abs, abs_of_pos (sobolevWeight_pos s n), mul_pow]

lemma summable_mFourierCoeff_norm_sq (f : L²(UnitAddTorus d)) :
    Summable (fun n : d → ℤ ↦ ‖mFourierCoeff f n‖ ^ 2) := by
  have hf : f ∈ sobolev (d := d) 0 := by simp [sobolev_zero]
  simpa using summable_sobolevTerm_of_mem hf

lemma summable_semiNormTerm_of_mem_one {f : L²(UnitAddTorus d)} (hf : f ∈ sobolev 1) :
    Summable (fun n : d → ℤ ↦ (∑ i, (n i : ℝ) ^ 2) * ‖mFourierCoeff f n‖ ^ 2) := by
  refine Summable.of_nonneg_of_le (fun n ↦ mul_nonneg (Finset.sum_nonneg fun _ _ ↦ sq_nonneg _)
    (sq_nonneg _)) (fun n ↦ ?_) (summable_sobolevTerm_of_mem hf)
  rw [sobolevWeight_sq_one]
  exact mul_le_mul_of_nonneg_right (le_add_of_nonneg_left zero_le_one) (sq_nonneg _)

lemma sobolevNormSq_nonneg (s : ℝ) (f : L²(UnitAddTorus d)) : 0 ≤ sobolevNormSq s f :=
  tsum_nonneg fun _ ↦ mul_nonneg (sq_nonneg _) (sq_nonneg _)

lemma sobolevSemiNormSq_nonneg (f : L²(UnitAddTorus d)) : 0 ≤ sobolevSemiNormSq f :=
  tsum_nonneg fun _ ↦ mul_nonneg (Finset.sum_nonneg fun _ _ ↦ sq_nonneg _) (sq_nonneg _)

/-- Parseval's identity for `H⁰(𝕋ᵈ) = L²(𝕋ᵈ)`: `sobolevNormSq 0 f = ‖f‖ ^ 2`. -/
theorem sobolevNormSq_zero_eq_norm_sq (f : L²(UnitAddTorus d)) :
    sobolevNormSq 0 f = ‖f‖ ^ 2 := by
  unfold sobolevNormSq
  simp only [sobolevWeight_zero, one_pow, one_mul]
  have hrepr : ‖mFourierBasis.repr f‖ = ‖f‖ := LinearIsometryEquiv.norm_map _ f
  rw [← hrepr]
  have hsq : ‖mFourierBasis.repr f‖ ^ 2 = ∑' n : d → ℤ, ‖mFourierBasis.repr f n‖ ^ 2 := by
    have h := lp.norm_rpow_eq_tsum (p := 2) (by norm_num : (0 : ℝ) < (2 : ℝ≥0∞).toReal)
      (mFourierBasis.repr f)
    simpa [Real.rpow_two] using h
  rw [hsq]
  congr 1
  ext n
  rw [mFourierBasis_repr]

/-- Monotonicity of the squared Sobolev norm: `‖f‖²_{Hᵗ} ≤ ‖f‖²_{Hˢ}` for `t ≤ s`. -/
theorem sobolevNormSq_mono {s t : ℝ} {f : L²(UnitAddTorus d)} (hst : t ≤ s) (hf : f ∈ sobolev s) :
    sobolevNormSq t f ≤ sobolevNormSq s f := by
  have hft : f ∈ sobolev t := sobolev_antitone hst hf
  refine Summable.tsum_le_tsum (fun n ↦ ?_) (summable_sobolevTerm_of_mem hft)
    (summable_sobolevTerm_of_mem hf)
  refine mul_le_mul_of_nonneg_right ?_ (sq_nonneg _)
  exact pow_le_pow_left₀ (sobolevWeight_pos t n).le (sobolevWeight_le_sobolevWeight hst n) 2

/-- Exact `H¹` decomposition: `‖f‖²_{H¹} = ‖f‖²_{L²} + ‖f‖²_{Ḣ¹}`. -/
theorem sobolevNormSq_one_eq_add_semiNormSq {f : L²(UnitAddTorus d)} (hf : f ∈ sobolev 1) :
    sobolevNormSq 1 f = ‖f‖ ^ 2 + sobolevSemiNormSq f := by
  rw [← sobolevNormSq_zero_eq_norm_sq]
  unfold sobolevNormSq sobolevSemiNormSq
  rw [← Summable.tsum_add (by simpa using summable_mFourierCoeff_norm_sq f)
    (summable_semiNormTerm_of_mem_one hf)]
  congr 1
  ext n
  rw [sobolevWeight_sq_one, sobolevWeight_zero, one_pow, one_mul, add_mul, one_mul]

/-- Every nonzero integer wavevector has squared Euclidean length at least `1`. -/
lemma one_le_sum_sq_of_ne_zero {n : d → ℤ} (hn : n ≠ 0) :
    (1 : ℝ) ≤ ∑ i, (n i : ℝ) ^ 2 := by
  have hex : ∃ i, n i ≠ 0 := by
    by_contra h
    push Not at h
    exact hn (funext h)
  obtain ⟨i, hi⟩ := hex
  have h1 : (1 : ℝ) ≤ (n i : ℝ) ^ 2 := by
    have habs : (1 : ℤ) ≤ |n i| := Int.one_le_abs hi
    have habsR : (1 : ℝ) ≤ |(n i : ℝ)| := by exact_mod_cast habs
    nlinarith [sq_abs (n i : ℝ)]
  exact h1.trans (Finset.single_le_sum (fun j _ ↦ sq_nonneg (n j : ℝ)) (Finset.mem_univ i))

/-- **Poincaré inequality on the torus `𝕋ᵈ`**: for every mean-zero `f ∈ H¹(𝕋ᵈ)`
(`mFourierCoeff f 0 = 0`), `‖f‖²_{L²} ≤ ∑' n, |n|² |f̂(n)|² = ‖f‖²_{Ḣ¹}`. -/
theorem poincare_torus_semiNormSq {f : L²(UnitAddTorus d)}
    (hf : f ∈ sobolev 1) (h0 : mFourierCoeff f 0 = 0) :
    ‖f‖ ^ 2 ≤ sobolevSemiNormSq f := by
  rw [← sobolevNormSq_zero_eq_norm_sq]
  unfold sobolevNormSq sobolevSemiNormSq
  refine Summable.tsum_le_tsum (fun n ↦ ?_)
    (by simpa using summable_mFourierCoeff_norm_sq f)
    (summable_semiNormTerm_of_mem_one hf)
  by_cases hn : n = 0
  · subst hn
    simp [h0]
  · simp only [sobolevWeight_zero, one_pow, one_mul]
    calc ‖mFourierCoeff f n‖ ^ 2 = 1 * ‖mFourierCoeff f n‖ ^ 2 := (one_mul _).symm
      _ ≤ (∑ i, (n i : ℝ) ^ 2) * ‖mFourierCoeff f n‖ ^ 2 :=
          mul_le_mul_of_nonneg_right (one_le_sum_sq_of_ne_zero hn) (sq_nonneg _)

/-- **Poincaré inequality in full `H¹` norm**: for every mean-zero `f ∈ H¹(𝕋ᵈ)`,
`2 * ‖f‖²_{L²} ≤ ‖f‖²_{H¹}`. -/
theorem poincare_torus_sobolevNormSq {f : L²(UnitAddTorus d)}
    (hf : f ∈ sobolev 1) (h0 : mFourierCoeff f 0 = 0) :
    2 * ‖f‖ ^ 2 ≤ sobolevNormSq 1 f := by
  rw [sobolevNormSq_one_eq_add_semiNormSq hf]
  linarith [poincare_torus_semiNormSq hf h0]

/-- Pointwise weighted geometric-mean bound for Sobolev terms. -/
lemma sobolevTerm_interp_eq (s t θ : ℝ) (f : L²(UnitAddTorus d)) (n : d → ℤ) :
    (sobolevWeight (θ * s + (1 - θ) * t) n) ^ 2 * ‖mFourierCoeff f n‖ ^ 2 =
      ((sobolevWeight s n) ^ 2 * ‖mFourierCoeff f n‖ ^ 2) ^ θ *
      ((sobolevWeight t n) ^ 2 * ‖mFourierCoeff f n‖ ^ 2) ^ (1 - θ) := by
  have hw : 0 < 1 + ∑ i, (n i : ℝ) ^ 2 := zero_lt_one.trans_le (one_le_one_add_sum_sq n)
  rw [sobolevWeight_sq, sobolevWeight_sq, sobolevWeight_sq]
  rw [Real.mul_rpow (Real.rpow_nonneg hw.le _) (sq_nonneg _),
    Real.mul_rpow (Real.rpow_nonneg hw.le _) (sq_nonneg _)]
  rw [← Real.rpow_mul hw.le, ← Real.rpow_mul hw.le]
  have h1 : (1 + ∑ i, (n i : ℝ) ^ 2) ^ (θ * s + (1 - θ) * t) =
      (1 + ∑ i, (n i : ℝ) ^ 2) ^ (s * θ) * (1 + ∑ i, (n i : ℝ) ^ 2) ^ (t * (1 - θ)) := by
    rw [← Real.rpow_add hw]
    ring_nf
  have h2 : ‖mFourierCoeff f n‖ ^ 2 =
      (‖mFourierCoeff f n‖ ^ 2) ^ θ * (‖mFourierCoeff f n‖ ^ 2) ^ (1 - θ) := by
    by_cases hfn : ‖mFourierCoeff f n‖ ^ 2 = 0
    · rw [hfn]
      by_cases hθ0 : θ = 0
      · subst hθ0; simp
      · rw [Real.zero_rpow hθ0, zero_mul]
    · have hpos : 0 < ‖mFourierCoeff f n‖ ^ 2 := lt_of_le_of_ne (sq_nonneg _) (Ne.symm hfn)
      rw [← Real.rpow_add hpos, add_sub_cancel, Real.rpow_one]
  rw [h1]
  calc (1 + ∑ i, (n i : ℝ) ^ 2) ^ (s * θ) * (1 + ∑ i, (n i : ℝ) ^ 2) ^ (t * (1 - θ)) *
        ‖mFourierCoeff f n‖ ^ 2
      = (1 + ∑ i, (n i : ℝ) ^ 2) ^ (s * θ) * (1 + ∑ i, (n i : ℝ) ^ 2) ^ (t * (1 - θ)) *
        ((‖mFourierCoeff f n‖ ^ 2) ^ θ * (‖mFourierCoeff f n‖ ^ 2) ^ (1 - θ)) := by rw [← h2]
    _ = (1 + ∑ i, (n i : ℝ) ^ 2) ^ (s * θ) * (‖mFourierCoeff f n‖ ^ 2) ^ θ *
        ((1 + ∑ i, (n i : ℝ) ^ 2) ^ (t * (1 - θ)) * (‖mFourierCoeff f n‖ ^ 2) ^ (1 - θ)) := by ring

/-- Membership in the interpolated Sobolev space `H^{θ s + (1 - θ) t}(𝕋ᵈ)`. -/
theorem mem_sobolev_interp {s t θ : ℝ} {f : L²(UnitAddTorus d)}
    (hθ0 : 0 ≤ θ) (hθ1 : θ ≤ 1) (hfs : f ∈ sobolev s) (hft : f ∈ sobolev t) :
    f ∈ sobolev (θ * s + (1 - θ) * t) := by
  have hsum : Summable (fun n : d → ℤ ↦
      (sobolevWeight (θ * s + (1 - θ) * t) n) ^ 2 * ‖mFourierCoeff f n‖ ^ 2) := by
    refine Summable.of_nonneg_of_le (fun _ ↦ mul_nonneg (sq_nonneg _) (sq_nonneg _))
      (fun n ↦ ?_) ((summable_sobolevTerm_of_mem hfs).mul_left θ |>.add
        ((summable_sobolevTerm_of_mem hft).mul_left (1 - θ)))
    rw [sobolevTerm_interp_eq]
    exact Real.geom_mean_le_arith_mean2_weighted hθ0 (sub_nonneg.mpr hθ1)
      (mul_nonneg (sq_nonneg _) (sq_nonneg _)) (mul_nonneg (sq_nonneg _) (sq_nonneg _))
      (add_sub_cancel θ 1)
  rw [mem_sobolev_iff]
  have hp : (0 : ℝ) < (2 : ℝ≥0∞).toReal := by norm_num
  rw [memℓp_gen_iff hp]
  refine hsum.congr fun n ↦ ?_
  simp only [ENNReal.toReal_ofNat, Real.rpow_two, norm_mul, Complex.norm_real,
    Real.norm_eq_abs, abs_of_pos (sobolevWeight_pos _ n), mul_pow]

/-- **Sobolev interpolation inequality on `𝕋ᵈ`**: for `0 < θ < 1` and `f ∈ Hˢ ∩ Hᵗ`,
`‖f‖²_{H^{θ s + (1 - θ) t}} ≤ (‖f‖²_{Hˢ})^θ * (‖f‖²_{Hᵗ})^{1 - θ}`. -/
theorem sobolevNormSq_interp_le {s t θ : ℝ} {f : L²(UnitAddTorus d)}
    (hθ0 : 0 < θ) (hθ1 : θ < 1) (hfs : f ∈ sobolev s) (hft : f ∈ sobolev t) :
    sobolevNormSq (θ * s + (1 - θ) * t) f ≤
      (sobolevNormSq s f) ^ θ * (sobolevNormSq t f) ^ (1 - θ) := by
  have h1θ : 0 < 1 - θ := sub_pos.mpr hθ1
  set A := sobolevNormSq s f
  set B := sobolevNormSq t f
  have hA0 : 0 ≤ A := sobolevNormSq_nonneg s f
  have hB0 : 0 ≤ B := sobolevNormSq_nonneg t f
  by_cases hAz : A = 0
  · have hzero : ∀ n, (sobolevWeight s n) ^ 2 * ‖mFourierCoeff f n‖ ^ 2 = 0 := fun n ↦ by
      by_contra hne
      have hpos : 0 < (sobolevWeight s n) ^ 2 * ‖mFourierCoeff f n‖ ^ 2 :=
        lt_of_le_of_ne (mul_nonneg (sq_nonneg _) (sq_nonneg _)) (Ne.symm hne)
      have hle : (sobolevWeight s n) ^ 2 * ‖mFourierCoeff f n‖ ^ 2 ≤ A :=
        Summable.le_tsum (summable_sobolevTerm_of_mem hfs) n
          (fun m _ ↦ mul_nonneg (sq_nonneg _) (sq_nonneg _))
      linarith
    have hI : sobolevNormSq (θ * s + (1 - θ) * t) f = 0 := by
      unfold sobolevNormSq
      convert tsum_zero with n
      rw [sobolevTerm_interp_eq, hzero n, Real.zero_rpow hθ0.ne', zero_mul]
    rw [hI, hAz, Real.zero_rpow hθ0.ne', zero_mul]
  · by_cases hBz : B = 0
    · have hzero : ∀ n, (sobolevWeight t n) ^ 2 * ‖mFourierCoeff f n‖ ^ 2 = 0 := fun n ↦ by
        by_contra hne
        have hpos : 0 < (sobolevWeight t n) ^ 2 * ‖mFourierCoeff f n‖ ^ 2 :=
          lt_of_le_of_ne (mul_nonneg (sq_nonneg _) (sq_nonneg _)) (Ne.symm hne)
        have hle : (sobolevWeight t n) ^ 2 * ‖mFourierCoeff f n‖ ^ 2 ≤ B :=
          Summable.le_tsum (summable_sobolevTerm_of_mem hft) n
            (fun m _ ↦ mul_nonneg (sq_nonneg _) (sq_nonneg _))
        linarith
      have hI : sobolevNormSq (θ * s + (1 - θ) * t) f = 0 := by
        unfold sobolevNormSq
        convert tsum_zero with n
        rw [sobolevTerm_interp_eq, hzero n, Real.zero_rpow h1θ.ne', mul_zero]
      rw [hI, hBz, Real.zero_rpow h1θ.ne', mul_zero]
    · have hApos : 0 < A := lt_of_le_of_ne hA0 (Ne.symm hAz)
      have hBpos : 0 < B := lt_of_le_of_ne hB0 (Ne.symm hBz)
      have hABpos : 0 < A ^ θ * B ^ (1 - θ) :=
        mul_pos (Real.rpow_pos_of_pos hApos θ) (Real.rpow_pos_of_pos hBpos (1 - θ))
      have hmem := mem_sobolev_interp hθ0.le hθ1.le hfs hft
      have hle_div :
          sobolevNormSq (θ * s + (1 - θ) * t) f / (A ^ θ * B ^ (1 - θ)) ≤ 1 := by
        unfold sobolevNormSq
        rw [← tsum_div_const]
        have hsum_rhs : Summable (fun n : d → ℤ ↦
            θ * (((sobolevWeight s n) ^ 2 * ‖mFourierCoeff f n‖ ^ 2) / A) +
            (1 - θ) * (((sobolevWeight t n) ^ 2 * ‖mFourierCoeff f n‖ ^ 2) / B)) :=
          ((summable_sobolevTerm_of_mem hfs).div_const A |>.mul_left θ).add
            ((summable_sobolevTerm_of_mem hft).div_const B |>.mul_left (1 - θ))
        calc ∑' n, ((sobolevWeight (θ * s + (1 - θ) * t) n) ^ 2 * ‖mFourierCoeff f n‖ ^ 2) /
              (A ^ θ * B ^ (1 - θ))
            ≤ ∑' n, (θ * (((sobolevWeight s n) ^ 2 * ‖mFourierCoeff f n‖ ^ 2) / A) +
                (1 - θ) * (((sobolevWeight t n) ^ 2 * ‖mFourierCoeff f n‖ ^ 2) / B)) := by
              refine Summable.tsum_le_tsum (fun n ↦ ?_)
                ((summable_sobolevTerm_of_mem hmem).div_const _) hsum_rhs
              rw [sobolevTerm_interp_eq, div_eq_mul_inv, mul_inv, mul_mul_mul_comm,
                ← div_eq_mul_inv, ← div_eq_mul_inv,
                ← Real.div_rpow (mul_nonneg (sq_nonneg _) (sq_nonneg _)) hApos.le,
                ← Real.div_rpow (mul_nonneg (sq_nonneg _) (sq_nonneg _)) hBpos.le]
              exact Real.geom_mean_le_arith_mean2_weighted hθ0.le h1θ.le
                (div_nonneg (mul_nonneg (sq_nonneg _) (sq_nonneg _)) hApos.le)
                (div_nonneg (mul_nonneg (sq_nonneg _) (sq_nonneg _)) hBpos.le)
                (add_sub_cancel θ 1)
          _ = θ * (A / A) + (1 - θ) * (B / B) := by
              rw [Summable.tsum_add
                ((summable_sobolevTerm_of_mem hfs).div_const A |>.mul_left θ)
                ((summable_sobolevTerm_of_mem hft).div_const B |>.mul_left (1 - θ)),
                tsum_mul_left, tsum_mul_left, tsum_div_const, tsum_div_const]
              rfl
          _ = 1 := by
              rw [div_self hApos.ne', div_self hBpos.ne', mul_one, mul_one, add_sub_cancel]
      exact (div_le_one hABpos).mp hle_div

end UnitAddTorus
