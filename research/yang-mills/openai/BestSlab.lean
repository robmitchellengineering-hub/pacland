import WilsonFold
namespace YangMills.Pacland.WilsonAnimals.SiteMoment
variable {L : ℕ} [NeZero L]

def retained (a : Fin 4) (cut : ZMod L) (f : Face L) : Prop :=
  (a = f.2.val.1 ∨ a = f.2.val.2) ∧ f.1 a ≠ cut

open Classical in
noncomputable def hits (d : Pat (Face L)) (a : Fin 4) (t : ZMod L) :=
  (d.filter (retained a t)).card

theorem best_slab (d : Pat (Face L)) :
    ∃ a t, 2 * hits d a t ≤ d.card ∧ ∀ i j, hits d a t ≤ hits d i j := by
  classical
  obtain ⟨⟨a,t⟩,_,hm⟩ := Finset.exists_min_image Finset.univ
    (fun z : Fin 4 × ZMod L => hits d z.1 z.2) Finset.univ_nonempty
  have h (i : Fin 4) (j : ZMod L) : hits d a t ≤ hits d i j :=
    hm (i,j) (Finset.mem_univ _)
  refine ⟨a,t,?_,h⟩
  have hh : ∑ i : Fin 4, hits d i t ≤ 2*d.card := by
    unfold hits
    simp_rw [Finset.card_filter]
    rw [Finset.sum_comm]
    calc
      _ ≤ ∑ _f ∈ d, 2 := by
        apply Finset.sum_le_sum
        intro f _
        calc
          _ ≤ ∑ i : Fin 4, ((if i = f.2.val.1 then 1 else 0) +
              (if i = f.2.val.2 then 1 else 0) : ℕ) := by
            apply Finset.sum_le_sum
            intro i _
            split_ifs with hr h1 h2 <;> simp_all only [retained] <;> grind
          _ = 2 := by simp [Finset.sum_add_distrib]
      _ = _ := by simp [Nat.mul_comm]
  have lo := Finset.sum_le_sum (s := Finset.univ) (fun i _ => h i t)
  simp at lo
  omega

#print axioms best_slab
end YangMills.Pacland.WilsonAnimals.SiteMoment
