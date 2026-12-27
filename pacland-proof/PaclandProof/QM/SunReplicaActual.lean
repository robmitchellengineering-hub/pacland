import PaclandProof.QM.SunReplicaGap
import PaclandProof.QM.SuNMassGapGroup
import PaclandProof.QM.FullLattice

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# The actual SU(N) trace bound and the replica ratio

This file composes the tower's `trace_norm_le_card_of_unitary` (the SU(N) trace bound) with the
abstract `replica_ratio_bound` to discharge the "actual coupled SU(N) law" input: the two-copy
per-plaquette Boltzmann ratio is bounded below by `e^(−4Nβ)` on the actual group.
-/

open scoped BigOperators RealInnerProductSpace
noncomputable section

namespace QM.SunReplica

/-- **The actual SU(N) trace bound.** For `U ∈ SU(N)`, `|Re Tr U| ≤ N`: the tower's
`trace_norm_le_card_of_unitary` (`‖Tr U‖ ≤ N` for unitary `U`) composed with
`Complex.abs_re_le_norm`. -/
theorem re_trace_bound_suN {N : ℕ} [NeZero N] (U : Matrix.specialUnitaryGroup (Fin N) ℂ) :
    |(Matrix.trace (U : Matrix (Fin N) (Fin N) ℂ)).re| ≤ (N : ℝ) := by
  have htr : ‖Matrix.trace (U : Matrix (Fin N) (Fin N) ℂ)‖ ≤ (N : ℝ) :=
    QM.trace_norm_le_card_of_unitary (U : Matrix (Fin N) (Fin N) ℂ)
      (Matrix.mem_specialUnitaryGroup_iff.mp U.property).1
  exact (Complex.abs_re_le_norm (Matrix.trace (U : Matrix (Fin N) (Fin N) ℂ))).trans htr

