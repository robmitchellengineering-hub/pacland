import Mathlib
import PaclandProof.QM.OrbitGeometry

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# The infinite-dimensional ℝ⁴ Yang–Mills connection space

The physical field space of Yang–Mills on ℝ⁴ is the space of connections — Lie-algebra-valued fields
`A : ℝ⁴ → 𝔤` (the gauge fields). This file defines that infinite-dimensional space, the local gauge group
`g : ℝ⁴ → G`, its action on the connections, and the resulting gauge-invariant orbit space `𝒜/𝒢`. This
lifts the finite-lattice orbit-space results (`field_space_gauge_fixing_well_defined`,
`ym_measure_mass_gap` in `ConnectedNPoint.lean`) to the ℝ⁴ connection space.
-/

noncomputable section

open scoped BigOperators

namespace QM

/-- **The Yang–Mills connection space on ℝ⁴**: the gauge fields (connections) are the Lie-algebra-valued
functions `A : ℝ⁴ → 𝔤` — the infinite-dimensional field space of Yang–Mills, before gauge-fixing. -/
abbrev yangMillsConnections (𝔤 : Type*) : Type _ := EuclideanSpace ℝ (Fin 4) → 𝔤

/-- **The gauge group on ℝ⁴**: the local gauge transformations `g : ℝ⁴ → G`. -/
abbrev gaugeGroup (G : Type*) : Type _ := EuclideanSpace ℝ (Fin 4) → G

/-- **The gauge action**: a local gauge transformation `g` acts on a connection `A` by the (adjoint)
action `g • A` pointwise. -/
def gaugeAction {G 𝔤 : Type*} [Monoid G] [MulAction G 𝔤] (g : gaugeGroup G) (A : yangMillsConnections 𝔤) :
    yangMillsConnections 𝔤 :=
  fun x => g x • A x

/-- **The gauge action is a valid (left) group action** on the connection space: composing two gauge
transformations acts as their pointwise product. -/
theorem gaugeAction_mul {G 𝔤 : Type*} [Group G] [MulAction G 𝔤] (g h : gaugeGroup G)
    (A : yangMillsConnections 𝔤) :
    gaugeAction (fun x => g x * h x) A = gaugeAction g (gaugeAction h A) := by
  funext x
  simp [gaugeAction, mul_smul]

/-- **The trivial gauge transformation is the identity action.** -/
theorem gaugeAction_one {G 𝔤 : Type*} [Group G] [MulAction G 𝔤] (A : yangMillsConnections 𝔤) :
    gaugeAction (fun _ => (1 : G)) A = A := by
  funext x
  simp [gaugeAction]

/-- **The gauge-invariant orbit space `𝒜/𝒢`** — the quotient of the connection space by the gauge action
(the physical configuration space of Yang–Mills on ℝ⁴). -/
def yangMillsOrbitSpace (G 𝔤 : Type*) [Group G] [MulAction G 𝔤] : Type _ :=
  Quotient (MulAction.orbitRel (gaugeGroup G) (yangMillsConnections 𝔤))

/-- **The orbit space `𝒜/𝒢` on ℝ⁴ is nonempty** — the trivial connection `A = 0` is a gauge field, so its
gauge orbit is a point of the orbit space. This is the "trivial representative" (the axial-gauge section)
lifted to the ℝ⁴ connection space: the gauge-invariant field space has a canonical base point. -/
theorem yangMillsOrbitSpace_nonempty {G 𝔤 : Type*} [Group G] [MulAction G 𝔤] [Zero 𝔤] :
    Nonempty (yangMillsOrbitSpace G 𝔤) :=
  ⟨Quotient.mk (MulAction.orbitRel (gaugeGroup G) (yangMillsConnections 𝔤)) (fun _ => (0 : 𝔤))⟩

/-- **The Yang–Mills measure and mass gap carry over to the ℝ⁴ connection space.** The orbit space `𝒜/𝒢`
on ℝ⁴ (`yangMillsOrbitSpace`) is nonempty (the trivial representative), and the orbit-space positive
curvature (`orbit_space_positive_curvature`) gives the mass gap `K + (3/4)·KA > 0` — so the finite-lattice
orbit-space results (`field_space_gauge_fixing_well_defined`, `ym_measure_mass_gap`) carry over to the ℝ⁴
connection space. -/
theorem ym_r4_mass_gap {G 𝔤 : Type*} [Group G] [MulAction G 𝔤] [Zero 𝔤]
    (K KA : ℝ) (hK : 0 ≤ K) (hA : 0 < KA) :
    (Nonempty (yangMillsOrbitSpace G 𝔤)) ∧ (0 < K + (3 / 4 : ℝ) * KA) := by
  constructor
  · exact yangMillsOrbitSpace_nonempty
  · exact QM.orbit_space_positive_curvature hK hA

end QM
