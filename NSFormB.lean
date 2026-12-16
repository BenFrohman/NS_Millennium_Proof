/-
Copyright (c) 2026 Benjamin Stanley Frohman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Benjamin Stanley Frohman
-/

import NSFormB.Basic
import NSFormB.LogMax
import NSFormB.Uniform
import NSFormB.Semantics
import NSFormB.Public
import NS_Millennium_Proof.TruthGate

/-!
# `NSFormB`: Form B in the strain norm for the real periodic Navier–Stokes solution

A separate library because it builds on `PeriodicNSContinuation` / `FeffermanClayNS`, whose
`NavierStokes3D` names clash with `NS_Millennium_Proof/Modules/NS_Equations.lean`, so the two cannot
be imported into one environment. It has its own Truth Gate lock file,
`truth-gate-formb.lock.json`, checked in-build below.
-/

#eval TruthGate.runTruthGate "truth-gate-formb.lock.json"
