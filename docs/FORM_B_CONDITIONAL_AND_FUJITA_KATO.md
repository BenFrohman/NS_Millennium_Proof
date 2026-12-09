# Form B conditional theorem and small-data Fujita–Kato (Lean status, 9 December 2026)

Author: Benjamin Stanley Frohman. Clay Millennium Problem Statement (B) stays **open**.

This note records the three-part plan agreed on 8 December 2026 and what the Lean library now
contains for each part. "Proved" means kernel-checked from `propext`, `Classical.choice` and
`Quot.sound` only, with no `sorry`. "Named hypothesis" means an explicit argument of the theorem.
It is not an axiom and not a `sorry`.

## 1. Geometric layer under assumed Navier–Stokes inputs

`FrohmanianTripleArchitecture.lean` lives in
[BenFrohman/frohmanian-tether-conditional-regularity](https://github.com/BenFrohman/frohmanian-tether-conditional-regularity)
(`FrohmanianTetherConditional/FrohmanianTripleArchitecture.lean`). `StrainEigenvalue` lives in
[BenFrohman/frohmanian-strain-eigenvalue](https://github.com/BenFrohman/frohmanian-strain-eigenvalue).
Both have green official kernel-certificate runs on `main`:

| Repository | Commit | Kernel certificate run |
|---|---|---|
| frohmanian-tether-conditional-regularity | `2dc618d` | 47122796730 (zero `sorry`; `#print axioms` standard only) |
| frohmanian-strain-eigenvalue | `efc21c9` | 47114535638 |

No new repository is needed.

## 2. Small-data Fujita–Kato (`NS_Millennium_Proof/Modules/Kato/SmallData.lean`)

| Statement | Status |
|---|---|
| `small_data_fixed_point`: in a Banach space, if `‖B u v‖ ≤ η‖u‖‖v‖` and `4η‖a‖ < 1`, then `x = a + B(x,x)` has exactly one solution in the ball of radius `2‖a‖` | **Proved** (Banach fixed point) |
| `HeatSemigroupEstimate`: `‖e^{tνΔ}u₀‖_X ≤ C₀‖u₀‖` | Named hypothesis |
| `DuhamelBilinearEstimate`: `‖B(u,v)‖_X ≤ η‖u‖_X‖v‖_X` for the Duhamel term | Named hypothesis |
| `fujita_kato_small_data`: under the two estimates and `4ηC₀‖u₀‖ < 1`, a unique small mild solution | **Proved from** the two named hypotheses |

The finite-dimensional Galerkin system (`Modules/Kato/Galerkin.lean`: smoothness, local existence,
uniqueness, divergence-free Leray symbol) was already proved. The heat-semigroup and bilinear
estimates on the Navier–Stokes solution space are not formalized.

## 3. Official conditional theorem (`NS_Millennium_Proof/Modules/FormBConditional.lean`)

| Statement | Status |
|---|---|
| Form B: `∫₀ᵀ ‖ω‖_{Ḃ⁰_{∞,∞}} dt ≤ C(‖u₀‖_{H^s}, ν, T)` for `T < T*` | **Named OPEN hypothesis** (`FormB`) |
| Kozono–Taniuchi criterion | Named hypothesis (`KozonoTaniuchiCriterion`) |
| Beale–Kato–Majda criterion | Named hypothesis (`BKMCriterion`) |
| `eq_top_of_blowupCriterion_of_bound`: a blow-up criterion plus a data-controlled bound gives `T* = ∞` | **Proved** |
| `global_of_formB`: Kozono–Taniuchi and Form B give `T* = ∞` | **Proved from** the named hypotheses |
| `global_of_formB_sup`: BKM and the `L^∞` Form B give `T* = ∞` | **Proved from** the named hypotheses |

Scope: `ClassicalSolutionInterface` is an abstract record (solutions, `T*`, data norm, viscosity,
vorticity-norm profiles). This module does not tie it to the Navier–Stokes equations or to Besov
spaces. The analytic content sits in the named hypotheses.

## Hypotheses that stay named elsewhere

`hIdent`, `hRiccati`, Kato local existence, BKM, `CorrectedMaxRate` and the hypotheses of
`frohmanian_tether_theorem` stay named hypotheses. The cubic sink is a hypothesized majorant. The
vorticity identity gives only the quadratic `M' ≤ C_CZ M²`; see `docs/LYAPUNOV_CUBIC_SINK_STATUS.md`.

## Source files known to be missing

These files are missing from every source searched. They are also listed in
`docs/official-conditional-theorem/PROVENANCE.md`:

- `I11_official_conditional_theorem.pdf`
- `Iteration11_Official_Conditional_Theorem.tex`
- `Frohman_H1_Trials_v02.pdf`
- `I11_kappa32_ledger.pdf`
- `Iteration11_Kappa32_Stretching_Remainders.tex`
- `Iteration11_Kappa32_Stretching_Remainders.pdf`
