/-
Copyright (c) 2026 Benjamin Stanley Frohman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Benjamin Stanley Frohman
-/

import NSFormB.Basic

/-!
# The log-maximum inequality, proved for the real periodic Navier–Stokes solution

`LogMax.logMaximumInequalityAlong_of_maximal`: along the maximal smooth periodic solution of the
unmodified, unforced Navier–Stokes equations (`ν > 0`), for every `0 ≤ T < T*`,
`M(T) ≤ M(0) exp ∫₀ᵀ ‖S(t)‖_{L^∞} dt` with `M(t) = sup_x |ω(t, x)|`. So the former named
hypothesis `NSFormB.LogMaximumInequalityAlong` is a theorem.

Proof (first touching). For `ε > 0` let `g(t) = (M(0)² + ε) exp(2∫₀ᵗ‖S‖ + εt)`. If `M² ≥ g`
somewhere on `[0, T]`, take the first such time `t₀ > 0` and a point `x₀` where `|ω(t₀, ·)|` is
maximal (periodicity and compactness). Then `t ↦ |ω(t, x₀)|² − g(t)` has a maximum on `(-∞, t₀]`
at `t₀`, so its derivative there is `≥ 0`. The vorticity equation (taken at the time `t₀` only),
`∇|ω|² = 0` and `⟨ω, Δω⟩ ≤ 0` at `x₀` (one-variable second-derivative test along each axis), and
`⟨ω, (∇u)ω⟩ = ⟨ω, Sω⟩ ≤ ‖S‖ |ω|²` give derivative `≤ 2‖S‖ g − (2‖S‖ + ε) g < 0`. Let `ε → 0`.

`global_of_formB_strain_real` is the official conditional theorem with only Form B (named
**open** hypothesis `FormBAlong`) and local boundedness of `C*` assumed. Form B is open, so it does
not solve Clay (B).
-/

open Set MeasureTheory Filter Topology FeffermanClayNS NavierStokes3D PeriodicNSContinuation
open PeriodicNSContinuation.Corrected PeriodicNSContinuation.Torus PeriodicNSContinuation.Clamp
open scoped ContDiff RealInnerProductSpace

namespace NSFormB
namespace LogMax

local notation "e" k => EuclideanSpace.single k (1 : ℝ)

/-- A continuous `ℤ³`-periodic field attains the supremum of its norm. -/
lemma exists_max_norm {E : Type*} [NormedAddCommGroup E] {F : T3 → E} (hF : Continuous F)
    (hper : IsZ3Periodic F) : ∃ x₀, ∀ x, ‖F x‖ ≤ ‖F x₀‖ := by
  set K : Set T3 := (fun r : ℝ × ℝ × ℝ => toT3 r.1 r.2.1 r.2.2) ''
    (Icc (0 : ℝ) 1 ×ˢ Icc (0 : ℝ) 1 ×ˢ Icc (0 : ℝ) 1)
  have hK : IsCompact K := (isCompact_Icc.prod (isCompact_Icc.prod isCompact_Icc)).image
    continuous_toT3'
  have hne : K.Nonempty := ⟨_, ⟨((0 : ℝ), (0 : ℝ), (0 : ℝ)),
    ⟨⟨le_rfl, zero_le_one⟩, ⟨le_rfl, zero_le_one⟩, ⟨le_rfl, zero_le_one⟩⟩, rfl⟩⟩
  obtain ⟨x₀, -, hx₀⟩ := hK.exists_isMaxOn hne hF.norm.continuousOn
  refine ⟨x₀, fun x => ?_⟩
  obtain ⟨a, ha, b, hb, c, hc, k, rfl⟩ := exists_cell x
  rw [hper]
  exact hx₀ ⟨(a, b, c), ⟨ha, hb, hc⟩, rfl⟩

lemma iSup_eq_of_max {F : T3 → ℝ} {x₀ : T3} (h : ∀ x, F x ≤ F x₀) : (⨆ x, F x) = F x₀ :=
  le_antisymm (ciSup_le h) (le_ciSup ⟨F x₀, by rintro _ ⟨x, rfl⟩; exact h x⟩ x₀)

lemma bddAbove_of_max {F : T3 → ℝ} {x₀ : T3} (h : ∀ x, F x ≤ F x₀) : BddAbove (range F) :=
  ⟨F x₀, by rintro _ ⟨x, rfl⟩; exact h x⟩

