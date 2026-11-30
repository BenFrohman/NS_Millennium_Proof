# historical/restored-2026-11-25

These two Lean files came onto `main` with commit `15c2de6` / merge `067270c`
("Restore October source files", 2026-11-25 4:24 PM CT). Neither file was on `main`
before that merge, and both had been taken off `main` earlier by merged pull requests.
Neither builds, so on 2026-11-30 the `.lean` files were taken out of `main`'s tree. They are kept
byte-identical, at their original paths, on the preserved branch
`archive/historical-lean-20261130` (commit `b498e1cd468f49c08969c466dc2565368c8edd6b`). Nothing was deleted.

| File (original path) | Taken off `main` by | Why it is here and not in the build |
|---|---|---|
| `NS_Millennium_Proof/Modules/GlobalRegularity.lean` | PR #32 (`eafdb89`, 2026-11-16) | Does not build on current `main`: it calls `global_regularity_of_constructions` and `TetheredLyapunov.global_regularity_of_restart`, which no longer exist, and two applications have type mismatches (lines 122, 149). Restoring those removed theorems would re-add statements that were withdrawn, so it cannot be fixed honestly in place. `Modules/GlobalRegularity.lean` is the current file. |
| `Modules/AnalyticEstimates.lean` | PR #34 (`b8d0c6a`, 2026-11-17) | Byte-identical to `historical/previous_implementations/complete_implementation_2026-05-28/Modules/AnalyticEstimates.lean`. It imports a module that does not exist (`NS_Millennium_Proof.Lean_Formalization_2026_05_28...`) and has 5 `sorry` (three `def ... := sorry` placeholders and two `theorem ... : True := by sorry`). There is no statement to prove. |

Moved on 2026-11-30 by Benjamin Stanley Frohman's GitHub Actions bot.
