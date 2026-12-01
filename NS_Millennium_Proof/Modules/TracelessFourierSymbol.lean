/-
Copyright (c) 2026 Benjamin Stanley Frohman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Benjamin Stanley Frohman
-/

module

public import Mathlib.Data.Real.Basic
public import Mathlib.Data.Matrix.Basic
public import Mathlib.LinearAlgebra.Matrix.Symmetric
public import Mathlib.LinearAlgebra.Matrix.Trace
public import Mathlib.Tactic

/-!
# Traceless Fourier symbol of the Leray projector

Pointwise 3-D Fourier-symbol algebra, at a frequency `ξ ≠ 0`, for the matrices
`P(ξ) = I − ξξᵀ / |ξ|²` (the Leray / Helmholtz symbol) and
`M(ξ) = (1/3) I − ξξᵀ / |ξ|²`.

The identity formalized here is `M = P − (2/3) • I`. This `M` is symmetric and
traceless, with `M ξ = −(2/3) ξ` and `M v = (1/3) v` whenever `v ⊥ ξ`. In
particular `M` is not transverse to `ξ`, and `M² = c • M` holds for no scalar
`c`, so `M` is not a projector. By contrast `P² = P` and `trace P = 2`.

These are algebraic identities for `Matrix (Fin 3) (Fin 3) ℝ`. They do not
identify `M` with a coadjoint-orbit projection, do not bound any Navier–Stokes
solution, and are not a Clay or Millennium claim.
-/

@[expose] public section

open Matrix

namespace TracelessFourierSymbol

noncomputable section

/-- Squared Euclidean length `|ξ|² = ∑ᵢ ξᵢ²` on `Fin 3 → ℝ`. This is *not*
the `Pi` supremum norm. -/
def normSq (ξ : Fin 3 → ℝ) : ℝ :=
  ∑ i, ξ i * ξ i

lemma normSq_eq_dotProduct (ξ : Fin 3 → ℝ) : normSq ξ = dotProduct ξ ξ := rfl

lemma normSq_nonneg (ξ : Fin 3 → ℝ) : 0 ≤ normSq ξ :=
  Finset.sum_nonneg fun _ _ => mul_self_nonneg _

lemma normSq_eq_zero_iff (ξ : Fin 3 → ℝ) : normSq ξ = 0 ↔ ξ = 0 := by
  constructor
  · intro h
    ext i
    have hsum :=
      (Finset.sum_eq_zero_iff_of_nonneg (s := (Finset.univ : Finset (Fin 3)))
        (fun j _ => mul_self_nonneg (ξ j))).1 h i (Finset.mem_univ i)
    exact mul_self_eq_zero.mp hsum
  · intro h
    simp [normSq, h]

lemma normSq_ne_zero {ξ : Fin 3 → ℝ} (hξ : ξ ≠ 0) : normSq ξ ≠ 0 :=
  (normSq_eq_zero_iff ξ).not.mpr hξ

/-- The Leray (Helmholtz) Fourier symbol `P(ξ) = I − ξξᵀ / |ξ|²`. Theorems
below assume `ξ ≠ 0`. -/
def leraySymbol (ξ : Fin 3 → ℝ) : Matrix (Fin 3) (Fin 3) ℝ :=
  1 - (normSq ξ)⁻¹ • vecMulVec ξ ξ

/-- The traceless symbol `M(ξ) = (1/3) I − ξξᵀ / |ξ|²`. This equals
`P(ξ) − (2/3) • I` and is not the Leray projector. Theorems below assume
`ξ ≠ 0`. -/
def tracelessSymbol (ξ : Fin 3 → ℝ) : Matrix (Fin 3) (Fin 3) ℝ :=
  ((1 / 3 : ℝ) • (1 : Matrix (Fin 3) (Fin 3) ℝ)) - (normSq ξ)⁻¹ • vecMulVec ξ ξ

lemma entry_sub_smul (A B : Matrix (Fin 3) (Fin 3) ℝ) (c : ℝ) (i j : Fin 3) :
    (A - c • B) i j = A i j - c * B i j := by
  simp [sub_apply, smul_apply, smul_eq_mul]

lemma entry_smul_one (c : ℝ) (i j : Fin 3) :
    (c • (1 : Matrix (Fin 3) (Fin 3) ℝ)) i j = c * (if i = j then (1 : ℝ) else 0) := by
  simp [smul_apply, one_apply, smul_eq_mul]

lemma entry_vecMulVec (ξ : Fin 3 → ℝ) (c : ℝ) (i j : Fin 3) :
    (c • vecMulVec ξ ξ) i j = c * (ξ i * ξ j) := by
  simp [smul_apply, vecMulVec, smul_eq_mul]

