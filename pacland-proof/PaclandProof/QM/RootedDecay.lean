import PaclandProof.QM.AnimalsBound

/-! Rooted connected supports, counted by summing the walk bounds before estimating.
The bound is independent of volume and preserves the original convergence threshold.
This file makes no identification of support weights with Wilson correlations. -/

namespace QM
open scoped BigOperators
universe u

theorem walk_length_sum_le (D m : ℕ) :
    (∑ i ∈ Finset.range (m + 1), D ^ i) ≤ (D + 1) ^ m := by
  induction m with
  | zero => simp
  | succ m ih =>
    rw [Finset.sum_range_succ, pow_succ (D + 1), mul_add, mul_one, add_comm]
    exact Nat.add_le_add
      (by rw [pow_succ]; exact Nat.mul_le_mul_right _ (Nat.pow_le_pow_left (Nat.le_succ _) _)) ih

/-- Count sets containing the first source. A second source only shrinks this family. -/
theorem rooted_support_count {V : Type u} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) [DecidableRel G.Adj] [Fintype G.edgeSet]
    (r : V) (D : ℕ) (hD : G.maxDegree ≤ D) (n : ℕ) :
    (Finset.univ.filter (fun S : Finset V =>
      r ∈ S ∧ (G.induce (S : Set V)).Connected ∧ S.card = n)).card ≤
      (D+1)^(2*(n-1)) := by
  classical
  let m := 2 * (n - 1)
  let W := (Finset.range (m+1)).biUnion (fun i => G.finsetWalkLength i r r)
  calc
    _ ≤ (W.image (fun w => w.support.toFinset)).card := by
      apply Finset.card_le_card
      intro S hS
      obtain ⟨hr, hc, hn⟩ := (Finset.mem_filter.mp hS).2
      obtain ⟨w, hw, hl⟩ := rooted_connected_subset_tour_gen G S hc r hr
      rw [hn] at hl
      refine Finset.mem_image.mpr ⟨w, ?_, ?_⟩
      · exact Finset.mem_biUnion.mpr ⟨w.length,
          Finset.mem_range.mpr (Nat.lt_succ_of_le hl), by simp [G.mem_finsetWalkLength_iff]⟩
      · ext x
        simpa only [List.mem_toFinset] using hw x
    _ ≤ W.card := Finset.card_image_le
    _ ≤ ∑ i ∈ Finset.range (m+1), (G.finsetWalkLength i r r).card :=
      Finset.card_biUnion_le
    _ ≤ ∑ i ∈ Finset.range (m+1), D ^ i := by
      exact Finset.sum_le_sum (fun i _ =>
        (walk_count_bound G r r i).trans (Nat.pow_le_pow_left hD i))
    _ ≤ _ := walk_length_sum_le D m

/-- Sum actual (possibly complex) weights, allowing zero outside the second source.
For applications with repeated polymers, w must already aggregate all terms on
each support, with the stated bound on that aggregate. -/
theorem rooted_support_tail {V : Type u} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) [DecidableRel G.Adj] [Fintype G.edgeSet]
    (r : V) (D : ℕ) (hD : G.maxDegree ≤ D) (C q : ℝ)
    (hC : 0 ≤ C) (hq : 0 ≤ q) (hconv : ((D : ℝ)+1)^2 * q < 1)
    (w : Finset V → ℂ)
    (hw : ∀ S : Finset V, r ∈ S → (G.induce (S : Set V)).Connected →
      ‖w S‖ ≤ C * q ^ S.card) (d : ℕ) :
    ‖∑' j : ℕ, ∑ S ∈ Finset.univ.filter (fun S : Finset V =>
      r ∈ S ∧ (G.induce (S : Set V)).Connected ∧ S.card = d+j+1), w S‖ ≤
      C * q * (((D : ℝ)+1)^2 * q)^d / (1 - ((D : ℝ)+1)^2 * q) := by
  let a : ℝ := ((D : ℝ)+1)^2 * q
  have ha : 0 ≤ a := mul_nonneg (sq_nonneg _) hq
  let F (j : ℕ) := Finset.univ.filter (fun S : Finset V =>
    r ∈ S ∧ (G.induce (S : Set V)).Connected ∧ S.card = d+j+1)
  have hpoint (j : ℕ) : ‖∑ S ∈ F j, w S‖ ≤ C*q*a^d * a^j := by
    have hcard : ((F j).card : ℝ) ≤ ((D : ℝ)+1)^(2*(d+j)) := by
      exact_mod_cast (rooted_support_count G r D hD (d+j+1))
    calc
      _ ≤ ∑ S ∈ F j, ‖w S‖ := norm_sum_le _ _
      _ ≤ ∑ _S ∈ F j, C * q^(d+j+1) := by
        apply Finset.sum_le_sum
        intro S hS
        obtain ⟨hr, hc, hn⟩ := (Finset.mem_filter.mp hS).2
        simpa only [hn] using hw S hr hc
      _ = ((F j).card : ℝ) * (C*q^(d+j+1)) := by rw [Finset.sum_const, nsmul_eq_mul]
      _ ≤ ((D : ℝ)+1)^(2*(d+j)) * (C*q^(d+j+1)) :=
        mul_le_mul_of_nonneg_right hcard (mul_nonneg hC (pow_nonneg hq _))
      _ = _ := by
        dsimp [a]
        rw [pow_mul, pow_succ q, pow_add, pow_add, mul_pow _ q d, mul_pow _ q j]
        ring
  have hgeom := (summable_geometric_of_lt_one ha hconv).mul_left (C*q*a^d)
  have habs := Summable.of_nonneg_of_le (fun j => norm_nonneg _) hpoint hgeom
  calc
    _ ≤ ∑' j : ℕ, ‖∑ S ∈ F j, w S‖ := norm_tsum_le_tsum_norm habs
    _ ≤ ∑' j : ℕ, C*q*a^d * a^j := habs.tsum_le_tsum hpoint hgeom
    _ = _ := by rw [tsum_mul_left, tsum_geometric_of_lt_one ha hconv, div_eq_mul_inv]

#print axioms rooted_support_count
#print axioms rooted_support_tail
end QM
