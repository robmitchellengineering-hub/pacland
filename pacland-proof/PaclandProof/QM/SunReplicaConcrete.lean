import PaclandProof.QM.SunReplicaActual

/-!
# Concrete discharge of the replica swap-support: the marked-link graph

The single un-discharged lemma of the replica route is the component-exchange involution on the coupled
law. This file builds its foundation: the marked-link graph (two links are adjacent when they share a
marked plaquette), the reachability relation (a marked chain), the "no chain connects the supports"
condition, and the components meeting a support.
-/

open scoped Classical
noncomputable section

namespace QM.SunReplica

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

end QM.SunReplica

#print axioms QM.SunReplica.markReachable_trans
#print axioms QM.SunReplica.markReachable_symm