lemma tracelessSymbol_apply (ξ : Fin 3 → ℝ) (i j : Fin 3) :
    tracelessSymbol ξ i j =
      (1 / 3 : ℝ) * (if i = j then (1 : ℝ) else 0) - (normSq ξ)⁻¹ * (ξ i * ξ j) := by
  simp [tracelessSymbol, sub_apply, smul_apply, one_apply, vecMulVec, smul_eq_mul]

lemma leraySymbol_apply (ξ : Fin 3 → ℝ) (i j : Fin 3) :
    leraySymbol ξ i j =
      (if i = j then (1 : ℝ) else 0) - (normSq ξ)⁻¹ * (ξ i * ξ j) := by
  simp [leraySymbol, sub_apply, smul_apply, one_apply, vecMulVec, smul_eq_mul]

lemma trace_vecMulVec_self (ξ : Fin 3 → ℝ) :
    (vecMulVec ξ ξ).trace = normSq ξ := by
  simp [Matrix.trace, vecMulVec, normSq]

lemma vecMulVec_mulVec_self (ξ v : Fin 3 → ℝ) :
    (vecMulVec ξ ξ).mulVec v = dotProduct ξ v • ξ := by
  ext i
  simp only [mulVec, vecMulVec, Pi.smul_apply, smul_eq_mul, dotProduct]
  calc
    ∑ j, ξ i * ξ j * v j = ξ i * ∑ j, ξ j * v j := by
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun j _ => by ring
    _ = (∑ j, ξ j * v j) * ξ i := by ring

lemma vecMulVec_mul_self (ξ : Fin 3 → ℝ) :
    vecMulVec ξ ξ * vecMulVec ξ ξ = normSq ξ • vecMulVec ξ ξ := by
  ext i j
  simp only [mul_apply, vecMulVec, smul_apply, smul_eq_mul, normSq]
  calc
    ∑ k, (ξ i * ξ k) * (ξ k * ξ j)
        = ∑ k, (ξ k * ξ k) * (ξ i * ξ j) :=
      Finset.sum_congr rfl fun k _ => by ring
    _ = (∑ k, ξ k * ξ k) * (ξ i * ξ j) := by
      rw [← Finset.sum_mul]

lemma sub_mulVec' (A B : Matrix (Fin 3) (Fin 3) ℝ) (v : Fin 3 → ℝ) :
    (A - B).mulVec v = A.mulVec v - B.mulVec v := by
  ext i
  simp only [mulVec, sub_apply, Pi.sub_apply, dotProduct]
  have hmul : ∀ j, (A i j - B i j) * v j = A i j * v j - B i j * v j :=
    fun j => sub_mul _ _ _
  simp_rw [hmul]
  exact Finset.sum_sub_distrib (s := (Finset.univ : Finset (Fin 3)))
    (f := fun j => A i j * v j) (g := fun j => B i j * v j)

lemma smul_mulVec' (c : ℝ) (A : Matrix (Fin 3) (Fin 3) ℝ) (v : Fin 3 → ℝ) :
    (c • A).mulVec v = c • A.mulVec v := by
  ext i
  simp only [mulVec, smul_apply, Pi.smul_apply, smul_eq_mul, dotProduct]
  rw [Finset.mul_sum]
  exact Finset.sum_congr rfl fun j _ => by ring

lemma one_mulVec' (v : Fin 3 → ℝ) :
    (1 : Matrix (Fin 3) (Fin 3) ℝ).mulVec v = v := by
  ext i
  simp only [mulVec, one_apply, dotProduct]
  simp [Finset.sum_ite_eq, Finset.mem_univ]

lemma mulVec_smul' (A : Matrix (Fin 3) (Fin 3) ℝ) (c : ℝ) (v : Fin 3 → ℝ) :
    A.mulVec (c • v) = c • A.mulVec v := by
  ext i
  simp only [mulVec, Pi.smul_apply, smul_eq_mul, dotProduct]
  calc
    ∑ j, A i j * (c * v j) = ∑ j, c * (A i j * v j) :=
      Finset.sum_congr rfl fun j _ => by ring
    _ = c * ∑ j, A i j * v j := by
      rw [Finset.mul_sum]

