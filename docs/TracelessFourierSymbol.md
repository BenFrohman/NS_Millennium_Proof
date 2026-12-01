# Traceless Fourier symbol `M = P − (2/3) I`

Author: Benjamin Stanley Frohman. These notes accompany the Lean module
`NS_Millennium_Proof.Modules.TracelessFourierSymbol`. They record exactly the
algebra that module proves, and nothing more. This is not a Clay or Millennium
claim, and it does not identify `M` with a coadjoint-orbit projection.

## Definitions

At a frequency `ξ ∈ ℝ³` with `ξ ≠ 0`, write `|ξ|² = ∑ᵢ ξᵢ²` and

\[
P_{ij}(\xi) = \delta_{ij} - \frac{\xi_i\xi_j}{|\xi|^2},
\qquad
M_{ij}(\xi) = \tfrac13\delta_{ij} - \frac{\xi_i\xi_j}{|\xi|^2}.
\]

`P` is the Fourier symbol of the Leray (Helmholtz) projector. `M` is a different
matrix: it is the traceless part of `P` in the sense of the identity below, not
a transverse projector.

## What the form `M = P − (2/3)I` buys

A direct expansion gives

\[
P - \tfrac23 I
  = I - \frac{\xi\xi^{\mathsf T}}{|\xi|^2} - \tfrac23 I
  = \tfrac13 I - \frac{\xi\xi^{\mathsf T}}{|\xi|^2}
  = M.
\]

That is the identity to use in the paper and in Lean (theorem
`tracelessSymbol_eq_leraySymbol_sub`). It is *not* the same as the scaled
matrix `\frac13\bigl(P - \tfrac23 I\bigr)`, which expands to
`\frac19 I - \frac13 \xi\xi^{\mathsf T}/|\xi|^2`.

Once `M` is written as an affine shift of the Leray symbol, the remaining
algebra is immediate and can be kernel-checked without any Navier–Stokes input:

- symmetry of `M` and of `P` (`tracelessSymbol_isSymm`, `leraySymbol_isSymm`);
- `trace M = 0` and `trace P = 2` (`trace_tracelessSymbol`, `trace_leraySymbol`);
- the action on the line of `ξ` and on the plane `ξ^⊥`:
  `Mξ = −(2/3)ξ` and `Mv = (1/3)v` whenever `v ⊥ ξ`
  (`tracelessSymbol_mulVec_self`, `tracelessSymbol_mulVec_orthogonal`);
- idempotence of `P`: `P² = P` (`leraySymbol_idempotent`);
- failure of every scalar multiple of `M` to be a projector:
  `M² ≠ c•M` for every `c ∈ ℝ` (`tracelessSymbol_sq_ne_smul`).

The last two items together show that `M` and `P` must not be conflated. A
projector has trace equal to its rank, so a traceless projector on a
3-dimensional space is zero; `M` is traceless and nonzero. `M` is also not
transverse: `Mξ = −(2/3)ξ ≠ 0`.

The eigenvalues of `M` are `−2/3` once (along `ξ`) and `1/3` twice (on `ξ^⊥`).
Those values are used in the proof that `M²` is not a scalar multiple of `M`,
because they would force the inconsistent requirements `c = −2/3` and
`c = 1/3`.

## What is not claimed

No theorem in the module states that `M` is the linearised symbol of a
coadjoint-orbit projection, a transverse-traceless projector, or a term in the
tethered Lyapunov functional. Those are separate statements, and they are not
proved here. The formalization shows that this particular 3×3 symbol is present
as ordinary linear algebra, and that it is distinct from the Leray symbol.
