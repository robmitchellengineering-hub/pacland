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

open scoped BigOperators RealInnerProductSpace Classical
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

/- The per-position boundary-hit bounds: position 0/3 hit the same-site plaquettes
(`planesFirst`/`planesSecond`), positions 1/2 hit the shifted-site plaquettes — each bounded by the
corresponding plane count via the injectivity of `shiftSite`. -/
theorem boundary_hit_0_le {L : ℕ} [NeZero L] (l : latticeLinks4 L) :
    ((Finset.univ : Finset (latticePlaquettes4 L)).filter
      (fun plaq => plaquetteBoundary plaq 0 = l)).card ≤ (planesFirst l.2).card := by
  classical
  refine Finset.card_le_card_of_injOn (fun plaq => plaq.2) ?_ ?_
  · intro plaq hpin
    have hb : plaquetteBoundary plaq 0 = l := (Finset.mem_filter.mp hpin).2
    have hpair : (plaq.1, (planeDirections plaq.2).1) = (l.1, l.2) := by
      simpa [plaquetteBoundary, boundaryLinks] using hb
    simpa [planesFirst] using (Prod.ext_iff.mp hpair).2
  · intro plaq hpin plaq' hqin h
    have hb : plaquetteBoundary plaq 0 = l := (Finset.mem_filter.mp hpin).2
    have hb' : plaquetteBoundary plaq' 0 = l := (Finset.mem_filter.mp hqin).2
    have hp' : (plaq.1, (planeDirections plaq.2).1) = (l.1, l.2) := by
      simpa [plaquetteBoundary, boundaryLinks] using hb
    have hq' : (plaq'.1, (planeDirections plaq'.2).1) = (l.1, l.2) := by
      simpa [plaquetteBoundary, boundaryLinks] using hb'
    apply Prod.ext
    · rw [congrArg Prod.fst hp', congrArg Prod.fst hq']
    · exact h

theorem boundary_hit_3_le {L : ℕ} [NeZero L] (l : latticeLinks4 L) :
    ((Finset.univ : Finset (latticePlaquettes4 L)).filter
      (fun plaq => plaquetteBoundary plaq 3 = l)).card ≤ (planesSecond l.2).card := by
  classical
  refine Finset.card_le_card_of_injOn (fun plaq => plaq.2) ?_ ?_
  · intro plaq hpin
    have hb : plaquetteBoundary plaq 3 = l := (Finset.mem_filter.mp hpin).2
    have hpair : (plaq.1, (planeDirections plaq.2).2) = (l.1, l.2) := by
      simpa [plaquetteBoundary, boundaryLinks] using hb
    simpa [planesSecond] using (Prod.ext_iff.mp hpair).2
  · intro plaq hpin plaq' hqin h
    have hb : plaquetteBoundary plaq 3 = l := (Finset.mem_filter.mp hpin).2
    have hb' : plaquetteBoundary plaq' 3 = l := (Finset.mem_filter.mp hqin).2
    have hp' : (plaq.1, (planeDirections plaq.2).2) = (l.1, l.2) := by
      simpa [plaquetteBoundary, boundaryLinks] using hb
    have hq' : (plaq'.1, (planeDirections plaq'.2).2) = (l.1, l.2) := by
      simpa [plaquetteBoundary, boundaryLinks] using hb'
    apply Prod.ext
    · rw [congrArg Prod.fst hp', congrArg Prod.fst hq']
    · exact h

theorem boundary_hit_1_le {L : ℕ} [NeZero L] (l : latticeLinks4 L) :
    ((Finset.univ : Finset (latticePlaquettes4 L)).filter
      (fun plaq => plaquetteBoundary plaq 1 = l)).card ≤ (planesSecond l.2).card := by
  classical
  refine Finset.card_le_card_of_injOn (fun plaq => plaq.2) ?_ ?_
  · intro plaq hpin
    have hb : plaquetteBoundary plaq 1 = l := (Finset.mem_filter.mp hpin).2
    have hpair : (shiftSite plaq.1 (planeDirections plaq.2).1, (planeDirections plaq.2).2) = (l.1, l.2) := by
      simpa [plaquetteBoundary, boundaryLinks] using hb
    simpa [planesSecond] using (Prod.ext_iff.mp hpair).2
  · intro plaq hpin plaq' hqin h
    have hb : plaquetteBoundary plaq 1 = l := (Finset.mem_filter.mp hpin).2
    have hb' : plaquetteBoundary plaq' 1 = l := (Finset.mem_filter.mp hqin).2
    have hp' : (shiftSite plaq.1 (planeDirections plaq.2).1, (planeDirections plaq.2).2) = (l.1, l.2) := by
      simpa [plaquetteBoundary, boundaryLinks] using hb
    have hq' : (shiftSite plaq'.1 (planeDirections plaq'.2).1, (planeDirections plaq'.2).2) = (l.1, l.2) := by
      simpa [plaquetteBoundary, boundaryLinks] using hb'
    have hsite1 : shiftSite plaq.1 (planeDirections plaq.2).1 = l.1 := by
      simpa using (Prod.ext_iff.mp hp').1
    have hsite2 : shiftSite plaq'.1 (planeDirections plaq'.2).1 = l.1 := by
      simpa using (Prod.ext_iff.mp hq').1
    have hsite : shiftSite plaq.1 (planeDirections plaq.2).1 = shiftSite plaq'.1 (planeDirections plaq'.2).1 := by
      rw [hsite1, hsite2]
    have hdir : (planeDirections plaq.2).1 = (planeDirections plaq'.2).1 := by simp [h]
    have hp1eq : plaq.1 = plaq'.1 := by
      apply shiftSite_injective (planeDirections plaq.2).1
      simpa [← hdir] using hsite
    apply Prod.ext
    · exact hp1eq
    · exact h

theorem boundary_hit_2_le {L : ℕ} [NeZero L] (l : latticeLinks4 L) :
    ((Finset.univ : Finset (latticePlaquettes4 L)).filter
      (fun plaq => plaquetteBoundary plaq 2 = l)).card ≤ (planesFirst l.2).card := by
  classical
  refine Finset.card_le_card_of_injOn (fun plaq => plaq.2) ?_ ?_
  · intro plaq hpin
    have hb : plaquetteBoundary plaq 2 = l := (Finset.mem_filter.mp hpin).2
    have hpair : (shiftSite plaq.1 (planeDirections plaq.2).2, (planeDirections plaq.2).1) = (l.1, l.2) := by
      simpa [plaquetteBoundary, boundaryLinks] using hb
    simpa [planesFirst] using (Prod.ext_iff.mp hpair).2
  · intro plaq hpin plaq' hqin h
    have hb : plaquetteBoundary plaq 2 = l := (Finset.mem_filter.mp hpin).2
    have hb' : plaquetteBoundary plaq' 2 = l := (Finset.mem_filter.mp hqin).2
    have hp' : (shiftSite plaq.1 (planeDirections plaq.2).2, (planeDirections plaq.2).1) = (l.1, l.2) := by
      simpa [plaquetteBoundary, boundaryLinks] using hb
    have hq' : (shiftSite plaq'.1 (planeDirections plaq'.2).2, (planeDirections plaq'.2).1) = (l.1, l.2) := by
      simpa [plaquetteBoundary, boundaryLinks] using hb'
    have hsite1 : shiftSite plaq.1 (planeDirections plaq.2).2 = l.1 := by
      simpa using (Prod.ext_iff.mp hp').1
    have hsite2 : shiftSite plaq'.1 (planeDirections plaq'.2).2 = l.1 := by
      simpa using (Prod.ext_iff.mp hq').1
    have hsite : shiftSite plaq.1 (planeDirections plaq.2).2 = shiftSite plaq'.1 (planeDirections plaq'.2).2 := by
      rw [hsite1, hsite2]
    have hdir : (planeDirections plaq.2).2 = (planeDirections plaq'.2).2 := by simp [h]
    have hp1eq : plaq.1 = plaq'.1 := by
      apply shiftSite_injective (planeDirections plaq.2).2
      simpa [← hdir] using hsite
    apply Prod.ext
    · exact hp1eq
    · exact h

/-- **The sum of the four per-position boundary-hit counts is ≤ 6.** Expands the `Fin 4` sum via
`Fin.sum_univ_four` and combines the four `boundary_hit_*_le` bounds with `incidence_degree_sum`. -/
theorem per_position_sum_le_six {L : ℕ} [NeZero L] (l : latticeLinks4 L) :
    ∑ i : Fin 4, ((Finset.univ : Finset (latticePlaquettes4 L)).filter
      (fun plaq => plaquetteBoundary plaq i = l)).card ≤ 6 := by
  have h0 := boundary_hit_0_le l
  have h1 := boundary_hit_1_le l
  have h2 := boundary_hit_2_le l
  have h3 := boundary_hit_3_le l
  rw [Fin.sum_univ_four]
  have hsum : (planesFirst l.2).card + (planesSecond l.2).card + (planesFirst l.2).card + (planesSecond l.2).card = 6 := by
    rw [planesFirst_card, planesSecond_card]; omega
  nlinarith

/-- **The witness-pair count is ≤ 6.** The pairs `(plaq, i)` with `plaquetteBoundary plaq i = l` inject
into the sigma `Σ i, {plaq | boundary = l}`, whose card is the sum bounded by `per_position_sum_le_six`. -/
theorem link_pairs_le_six {L : ℕ} [NeZero L] (l : latticeLinks4 L) :
    ((Finset.univ : Finset (latticePlaquettes4 L × Fin 4)).filter
      (fun pi => plaquetteBoundary pi.1 pi.2 = l)).card ≤ 6 := by
  classical
  have hle : ((Finset.univ : Finset (latticePlaquettes4 L × Fin 4)).filter
      (fun pi => plaquetteBoundary pi.1 pi.2 = l)).card ≤
      ((Finset.univ : Finset (Fin 4)).sigma
        (fun i => (Finset.univ : Finset (latticePlaquettes4 L)).filter (fun plaq => plaquetteBoundary plaq i = l))).card := by
    refine Finset.card_le_card_of_injOn
      (fun pi => (⟨pi.2, pi.1⟩ : Sigma (fun _ : Fin 4 => latticePlaquettes4 L))) ?_ ?_
    · intro pi hpi
      have hpi' : plaquetteBoundary pi.1 pi.2 = l := (Finset.mem_filter.mp hpi).2
      exact Finset.mem_sigma.mpr ⟨Finset.mem_univ pi.2,
        (Finset.mem_filter.mpr ⟨Finset.mem_univ pi.1, hpi'⟩)⟩
    · intro a ha b hb h
      have h1 : a.2 = b.2 := congrArg Sigma.fst h
      have h2 : a.1 = b.1 := eq_of_heq (Sigma.ext_iff.mp h).2
      exact Prod.ext h2 h1
  calc
    ((Finset.univ : Finset (latticePlaquettes4 L × Fin 4)).filter
      (fun pi => plaquetteBoundary pi.1 pi.2 = l)).card
        ≤ ((Finset.univ : Finset (Fin 4)).sigma
          (fun i => (Finset.univ : Finset (latticePlaquettes4 L)).filter (fun plaq => plaquetteBoundary plaq i = l))).card := hle
    _ = ∑ i : Fin 4, ((Finset.univ : Finset (latticePlaquettes4 L)).filter
          (fun plaq => plaquetteBoundary plaq i = l)).card := by
          rw [Finset.card_sigma]
    _ ≤ 6 := per_position_sum_le_six l

/-- **The L=6 incidence degree: each link is a boundary of at most 6 plaquettes.** The distinct
plaquettes `p` with `linkOnPlaquette l p` are the image of the witness-pair set under the projection
`(p, i) ↦ p`, so their count is ≤ the pair count, which is ≤ 6 by `link_pairs_le_six`. -/
theorem link_on_plaquette_card_le_six {L : ℕ} [NeZero L] (l : latticeLinks4 L) :
    ((Finset.univ : Finset (latticePlaquettes4 L)).filter (linkOnPlaquette l)).card ≤ 6 := by
  classical
  have hdist : ((Finset.univ : Finset (latticePlaquettes4 L)).filter (linkOnPlaquette l)).card ≤
      ((Finset.univ : Finset (latticePlaquettes4 L × Fin 4)).filter
        (fun pi => plaquetteBoundary pi.1 pi.2 = l)).card := by
    have heq : (Finset.univ : Finset (latticePlaquettes4 L)).filter (linkOnPlaquette l) =
        ((Finset.univ : Finset (latticePlaquettes4 L × Fin 4)).filter
          (fun pi => plaquetteBoundary pi.1 pi.2 = l)).image (fun pi => pi.1) := by
      ext plaq
      simp [linkOnPlaquette]
    rw [heq]
    exact Finset.card_image_le
  exact le_trans hdist (link_pairs_le_six l)

open MeasureTheory

/-- **The product measure is invariant under the coordinate swap.** This is the measure-theoretic
core of the SUN-REPLICA-GAP two-copy cancellation: the swap `(u, v) ↦ (v, u)` preserves the coupled
measure `μ ⊗ μ`, so a swap-antisymmetric observable integrates to zero on the symmetric part. -/
theorem prod_measure_swap_self {X : Type*} [MeasurableSpace X] (μ : Measure X) [MeasureTheory.SFinite μ] :
    (μ.prod μ).map Prod.swap = μ.prod μ := by
  simpa using (MeasureTheory.Measure.prod_swap (μ := μ) (ν := μ))

/-- **The first-coordinate projection integral.** For a probability measure `μ`, integrating a
function of only the first coordinate against the product measure gives the same value: the second
factor contributes `μ Set.univ = 1`. Computed via `integral_prod_mul` with the constant `1`. -/
lemma integral_first_coord {X : Type*} [MeasurableSpace X] (μ : Measure X) [IsProbabilityMeasure μ]
    (g : X → ℝ) (hg : Integrable g μ) :
    ∫ p : X × X, g p.1 ∂(μ.prod μ) = ∫ x, g x ∂μ := by
  have h := MeasureTheory.integral_prod_mul (μ := μ) (ν := μ) g (fun _ : X => (1 : ℝ))
  have h1 : (∫ x : X, (1 : ℝ) ∂μ) = 1 := by
    rw [MeasureTheory.integral_const]
    have hμ : (μ Set.univ).toReal = 1 := by rw [MeasureTheory.measure_univ]; simp
    simp [hμ]
  calc
    ∫ p : X × X, g p.1 ∂(μ.prod μ)
        = ∫ p : X × X, g p.1 * (1 : ℝ) ∂(μ.prod μ) := by simp
    _ = (∫ x : X, g x ∂μ) * (∫ x : X, (1 : ℝ) ∂μ) := h
    _ = ∫ x : X, g x ∂μ := by rw [h1]; simp

/-- **The second-coordinate projection integral.** Dual of `integral_first_coord`. -/
lemma integral_second_coord {X : Type*} [MeasurableSpace X] (μ : Measure X) [IsProbabilityMeasure μ]
    (g : X → ℝ) (hg : Integrable g μ) :
    ∫ p : X × X, g p.2 ∂(μ.prod μ) = ∫ x, g x ∂μ := by
  have h := MeasureTheory.integral_prod_mul (μ := μ) (ν := μ) (fun _ : X => (1 : ℝ)) g
  have h1 : (∫ x : X, (1 : ℝ) ∂μ) = 1 := by
    rw [MeasureTheory.integral_const]
    have hμ : (μ Set.univ).toReal = 1 := by rw [MeasureTheory.measure_univ]; simp
    simp [hμ]
  calc
    ∫ p : X × X, g p.2 ∂(μ.prod μ)
        = ∫ p : X × X, (1 : ℝ) * g p.2 ∂(μ.prod μ) := by simp
    _ = (∫ x : X, (1 : ℝ) ∂μ) * (∫ x : X, g x ∂μ) := h
    _ = ∫ x : X, g x ∂μ := by rw [h1]; simp

/-- **The two-copy covariance identity (continuous form of `finite_covariance`).** For a probability
measure `μ`, the double integral of the swapped difference equals twice the covariance:
`∫∫ (F u − F v)(H u − H v) dμ dμ = 2·(∫FH dμ − ∫F dμ·∫H dμ)`. This is the measure-theoretic swap
cancellation that grounds the SUN-REPLICA-GAP covariance estimate (the strict input to
`strict_covariance_of_swap`). The four explicit integrability hypotheses are exactly what the
bounded-observable setting (`‖F‖∞, ‖H‖∞ < ∞`, where `L∞ ⊆ L¹` on a probability measure) provides. -/
theorem two_copy_covariance {X : Type*} [MeasurableSpace X] (μ : Measure X) [IsProbabilityMeasure μ]
    (F H : X → ℝ)
    (hF : Integrable F μ) (hH : Integrable H μ)
    (hFH : Integrable (fun x => F x * H x) μ)
    (h_diag1 : Integrable (fun p : X × X => F p.1 * H p.1) (μ.prod μ))
    (h_cross12 : Integrable (fun p : X × X => F p.1 * H p.2) (μ.prod μ))
    (h_cross21 : Integrable (fun p : X × X => F p.2 * H p.1) (μ.prod μ))
    (h_diag2 : Integrable (fun p : X × X => F p.2 * H p.2) (μ.prod μ)) :
    ∫ p : X × X, (F p.1 - F p.2) * (H p.1 - H p.2) ∂(μ.prod μ)
      = 2 * (∫ x, F x * H x ∂μ - (∫ x, F x ∂μ) * (∫ x, H x ∂μ)) := by
  calc
    ∫ p : X × X, (F p.1 - F p.2) * (H p.1 - H p.2) ∂(μ.prod μ)
        = ∫ p : X × X, (F p.1 * H p.1 - F p.1 * H p.2 - F p.2 * H p.1 + F p.2 * H p.2) ∂(μ.prod μ) := by
            apply MeasureTheory.integral_congr_ae
            filter_upwards with p
            ring
    _ = (∫ p : X × X, F p.1 * H p.1 ∂(μ.prod μ)) - (∫ p : X × X, F p.1 * H p.2 ∂(μ.prod μ))
        - (∫ p : X × X, F p.2 * H p.1 ∂(μ.prod μ)) + (∫ p : X × X, F p.2 * H p.2 ∂(μ.prod μ)) := by
            rw [integral_add, integral_sub, integral_sub]
            · exact h_diag1
            · exact h_cross12
            · exact h_diag1.sub h_cross12
            · exact h_cross21
            · exact (h_diag1.sub h_cross12).sub h_cross21
            · exact h_diag2
    _ = 2 * (∫ x, F x * H x ∂μ - (∫ x, F x ∂μ) * (∫ x, H x ∂μ)) := by
            have hd1 : ∫ p : X × X, F p.1 * H p.1 ∂(μ.prod μ) = ∫ x, F x * H x ∂μ := by
              simpa [Pi.mul_apply] using integral_first_coord (μ := μ) (g := F * H) hFH
            have hd2 : ∫ p : X × X, F p.2 * H p.2 ∂(μ.prod μ) = ∫ x, F x * H x ∂μ := by
              simpa [Pi.mul_apply] using integral_second_coord (μ := μ) (g := F * H) hFH
            have hc1 : ∫ p : X × X, F p.1 * H p.2 ∂(μ.prod μ) = (∫ x, F x ∂μ) * (∫ x, H x ∂μ) := by
              simpa using MeasureTheory.integral_prod_mul (μ := μ) (ν := μ) F H
            have hc2 : ∫ p : X × X, F p.2 * H p.1 ∂(μ.prod μ) = (∫ x, H x ∂μ) * (∫ x, F x ∂μ) := by
              simpa [mul_comm] using MeasureTheory.integral_prod_mul (μ := μ) (ν := μ) H F
            rw [hd1, hd2, hc1, hc2]
            ring

/-- **The abstract covariance bound (the SUN-REPLICA-GAP assembly).** Given the trivial bound
`|x| ≤ 2A` and the decay bound `|x| ≤ 2A·P` with `P ≤ C` (the swap cancellation with connection
probability `P` and the path count `P ≤ C`), the covariance is bounded by `2A·min(1, C)`. Instantiating
`A = ‖F‖∞‖H‖∞` and `C = 6|A|·p·q^(d−1)` gives the SUN-REPLICA-GAP covariance bound
`|Cov(F,H)| ≤ 2‖F‖∞‖H‖∞·min(1, 6|A|·p·q^(d−1))`. -/
theorem covariance_bound_of_swap_and_path (A C P : ℝ) (hA : 0 ≤ A) (hC : 0 ≤ C)
    (x : ℝ) (hswap : |x| ≤ 2 * A * P) (hpath : P ≤ C) (htrivial : |x| ≤ 2 * A) :
    |x| ≤ 2 * A * min 1 C := by
  have hdecay : |x| ≤ 2 * A * C := by
    nlinarith [hswap, hpath, hA]
  by_cases hC1 : C ≤ 1
  · rw [min_eq_right hC1]
    exact hdecay
  · have hC1' : 1 ≤ C := by linarith
    rw [min_eq_left hC1']
    simpa using htrivial

/-- **The pointwise bound on the swapped product.** For `|F| ≤ A_F` and `|H| ≤ A_H`, the swapped
product `(F u − F v)(H u − H v)` is bounded by `4·A_F·A_H` — the input to the swap cancellation's
marked-part bound. -/
theorem swapped_product_bound {X : Type*} (A_F A_H : ℝ) (hAF : 0 ≤ A_F) (hAH : 0 ≤ A_H)
    (F H : X → ℝ) (hF : ∀ x, |F x| ≤ A_F) (hH : ∀ x, |H x| ≤ A_H) (u v : X) :
    |(F u - F v) * (H u - H v)| ≤ 4 * A_F * A_H := by
  have hdiff1 : |F u - F v| ≤ 2 * A_F := by
    have htri : |F u - F v| ≤ |F u| + |F v| := by
      calc |F u - F v| = |F u + (-F v)| := by ring
        _ ≤ |F u| + |-F v| := abs_add_le (F u) (-F v)
        _ = |F u| + |F v| := by simp
    nlinarith [htri, hF u, hF v]
  have hdiff2 : |H u - H v| ≤ 2 * A_H := by
    have htri : |H u - H v| ≤ |H u| + |H v| := by
      calc |H u - H v| = |H u + (-H v)| := by ring
        _ ≤ |H u| + |-H v| := abs_add_le (H u) (-H v)
        _ = |H u| + |H v| := by simp
    nlinarith [htri, hH u, hH v]
  calc |(F u - F v) * (H u - H v)| = |F u - F v| * |H u - H v| := abs_mul _ _
    _ ≤ (2 * A_F) * (2 * A_H) := mul_le_mul hdiff1 hdiff2 (abs_nonneg _) (by nlinarith [hAH])
    _ = 4 * A_F * A_H := by ring

/-- **The abstract swap cancellation.** Given the covariance identity `|Cov| = (1/2)·|double integral|`
and the marked bound `|double integral| ≤ 4·A_F·A_H·P` (the pointwise bound times the marked
probability), the covariance is bounded by `2·A_F·A_H·P` — the SUN-REPLICA-GAP swap cancellation with
`P = P(marked chain)`. -/
theorem swap_cancellation (A_F A_H P : ℝ) (Cov double_integral : ℝ)
    (hidentity : |Cov| = (1 / 2) * |double_integral|)
    (hmarked : |double_integral| ≤ 4 * A_F * A_H * P) :
    |Cov| ≤ 2 * A_F * A_H * P := by
  rw [hidentity]
  have hhalf : (1 / 2 : ℝ) * (4 * A_F * A_H * P) = 2 * A_F * A_H * P := by ring
  rw [← hhalf]
  exact mul_le_mul_of_nonneg_left hmarked (by norm_num : 0 ≤ (1 / 2 : ℝ))

/-- **The abstract path-count bound (the SUN-REPLICA-GAP §3 assembly).** The union bound
`P_marked ≤ N·p^(n+1)`, the chain count `N ≤ C`, and the replica arithmetic `C·p^(n+1) = C'·q^n`
give `P_marked ≤ C'·q^n`. Instantiating `C = 6|A|·15^n`, `C' = 6|A|·p`, `q = 15p` (via
`replica_chain_factor` and `chain_count_bound`) gives the path-count bound `6|A|·p·q^(d−1)`. -/
theorem path_count_bound_abstract (N C C' p q : ℝ) (n : ℕ) (P_marked : ℝ)
    (hp : 0 ≤ p) (hunion : P_marked ≤ N * p ^ (n + 1)) (hcount : N ≤ C)
    (harith : C * p ^ (n + 1) = C' * q ^ n) :
    P_marked ≤ C' * q ^ n := by
  have hpow : 0 ≤ p ^ (n + 1) := pow_nonneg hp (n + 1)
  have h1 : N * p ^ (n + 1) ≤ C * p ^ (n + 1) := mul_le_mul_of_nonneg_right hcount hpow
  nlinarith [hunion, h1, harith]

/-- **The union bound.** Finitely many events each of measure ≤ `p` have union measure at most
`(s.card)·p` — the standard bound that turns the path count into the connection-probability bound
`6|A|·p·q^(d−1)`. -/
theorem union_bound_finset {X : Type*} [MeasurableSpace X] (μ : Measure X)
    {ι : Type*} (s : Finset ι) (E : ι → Set X) (p : ENNReal)
    (hprob : ∀ i ∈ s, μ (E i) ≤ p) :
    μ (⋃ i ∈ s, E i) ≤ (s.card : ENNReal) * p := by
  calc
    μ (⋃ i ∈ s, E i) ≤ ∑ i ∈ s, μ (E i) := MeasureTheory.measure_biUnion_finset_le s E
    _ ≤ ∑ i ∈ s, p := Finset.sum_le_sum (fun i hi => hprob i hi)
    _ = (s.card : ENNReal) * p := by simp [Finset.sum_const, nsmul_eq_mul]

/-- **The abstract marked-part bound (the SUN-REPLICA-GAP §2 support fact).** Given the support fact
`|double integral| = |marked integral|` (the unmarked part cancels under the swap), the pointwise
bound `|marked integral| ≤ C·P_marked`, and the measure bound `P_marked ≤ P`, the double integral is
bounded by `C·P` — with `C = 4·A_F·A_H` (from `swapped_product_bound`) and `P = P(marked chain)`. -/
theorem marked_part_bound_abstract (C P_marked P : ℝ) (double_integral marked_integral : ℝ)
    (hP : 0 ≤ P) (hPm : 0 ≤ P_marked) (hC : 0 ≤ C)
    (hsupport : |double_integral| = |marked_integral|)
    (hbound : |marked_integral| ≤ C * P_marked)
    (hmeasure : P_marked ≤ P) :
    |double_integral| ≤ C * P := by
  rw [hsupport]
  have h1 : C * P_marked ≤ C * P := mul_le_mul_of_nonneg_left hmeasure hC
  nlinarith [hbound, h1]

/-- **The set-integral bound.** For `|f| ≤ C` on a set `S` of finite measure, `|∫ x in S, f x ∂μ| ≤
C·μ.real S` — the concrete measure-theoretic input to the marked-part bound (the integral over the
marked set is bounded by the pointwise bound times the marked measure). -/
theorem set_integral_bound {X : Type*} [MeasurableSpace X] (μ : Measure X) (S : Set X) (f : X → ℝ) (C : ℝ)
    (hC : 0 ≤ C) (hfin : μ S < ⊤) (hf : ∀ x ∈ S, |f x| ≤ C) :
    |∫ x in S, f x ∂μ| ≤ C * μ.real S := by
  exact MeasureTheory.norm_setIntegral_le_of_norm_le_const (μ := μ) (f := f) (s := S) (C := C) hfin hf

/-- **The involution cancellation (the abstract swap-support fact).** A measure-preserving
involution `ι` that flips the sign of the integrand (`f ∘ ι = −f`) forces `∫ f ∂μ = 0`. This is the
measure-theoretic core of the SUN-REPLICA-GAP §2 marked/unmarked decomposition: on the unmarked set,
the swap `prod_measure_swap_self` is such an involution, so the unmarked part of the double integral
cancels, leaving only the marked part (the support fact feeding `marked_part_bound_abstract`). -/
theorem involution_cancellation {X : Type*} [MeasurableSpace X] (μ : Measure X) (ι : X ≃ X)
    (hιmeas : Measurable ι) (hpreserve : μ.map ι = μ) (f : X → ℝ) (hflip : ∀ x, f (ι x) = -f x)
    (hint : Integrable f μ) (hf_meas : AEStronglyMeasurable f (μ.map ι)) :
    ∫ x, f x ∂μ = 0 := by
  have h1 : ∫ x, f x ∂μ = ∫ x, f (ι x) ∂μ := by
    have hmap := MeasureTheory.integral_map (μ := μ) (φ := (ι : X → X)) hιmeas.aemeasurable (f := f) hf_meas
    rw [hpreserve] at hmap
    simpa using hmap
  have h2 : ∫ x, f (ι x) ∂μ = ∫ x, -f x ∂μ := by
    apply MeasureTheory.integral_congr_ae
    filter_upwards with x
    exact hflip x
  have h3 : ∫ x, -f x ∂μ = -∫ x, f x ∂μ := MeasureTheory.integral_neg f
  nlinarith

/-- **The abstract full covariance bound (the "H-machinery" final assembly).** The covariance identity
`|Cov| = (1/2)·|double integral|`, the swap-support fact `|double integral| = |marked integral|`,
the pointwise bound `|marked integral| ≤ 4·A_F·A_H·P_marked`, and the path-count bound
`P_marked ≤ C·q^n` together give `|Cov| ≤ 2·A_F·A_H·min(1, C·q^n)` — the SUN-REPLICA-GAP covariance
bound in full abstract form, with `A_F = ‖F‖∞`, `A_H = ‖H‖∞`, `C = 6|A|·p·q^(−1)`-type prefactor. -/
theorem abstract_covariance_bound
    (Cov double_integral marked_integral P_marked C : ℝ) (A_F A_H q : ℝ) (n : ℕ)
    (hAF : 0 ≤ A_F) (hAH : 0 ≤ A_H) (hq : 0 ≤ q) (hC : 0 ≤ C)
    (hidentity : |Cov| = (1 / 2) * |double_integral|)
    (hsupport : |double_integral| = |marked_integral|)
    (hmarked : |marked_integral| ≤ 4 * A_F * A_H * P_marked)
    (hpath : P_marked ≤ C * q ^ n)
    (htrivial : |Cov| ≤ 2 * A_F * A_H) :
    |Cov| ≤ 2 * A_F * A_H * min 1 (C * q ^ n) := by
  have hdouble : |double_integral| ≤ 4 * A_F * A_H * P_marked := by
    rw [hsupport]
    exact hmarked
  have hswap : |Cov| ≤ 2 * A_F * A_H * P_marked :=
    swap_cancellation A_F A_H P_marked Cov double_integral hidentity hdouble
  have hA : 0 ≤ A_F * A_H := mul_nonneg hAF hAH
  have hCq : 0 ≤ C * q ^ n := mul_nonneg hC (pow_nonneg hq n)
  have hswap' : |Cov| ≤ 2 * (A_F * A_H) * P_marked := by simpa [mul_assoc] using hswap
  have htrivial' : |Cov| ≤ 2 * (A_F * A_H) := by simpa [mul_assoc] using htrivial
  simpa [mul_assoc] using covariance_bound_of_swap_and_path (A_F * A_H) (C * q ^ n) P_marked hA hCq Cov hswap' hpath htrivial'

/-- **The abstract trivial covariance bound.** `|∫FH − ∫F·∫H| ≤ 2·A_F·A_H` from `|∫FH| ≤ A_F·A_H`,
`|∫F| ≤ A_F`, `|∫H| ≤ A_H` — the `htrivial` input to the covariance bound (for bounded observables
`|F| ≤ A_F`, `|H| ≤ A_H` on a probability measure). -/
theorem trivial_covariance_bound_abstract (intFH intF intH A_F A_H : ℝ)
    (hAF : 0 ≤ A_F) (hAH : 0 ≤ A_H)
    (hFH : |intFH| ≤ A_F * A_H) (hF : |intF| ≤ A_F) (hH : |intH| ≤ A_H) :
    |intFH - intF * intH| ≤ 2 * A_F * A_H := by
  have hprod : |intF * intH| ≤ A_F * A_H := by
    rw [abs_mul]
    exact mul_le_mul hF hH (abs_nonneg _) hAF
  have htri : |intFH - intF * intH| ≤ |intFH| + |intF * intH| := by
    calc |intFH - intF * intH| = |intFH + (-(intF * intH))| := by ring
      _ ≤ |intFH| + |-(intF * intH)| := abs_add_le intFH (-(intF * intH))
      _ = |intFH| + |intF * intH| := by simp
  nlinarith [htri, hFH, hprod]

/-- From `double_integral = 2·Cov`, the abs identity `|Cov| = (1/2)·|double_integral|`. -/
lemma cov_abs_identity (Cov double_integral : ℝ) (h : double_integral = 2 * Cov) :
    |Cov| = (1 / 2) * |double_integral| := by
  rw [h]
  rw [abs_mul]
  norm_num
  ring

/-- **The integral of a bounded function is bounded** (probability measure): `|∫ f ∂μ| ≤ A` for
`|f| ≤ A` a.e. — the concrete input to `trivial_covariance_bound_abstract`. -/
theorem integral_bound_of_bounded {X : Type*} [MeasurableSpace X] (μ : Measure X) [IsProbabilityMeasure μ]
    (f : X → ℝ) (A : ℝ) (hA : 0 ≤ A) (hf : ∀ᵐ x ∂μ, |f x| ≤ A) :
    |∫ x, f x ∂μ| ≤ A := by
  have h := MeasureTheory.norm_integral_le_of_norm_le_const (μ := μ) (f := f) (C := A) hf
  have hμ : μ Set.univ = 1 := by simp
  simpa [hμ] using h

/-- **The concrete covariance bound (the final instantiation).** For bounded observables
`|F| ≤ A_F`, `|H| ≤ A_H` and a marked set `M` with the swap-support fact `hsupport`, the pointwise
bound `hmarked`, and the path-count bound `hpath`, the SUN-REPLICA-GAP covariance bound holds:
`|∫FH − ∫F·∫H| ≤ 2·A_F·A_H·min(1, C·q^n)`. This is the concrete form that, instantiated with
`A_F = ‖F‖∞`, `A_H = ‖H‖∞`, `C = 6|A|·p`, `q = 15p`, feeds the transport to δ_G. -/
theorem covariance_bound_concrete {X : Type*} [MeasurableSpace X] (μ : Measure X) [IsProbabilityMeasure μ]
    (F H : X → ℝ) (A_F A_H C q : ℝ) (n : ℕ)
    (hAF : 0 ≤ A_F) (hAH : 0 ≤ A_H) (hC : 0 ≤ C) (hq : 0 ≤ q)
    (hF : ∀ x, |F x| ≤ A_F) (hH : ∀ x, |H x| ≤ A_H)
    (hFint : Integrable F μ) (hHint : Integrable H μ) (hFHint : Integrable (fun x => F x * H x) μ)
    (h_diag1 : Integrable (fun p : X × X => F p.1 * H p.1) (μ.prod μ))
    (h_cross12 : Integrable (fun p : X × X => F p.1 * H p.2) (μ.prod μ))
    (h_cross21 : Integrable (fun p : X × X => F p.2 * H p.1) (μ.prod μ))
    (h_diag2 : Integrable (fun p : X × X => F p.2 * H p.2) (μ.prod μ))
    (M : Set (X × X)) (P_marked : ℝ) (hP : 0 ≤ P_marked)
    (hsupport : |∫ p : X × X, (F p.1 - F p.2) * (H p.1 - H p.2) ∂(μ.prod μ)|
      = |∫ p : X × X in M, (F p.1 - F p.2) * (H p.1 - H p.2) ∂(μ.prod μ)|)
    (hmarked : |∫ p : X × X in M, (F p.1 - F p.2) * (H p.1 - H p.2) ∂(μ.prod μ)| ≤ 4 * A_F * A_H * P_marked)
    (hpath : P_marked ≤ C * q ^ n) :
    |(∫ x, F x * H x ∂μ) - (∫ x, F x ∂μ) * (∫ x, H x ∂μ)| ≤ 2 * A_F * A_H * min 1 (C * q ^ n) := by
  have hcov := two_copy_covariance (μ := μ) F H hFint hHint hFHint h_diag1 h_cross12 h_cross21 h_diag2
  have hidentity : |(∫ x, F x * H x ∂μ) - (∫ x, F x ∂μ) * (∫ x, H x ∂μ)|
      = (1 / 2) * |∫ p : X × X, (F p.1 - F p.2) * (H p.1 - H p.2) ∂(μ.prod μ)| := by
    exact cov_abs_identity ((∫ x, F x * H x ∂μ) - (∫ x, F x ∂μ) * (∫ x, H x ∂μ))
      (∫ p : X × X, (F p.1 - F p.2) * (H p.1 - H p.2) ∂(μ.prod μ)) hcov
  have h_intFH : |∫ x, F x * H x ∂μ| ≤ A_F * A_H := by
    exact integral_bound_of_bounded μ (fun x => F x * H x) (A_F * A_H) (mul_nonneg hAF hAH)
      (by filter_upwards with x; rw [abs_mul]; exact mul_le_mul (hF x) (hH x) (abs_nonneg (H x)) hAF)
  have h_intF : |∫ x, F x ∂μ| ≤ A_F := by
    exact integral_bound_of_bounded μ F A_F hAF (by filter_upwards with x; exact hF x)
  have h_intH : |∫ x, H x ∂μ| ≤ A_H := by
    exact integral_bound_of_bounded μ H A_H hAH (by filter_upwards with x; exact hH x)
  have htrivial : |(∫ x, F x * H x ∂μ) - (∫ x, F x ∂μ) * (∫ x, H x ∂μ)| ≤ 2 * A_F * A_H := by
    exact trivial_covariance_bound_abstract (∫ x, F x * H x ∂μ) (∫ x, F x ∂μ) (∫ x, H x ∂μ) A_F A_H hAF hAH h_intFH h_intF h_intH
  exact abstract_covariance_bound
    ((∫ x, F x * H x ∂μ) - (∫ x, F x ∂μ) * (∫ x, H x ∂μ))
    (∫ p : X × X, (F p.1 - F p.2) * (H p.1 - H p.2) ∂(μ.prod μ))
    (∫ p : X × X in M, (F p.1 - F p.2) * (H p.1 - H p.2) ∂(μ.prod μ))
    P_marked C A_F A_H q n hAF hAH hq hC hidentity hsupport hmarked hpath htrivial

/-- **The path-count bound (the §3 union bound in concrete replica form).** The union bound
`P_marked ≤ N·p^n·p`, the chain count `N ≤ 6A·15^n`, and the replica arithmetic
`6A·15^n·p^n·p = 6A·p·q^n` (from `replica_chain_factor`) give `P_marked ≤ 6A·p·q^n` — the
connection-probability bound feeding `covariance_bound_concrete`'s `hpath`. -/
theorem path_count_bound_replica (N : ℕ) (A : ℝ) (β : ℝ) (n : ℕ) (P_marked : ℝ)
    (hp : 0 ≤ replicaP N β) (hunion : P_marked ≤ (N : ℝ) * replicaP N β ^ n * replicaP N β)
    (hcount : (N : ℝ) ≤ (6 * A) * 15 ^ n) :
    P_marked ≤ (6 * A) * replicaP N β * replicaQ N β ^ n := by
  have harith := replica_chain_factor (N := N) (n := n) (A := A) (β := β)
  have hpow : 0 ≤ replicaP N β ^ n := pow_nonneg hp n
  have h1 : (N : ℝ) * replicaP N β ^ n * replicaP N β ≤ (6 * A) * 15 ^ n * replicaP N β ^ n * replicaP N β := by
    exact mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right hcount hpow) hp
  nlinarith [hunion, h1, harith]

/-- **The abstract swap-support discharge.** Given the linearity `intG = intM + intMc` (the integral
over the whole space = the marked part + the complement) and the vanishing `intMc = 0` (the unmarked
part cancels under the swap), `|intG| = |intM|` — the `hsupport` input to `covariance_bound_concrete`. -/
theorem swap_support_discharge (intG intM intMc : ℝ)
    (hlinear : intG = intM + intMc) (hvanish : intMc = 0) :
    |intG| = |intM| := by
  rw [hlinear, hvanish]
  simp

/-- **The concrete complement-vanish fact (the `hsupport` discharge).** A measure-preserving
involution `ι` that flips the sign of `G` on the complement of a set `M` (and preserves `M`) forces
the integral over `Mᶜ` to vanish — the measure-theoretic core that, with `swap_support_discharge`,
gives the swap-support fact `|∫ G| = |∫ over M G|`. -/
theorem integral_complement_vanish {X : Type*} [MeasurableSpace X] (μ : Measure X) (M : Set X) (ι : X ≃ X)
    (G : X → ℝ) (hG : Integrable G μ)
    (hιmeas : Measurable ι) (hpreserve : μ.map ι = μ)
    (hM : MeasurableSet M) (hpinv : ∀ x, ι x ∈ M ↔ x ∈ M)
    (hflip : ∀ x, x ∉ M → G (ι x) = -G x)
    (hmeas_ind : AEStronglyMeasurable (Mᶜ.indicator G) (μ.map ι)) :
    ∫ x in Mᶜ, G x ∂μ = 0 := by
  -- ∫ Mᶜ.indicator G = 0 via involution_cancellation on the indicator
  have hflip' : ∀ x, (Mᶜ.indicator G) (ι x) = -(Mᶜ.indicator G) x := by
    intro x
    by_cases hx : x ∈ M
    · have hιx : ι x ∈ M := (hpinv x).2 hx
      simp [Set.indicator, hx, hιx]
    · have hx' : x ∈ Mᶜ := hx
      have hιx : ι x ∉ M := by
        intro h
        exact hx ((hpinv x).1 h)
      have hιx' : ι x ∈ Mᶜ := hιx
      simp [Set.indicator, hx', hιx']
      exact hflip x hx' 
  -- apply involution_cancellation to the indicator
  have hint_ind : Integrable (Mᶜ.indicator G) μ := hG.indicator hM.compl
  have hzero : ∫ x, (Mᶜ.indicator G) x ∂μ = 0 :=
    involution_cancellation μ ι hιmeas hpreserve (Mᶜ.indicator G) hflip' hint_ind hmeas_ind
  have hset : ∫ x in Mᶜ, G x ∂μ = ∫ x, (Mᶜ.indicator G) x ∂μ := by
    have h := MeasureTheory.setIntegral_indicator (μ := μ) (f := G) (s := Set.univ) (t := Mᶜ) hM.compl
    simpa using h.symm
  rw [hset]
  exact hzero

/-- **The strict covariance from the decay.** The covariance bound `|Cov| ≤ 2A·min(1, C·q^n)` with
`C·q^n < 1` (the strict-contraction range, large horizon) gives `|Cov| < 2A` — the decay step of the
§4 T→∞ limit that yields the strict margin and hence δ_G. -/
theorem strict_covariance_of_bound (A C q : ℝ) (n : ℕ) (Cov : ℝ)
    (hA : 0 < A) (hbound : |Cov| ≤ 2 * A * min 1 (C * q ^ n)) (hdecay : C * q ^ n < 1) :
    |Cov| < 2 * A := by
  have hmin : min 1 (C * q ^ n) = C * q ^ n := min_eq_right (le_of_lt hdecay)
  rw [hmin] at hbound
  have hlt : 2 * A * (C * q ^ n) < 2 * A := by
    have h := mul_lt_mul_of_pos_left hdecay (mul_pos (by norm_num : 0 < (2 : ℝ)) hA)
    simpa using h
  nlinarith [hbound, hlt]

/-- **The strict margin from the strict covariance.** `⟨a,c⟩ < q‖a‖²` gives the strict projected
margin `(1−q)‖a‖² < ‖a‖² − ⟨a,c⟩` — the strict version of `margin_of_covariance`, the transport step
that turns the strict covariance `|Cov| < 2A` (from `strict_covariance_of_bound`) into the `pos`
hypothesis of `eventual_pass`. -/
theorem strict_margin_of_covariance {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    (a c : V) (q : ℝ) (hcov : ⟪a,c⟫ < q * ‖a‖^2) :
    (1 - q) * ‖a‖^2 < ‖a‖^2 - ⟪a,c⟫ := by
  nlinarith [hcov]

/-- **The transport to δ_G (abstract).** The strict margin `⟨f,g⟩ < q‖f‖²` with `0 < q < 1` yields
the relative margin `δ_G = 1−q ∈ (0,1)` — the final step connecting the covariance bound to the
periodic-source spectral gap `[0,q] ∪ {1}`. -/
theorem transport_margin_to_delta (q δ : ℝ) (hδ : δ = 1 - q)
    (hq0 : 0 < q) (hq1 : q < 1) :
    0 < δ ∧ δ < 1 := by
  subst δ
  constructor <;> linarith

/-- **The abstract normalization.** The strict covariance `|Cov| < 2A` and the normalization
`2A ≤ q‖f‖²` give the strict margin `Cov < q‖f‖²` — the connection from the decay to the strict
margin. -/
theorem strict_margin_of_normalized (A q : ℝ) (Cov normf : ℝ)
    (hdecay : |Cov| < 2 * A) (hnorm : 2 * A ≤ q * normf ^ 2) :
    Cov < q * normf ^ 2 := by
  have h : Cov ≤ |Cov| := le_abs_self Cov
  nlinarith [h, hdecay, hnorm]

/-- **The final abstract transport (the "H-machinery" endpoint).** The covariance bound
`|Cov| ≤ 2A·min(1, C·q^n)`, the decay `C·q^n < 1`, and the normalization `2A ≤ q‖f‖²` give the strict
margin `Cov < q‖f‖²` and `δ_G = 1−q ∈ (0,1)`. This is the abstract form of the SUN-REPLICA-GAP §4
T→∞ limit: the strict margin feeds the tower's `eventual_pass`/`spectrum_of_trials` to close the
spectral gap `[0,q] ∪ {1}`. -/
theorem final_transport (A C q : ℝ) (n : ℕ) (Cov normf : ℝ) (δ : ℝ)
    (hA : 0 < A) (hbound : |Cov| ≤ 2 * A * min 1 (C * q ^ n)) (hdecay : C * q ^ n < 1)
    (hnorm : 2 * A ≤ q * normf ^ 2) (hδ : δ = 1 - q) (hq0 : 0 < q) (hq1 : q < 1) :
    Cov < q * normf ^ 2 ∧ 0 < δ ∧ δ < 1 := by
  have hstrict : |Cov| < 2 * A := by
    have hmin : min 1 (C * q ^ n) = C * q ^ n := min_eq_right (le_of_lt hdecay)
    rw [hmin] at hbound
    have hlt : 2 * A * (C * q ^ n) < 2 * A := by
      have h := mul_lt_mul_of_pos_left hdecay (mul_pos (by norm_num : 0 < (2 : ℝ)) hA)
      simpa using h
    nlinarith [hbound, hlt]
  have hmargin := strict_margin_of_normalized A q Cov normf hstrict hnorm
  have hδpos : 0 < δ ∧ δ < 1 := by
    subst δ
    constructor <;> linarith
  exact ⟨hmargin, hδpos⟩

/-- **The covariance bound with the replica constants (the specific instantiation).** The concrete
`covariance_bound_concrete` with `C = 6A·p` and `q = replicaQ N β`: for a marked set with the
swap-support and path-count facts, `|Cov| ≤ 2·A_F·A_H·min(1, 6A·p·q^n)`. This is the precise form the
SUN-REPLICA-GAP uses (`p = 1 − e^(−4N|β|)`, `q = 15p`, `n = d−1`), feeding `final_transport`. -/
theorem covariance_bound_replica {X : Type*} [MeasurableSpace X] (μ : Measure X) [IsProbabilityMeasure μ]
    (F H : X → ℝ) (A_F A_H A : ℝ) (N : ℕ) (β : ℝ) (n : ℕ)
    (hAF : 0 ≤ A_F) (hAH : 0 ≤ A_H) (hA : 0 ≤ A) (hp : 0 ≤ replicaP N β) (hq : 0 ≤ replicaQ N β)
    (hF : ∀ x, |F x| ≤ A_F) (hH : ∀ x, |H x| ≤ A_H)
    (hFint : Integrable F μ) (hHint : Integrable H μ) (hFHint : Integrable (fun x => F x * H x) μ)
    (h_diag1 : Integrable (fun p : X × X => F p.1 * H p.1) (μ.prod μ))
    (h_cross12 : Integrable (fun p : X × X => F p.1 * H p.2) (μ.prod μ))
    (h_cross21 : Integrable (fun p : X × X => F p.2 * H p.1) (μ.prod μ))
    (h_diag2 : Integrable (fun p : X × X => F p.2 * H p.2) (μ.prod μ))
    (M : Set (X × X)) (P_marked : ℝ) (hP : 0 ≤ P_marked)
    (hsupport : |∫ p : X × X, (F p.1 - F p.2) * (H p.1 - H p.2) ∂(μ.prod μ)|
      = |∫ p : X × X in M, (F p.1 - F p.2) * (H p.1 - H p.2) ∂(μ.prod μ)|)
    (hmarked : |∫ p : X × X in M, (F p.1 - F p.2) * (H p.1 - H p.2) ∂(μ.prod μ)| ≤ 4 * A_F * A_H * P_marked)
    (hpath : P_marked ≤ (6 * A) * replicaP N β * replicaQ N β ^ n) :
    |(∫ x, F x * H x ∂μ) - (∫ x, F x ∂μ) * (∫ x, H x ∂μ)| ≤ 2 * A_F * A_H * min 1 ((6 * A) * replicaP N β * replicaQ N β ^ n) := by
  exact covariance_bound_concrete μ F H A_F A_H ((6 * A) * replicaP N β) (replicaQ N β) n
    hAF hAH (mul_nonneg (mul_nonneg (by norm_num : 0 ≤ (6 : ℝ)) hA) hp) hq
    hF hH hFint hHint hFHint h_diag1 h_cross12 h_cross21 h_diag2
    M P_marked hP hsupport hmarked hpath

/-- **The concrete normalization (the decay-beats-margin transport).** The covariance bound
`|Cov| ≤ 2A·min(1, C·q^n)`, the decay `C·q^n < 1`, and the specific normalization
`2A·C·q^n < q·normf²` give the strict margin `Cov < q·normf²`. This is the precise SUN-REPLICA-GAP
§4 form: `A = ‖F‖∞‖H‖∞`, `C = 6|A|·p`, `normf = ‖f‖` (the unit eigenfunction), and the decay beats
the margin for large `n = d−1`. -/
theorem strict_margin_concrete (A C q : ℝ) (n : ℕ) (Cov normf : ℝ)
    (hbound : |Cov| ≤ 2 * A * min 1 (C * q ^ n)) (hdecay : C * q ^ n < 1)
    (hmargin : 2 * A * C * q ^ n < q * normf ^ 2) :
    Cov < q * normf ^ 2 := by
  have hmin : min 1 (C * q ^ n) = C * q ^ n := min_eq_right (le_of_lt hdecay)
  rw [hmin] at hbound
  have h : Cov ≤ |Cov| := le_abs_self Cov
  nlinarith [h, hbound, hmargin]

/-- **The concrete decay-beats-margin normalization.** `2A·C·q^(n−1) < normf²` gives
`2A·C·q^n < q·normf²` (multiply by `q > 0`), for `n ≥ 1`. -/
theorem concrete_normalization (A C q : ℝ) (n : ℕ) (normf : ℝ)
    (hq : 0 < q) (hn : 0 < n) (hdecay : 2 * A * C * q ^ (n - 1) < normf ^ 2) :
    2 * A * C * q ^ n < q * normf ^ 2 := by
  have hpow : q * q ^ (n - 1) = q ^ n := by
    calc q * q ^ (n - 1) = q ^ ((n - 1) + 1) := (pow_succ' q (n - 1)).symm
      _ = q ^ n := by congr 1; omega
  have hlt : q * (2 * A * C * q ^ (n - 1)) < q * normf ^ 2 :=
    mul_lt_mul_of_pos_left hdecay hq
  -- q·(2A·C·q^(n−1)) = 2A·C·(q·q^(n−1)) = 2A·C·q^n
  have hcomm : q * (2 * A * C * q ^ (n - 1)) = 2 * A * C * q ^ n := by
    calc q * (2 * A * C * q ^ (n - 1)) = 2 * A * C * (q * q ^ (n - 1)) := by ring
      _ = 2 * A * C * q ^ n := by rw [hpow]
  rwa [hcomm] at hlt

end QM.SunReplica

#print axioms QM.SunReplica.replica_ratio_suN
#print axioms QM.SunReplica.linkOnPlaquette_plane_mem
#print axioms QM.SunReplica.planesThrough_card
#print axioms QM.SunReplica.incidence_degree_sum
#print axioms QM.SunReplica.shiftSite_injective
#print axioms QM.SunReplica.boundary_hit_1_le
#print axioms QM.SunReplica.link_on_plaquette_card_le_six
#print axioms QM.SunReplica.prod_measure_swap_self
#print axioms QM.SunReplica.integral_first_coord
#print axioms QM.SunReplica.two_copy_covariance
#print axioms QM.SunReplica.covariance_bound_of_swap_and_path
#print axioms QM.SunReplica.swap_cancellation
#print axioms QM.SunReplica.path_count_bound_abstract
#print axioms QM.SunReplica.union_bound_finset
#print axioms QM.SunReplica.marked_part_bound_abstract
#print axioms QM.SunReplica.set_integral_bound
#print axioms QM.SunReplica.involution_cancellation
#print axioms QM.SunReplica.abstract_covariance_bound
#print axioms QM.SunReplica.trivial_covariance_bound_abstract
#print axioms QM.SunReplica.integral_bound_of_bounded
#print axioms QM.SunReplica.covariance_bound_concrete
#print axioms QM.SunReplica.path_count_bound_replica
#print axioms QM.SunReplica.swap_support_discharge
#print axioms QM.SunReplica.integral_complement_vanish
#print axioms QM.SunReplica.strict_covariance_of_bound
#print axioms QM.SunReplica.strict_margin_of_covariance
#print axioms QM.SunReplica.final_transport
#print axioms QM.SunReplica.covariance_bound_replica
#print axioms QM.SunReplica.strict_margin_concrete