lemma mulVec_mul' (A B : Matrix (Fin 3) (Fin 3) ℝ) (v : Fin 3 → ℝ) :
    (A * B).mulVec v = A.mulVec (B.mulVec v) := by
  ext i
  simp only [mulVec, mul_apply, dotProduct]
  calc
    ∑ j, (∑ k, A i k * B k j) * v j
        = ∑ j, ∑ k, A i k * B k j * v j := by
      refine Finset.sum_congr rfl fun j _ => ?_
      rw [Finset.sum_mul]
      ring
    _ = ∑ k, ∑ j, A i k * B k j * v j := by
      rw [Finset.sum_comm]
    _ = ∑ k, A i k * ∑ j, B k j * v j := by
      refine Finset.sum_congr rfl fun k _ => ?_
      calc
        ∑ j, A i k * B k j * v j = ∑ j, A i k * (B k j * v j) :=
          Finset.sum_congr rfl fun j _ => by ring
        _ = A i k * ∑ j, B k j * v j := by
          rw [Finset.mul_sum]

/-- `M = P − (2/3) • I`. -/
theorem tracelessSymbol_eq_leraySymbol_sub (ξ : Fin 3 → ℝ) :
    tracelessSymbol ξ =
      leraySymbol ξ - (2 / 3 : ℝ) • (1 : Matrix (Fin 3) (Fin 3) ℝ) := by
  ext i j
  rw [tracelessSymbol_apply, sub_apply, leraySymbol_apply, entry_smul_one]
  split_ifs <;> ring

theorem tracelessSymbol_isSymm (ξ : Fin 3 → ℝ) : (tracelessSymbol ξ).IsSymm := by
  ext i j
  rw [transpose_apply, tracelessSymbol_apply, tracelessSymbol_apply]
  simp [eq_comm, mul_comm]

theorem leraySymbol_isSymm (ξ : Fin 3 → ℝ) : (leraySymbol ξ).IsSymm := by
  ext i j
  rw [transpose_apply, leraySymbol_apply, leraySymbol_apply]
  simp [eq_comm, mul_comm]

theorem trace_tracelessSymbol {ξ : Fin 3 → ℝ} (hξ : ξ ≠ 0) :
    (tracelessSymbol ξ).trace = 0 := by
  have hs := normSq_ne_zero hξ
  have hQ : ((normSq ξ)⁻¹ • vecMulVec ξ ξ).trace = 1 := by
    rw [trace_smul, trace_vecMulVec_self, smul_eq_mul, inv_mul_cancel₀ hs]
  simp only [tracelessSymbol, trace_sub, trace_one, Fintype.card_fin]
  rw [hQ]
  norm_num

theorem trace_leraySymbol {ξ : Fin 3 → ℝ} (hξ : ξ ≠ 0) :
    (leraySymbol ξ).trace = 2 := by
  have hs := normSq_ne_zero hξ
  have hQ : ((normSq ξ)⁻¹ • vecMulVec ξ ξ).trace = 1 := by
    rw [trace_smul, trace_vecMulVec_self, smul_eq_mul, inv_mul_cancel₀ hs]
  simp only [leraySymbol, trace_sub, trace_one, Fintype.card_fin]
  rw [hQ]
  norm_num

lemma tracelessSymbol_mulVec (ξ v : Fin 3 → ℝ) :
    (tracelessSymbol ξ).mulVec v =
      (1 / 3 : ℝ) • v - (normSq ξ)⁻¹ • (dotProduct ξ v • ξ) := by
  rw [tracelessSymbol, sub_mulVec', smul_mulVec', one_mulVec', smul_mulVec',
    vecMulVec_mulVec_self]