/-- **The actual two-copy per-plaquette ratio** `b/B ≥ e^(−4Nβ)` for `U, V, U', V' ∈ SU(N)` and
`β ≥ 0`: `re_trace_bound_suN` supplies the `|x| ≤ N` inputs to `replica_ratio_bound`. This is the
"actual coupled SU(N) law" step that grounds `p = 1 − e^(−4N|β|)` in the group. -/
theorem replica_ratio_suN {N : ℕ} [NeZero N] (β : ℝ) (hβ : 0 ≤ β)
    (U V U' V' : Matrix.specialUnitaryGroup (Fin N) ℂ) :
    Real.exp (-4 * (N : ℝ) * β) ≤
      (Real.exp (β * (Matrix.trace (U : Matrix (Fin N) (Fin N) ℂ)).re) *
        Real.exp (β * (Matrix.trace (V : Matrix (Fin N) (Fin N) ℂ)).re)) /
      (Real.exp (β * (Matrix.trace (U' : Matrix (Fin N) (Fin N) ℂ)).re) *
        Real.exp (β * (Matrix.trace (V' : Matrix (Fin N) (Fin N) ℂ)).re)) := by
  exact replica_ratio_bound (N := (N : ℝ)) β hβ
    (xU := (Matrix.trace (U : Matrix (Fin N) (Fin N) ℂ)).re)
    (xV := (Matrix.trace (V : Matrix (Fin N) (Fin N) ℂ)).re)
    (xU' := (Matrix.trace (U' : Matrix (Fin N) (Fin N) ℂ)).re)
    (xV' := (Matrix.trace (V' : Matrix (Fin N) (Fin N) ℂ)).re)
    (re_trace_bound_suN U) (re_trace_bound_suN V)
    (re_trace_bound_suN U') (re_trace_bound_suN V')

/-- **Each plaquette has at most 4 boundary links.** The boundary map `plaquetteBoundary p` has
domain `Fin 4`, so its image has cardinal ≤ 4 — the `P = 4` incidence degree in the branching
`(P−1)(L−1) = 15`. -/
theorem plaquette_boundary_card_le_four {L : ℕ} [NeZero L] (p : latticePlaquettes4 L) :
    (Finset.image (plaquetteBoundary p) Finset.univ).card ≤ 4 := by
  have h : (Finset.image (plaquetteBoundary p) Finset.univ).card ≤ Finset.univ.card :=
    Finset.card_image_le
  simpa [Fintype.card_fin] using h

/-- A link `l` is on a plaquette `p` if it is one of the four boundary links. -/
def linkOnPlaquette {L : ℕ} [NeZero L] (l : latticeLinks4 L) (p : latticePlaquettes4 L) : Prop :=
  ∃ i : Fin 4, plaquetteBoundary p i = l

/-- The set of planes (`Fin 6`) containing a given direction `d`. -/
def planesThrough (d : Fin 4) : Finset (Fin 6) :=
  Finset.univ.filter (fun plane => let (μ, ν) := planeDirections plane; μ = d ∨ ν = d)

/-- **Each direction lies in exactly 3 of the 6 planes** (the 3 coordinate planes through it) — the
`3` in the incidence count `2(d−1) = 2·3 = 6`. -/
theorem planesThrough_card (d : Fin 4) : (planesThrough d).card = 3 := by
  unfold planesThrough
  fin_cases d <;> native_decide

/-- **A link is only on plaquettes whose plane contains its direction.** If `(s,d)` is a boundary of
`(s', plane)`, then `planeDirections plane = (d, ·)` or `(·, d)` — every boundary position has the
link's direction as one of the plane's two directions. -/
theorem linkOnPlaquette_plane_mem {L : ℕ} [NeZero L] (l : latticeLinks4 L) (p : latticePlaquettes4 L)
    (h : linkOnPlaquette l p) : p.2 ∈ planesThrough l.2 := by
  rcases h with ⟨i, hi⟩
  unfold planesThrough
  simp only [Finset.mem_filter, Finset.mem_univ, true_and]
  have hdir : (boundaryLinks p.1 (planeDirections p.2).1 (planeDirections p.2).2 i).2 =
      (planeDirections p.2).1 ∨ (boundaryLinks p.1 (planeDirections p.2).1 (planeDirections p.2).2 i).2 =
      (planeDirections p.2).2 := by
    fin_cases i <;> simp [boundaryLinks]
  have hbl : boundaryLinks p.1 (planeDirections p.2).1 (planeDirections p.2).2 i = l := by
    simpa [plaquetteBoundary] using hi
  have hsecond : l.2 = (planeDirections p.2).1 ∨ l.2 = (planeDirections p.2).2 := by
    rw [hbl] at hdir
    exact hdir
  simpa [eq_comm] using hsecond

/-- `shiftSite` is injective in each direction (the `+1` in one coordinate of `(Fin L)⁴` is injective). -/
theorem shiftSite_injective {L : ℕ} [NeZero L] (d : Fin 4) :
    Function.Injective (fun s : latticeSite4 L => shiftSite s d) := by
  intro s t h
  fin_cases d <;> simp [shiftSite] at h <;> ext <;> simp_all [Fin.ext_iff]

/-- The planes whose **first** direction is `d` (the `(d, ν)` with `d < ν`). -/
def planesFirst (d : Fin 4) : Finset (Fin 6) :=
  Finset.univ.filter (fun plane => (planeDirections plane).1 = d)

/-- The planes whose **second** direction is `d` (the `(μ, d)` with `μ < d`). -/
def planesSecond (d : Fin 4) : Finset (Fin 6) :=
  Finset.univ.filter (fun plane => (planeDirections plane).2 = d)

/-- There are `3 − d` planes with first direction `d`. -/
theorem planesFirst_card (d : Fin 4) : (planesFirst d).card = 3 - d.1 := by
  unfold planesFirst; fin_cases d <;> native_decide

/-- There are `d` planes with second direction `d`. -/
theorem planesSecond_card (d : Fin 4) : (planesSecond d).card = d.1 := by
  unfold planesSecond; fin_cases d <;> native_decide

/-- The L=6 incidence degrees: `(3−d) + d + (3−d) + d = 6` — the boundary map hits a link at most once
per (position, plane), positions 0/2 hit `planesFirst d` (`3−d` planes) and positions 1/3 hit
`planesSecond d` (`d` planes), summing to 6. -/
theorem incidence_degree_sum (d : Fin 4) :
    (planesFirst d).card + (planesSecond d).card + (planesFirst d).card + (planesSecond d).card = 6 := by
  rw [planesFirst_card, planesSecond_card]
  omega

end QM.SunReplica

#print axioms QM.SunReplica.replica_ratio_suN
#print axioms QM.SunReplica.linkOnPlaquette_plane_mem
#print axioms QM.SunReplica.planesThrough_card
#print axioms QM.SunReplica.incidence_degree_sum
#print axioms QM.SunReplica.shiftSite_injective