/-- One-variable second-derivative test (necessary condition at a maximum). -/
lemma second_deriv_nonpos_of_max {φ φ' : ℝ → ℝ} {c : ℝ}
    (hφ : ∀ r, HasDerivAt φ (φ' r) r) (hφ' : HasDerivAt φ' c 0)
    (hmax : ∀ r, φ r ≤ φ 0) : c ≤ 0 := by
  by_contra hc
  replace hc := not_le.mp hc
  have h0 : φ' 0 = 0 := IsLocalMax.hasDerivAt_eq_zero (Filter.Eventually.of_forall hmax) (hφ 0)
  have hslope := hasDerivAt_iff_tendsto_slope.mp hφ'
  have hev : ∀ᶠ r in 𝓝[>] (0 : ℝ), 0 < φ' r := by
    have h1 := hslope.eventually (eventually_gt_nhds hc)
    filter_upwards [nhdsGT_le_nhdsNE 0 h1, self_mem_nhdsWithin] with r hr (hr0 : 0 < r)
    rw [slope_def_field, h0, sub_zero, sub_zero] at hr
    exact (div_pos_iff_of_pos_right hr0).mp hr
  obtain ⟨δ, hδ, hδsub⟩ := (mem_nhdsGT_iff_exists_Ioo_subset).mp hev
  have hδ2 : (0 : ℝ) < δ / 2 := half_pos hδ
  obtain ⟨ξ, hξ, hξeq⟩ := exists_hasDerivAt_eq_slope φ φ' hδ2
    (fun r _ => (hφ r).continuousAt.continuousWithinAt) (fun r _ => hφ r)
  have hpos : 0 < φ' ξ := hδsub ⟨hξ.1, hξ.2.trans (half_lt_self hδ)⟩
  rw [hξeq, sub_zero] at hpos
  have := (div_pos_iff_of_pos_right hδ2).mp hpos
  linarith [hmax (δ / 2)]


/-- At a maximum of `‖w‖`, `⟨w, Δw⟩ ≤ 0`. -/
lemma inner_laplacian_nonpos {w : VelocityField} (hw : ContDiff ℝ 2 w) {x₀ : T3}
    (hmax : ∀ x, ‖w x‖ ≤ ‖w x₀‖) : ⟪w x₀, laplacian w x₀⟫ ≤ 0 := by
  have hw1 : Differentiable ℝ w := hw.differentiable (by norm_num)
  have hdw : ContDiff ℝ 1 (fderiv ℝ w) := hw.fderiv_right (by norm_num)
  unfold laplacian
  rw [inner_sum]
  refine Finset.sum_nonpos fun i _ => ?_
  set v : T3 := e i with hv
  set γ : ℝ → T3 := fun r => x₀ + r • v with hγdef
  have hγ : ∀ r, HasDerivAt γ v r := fun r => by
    have h := ((hasDerivAt_id r).smul_const v).const_add x₀
    rwa [one_smul] at h
  have hγ0 : γ 0 = x₀ := by simp [γ]
  set g : T3 → T3 := fun y => fderiv ℝ w y v with hgdef
  have hg : Differentiable ℝ g := fun y =>
    (hdw.differentiable (by norm_num) y).clm_apply (differentiableAt_const v)
  have hwγ : ∀ r, HasDerivAt (fun r => w (γ r)) (g (γ r)) r := fun r =>
    (hw1 (γ r)).hasFDerivAt.comp_hasDerivAt r (hγ r)
  have hgγ : HasDerivAt (fun r => g (γ r)) (fderiv ℝ g x₀ v) 0 := by
    have := (hg (γ 0)).hasFDerivAt.comp_hasDerivAt 0 (hγ 0)
    rwa [hγ0] at this
  have hφ : ∀ r, HasDerivAt (fun r => ‖w (γ r)‖ ^ 2) (2 * ⟪w (γ r), g (γ r)⟫) r :=
    fun r => (hwγ r).norm_sq
  have hφ' : HasDerivAt (fun r => 2 * ⟪w (γ r), g (γ r)⟫)
      (2 * (⟪w x₀, fderiv ℝ g x₀ v⟫ + ⟪g x₀, g x₀⟫)) 0 := by
    have := (HasDerivAt.inner ℝ (hwγ 0) hgγ).const_mul 2
    rwa [hγ0] at this
  have hmax' : ∀ r, ‖w (γ r)‖ ^ 2 ≤ ‖w (γ 0)‖ ^ 2 := fun r => by
    rw [hγ0]
    exact pow_le_pow_left₀ (norm_nonneg _) (hmax _) 2
  have h2 := second_deriv_nonpos_of_max (φ := fun r => ‖w (γ r)‖ ^ 2) hφ hφ' hmax'
  have hself : 0 ≤ ⟪g x₀, g x₀⟫ := real_inner_self_nonneg
  show ⟪w x₀, fderiv ℝ g x₀ v⟫ ≤ 0
  linarith

/-- At a maximum of `‖w‖`, `⟨w, ∇_v w⟩ = 0`. -/
lemma inner_fderiv_eq_zero_of_max {w : VelocityField} (hw : Differentiable ℝ w) {x₀ : T3}
    (hmax : ∀ x, ‖w x‖ ≤ ‖w x₀‖) (v : T3) : ⟪w x₀, fderiv ℝ w x₀ v⟫ = 0 := by
  have hloc : IsLocalMax (fun x => ‖w x‖ ^ 2) x₀ :=
    Filter.Eventually.of_forall fun x => pow_le_pow_left₀ (norm_nonneg _) (hmax x) 2
  have h1 := hloc.hasFDerivAt_eq_zero (hw x₀).hasFDerivAt.norm_sq
  have h2 := congrArg (fun L : T3 →L[ℝ] ℝ => L v) h1
  simpa using h2

/-- `⟨ω, Lω⟩ = ⟨ω, Sω⟩ ≤ ‖S‖ |ω|²` with `S = ½(L + Lᵀ)`. -/
lemma inner_apply_le_sym (L : T3 →L[ℝ] T3) (w : T3) :
    ⟪w, L w⟫ ≤ ‖(1 / 2 : ℝ) • (L + ContinuousLinearMap.adjoint L)‖ * ‖w‖ ^ 2 := by
  set S := (1 / 2 : ℝ) • (L + ContinuousLinearMap.adjoint L) with hS
  have h1 : ⟪w, S w⟫ = ⟪w, L w⟫ := by
    rw [hS, ContinuousLinearMap.smul_apply, ContinuousLinearMap.add_apply, inner_smul_right,
      inner_add_right, ContinuousLinearMap.adjoint_inner_right, real_inner_comm w (L w)]
    ring
  rw [← h1]
  calc ⟪w, S w⟫ ≤ ‖w‖ * ‖S w‖ := real_inner_le_norm _ _
    _ ≤ ‖w‖ * (‖S‖ * ‖w‖) := by gcongr; exact S.le_opNorm w
    _ = ‖S‖ * ‖w‖ ^ 2 := by ring

lemma single_eq_smul (i : Fin 3) (r : ℝ) : (EuclideanSpace.single i r : T3) = r • (e i) := by
  ext j; simp

lemma contDiff_single' {n : WithTop ℕ∞} (i : Fin 3) :
    ContDiff ℝ n (fun r : ℝ => (EuclideanSpace.single i r : T3)) := by
  rw [show (fun r : ℝ => (EuclideanSpace.single i r : T3)) = fun r : ℝ => r • (e i) from
    funext (single_eq_smul i)]
  fun_prop

lemma contDiff_curlOf {n : WithTop ℕ∞} : ContDiff ℝ n curlOf := by
  unfold curlOf
  refine (((contDiff_single' 0).comp ?_).add ((contDiff_single' 1).comp ?_)).add
    ((contDiff_single' 2).comp ?_) <;> fun_prop

lemma continuous_sym : Continuous fun L : T3 →L[ℝ] T3 =>
    (1 / 2 : ℝ) • (L + ContinuousLinearMap.adjoint L) :=
  continuous_const.smul (continuous_id.add (ContinuousLinearMap.adjoint (𝕜 := ℝ)).continuous)

/-- Vorticity transport at one point, from the momentum equation at the time `t` only. -/
theorem vorticity_transport_local
    (u : TimeDependentVelocity) (p : TimeDependentPressure) (ν t : ℝ) (x : T3)
    (hfield : ∀ y, time_deriv u t y + convective (u t) (u t) y + pressureGradient (p t) y =
      ν • laplacian (u t) y)
    (hdiv : div (u t) x = 0)
    (hreg : VorticityTransportRegularity u p t x) :
    time_deriv (fun s => vorticity (u s)) t x + convective (u t) (vorticity (u t)) x =
      convective (vorticity (u t)) (u t) x + ν • laplacian (vorticity (u t)) x := by
  have hfield' :
      (fun y => time_deriv u t y + convective (u t) (u t) y + pressureGradient (p t) y) =
        fun y => ν • laplacian (u t) y := funext hfield
  have hu1 := hreg.spaceC1
  have hu2 := hreg.spaceC2
  have hdt : ∀ i, DifferentiableAt ℝ (fun y => time_deriv u t y i) x :=
    fun i => differentiableAt_time_deriv_coord u t x i hreg.spacetimeC2
  have hconv : ∀ i, DifferentiableAt ℝ (fun y => convective (u t) (u t) y i) x :=
    fun i => differentiableAt_convective_coord (u t) (u t) x i hu1 hu2
  have hgrad : ∀ i, DifferentiableAt ℝ (fun y => pressureGradient (p t) y i) x :=
    fun i => differentiableAt_pressureGradient_coord (p t) x i hreg.pressureC2
  have hcurlL :=
    curl_add3 (fun y => time_deriv u t y) (convective (u t) (u t))
      (pressureGradient (p t)) x hdt hconv hgrad
  have hcurlR :
      curl (fun y => ν • laplacian (u t) y) x = ν • laplacian (curl (u t)) x := by
    rw [curl_smul, curl_laplacian (u t) x hreg.spaceC3]
  have hident :
      time_deriv (fun s => curl (u s)) t x +
          (convective (u t) (curl (u t)) x - convective (curl (u t)) (u t) x) =
        ν • laplacian (curl (u t)) x := by
    have hcurl_eq :
        curl (fun y =>
            time_deriv u t y + convective (u t) (u t) y + pressureGradient (p t) y) x =
          curl (fun y => ν • laplacian (u t) y) x := by
      rw [hfield']
    rw [hcurlL, curl_time_deriv u t x hreg.spacetimeC2,
      curl_convective_div_free (u t) x hu2 hdiv,
      curl_gradient (p t) x hreg.pressureC2, add_zero] at hcurl_eq
    rw [hcurlR] at hcurl_eq
    exact hcurl_eq
  calc
    time_deriv (fun s => vorticity (u s)) t x + convective (u t) (vorticity (u t)) x
        = time_deriv (fun s => curl (u s)) t x + convective (u t) (curl (u t)) x := rfl
    _ = time_deriv (fun s => curl (u s)) t x +
          ((convective (u t) (curl (u t)) x - convective (curl (u t)) (u t) x) +
            convective (curl (u t)) (u t) x) := by
          rw [sub_add_cancel]
    _ = (time_deriv (fun s => curl (u s)) t x +
          (convective (u t) (curl (u t)) x - convective (curl (u t)) (u t) x)) +
            convective (curl (u t)) (u t) x := by
          rw [add_assoc]
    _ = ν • laplacian (curl (u t)) x + convective (curl (u t)) (u t) x := by
          rw [hident]
    _ = convective (vorticity (u t)) (u t) x + ν • laplacian (vorticity (u t)) x := by
          rw [add_comm]
          rfl

/-- At a maximum on `(-∞, t]`, the derivative at `t` is `≥ 0`. -/
lemma deriv_nonneg_of_isLocalMaxOn_Iic {φ : ℝ → ℝ} {c t : ℝ} (h : IsLocalMaxOn φ (Iic t) t)
    (hd : HasDerivAt φ c t) : 0 ≤ c := by
  have hy : (-1 : ℝ) ∈ posTangentConeAt (Iic t) t := by
    apply mem_posTangentConeAt_of_segment_subset
    rw [segment_eq_uIcc]
    intro z hz
    exact hz.2.trans (max_le le_rfl (by linarith))
  have := h.hasFDerivWithinAt_nonpos hd.hasFDerivAt.hasFDerivWithinAt hy
  simpa using this

section solution

variable {ν T' : ℝ} {u₀ : VelocityField} {u : TimeDependentVelocity} {p : TimeDependentPressure}

lemma sol_contDiff (hsol : IsPeriodicSmoothSolutionOn ν u₀ (fun _ _ => 0) T' u p) {t : ℝ}
    (ht : t ∈ Icc (0 : ℝ) T') : ContDiff ℝ ∞ (u t) :=
  contDiff_slice hsol.2.2.2.1 ht

lemma vort_eq (hsol : IsPeriodicSmoothSolutionOn ν u₀ (fun _ _ => 0) T' u p) {t : ℝ}
    (ht : t ∈ Icc (0 : ℝ) T') : vorticity (u t) = fun x => curlOf (fderiv ℝ (u t) x) :=
  funext fun x => curl_eq_curlOf ((sol_contDiff hsol ht).differentiable (by simp)) x

lemma vort_contDiff (hsol : IsPeriodicSmoothSolutionOn ν u₀ (fun _ _ => 0) T' u p) {t : ℝ}
    (ht : t ∈ Icc (0 : ℝ) T') : ContDiff ℝ ∞ (vorticity (u t)) := by
  rw [vort_eq hsol ht]
  exact contDiff_curlOf.comp ((sol_contDiff hsol ht).fderiv_right (m := ∞) le_rfl)

lemma vort_periodic (hsol : IsPeriodicSmoothSolutionOn ν u₀ (fun _ _ => 0) T' u p) {t : ℝ}
    (ht : t ∈ Icc (0 : ℝ) T') : IsZ3Periodic (vorticity (u t)) := by
  intro x k
  rw [vort_eq hsol ht]
  show curlOf _ = curlOf _
  rw [isZ3Periodic_fderiv (hsol.2.1 t ht)]

lemma vort_max (hsol : IsPeriodicSmoothSolutionOn ν u₀ (fun _ _ => 0) T' u p) {t : ℝ}
    (ht : t ∈ Icc (0 : ℝ) T') : ∃ x₀, ∀ x, ‖vorticity (u t) x‖ ≤ ‖vorticity (u t) x₀‖ :=
  exists_max_norm (vort_contDiff hsol ht).continuous (vort_periodic hsol ht)

lemma strain_continuous (hsol : IsPeriodicSmoothSolutionOn ν u₀ (fun _ _ => 0) T' u p) {t : ℝ}
    (ht : t ∈ Icc (0 : ℝ) T') : Continuous (strainTensor (u t)) :=
  continuous_sym.comp ((sol_contDiff hsol ht).continuous_fderiv (by simp))

lemma strain_periodic (hsol : IsPeriodicSmoothSolutionOn ν u₀ (fun _ _ => 0) T' u p) {t : ℝ}
    (ht : t ∈ Icc (0 : ℝ) T') : IsZ3Periodic (strainTensor (u t)) := by
  intro x k
  simp only [strainTensor]
  rw [isZ3Periodic_fderiv (hsol.2.1 t ht)]

lemma strain_le (hsol : IsPeriodicSmoothSolutionOn ν u₀ (fun _ _ => 0) T' u p) {t : ℝ}
    (ht : t ∈ Icc (0 : ℝ) T') (x : T3) : ‖strainTensor (u t) x‖ ≤ strainLinf (u t) := by
  obtain ⟨x₁, hx₁⟩ := exists_max_norm (strain_continuous hsol ht) (strain_periodic hsol ht)
  exact le_ciSup (bddAbove_of_max (F := fun x => ‖strainTensor (u t) x‖) hx₁) x

/-- `t ↦ ‖S(t)‖_{L^∞}` is continuous on `[0, T']`. -/
lemma strainLinf_continuousOn (hsol : IsPeriodicSmoothSolutionOn ν u₀ (fun _ _ => 0) T' u p) :
    ContinuousOn (fun t => strainLinf (u t)) (Icc 0 T') := by
  have hT := hsol.1
  have hu := hsol.2.2.2.1
  have hD : ContinuousOn (fun q : ℝ × T3 => fderiv ℝ (u q.1) q.2) (S T') := by
    refine ((continuousOn_D hu hT).clm_comp
      (continuousOn_const (c := ContinuousLinearMap.inr ℝ ℝ T3))).congr fun q hq => ?_
    exact fderiv_slice hu hq.1 q.2
  exact supNorm_continuousOn (F := fun t => strainTensor (u t)) hT.le
    (continuous_sym.comp_continuousOn hD) fun t ht => strain_periodic hsol ht

lemma U_contDiffAt (hsol : IsPeriodicSmoothSolutionOn ν u₀ (fun _ _ => 0) T' u p) {t : ℝ}
    (ht : t ∈ Ioo (0 : ℝ) T') (x : T3) :
    ContDiffAt ℝ ∞ (fun q : ℝ × T3 => u q.1 q.2) (t, x) :=
  hsol.2.2.2.1.contDiffAt (prod_mem_nhds (Icc_mem_nhds ht.1 ht.2) univ_mem)

lemma reg_at (hsol : IsPeriodicSmoothSolutionOn ν u₀ (fun _ _ => 0) T' u p) {t : ℝ}
    (ht : t ∈ Ioo (0 : ℝ) T') (x : T3) : VorticityTransportRegularity u p t x where
  spaceC3 k := ((contDiff_piLp_apply (p := 2) (i := k)).comp
    (sol_contDiff hsol (Ioo_subset_Icc_self ht))).contDiffAt.of_le (by norm_cast)
  spacetimeC2 k := ((contDiff_piLp_apply (p := 2) (i := k)).contDiffAt.comp (t, x)
    (U_contDiffAt hsol ht x)).of_le (by norm_cast)
  pressureC2 := (contDiff_slice_p hsol.2.2.2.2.1 (Ioo_subset_Icc_self ht)).contDiffAt.of_le
    (by norm_cast)

lemma field_at (hsol : IsPeriodicSmoothSolutionOn ν u₀ (fun _ _ => 0) T' u p) {t : ℝ}
    (ht : t ∈ Ioo (0 : ℝ) T') (y : T3) :
    time_deriv u t y + convective (u t) (u t) y + pressureGradient (p t) y =
      ν • laplacian (u t) y := by
  have h := hsol.2.2.2.2.2.1 t (Ioo_subset_Icc_self ht) y
  have hd : derivWithin (fun s => u s y) (Icc (0 : ℝ) T') t = time_deriv u t y :=
    derivWithin_of_mem_nhds (Icc_mem_nhds ht.1 ht.2)
  rw [hd] at h
  rw [h]
  simp only [add_zero, sub_add_cancel]

lemma vort_hasDerivAt (hsol : IsPeriodicSmoothSolutionOn ν u₀ (fun _ _ => 0) T' u p) {t : ℝ}
    (ht : t ∈ Ioo (0 : ℝ) T') (x₀ : T3) :
    HasDerivAt (fun s => vorticity (u s) x₀) (time_deriv (fun s => vorticity (u s)) t x₀) t := by
  set U : ℝ × T3 → T3 := fun q => u q.1 q.2 with hU
  have heq : (fun s => curlOf ((fderiv ℝ U (s, x₀)).comp (ContinuousLinearMap.inr ℝ ℝ T3)))
      =ᶠ[𝓝 t] fun s => vorticity (u s) x₀ := by
    filter_upwards [Ioo_mem_nhds ht.1 ht.2] with s hs
    rw [vort_eq hsol (Ioo_subset_Icc_self hs)]
    have h1 : HasFDerivAt (fun y : T3 => (s, y)) (ContinuousLinearMap.inr ℝ ℝ T3) x₀ :=
      (hasFDerivAt_const s x₀).prodMk (hasFDerivAt_id x₀)
    have h2 := (((U_contDiffAt hsol hs x₀).differentiableAt (by simp)).hasFDerivAt).comp x₀ h1
    exact congrArg curlOf h2.fderiv.symm
  have hdiff : DifferentiableAt ℝ
      (fun s => curlOf ((fderiv ℝ U (s, x₀)).comp (ContinuousLinearMap.inr ℝ ℝ T3))) t := by
    have hF : DifferentiableAt ℝ (fderiv ℝ U) (t, x₀) :=
      ((U_contDiffAt hsol ht x₀).fderiv_right (m := 1) (by norm_cast)).differentiableAt
        (by norm_num)
    have hγ : DifferentiableAt ℝ (fun s : ℝ => (s, x₀)) t :=
      differentiableAt_id.prodMk (differentiableAt_const _)
    have hG : DifferentiableAt ℝ (fun s => fderiv ℝ U (s, x₀)) t := hF.comp t hγ
    exact ((contDiff_curlOf (n := 1)).differentiable (by norm_num) _).comp t
      (hG.clm_comp (differentiableAt_const _))
  exact (hdiff.congr_of_eventuallyEq heq.symm).hasDerivAt

/-- At an interior time and a spatial maximum of `|ω|`,
`d/dt |ω(t, x₀)|² ≤ 2 ‖S(t)‖_{L^∞} |ω(t, x₀)|²`. -/
theorem vort_sq_deriv_le (hν : 0 ≤ ν)
    (hsol : IsPeriodicSmoothSolutionOn ν u₀ (fun _ _ => 0) T' u p) {t : ℝ}
    (ht : t ∈ Ioo (0 : ℝ) T') {x₀ : T3}
    (hmax : ∀ x, ‖vorticity (u t) x‖ ≤ ‖vorticity (u t) x₀‖) :
    ∃ d, HasDerivAt (fun s => ‖vorticity (u s) x₀‖ ^ 2) d t ∧
      d ≤ 2 * strainLinf (u t) * ‖vorticity (u t) x₀‖ ^ 2 := by
  have htI := Ioo_subset_Icc_self ht
  refine ⟨_, (vort_hasDerivAt hsol ht x₀).norm_sq, ?_⟩
  have htr := vorticity_transport_local u p ν t x₀ (field_at hsol ht)
    (hsol.2.2.2.2.2.2.1 t htI x₀) (reg_at hsol ht x₀)
  have hw' := eq_sub_of_add_eq htr
  rw [hw', inner_sub_right, inner_add_right, inner_smul_right]
  have hw := vort_contDiff hsol htI
  have h1 : ⟪vorticity (u t) x₀, convective (u t) (vorticity (u t)) x₀⟫ = 0 :=
    inner_fderiv_eq_zero_of_max (hw.differentiable (by simp)) hmax _
  have h2 : ⟪vorticity (u t) x₀, laplacian (vorticity (u t)) x₀⟫ ≤ 0 :=
    inner_laplacian_nonpos (hw.of_le (by norm_cast)) hmax
  have h3 : ⟪vorticity (u t) x₀, convective (vorticity (u t)) (u t) x₀⟫ ≤
      strainLinf (u t) * ‖vorticity (u t) x₀‖ ^ 2 :=
    (inner_apply_le_sym (fderiv ℝ (u t) x₀) (vorticity (u t) x₀)).trans
      (mul_le_mul_of_nonneg_right (strain_le hsol htI x₀) (sq_nonneg _))
  rw [h1]
  nlinarith [mul_nonpos_of_nonneg_of_nonpos hν h2]

end solution

section barrier

variable {ν T' : ℝ} {u₀ : VelocityField} {u : TimeDependentVelocity} {p : TimeDependentPressure}

/-- **Proved.** The log-maximum inequality on a solution horizon: for `0 ≤ T < T'`,
`M(T) ≤ M(0) exp ∫₀ᵀ ‖S(t)‖_{L^∞} dt`. First-touching (barrier) argument with
`g_ε(t) = (M(0)² + ε) exp(2∫₀ᵗ‖S‖ + εt)`, the vorticity equation at a spatial maximum of `|ω|`,
`∇|ω|² = 0` and `⟨ω, Δω⟩ ≤ 0` there, and `⟨ω, (∇u)ω⟩ = ⟨ω, Sω⟩ ≤ ‖S‖ |ω|²`. -/
theorem logMax_on (hν : 0 < ν) (hsol : IsPeriodicSmoothSolutionOn ν u₀ (fun _ _ => 0) T' u p)
    {T : ℝ} (hT0 : 0 ≤ T) (hTT : T < T') :
    vorticity_sup_norm (vorticity (u T)) ≤
      vorticity_sup_norm (vorticity (u 0)) * Real.exp (∫ t in (0 : ℝ)..T, strainLinf (u t)) := by
  set M : ℝ → ℝ := fun t => vorticity_sup_norm (vorticity (u t)) with hMdef
  set σ : ℝ → ℝ := fun t => strainLinf (u t) with hσdef
  set A : ℝ → ℝ := fun t => ∫ s in (0 : ℝ)..t, σ s with hAdef
  have hT'0 : 0 ≤ T' := hsol.1.le
  have hMc : ContinuousOn M (Icc 0 T') := (periodicSupNormContinuity ν hν u₀ u p T' hsol).2
  have hσc : ContinuousOn σ (Icc 0 T') := strainLinf_continuousOn hsol
  have hAc : ContinuousOn A (Icc 0 T') := by
    have := intervalIntegral.continuousOn_primitive_interval (μ := volume) (a := 0) (b := T')
      (f := σ) (by rw [uIcc_of_le hT'0]; exact hσc.integrableOn_Icc)
    rwa [uIcc_of_le hT'0] at this
  have hAd : ∀ t ∈ Ioo (0 : ℝ) T', HasDerivAt A (σ t) t := fun t ht =>
    intervalIntegral.integral_hasDerivAt_right
      ((hσc.mono (Icc_subset_Icc le_rfl ht.2.le)).intervalIntegrable_of_Icc ht.1.le)
      ((hσc.mono Ioo_subset_Icc_self).stronglyMeasurableAtFilter isOpen_Ioo t ht)
      (hσc.continuousAt (Icc_mem_nhds ht.1 ht.2))
  have hM0 : 0 ≤ M 0 := vorticity_sup_norm_nonneg _
  have hle_M : ∀ s ∈ Icc (0 : ℝ) T', ∀ x, ‖vorticity (u s) x‖ ≤ M s := fun s hs x => by
    obtain ⟨x₁, hx₁⟩ := vort_max hsol hs
    exact le_ciSup (bddAbove_of_max (F := fun x => ‖vorticity (u s) x‖) hx₁) x
  have hbar : ∀ ε > 0, M T ^ 2 < (M 0 ^ 2 + ε) * Real.exp (2 * A T + ε * T) := by
    intro ε hε
    set g : ℝ → ℝ := fun s => (M 0 ^ 2 + ε) * Real.exp (2 * A s + ε * s) with hgdef
    have hgpos : ∀ s, 0 < g s := fun s => mul_pos (by positivity) (Real.exp_pos _)
    by_contra hcon
    have hTK : 0 ≤ M T ^ 2 - g T := by simp only [g]; linarith [not_lt.mp hcon]
    set K : Set ℝ := Icc 0 T ∩ (fun s => M s ^ 2 - g s) ⁻¹' Ici 0 with hK
    have hsub : Icc (0 : ℝ) T ⊆ Icc 0 T' := Icc_subset_Icc le_rfl hTT.le
    have hcont : ContinuousOn (fun s => M s ^ 2 - g s) (Icc 0 T) :=
      ((hMc.mono hsub).pow 2).sub (continuousOn_const.mul
        (((continuousOn_const.mul (hAc.mono hsub)).add
          (continuousOn_const.mul continuousOn_id)).rexp))
    have hKc : IsClosed K := hcont.preimage_isClosed_of_isClosed isClosed_Icc isClosed_Ici
    have hKne : K.Nonempty := ⟨T, ⟨⟨hT0, le_rfl⟩, hTK⟩⟩
    have hKbdd : BddBelow K := ⟨0, fun s hs => hs.1.1⟩
    set t₀ := sInf K with ht₀def
    have ht₀K : t₀ ∈ K := hKc.csInf_mem hKne hKbdd
    have ht₀h : 0 ≤ M t₀ ^ 2 - g t₀ := ht₀K.2
    have hbefore : ∀ s ∈ Icc (0 : ℝ) T, s < t₀ → M s ^ 2 - g s < 0 := fun s hs hst => by
      by_contra hc
      exact absurd (csInf_le hKbdd ⟨hs, not_lt.mp hc⟩) (not_le.mpr hst)
    have hA0 : A 0 = 0 := intervalIntegral.integral_same
    have hh0 : M 0 ^ 2 - g 0 < 0 := by
      simp only [g, hA0, mul_zero, add_zero, Real.exp_zero, mul_one]; linarith
    have ht₀pos : 0 < t₀ := by
      rcases ht₀K.1.1.lt_or_eq with h | h
      · exact h
      · exfalso
        have h2 := ht₀h
        rw [← h] at h2
        linarith
    have ht₀I : t₀ ∈ Ioo (0 : ℝ) T' := ⟨ht₀pos, ht₀K.1.2.trans_lt hTT⟩
    have ht₀Icc : t₀ ∈ Icc (0 : ℝ) T' := Ioo_subset_Icc_self ht₀I
    obtain ⟨x₀, hx₀⟩ := vort_max hsol ht₀Icc
    have hMt₀ : M t₀ = ‖vorticity (u t₀) x₀‖ :=
      iSup_eq_of_max (F := fun x => ‖vorticity (u t₀) x‖) hx₀
    obtain ⟨d, hd, hdle⟩ := vort_sq_deriv_le hν.le hsol ht₀I hx₀
    have hg : HasDerivAt g (g t₀ * (2 * σ t₀ + ε)) t₀ := by
      have h := (((hAd t₀ ht₀I).const_mul 2).add ((hasDerivAt_id t₀).const_mul ε)).exp.const_mul
        (M 0 ^ 2 + ε)
      convert h using 1
      simp only [g, id, Pi.add_apply]
      ring
    set φ : ℝ → ℝ := fun s => ‖vorticity (u s) x₀‖ ^ 2 - g s with hφdef
    have hφd : HasDerivAt φ (d - g t₀ * (2 * σ t₀ + ε)) t₀ := hd.sub hg
    have hφbefore : ∀ s ∈ Ico (0 : ℝ) t₀, φ s < 0 := fun s hs => by
      have hsT : s ∈ Icc (0 : ℝ) T := ⟨hs.1, hs.2.le.trans ht₀K.1.2⟩
      have hsT' : s ∈ Icc (0 : ℝ) T' := ⟨hs.1, (hs.2.trans ht₀I.2).le⟩
      have h1 := pow_le_pow_left₀ (norm_nonneg _) (hle_M s hsT' x₀) 2
      have h2 := hbefore s hsT hs.2
      simp only [φ]
      linarith
    have hφt₀ : φ t₀ = M t₀ ^ 2 - g t₀ := by simp only [φ, hMt₀]
    have hφt₀le : φ t₀ ≤ 0 := by
      refine le_of_tendsto (hφd.continuousAt.tendsto.mono_left (nhdsWithin_le_nhds (s := Iio t₀))) ?_
      filter_upwards [Ioo_mem_nhdsLT ht₀pos] with s hs
      exact (hφbefore s ⟨hs.1.le, hs.2⟩).le
    have hφ0 : φ t₀ = 0 := le_antisymm hφt₀le (by rw [hφt₀]; exact ht₀h)
    have hloc : IsLocalMaxOn φ (Iic t₀) t₀ := by
      have h0 : ∀ᶠ s in 𝓝[Iic t₀] t₀, s ∈ Ioi (0 : ℝ) :=
        mem_nhdsWithin_of_mem_nhds (Ioi_mem_nhds ht₀pos)
      filter_upwards [h0, self_mem_nhdsWithin] with s hs0 hst
      rcases (show s ≤ t₀ from hst).lt_or_eq with h | h
      · rw [hφ0]; exact (hφbefore s ⟨le_of_lt hs0, h⟩).le
      · rw [h]
    have hnn := deriv_nonneg_of_isLocalMaxOn_Iic hloc hφd
    have hsq : ‖vorticity (u t₀) x₀‖ ^ 2 = g t₀ := by
      have h1 : φ t₀ = ‖vorticity (u t₀) x₀‖ ^ 2 - g t₀ := rfl
      linarith
    rw [hsq] at hdle
    have h3 : ε * g t₀ ≤ 0 := by nlinarith
    exact absurd h3 (not_le.mpr (mul_pos hε (hgpos t₀)))
  have hlim : M T ^ 2 ≤ M 0 ^ 2 * Real.exp (2 * A T) := by
    have hFc : Continuous fun ε : ℝ => (M 0 ^ 2 + ε) * Real.exp (2 * A T + ε * T) := by
      fun_prop
    have ht := (hFc.tendsto 0).mono_left (nhdsWithin_le_nhds (s := Ioi (0 : ℝ)))
    simp only [add_zero, zero_mul] at ht
    exact ge_of_tendsto ht (eventually_nhdsWithin_of_forall fun ε hε => (hbar ε hε).le)
  have hR : 0 ≤ M 0 * Real.exp (A T) := mul_nonneg hM0 (Real.exp_nonneg _)
  have hsq : (M 0 * Real.exp (A T)) ^ 2 = M 0 ^ 2 * Real.exp (2 * A T) := by
    rw [mul_pow, ← Real.exp_nat_mul]
    norm_num
  exact (pow_le_pow_iff_left₀ (vorticity_sup_norm_nonneg _) hR two_ne_zero).mp
    (by rw [hsq]; exact hlim)

/-- **Proved.** The log-maximum inequality holds along every maximal solution: the former named
hypothesis `LogMaximumInequalityAlong` is a theorem. -/
theorem logMaximumInequalityAlong_of_maximal (hν : 0 < ν)
    (hmax : IsPeriodicMaximalSolution ν u₀ u p) : LogMaximumInequalityAlong ν u₀ u := by
  intro T hT0 hTlt
  obtain ⟨T', hTT', hT'lt⟩ := EReal.lt_iff_exists_real_btwn.mp hTlt
  have hTT'r : T < T' := by exact_mod_cast hTT'
  exact logMax_on hν (hmax T' (hT0.trans_lt hTT'r) hT'lt) hT0 hTT'r

end barrier

end LogMax

/-- **Official conditional theorem (Nov 23 strength), strain form, for the real maximal
solution.** Let `ν > 0`, `s > 5/2`, `u₀` smooth, divergence-free and `ℤ³`-periodic, and `(u, p)`
the maximal smooth periodic solution of the unmodified, unforced Navier–Stokes equations from `u₀`.
If Form B holds along `u` (named **open** hypothesis `FormBAlong`) with a constant
`C*(‖u₀‖_{H^s}, ν, T)` bounded on bounded time intervals (`ConstantLocallyBounded`), then `T* = ∞`
and `(u, p)` is a `C^∞` periodic solution on `[0, ∞) × ℝ³`. The log-maximum inequality
(`LogMax.logMaximumInequalityAlong_of_maximal`), Beale–Kato–Majda, local existence and the `C^∞`
step are all proved. Form B is open, so this does not solve Clay (B). -/
theorem global_of_formB_strain_real {ν s : ℝ} (hν : 0 < ν) (hs : 5 / 2 < s)
    {u₀ : VelocityField} (hu₀ : IsPeriodicSmoothInitialData u₀)
    {u : TimeDependentVelocity} {p : TimeDependentPressure}
    (hmax : IsPeriodicMaximalSolution ν u₀ u p) {Cstar : ℝ → ℝ → ℝ → ℝ}
    (hB : FormBAlong ν s u₀ u Cstar) (hC : ConstantLocallyBounded Cstar (hsNorm s u₀) ν) :
    periodicTstar ν u₀ = ⊤ ∧ IsPeriodicSmoothSolution ν u₀ (fun _ _ => 0) u p :=
  global_of_formB_strain_kato hν hs hu₀ hmax (LogMax.logMaximumInequalityAlong_of_maximal hν hmax)
    hB hC

end NSFormB