lemma leraySymbol_mulVec (ξ v : Fin 3 → ℝ) :
    (leraySymbol ξ).mulVec v =
      v - (normSq ξ)⁻¹ • (dotProduct ξ v • ξ) := by
  rw [leraySymbol, sub_mulVec', one_mulVec', smul_mulVec', vecMulVec_mulVec_self]

/-- `M · ξ = −(2/3) ξ`. In particular `M` is not transverse to `ξ`. -/
theorem tracelessSymbol_mulVec_self {ξ : Fin 3 → ℝ} (hξ : ξ ≠ 0) :
    (tracelessSymbol ξ).mulVec ξ = (-(2 / 3 : ℝ)) • ξ := by
  have hs := normSq_ne_zero hξ
  rw [tracelessSymbol_mulVec]
  have hdot : dotProduct ξ ξ = normSq ξ := rfl
  rw [hdot, smul_smul, inv_mul_cancel₀ hs, one_smul]
  ext i
  simp only [Pi.sub_apply, Pi.smul_apply, smul_eq_mul]
  ring

/-- `M · v = (1/3) v` whenever `v ⊥ ξ`. -/
theorem tracelessSymbol_mulVec_orthogonal {ξ v : Fin 3 → ℝ} (_hξ : ξ ≠ 0)
    (hv : dotProduct ξ v = 0) :
    (tracelessSymbol ξ).mulVec v = (1 / 3 : ℝ) • v := by
  rw [tracelessSymbol_mulVec, hv, zero_smul, smul_zero, sub_zero]

/-- A concrete vector orthogonal to `ξ`: `(ξ₁, −ξ₀, 0)`. This vanishes exactly
when `ξ₀ = ξ₁ = 0`. -/
def perpOf (ξ : Fin 3 → ℝ) : Fin 3 → ℝ :=
  fun i => if i = 0 then ξ 1 else if i = 1 then -ξ 0 else 0

lemma perpOf_zero (ξ : Fin 3 → ℝ) : perpOf ξ 0 = ξ 1 := by
  simp [perpOf]

lemma perpOf_one (ξ : Fin 3 → ℝ) : perpOf ξ 1 = -ξ 0 := by
  simp [perpOf]

lemma perpOf_two (ξ : Fin 3 → ℝ) : perpOf ξ 2 = 0 := by
  simp [perpOf]

lemma sum_univ_fin3 (f : Fin 3 → ℝ) : ∑ i, f i = f 0 + f 1 + f 2 := by
  have h : (Finset.univ : Finset (Fin 3)) = {0, 1, 2} := by
    ext i
    fin_cases i <;> simp
  rw [h]
  simp [Finset.sum_insert, Finset.sum_singleton]
  ring

lemma dotProduct_perpOf (ξ : Fin 3 → ℝ) : dotProduct ξ (perpOf ξ) = 0 := by
  simp only [dotProduct]
  rw [sum_univ_fin3, perpOf_zero, perpOf_one, perpOf_two]
  ring

lemma exists_orthogonal (ξ : Fin 3 → ℝ) (hξ : ξ ≠ 0) :
    ∃ v : Fin 3 → ℝ, v ≠ 0 ∧ dotProduct ξ v = 0 := by
  by_cases h01 : ξ 0 = 0 ∧ ξ 1 = 0
  · refine ⟨fun i => if i = 0 then (1 : ℝ) else 0, ?_, ?_⟩
    · intro hv
      have : (1 : ℝ) = 0 := by
        simpa using congrFun hv (0 : Fin 3)
      exact one_ne_zero this
    · simp only [dotProduct]
      rw [sum_univ_fin3]
      simp [h01.1]
  · refine ⟨perpOf ξ, ?_, dotProduct_perpOf ξ⟩
    intro hv
    apply h01
    have h0 := congrFun hv 0
    have h1 := congrFun hv 1
    rw [perpOf_zero] at h0
    rw [perpOf_one] at h1
    exact ⟨neg_eq_zero.mp h1, h0⟩

lemma smul_eq_zero_of_ne_zero {ξ : Fin 3 → ℝ} {a : ℝ} (hξ : ξ ≠ 0)
    (h : a • ξ = 0) : a = 0 := by
  by_contra ha
  apply hξ
  ext i
  have hi := congrFun h i
  simp only [Pi.smul_apply, smul_eq_mul, Pi.zero_apply] at hi
  exact (mul_eq_zero.mp hi).resolve_left ha

/-- `P² = P`. -/
theorem leraySymbol_idempotent {ξ : Fin 3 → ℝ} (hξ : ξ ≠ 0) :
    leraySymbol ξ * leraySymbol ξ = leraySymbol ξ := by
  have hs := normSq_ne_zero hξ
  set V := vecMulVec ξ ξ
  set Q := (normSq ξ)⁻¹ • V
  have hQQ : Q * Q = Q := by
    have hVV : V * V = normSq ξ • V := vecMulVec_mul_self ξ
    ext i j
    have hsum :
        ∑ k, ((normSq ξ)⁻¹ * V i k) * ((normSq ξ)⁻¹ * V k j) =
          (normSq ξ)⁻¹ * V i j := by
      have thisVV : ∑ k, V i k * V k j = (V * V) i j := by
        simp [mul_apply]
      have hVV_ij : (V * V) i j = normSq ξ * V i j := by
        simp [hVV, smul_apply, smul_eq_mul]
      calc
        ∑ k, ((normSq ξ)⁻¹ * V i k) * ((normSq ξ)⁻¹ * V k j)
            = (normSq ξ)⁻¹ * (normSq ξ)⁻¹ * ∑ k, V i k * V k j := by
          rw [Finset.mul_sum]
          exact Finset.sum_congr rfl fun k _ => by ring
        _ = (normSq ξ)⁻¹ * (normSq ξ)⁻¹ * (normSq ξ * V i j) := by
          rw [thisVV, hVV_ij]
        _ = (normSq ξ)⁻¹ * V i j := by
          field_simp [hs]
    simpa [Q, mul_apply, smul_apply, smul_eq_mul] using hsum
  change (1 - Q) * (1 - Q) = 1 - Q
  calc
    (1 - Q) * (1 - Q) = (1 - Q) * 1 - (1 - Q) * Q := by
      rw [mul_sub]
    _ = 1 * 1 - Q * 1 - (1 * Q - Q * Q) := by
      have h1 : (1 - Q) * 1 = 1 * 1 - Q * 1 := sub_mul 1 Q 1
      have h2 : (1 - Q) * Q = 1 * Q - Q * Q := sub_mul 1 Q Q
      rw [h1, h2]
    _ = 1 - Q - (Q - Q * Q) := by
      simp
    _ = 1 - Q - (Q - Q) := by
      rw [hQQ]
    _ = 1 - Q := by
      simp

/-- `M² ≠ c • M` for every scalar `c`. In particular `M` is not a projector. -/
theorem tracelessSymbol_sq_ne_smul {ξ : Fin 3 → ℝ} (hξ : ξ ≠ 0) (c : ℝ) :
    tracelessSymbol ξ * tracelessSymbol ξ ≠ c • tracelessSymbol ξ := by
  intro h
  have hMξ := tracelessSymbol_mulVec_self hξ
  have hM2ξ :
      (tracelessSymbol ξ * tracelessSymbol ξ).mulVec ξ =
        ((-2 / 3 : ℝ) * (-2 / 3 : ℝ)) • ξ := by
    rw [mulVec_mul', hMξ, mulVec_smul', hMξ, smul_smul]
    ext i
    simp [Pi.smul_apply, smul_eq_mul]
    ring
  have hcξ :
      (c • tracelessSymbol ξ).mulVec ξ = (c * (-2 / 3 : ℝ)) • ξ := by
    rw [smul_mulVec', hMξ, smul_smul]
    ext i
    simp [Pi.smul_apply, smul_eq_mul]
    ring
  have hcoef : ((-2 / 3 : ℝ) * (-2 / 3 : ℝ)) • ξ = (c * (-2 / 3 : ℝ)) • ξ := by
    rw [← hM2ξ, h, hcξ]
  have hzero :
      (((-2 / 3 : ℝ) * (-2 / 3 : ℝ)) - c * (-2 / 3 : ℝ)) • ξ = 0 := by
    rw [sub_smul, hcoef, sub_self]
  have hc : (-2 / 3 : ℝ) * (-2 / 3 : ℝ) - c * (-2 / 3 : ℝ) = 0 :=
    smul_eq_zero_of_ne_zero hξ hzero
  have hcval : c = -2 / 3 := by
    linarith
  obtain ⟨v, hv_ne, hv_orth⟩ := exists_orthogonal ξ hξ
  have hMv := tracelessSymbol_mulVec_orthogonal hξ hv_orth
  have hM2v :
      (tracelessSymbol ξ * tracelessSymbol ξ).mulVec v =
        ((1 / 3 : ℝ) * (1 / 3 : ℝ)) • v := by
    rw [mulVec_mul', hMv, mulVec_smul', hMv, smul_smul]
    ext i
    simp [Pi.smul_apply, smul_eq_mul]
    ring
  have hcv :
      (c • tracelessSymbol ξ).mulVec v = (c * (1 / 3 : ℝ)) • v := by
    rw [smul_mulVec', hMv, smul_smul]
    ext i
    simp [Pi.smul_apply, smul_eq_mul]
    ring
  have hcoefv : ((1 / 3 : ℝ) * (1 / 3 : ℝ)) • v = (c * (1 / 3 : ℝ)) • v := by
    rw [← hM2v, h, hcv]
  have hzerov :
      (((1 / 3 : ℝ) * (1 / 3 : ℝ)) - c * (1 / 3 : ℝ)) • v = 0 := by
    rw [sub_smul, hcoefv, sub_self]
  have : (1 / 9 : ℝ) - c * (1 / 3 : ℝ) = 0 :=
    smul_eq_zero_of_ne_zero hv_ne (by
      convert hzerov using 2
      ring)
  subst hcval
  linarith

#print axioms tracelessSymbol_eq_leraySymbol_sub
#print axioms tracelessSymbol_isSymm
#print axioms leraySymbol_isSymm
#print axioms trace_tracelessSymbol
#print axioms trace_leraySymbol
#print axioms tracelessSymbol_mulVec_self
#print axioms tracelessSymbol_mulVec_orthogonal
#print axioms leraySymbol_idempotent
#print axioms tracelessSymbol_sq_ne_smul

end

end TracelessFourierSymbol
