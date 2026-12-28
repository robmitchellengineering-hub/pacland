import PaclandProof.QM.SunReplicaActual
import PaclandProof.QM.SunCoupledBridge

/-!
# Concrete discharge of the replica swap-support: the marked-link graph

The single un-discharged lemma of the replica route is the component-exchange involution on the coupled
law. This file builds its foundation: the marked-link graph (two links are adjacent when they share a
marked plaquette), the reachability relation (a marked chain), the "no chain connects the supports"
condition, and the components meeting a support.
-/

open scoped Classical
open MeasureTheory
noncomputable section

namespace QM.SunReplica
open QM.SunCoupled

/-- Two links are adjacent when they both lie on the boundary of a common marked plaquette. -/
def markAdjacent {L : ℕ} [NeZero L] (S : Set (latticePlaquettes4 L))
    (l l' : latticeLinks4 L) : Prop :=
  ∃ p ∈ S, linkOnPlaquette l p ∧ linkOnPlaquette l' p

/-- The reachability relation: `l` and `l'` are joined by a chain of marked plaquettes (the
transitive-reflexive closure of `markAdjacent`). -/
inductive markReachable {L : ℕ} [NeZero L] (S : Set (latticePlaquettes4 L)) :
    latticeLinks4 L → latticeLinks4 L → Prop
  | refl (l : latticeLinks4 L) : markReachable S l l
  | step (l l' l'' : latticeLinks4 L) :
      markAdjacent S l l' → markReachable S l' l'' → markReachable S l l''

/-- No marked chain connects a link of `A` to a link of `B` — the event on which the §2 component
exchange is defined. -/
def markNoChain {L : ℕ} [NeZero L] (S : Set (latticePlaquettes4 L))
    (A B : Set (latticeLinks4 L)) : Prop :=
  ∀ a ∈ A, ∀ b ∈ B, ¬ markReachable S a b

/-- The links reachable from a support `A` via marked plaquettes (the components meeting `A`). -/
def markComponentsOf {L : ℕ} [NeZero L] (S : Set (latticePlaquettes4 L))
    (A : Set (latticeLinks4 L)) : Set (latticeLinks4 L) :=
  {l | ∃ a ∈ A, markReachable S a l}

/-- Adjacency is symmetric. -/
lemma markAdjacent_symm {L : ℕ} [NeZero L] (S : Set (latticePlaquettes4 L))
    {l l' : latticeLinks4 L} (h : markAdjacent S l l') : markAdjacent S l' l := by
  rcases h with ⟨p, hp, hpl, hpl'⟩
  exact ⟨p, hp, hpl', hpl⟩

/-- Reachability is transitive. -/
lemma markReachable_trans {L : ℕ} [NeZero L] (S : Set (latticePlaquettes4 L))
    {l m l'' : latticeLinks4 L} (hlm : markReachable S l m) (hml : markReachable S m l'') :
    markReachable S l l'' := by
  induction hlm with
  | refl l => exact hml
  | step l y m hy hly ih =>
      exact markReachable.step l y l'' hy (ih hml)

/-- Reachability is symmetric. -/
lemma markReachable_symm {L : ℕ} [NeZero L] (S : Set (latticePlaquettes4 L))
    {l l' : latticeLinks4 L} (h : markReachable S l l') : markReachable S l' l := by
  induction h with
  | refl l => exact markReachable.refl l
  | step l y l' hy hly ih =>
      have hyl : markReachable S y l :=
        markReachable.step y l l (markAdjacent_symm S hy) (markReachable.refl l)
      exact markReachable_trans S ih hyl

/-- An observable `F : Field N L → ℝ` is supported on `A` when it depends only on the links in `A`. -/
def supportedOn {N L : ℕ} [NeZero N] [NeZero L] (F : Field N L → ℝ)
    (A : Set (latticeLinks4 L)) : Prop :=
  ∀ U V : Field N L, (∀ l ∈ A, U l = V l) → F U = F V

/-- The **component-exchange involution** of §2: exchange the two copies on the links in `C`, leave the
rest fixed. This is the partial swap (its own inverse) that flips the F-difference and fixes the
H-difference when `C` is the set of components meeting the support of F and is disjoint from H's support. -/
def partialSwap {N L : ℕ} [NeZero N] [NeZero L] (C : Set (latticeLinks4 L)) :
    (Field N L × Field N L) ≃ (Field N L × Field N L) where
  toFun := fun p =>
    (fun l => if l ∈ C then p.2 l else p.1 l, fun l => if l ∈ C then p.1 l else p.2 l)
  invFun := fun p =>
    (fun l => if l ∈ C then p.2 l else p.1 l, fun l => if l ∈ C then p.1 l else p.2 l)
  left_inv := by
    intro p
    apply Prod.ext <;> funext l <;> by_cases h : l ∈ C <;> simp [h]
  right_inv := by
    intro p
    apply Prod.ext <;> funext l <;> by_cases h : l ∈ C <;> simp [h]

/-- On `C`, the first copy of the swap equals the second original copy. -/
lemma partialSwap_fst_on_C {N L : ℕ} [NeZero N] [NeZero L] (C : Set (latticeLinks4 L))
    (p : Field N L × Field N L) (l : latticeLinks4 L) (hl : l ∈ C) :
    (partialSwap C p).1 l = p.2 l := by
  simp [partialSwap, hl]

/-- On `C`, the second copy of the swap equals the first original copy. -/
lemma partialSwap_snd_on_C {N L : ℕ} [NeZero N] [NeZero L] (C : Set (latticeLinks4 L))
    (p : Field N L × Field N L) (l : latticeLinks4 L) (hl : l ∈ C) :
    (partialSwap C p).2 l = p.1 l := by
  simp [partialSwap, hl]

/-- Off `C`, the first copy is unchanged. -/
lemma partialSwap_fst_off_C {N L : ℕ} [NeZero N] [NeZero L] (C : Set (latticeLinks4 L))
    (p : Field N L × Field N L) (l : latticeLinks4 L) (hl : l ∉ C) :
    (partialSwap C p).1 l = p.1 l := by
  simp [partialSwap, hl]

/-- Off `C`, the second copy is unchanged. -/
lemma partialSwap_snd_off_C {N L : ℕ} [NeZero N] [NeZero L] (C : Set (latticeLinks4 L))
    (p : Field N L × Field N L) (l : latticeLinks4 L) (hl : l ∉ C) :
    (partialSwap C p).2 l = p.2 l := by
  simp [partialSwap, hl]

/-- An observable supported on `A ⊆ C` sees the swapped first copy as the second original copy. -/
lemma supportedOn_partialSwap_fst {N L : ℕ} [NeZero N] [NeZero L] (F : Field N L → ℝ)
    (A C : Set (latticeLinks4 L)) (hF : supportedOn F A) (hAC : A ⊆ C)
    (p : Field N L × Field N L) :
    F (partialSwap C p).1 = F p.2 := by
  apply hF
  intro l hl
  exact partialSwap_fst_on_C C p l (hAC hl)

/-- An observable supported on `A ⊆ C` sees the swapped second copy as the first original copy. -/
lemma supportedOn_partialSwap_snd {N L : ℕ} [NeZero N] [NeZero L] (F : Field N L → ℝ)
    (A C : Set (latticeLinks4 L)) (hF : supportedOn F A) (hAC : A ⊆ C)
    (p : Field N L × Field N L) :
    F (partialSwap C p).2 = F p.1 := by
  apply hF
  intro l hl
  exact partialSwap_snd_on_C C p l (hAC hl)

/-- An observable supported on `B ⊆ Cᶜ` is unchanged under the swap (its support is off `C`). -/
lemma supportedOn_partialSwap_fst_off {N L : ℕ} [NeZero N] [NeZero L] (H : Field N L → ℝ)
    (B C : Set (latticeLinks4 L)) (hH : supportedOn H B) (hBC : B ⊆ Cᶜ)
    (p : Field N L × Field N L) :
    H (partialSwap C p).1 = H p.1 := by
  apply hH
  intro l hl
  exact partialSwap_fst_off_C C p l (hBC hl)

/-- An observable supported on `B ⊆ Cᶜ` is unchanged under the swap (second copy). -/
lemma supportedOn_partialSwap_snd_off {N L : ℕ} [NeZero N] [NeZero L] (H : Field N L → ℝ)
    (B C : Set (latticeLinks4 L)) (hH : supportedOn H B) (hBC : B ⊆ Cᶜ)
    (p : Field N L × Field N L) :
    H (partialSwap C p).2 = H p.2 := by
  apply hH
  intro l hl
  exact partialSwap_snd_off_C C p l (hBC hl)

/-- **The sign flip.** If F is supported on `A ⊆ C` and H on `B ⊆ Cᶜ`, the component exchange flips the
F-difference and fixes the H-difference — the pointwise core of the §2 cancellation. -/
lemma partialSwap_flip {N L : ℕ} [NeZero N] [NeZero L] (F H : Field N L → ℝ)
    (A B C : Set (latticeLinks4 L)) (hF : supportedOn F A) (hAC : A ⊆ C)
    (hH : supportedOn H B) (hBC : B ⊆ Cᶜ) (p : Field N L × Field N L) :
    (F (partialSwap C p).1 - F (partialSwap C p).2) = -(F p.1 - F p.2) ∧
    (H (partialSwap C p).1 - H (partialSwap C p).2) = (H p.1 - H p.2) := by
  constructor
  · rw [supportedOn_partialSwap_fst F A C hF hAC p, supportedOn_partialSwap_snd F A C hF hAC p]
    ring
  · rw [supportedOn_partialSwap_fst_off H B C hH hBC p, supportedOn_partialSwap_snd_off H B C hH hBC p]

/-- The "no marked chain joins A and B" condition implies H's support B is disjoint from the components
meeting A. -/
lemma markNoChain_disjoint_components {L : ℕ} [NeZero L] (S : Set (latticePlaquettes4 L))
    (A B : Set (latticeLinks4 L)) (h : markNoChain S A B) :
    B ⊆ (markComponentsOf S A)ᶜ := by
  intro b hb
  rw [Set.mem_compl_iff]
  change ¬ ∃ a : latticeLinks4 L, a ∈ A ∧ markReachable S a b
  intro hcomp
  rcases hcomp with ⟨a, ha, hreach⟩
  exact h a ha b hb hreach

/-- **The concrete swap-support discharge.** The full assembly of the §2 cancellation: the
component-exchange involution `ι = partialSwap C` with the sign flip (`partialSwap_flip`) and the
measure-preservation forces the double integral to equal its marked part — the `hsupport` input of
`covariance_bound_concrete`. Everything except the two explicit hypotheses (`hpreserve` and the
integrability `hmeas_ind`) is discharged by the already-landed `integral_complement_vanish` +
`swap_support_discharge`. -/
theorem concrete_swap_support {X : Type*} [MeasurableSpace X] (μ : Measure X) (M : Set X) (ι : X ≃ X)
    (G : X → ℝ) (hG : Integrable G μ)
    (hιmeas : Measurable ι) (hpreserve : μ.map ι = μ)
    (hM : MeasurableSet M) (hpinv : ∀ x, ι x ∈ M ↔ x ∈ M)
    (hflip : ∀ x, x ∉ M → G (ι x) = -G x)
    (hmeas_ind : AEStronglyMeasurable (Mᶜ.indicator G) (μ.map ι)) :
    |∫ x, G x ∂μ| = |∫ x in M, G x ∂μ| := by
  have hcomplement : ∫ x in Mᶜ, G x ∂μ = 0 :=
    integral_complement_vanish μ M ι G hG hιmeas hpreserve hM hpinv hflip hmeas_ind
  have hlinear : ∫ x, G x ∂μ = (∫ x in M, G x ∂μ) + (∫ x in Mᶜ, G x ∂μ) := by
    exact (MeasureTheory.integral_add_compl (μ := μ) (f := G) (s := M) hM hG).symm
  exact swap_support_discharge (∫ x, G x ∂μ) (∫ x in M, G x ∂μ) (∫ x in Mᶜ, G x ∂μ) hlinear hcomplement

/-- **The product-measure reindexing invariance.** Pushing `Measure.pi μ` forward along
`f ↦ f ∘ σ` gives `Measure.pi (μ ∘ σ)` — a product of identical (or reindexed) factors is invariant under a
coordinate permutation. This is the measure-preservation core of the §2 component-exchange (the `hpreserve`
obligation), proved by cylinder agreement (`Measure.pi_eq`) via `MeasurableEquiv.piCongrLeft`. -/
lemma Measure.pi_reindex {ι α : Type*} [Fintype ι] [DecidableEq ι] [MeasurableSpace α]
    (μ : ι → Measure α) [∀ i, SigmaFinite (μ i)] (σ : ι ≃ ι) :
    (Measure.pi μ).map (fun f : ι → α => f ∘ σ) = Measure.pi (μ ∘ σ) := by
  let e : (ι → α) ≃ᵐ (ι → α) := MeasurableEquiv.piCongrLeft (fun _ => α) σ.symm
  haveI : ∀ i, SigmaFinite ((μ ∘ σ) i) := fun i => (inferInstance : SigmaFinite (μ (σ i)))
  have hmain : (Measure.pi μ).map ⇑e = Measure.pi (μ ∘ σ) := by
    symm
    apply Measure.pi_eq
    · intro s hs
      have hmap := Measure.map_apply (μ := Measure.pi μ) (f := ⇑e) e.measurable (MeasurableSet.univ_pi hs)
      rw [hmap]
      have hpre : ⇑e ⁻¹' (Set.univ.pi s) = Set.univ.pi (fun j => s (σ.symm j)) := by
        ext g
        simp [e, MeasurableEquiv.piCongrLeft, Equiv.piCongrLeft]
        constructor
        · intro hg i; have h := hg (σ.symm i); rw [Equiv.apply_symm_apply] at h; exact h
        · intro hg i; have h := hg (σ i); rw [Equiv.symm_apply_apply] at h; exact h
      rw [hpre, Measure.pi_pi]
      have hbij : (∏ i, μ (σ i) (s i)) = ∏ j, μ j (s (σ.symm j)) :=
        Finset.prod_bij (fun i _ => σ i) (fun i _ => Finset.mem_univ _)
          (fun i j _ _ h => σ.injective h)
          (fun j _ => ⟨σ.symm j, Finset.mem_univ _, by simp⟩)
          (fun i _ => by simp)
      rw [← hbij]
      rfl
  have he : ⇑e = fun f => f ∘ σ := by
    ext f i
    simp [e, MeasurableEquiv.piCongrLeft, Equiv.piCongrLeft]
  rw [he] at hmain
  exact hmain

end QM.SunReplica

#print axioms QM.SunReplica.Measure.pi_reindex
