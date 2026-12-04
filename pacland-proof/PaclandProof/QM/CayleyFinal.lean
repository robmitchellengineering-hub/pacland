import Mathlib
import PaclandProof.QM.CayleyGeneral
import PaclandProof.QM.CayleyMatching

/-!
# The general Cayley identity `det A = (Pf A)²` — the final assembly

Assembling the already-landed ingredients (`CayleyGeneral`: the odd-cycle cancellation via
`reverseZeroCycle`; `CayleyMatching`: the matching structure) into `det A = (pfaffian m A)²` for every
even-dimensional antisymmetric matrix. Done incrementally, one lemma per rung:

1. `det_eq_sum_fixedPointFree` — the Leibniz sum restricts to fixed-point-free permutations (a fixed
   point contributes `A i i = 0`).
2. (odd-cycle cancellation) — fixed-point-free permutations with an odd cycle cancel in pairs via
   `reverseZeroCycle`.
3. (even-cycle ↔ matchings) — the remaining all-even-cycle permutations pair into matchings, squaring
   the sum.
4. `det_eq_pfaffian_sq` — the final assembly.
-/

open Matrix
open scoped BigOperators
open Classical

noncomputable section

namespace QM

/-- **Step 1: fixed points vanish.** The determinant Leibniz sum (`det_apply'`) over all permutations
equals the sum over fixed-point-free permutations: a permutation with a fixed point `i` carries a factor
`A i i`, which is `0` by antisymmetry (`antisymm_diagonal_eq_zero`). -/
theorem det_eq_sum_fixedPointFree {n : ℕ} (A : Matrix (Fin n) (Fin n) ℂ) (hA : A.transpose = -A) :
    Matrix.det A = ∑ σ : Equiv.Perm (Fin n), if (∀ i, σ i ≠ i) then ((Equiv.Perm.sign σ : ℤ) : ℂ) * ∏ i, A (σ i) i else 0 := by
  rw [Matrix.det_apply']
  apply Finset.sum_congr rfl
  intro σ hσ
  by_cases h : ∀ i, σ i ≠ i
  · simp [h]
  · have hfix : ∃ i, σ i = i := by
      simpa using not_forall.mp h
    rcases hfix with ⟨i, hi⟩
    have hii : A i i = 0 := antisymm_diagonal_eq_zero A hA i
    have hterm : (∏ x : Fin n, A (σ x) x) = 0 := by
      have hi' : A (σ i) i = 0 := by rw [hi, hii]
      exact Finset.prod_eq_zero (Finset.mem_univ i) hi'
    simp [h, hterm]

/-- **Step 2 helper**: `reverseZeroCycle` preserves the odd-cycle-at-zero + fixed-point-free
condition, so it is an involution on the set being summed. -/
lemma reverseZeroCycle_mem_of_mem {n : ℕ} (σ : Equiv.Perm (Fin (n + 1)))
    (hfree : ∀ i, σ i ≠ i) (hodd : Odd (σ.cycleOf 0).support.card) :
    (∀ i, (reverseZeroCycle σ) i ≠ i) ∧ Odd ((reverseZeroCycle σ).cycleOf 0).support.card := by
  have h0 : σ 0 ≠ 0 := hfree 0
  constructor
  · intro i
    have hs : (reverseZeroCycle σ).support = σ.support := reverseZeroCycle_support σ h0
    exact Equiv.Perm.mem_support.mp (by rw [hs]; exact Equiv.Perm.mem_support.mpr (hfree i))
  · rw [reverseZeroCycle_cycleOf_zero σ h0]
    simpa [Equiv.Perm.support_inv] using hodd

/-- **Step 2**: fixed-point-free permutations with an odd cycle at `0` cancel in pairs under
`reverseZeroCycle`, so their Leibniz terms sum to zero. -/
theorem sum_fpf_term_eq_zero_of_odd_cycle_zero {n : ℕ} (A : Matrix (Fin (n + 1)) (Fin (n + 1)) ℂ)
    (hA : A.transpose = -A) :
    ∑ σ : Equiv.Perm (Fin (n + 1)) with ((∀ i, σ i ≠ i) ∧ Odd (σ.cycleOf 0).support.card),
      ((Equiv.Perm.sign σ : ℤ) : ℂ) * ∏ i, A (σ i) i = 0 := by
  let s : Finset (Equiv.Perm (Fin (n + 1))) := Finset.filter (fun σ => (∀ i, σ i ≠ i) ∧ Odd (σ.cycleOf 0).support.card) Finset.univ
  let f : Equiv.Perm (Fin (n + 1)) → ℂ := fun σ => ((Equiv.Perm.sign σ : ℤ) : ℂ) * ∏ i, A (σ i) i
  change ∑ σ ∈ s, f σ = 0
  refine Finset.sum_involution (s := s) (f := f)
    (g := fun σ _ => reverseZeroCycle σ)
    (fun σ hσ => ?_)
    (fun σ hσ _ => ?_)
    (fun σ hσ => ?_)
    (fun σ hσ => ?_)
  · -- f σ + f (reverseZeroCycle σ) = 0
    have hcond : (∀ i, σ i ≠ i) ∧ Odd (σ.cycleOf 0).support.card := Finset.mem_filter.mp hσ |>.2
    have hneg := reverseZeroCycle_term_neg_univ σ A hA (hcond.1 0) hcond.1 hcond.2
    change ((Equiv.Perm.sign σ : ℤ) : ℂ) * ∏ i, A (σ i) i + ((Equiv.Perm.sign (reverseZeroCycle σ) : ℤ) : ℂ) * ∏ i, A ((reverseZeroCycle σ) i) i = 0
    rw [hneg]
    ring
  · -- reverseZeroCycle σ ≠ σ
    have hcond : (∀ i, σ i ≠ i) ∧ Odd (σ.cycleOf 0).support.card := Finset.mem_filter.mp hσ |>.2
    exact reverseZeroCycle_ne_self σ (hcond.1 0) hcond.2
  · -- reverseZeroCycle σ ∈ s
    have hcond : (∀ i, σ i ≠ i) ∧ Odd (σ.cycleOf 0).support.card := Finset.mem_filter.mp hσ |>.2
    exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, reverseZeroCycle_mem_of_mem σ hcond.1 hcond.2⟩
  · -- reverseZeroCycle (reverseZeroCycle σ) = σ
    have hcond : (∀ i, σ i ≠ i) ∧ Odd (σ.cycleOf 0).support.card := Finset.mem_filter.mp hσ |>.2
    exact reverseZeroCycle_involution σ (hcond.1 0)

/-- **Pairing**: for a fixed-point-free involution `τ`, the product over all indices pairs up into the
product over the upper representatives of the two members of each edge. -/
lemma prod_eq_prod_pair_of_matching {m : ℕ} (τ : Equiv.Perm (Fin (2 * m))) (hm : IsMatching τ)
    (f : Fin (2 * m) → ℂ) :
    (∏ i : Fin (2 * m), f i) = ∏ i ∈ matchingUpperSupport τ, (f i * f (τ i)) := by
  let upper := matchingUpperSupport τ
  have hττ : ∀ i, τ (τ i) = i := fun i => by
    simpa [Equiv.Perm.mul_apply, pow_two] using congrFun (congrArg Equiv.toFun hm.1) i
  have hcompl : upperᶜ = upper.image τ := by
    ext i
    constructor
    · intro hi
      have hnot : ¬ (i < τ i) := by simpa [upper, matchingUpperSupport] using hi
      have hlt : τ i < i := lt_of_le_of_ne (le_of_not_gt hnot) (hm.2 i)
      refine Finset.mem_image.mpr ⟨τ i, ?_, ?_⟩
      · simpa [upper, matchingUpperSupport, hττ i] using hlt
      · exact hττ i
    · intro hi
      rcases Finset.mem_image.mp hi with ⟨j, hju, hj⟩
      have hnot : ¬ (i < τ i) := by
        intro hiu
        have hji : j < i := by simpa [upper, matchingUpperSupport, hj] using hju
        have hij : i < j := by
          have hτi : τ i = j := by rw [← hj]; exact hττ j
          simpa [hτi] using hiu
        omega
      simpa [upper, matchingUpperSupport] using hnot
  have hsplit : (∏ i : Fin (2 * m), f i) = (∏ i ∈ upper, f i) * (∏ i ∈ upperᶜ, f i) := by
    simpa using (Finset.prod_mul_prod_compl (s := upper) f).symm
  rw [hsplit]
  rw [hcompl]
  rw [Finset.prod_image (by intro i hi j hj h; exact Equiv.injective τ h)]
  rw [← Finset.prod_mul_distrib]


/-- The complement of the upper support of a matching is exactly its image under `τ` (the lower
representatives). -/
lemma matchingUpperSupport_compl_eq_image {m : ℕ} (τ : Equiv.Perm (Fin (2 * m))) (hm : IsMatching τ) :
    (matchingUpperSupport τ)ᶜ = (matchingUpperSupport τ).image τ := by
  ext i
  constructor
  · intro hi
    have hnot : ¬ (i < τ i) := by simpa [matchingUpperSupport] using hi
    have hlt : τ i < i := lt_of_le_of_ne (le_of_not_gt hnot) (hm.2 i)
    refine Finset.mem_image.mpr ⟨τ i, ?_, ?_⟩
    · have hττ : τ (τ i) = i := by
        simpa [Equiv.Perm.mul_apply, pow_two] using congrFun (congrArg Equiv.toFun hm.1) i
      simpa [matchingUpperSupport, hττ] using hlt
    · simpa [Equiv.Perm.mul_apply, pow_two] using congrFun (congrArg Equiv.toFun hm.1) i
  · intro hi
    rcases Finset.mem_image.mp hi with ⟨j, hju, hj⟩
    have hnot : ¬ (i < τ i) := by
      intro hiu
      have hji : j < i := by simpa [matchingUpperSupport, hj] using hju
      have hτj : τ (τ j) = j := by
        simpa [Equiv.Perm.mul_apply, pow_two] using congrFun (congrArg Equiv.toFun hm.1) j
      have hτi : τ i = j := by rw [← hj]; exact hτj
      have hij : i < j := by simpa [hτi] using hiu
      omega
    simpa [matchingUpperSupport] using hnot

/-- The upper support of a matching on `Fin (2m)` has `m` elements (one per edge). -/
lemma matchingUpperSupport_card_eq {m : ℕ} (τ : Equiv.Perm (Fin (2 * m))) (hm : IsMatching τ) :
    (matchingUpperSupport τ).card = m := by
  have hcompl := matchingUpperSupport_compl_eq_image τ hm
  have hcard_img : ((matchingUpperSupport τ).image τ).card = (matchingUpperSupport τ).card :=
    Finset.card_image_of_injective _ (Equiv.injective τ)
  have hcompl_card : (matchingUpperSupport τ)ᶜ.card = (matchingUpperSupport τ).card := by
    simpa [hcompl] using hcard_img
  have h' : (matchingUpperSupport τ).card + (matchingUpperSupport τ)ᶜ.card = 2 * m := by
    rw [Finset.card_add_card_compl]
    simp
  have h : (matchingUpperSupport τ).card + (matchingUpperSupport τ).card = 2 * m := by
    simpa [hcompl_card] using h'
  nlinarith

/-- **Step 3 ingredient**: the determinant's Leibniz term for a perfect matching `τ` equals the product
of the squared upper entries — the sign `(-1)^m` cancels the `(-1)^m` from the antisymmetric pair factors. -/
theorem detTerm_matching_eq_prod_sq {m : ℕ} (A : Matrix (Fin (2 * m)) (Fin (2 * m)) ℂ) (hA : A.transpose = -A)
    (τ : Equiv.Perm (Fin (2 * m))) (hm : IsMatching τ) :
    ((Equiv.Perm.sign τ : ℤ) : ℂ) * ∏ i, A (τ i) i = ∏ i ∈ matchingUpperSupport τ, (A i (τ i)) ^ 2 := by
  have hsign : ((Equiv.Perm.sign τ : ℤ) : ℂ) = (-1 : ℂ) ^ m := by
    rw [sign_fixedPointFree_involution τ hm.1 hm.2]
    norm_num [Int.cast_pow]
  have hantisymm : ∀ i j, A i j = - A j i := fun i j => congrFun (congrFun hA j) i
  have hττ : ∀ i, τ (τ i) = i := fun i => by
    simpa [Equiv.Perm.mul_apply, pow_two] using congrFun (congrArg Equiv.toFun hm.1) i
  have hcard := matchingUpperSupport_card_eq τ hm
  calc
    ((Equiv.Perm.sign τ : ℤ) : ℂ) * ∏ i, A (τ i) i
        = (-1 : ℂ)^m * ∏ i, A (τ i) i := by rw [hsign]
    _ = (-1 : ℂ)^m * (∏ i ∈ matchingUpperSupport τ, (A (τ i) i * A (τ (τ i)) (τ i))) := by
          rw [prod_eq_prod_pair_of_matching τ hm (fun i => A (τ i) i)]
    _ = (-1 : ℂ)^m * (∏ i ∈ matchingUpperSupport τ, (A (τ i) i * A i (τ i))) := by
          congr 1
          apply Finset.prod_congr rfl
          intro i hi
          rw [hττ i]
    _ = (-1 : ℂ)^m * (∏ i ∈ matchingUpperSupport τ, (-(A i (τ i)) * A i (τ i))) := by
          congr 1
          apply Finset.prod_congr rfl
          intro i hi
          rw [hantisymm (τ i) i]
    _ = (-1 : ℂ)^m * (∏ i ∈ matchingUpperSupport τ, (-(A i (τ i)) ^ 2)) := by
          congr 1
          apply Finset.prod_congr rfl
          intro i hi
          ring
    _ = (-1 : ℂ)^m * ((-1 : ℂ)^m * ∏ i ∈ matchingUpperSupport τ, (A i (τ i)) ^ 2) := by
          congr 1
          calc
            (∏ i ∈ matchingUpperSupport τ, (-(A i (τ i)) ^ 2))
                = ∏ i ∈ matchingUpperSupport τ, ((-1 : ℂ) * (A i (τ i)) ^ 2) := by
                  apply Finset.prod_congr rfl
                  intro i hi
                  ring
            _ = (∏ i ∈ matchingUpperSupport τ, (-1 : ℂ)) * (∏ i ∈ matchingUpperSupport τ, (A i (τ i)) ^ 2) := by
                  rw [Finset.prod_mul_distrib]
            _ = (-1 : ℂ)^m * (∏ i ∈ matchingUpperSupport τ, (A i (τ i)) ^ 2) := by
                  rw [Finset.prod_const, hcard]
    _ = ∏ i ∈ matchingUpperSupport τ, (A i (τ i)) ^ 2 := by
          have hneg : (-1 : ℂ)^m * (-1 : ℂ)^m = 1 := by
            rw [← mul_pow]
            norm_num
          rw [← mul_assoc, hneg, one_mul]


/-- The **crossing number** of a matching: pairs of upper reps `i < j` whose edges `(i, τ i)` and
`(j, τ j)` cross, i.e. `i < j < τ i < τ j`. This is the correct sign exponent for the Pfaffian
(the tower's `matchingCrossings` counts the weaker `i < j < τ i`, the containment count, which gives
the wrong sign for nested edges). -/
def crossingCount {m : ℕ} (τ : Equiv.Perm (Fin (2 * m))) : ℕ :=
  ((matchingUpperSupport τ).product (matchingUpperSupport τ)).filter
    (fun p => p.1 < p.2 ∧ p.2 < τ p.1 ∧ τ p.1 < τ p.2) |>.card

/-- The **shuffle sign** of a matching: `(-1)^crossings`. -/
def shuffleSign {m : ℕ} (τ : Equiv.Perm (Fin (2 * m))) (hm : IsMatching τ) : ℤ :=
  (-1 : ℤ) ^ crossingCount τ

/-- The signed Pfaffian term of a matching: the shuffle sign times the product over the upper edges. -/
def pfaffianTerm {m : ℕ} (A : Matrix (Fin (2 * m)) (Fin (2 * m)) ℂ) (τ : Equiv.Perm (Fin (2 * m)))
    (hm : IsMatching τ) : ℂ :=
  (shuffleSign τ hm : ℂ) * ∏ i ∈ matchingUpperSupport τ, A i (τ i)

/-- The transposition `(0 1)` on `Fin (2*1)` is a matching. -/
lemma swap01_isMatching : IsMatching (Equiv.swap (0 : Fin (2 * 1)) 1) := by
  constructor
  · ext i
    fin_cases i <;> rfl
  · intro i
    fin_cases i <;> norm_num

/-- The 2×2 matching has crossing number 0 (a single edge cannot cross anything). -/
lemma crossingCount_zero_of_two : crossingCount (m := 1) (Equiv.swap (0 : Fin (2 * 1)) 1) = 0 := by
  decide

/-- `IsMatching` is decidable: a finite computation on the permutation. This makes the sum over
matchings (a `Finset`/`Fintype` over the subtype) computable, clearing the tooling blocker for the
matching-sum induction. -/
instance decidableIsMatching {n : ℕ} (τ : Equiv.Perm (Fin n)) : Decidable (IsMatching τ) := by
  unfold IsMatching
  infer_instance

/-- **Base case of the matching-sum = pfaffian**: for `m = 0` both sides are `1`. -/
theorem pfaffian_zero_eq_matching_sum (A : Matrix (Fin 0) (Fin 0) ℂ) :
    pfaffian 0 A = ∑ τ : Equiv.Perm (Fin 0), if h : IsMatching τ then pfaffianTerm (m := 0) A τ h else 0 := by
  have hcard : ({x ∈ ({1} : Finset (Equiv.Perm (Fin 0))) | IsMatching x}.card = 1) := by decide
  simp [pfaffian, pfaffianTerm, shuffleSign, crossingCount, matchingUpperSupport, hcard]

/-- A fixed-point-free involution on a finite set pairs its elements, so the set has even
cardinality. This is the combinatorial heart of the shuffle-sign factorization: the edges strictly
between `0` and its partner `τ 0` that stay inside `{0, …, τ 0}` come in `τ`-pairs, hence an even
number, so the *crossing* edges have the same parity as `(τ 0).val - 1`. -/
lemma card_even_of_fixedPointFree_involution {α : Type*} [LinearOrder α] [Fintype α] [DecidableEq α]
    (s : Finset α) (τ : α → α)
    (hτ_mem : ∀ i ∈ s, τ i ∈ s) (hτ_invol : ∀ i ∈ s, τ (τ i) = i) (hτ_ne : ∀ i ∈ s, τ i ≠ i) :
    Even s.card := by
  let upper := s.filter (fun i => i < τ i)
  have hcompl : s = upper ∪ upper.image τ := by
    ext i
    constructor
    · intro hi
      rw [Finset.mem_union]
      by_cases hlt : i < τ i
      · left
        simp [upper, hlt, hi]
      · have hne : τ i < i := lt_of_le_of_ne (le_of_not_gt hlt) (hτ_ne i hi)
        right
        refine Finset.mem_image.mpr ⟨τ i, ?_, ?_⟩
        · simp [upper, hτ_invol i hi]
          exact ⟨hτ_mem i hi, hne⟩
        · exact hτ_invol i hi
    · intro hi
      rw [Finset.mem_union] at hi
      rcases hi with hi | hi
      · exact (Finset.mem_filter.mp hi).1
      · rcases Finset.mem_image.mp hi with ⟨j, hju, hj⟩
        rw [← hj]
        exact hτ_mem j (Finset.mem_filter.mp hju).1
  have hdisj : Disjoint upper (upper.image τ) := by
    rw [Finset.disjoint_left]
    intro i hi hli
    rcases Finset.mem_image.mp hli with ⟨j, hju, hj⟩
    have hiu : i < τ i := (Finset.mem_filter.mp hi).2
    have hju' : j < τ j := (Finset.mem_filter.mp hju).2
    have hji : j < i := by simpa [hj] using hju'
    have hij : i < j := by
      have hτi : τ i = j := by rw [← hj]; exact hτ_invol j (Finset.mem_filter.mp hju).1
      simpa [hτi] using hiu
    exact (lt_asymm hij hji)
  have hcard_img : (upper.image τ).card = upper.card := by
    exact Finset.card_image_of_injOn (s := upper) (f := τ) (by
      intro a ha b hb h
      have ha' := hτ_invol a (Finset.mem_filter.mp ha).1
      have hb' := hτ_invol b (Finset.mem_filter.mp hb).1
      rw [← ha', h, hb'])
  have hcard_total : s.card = upper.card + (upper.image τ).card := by
    rw [hcompl]
    exact Finset.card_union_of_disjoint hdisj
  rw [hcard_total, hcard_img, ← two_mul]
  exact even_two_mul upper.card

/-- **Sign-factorization**: the number of edges crossing `(0, τ 0)` has the same parity as
`(τ 0).val - 1`. -/
lemma crossings_of_zero_edge_even_sub {m : ℕ} (τ : Equiv.Perm (Fin (2 * (m + 1)))) (hm : IsMatching τ) :
    Even ((τ 0).val - 1 - ((Finset.univ : Finset (Fin (2 * (m + 1)))).filter
      (fun i => 0 < i ∧ i < τ 0 ∧ τ 0 < τ i)).card) := by
  let self_pairs := (Finset.univ : Finset (Fin (2 * (m + 1)))).filter (fun i => 0 < i ∧ i < τ 0 ∧ τ i < τ 0)
  let crossings := (Finset.univ : Finset (Fin (2 * (m + 1)))).filter (fun i => 0 < i ∧ i < τ 0 ∧ τ 0 < τ i)
  have hττ : ∀ i, τ (τ i) = i := fun i => by
    simpa [Equiv.Perm.mul_apply, pow_two] using congrFun (congrArg Equiv.toFun hm.1) i
  have h_even_self : Even self_pairs.card := by
    apply card_even_of_fixedPointFree_involution (s := self_pairs) (τ := fun i => τ i)
    · intro i hi
      have h0 : 0 < i := (Finset.mem_filter.mp hi).2.1
      have hlt : i < τ 0 := (Finset.mem_filter.mp hi).2.2.1
      have hτi : τ i < τ 0 := (Finset.mem_filter.mp hi).2.2.2
      rw [Finset.mem_filter]
      constructor
      · simp
      · constructor
        · have hτi0 : τ i ≠ 0 := by
            intro hz
            have hi : i = τ 0 := by rw [← hττ i, hz]
            exact (lt_irrefl (τ 0)) (by simpa [hi] using hlt)
          exact lt_of_le_of_ne (Nat.zero_le _) (by intro hz; exact hτi0 (Eq.symm hz))
        · constructor
          · exact hτi
          · rw [hττ i]; exact hlt
    · intro i hi
      exact hττ i
    · intro i hi
      exact hm.2 i
  have hpartition : (Finset.univ : Finset (Fin (2 * (m + 1)))).filter (fun i => 0 < i ∧ i < τ 0) = self_pairs ∪ crossings := by
    ext i
    simp only [self_pairs, crossings, Finset.mem_filter, Finset.mem_union]
    constructor
    · intro h
      have h0 : 0 < i := h.2.1
      have hlt : i < τ 0 := h.2.2
      by_cases hτi : τ i < τ 0
      · left; exact ⟨h.1, h0, hlt, hτi⟩
      · have hne : τ i ≠ τ 0 := by
          intro h
          have : i = 0 := by rw [← hττ i, h, hττ 0]
          exact (ne_of_gt h0) this
        have hτ0 : τ 0 < τ i := lt_of_le_of_ne (le_of_not_gt hτi) (Ne.symm hne)
        right; exact ⟨h.1, h0, hlt, hτ0⟩
    · intro h
      rcases h with h | h
      · exact ⟨h.1, h.2.1, h.2.2.1⟩
      · exact ⟨h.1, h.2.1, h.2.2.1⟩
  have hdisj : Disjoint self_pairs crossings := by
    rw [Finset.disjoint_left]
    intro i hi hli
    have hτi_lt : τ i < τ 0 := (Finset.mem_filter.mp hi).2.2.2
    have hτi_gt : τ 0 < τ i := (Finset.mem_filter.mp hli).2.2.2
    exact (not_lt_of_ge (le_of_lt hτi_lt)) hτi_gt
  have hcount : ((Finset.univ : Finset (Fin (2 * (m + 1)))).filter (fun i => 0 < i ∧ i < τ 0)).card = self_pairs.card + crossings.card := by
    rw [hpartition]
    rw [Finset.card_union_of_disjoint hdisj]
  have hinterval : ((Finset.univ : Finset (Fin (2 * (m + 1)))).filter (fun i => 0 < i ∧ i < τ 0)).card = (τ 0).val - 1 := by
    rw [show (Finset.univ : Finset (Fin (2 * (m + 1)))).filter (fun i => 0 < i ∧ i < τ 0)
        = Finset.Ioo (0 : Fin (2 * (m + 1))) (τ 0) by
      ext i
      simp]
    simp
  have htotal : self_pairs.card + crossings.card = (τ 0).val - 1 := by
    rw [← hcount, hinterval]
  change Even ((τ 0).val - 1 - crossings.card)
  have hsub : (τ 0).val - 1 - crossings.card = self_pairs.card := by omega
  rw [hsub]
  exact h_even_self

/-- The reindexing map of the recursive `pfaffian (m+1)`: sends `Fin (2*m)` into `Fin (2*(m+1))`
by skipping both `0` and `Fin.succ j`. -/
def reindexMap {m : ℕ} (j : Fin (2 * m + 1)) (i : Fin (2 * m)) : Fin (2 * (m + 1)) :=
  Fin.succAbove (Fin.succ j) (Fin.succ i)

/-- `reindexMap` is injective: it composes the injective `Fin.succ` and the injective
`Fin.succAbove (Fin.succ j)`. -/
lemma reindexMap_injective {m : ℕ} (j : Fin (2 * m + 1)) :
    Function.Injective (reindexMap (m := m) j) := by
  intro a b h
  exact Fin.succ_injective _ (Fin.succAbove_right_injective h)

/-- `reindexMap` never hits `0`. -/
lemma reindexMap_ne_zero {m : ℕ} (j : Fin (2 * m + 1)) (i : Fin (2 * m)) :
    reindexMap (m := m) j i ≠ 0 := by
  rw [reindexMap]
  intro h
  have h0 : Fin.succAbove (Fin.succ j) 0 = 0 := by
    rw [Fin.succAbove_of_castSucc_lt (Fin.succ j) 0 (Fin.succ_pos j)]
    rfl
  have h' : Fin.succAbove (Fin.succ j) (Fin.succ i) = Fin.succAbove (Fin.succ j) 0 := by
    rw [h, h0]
  exact Fin.succ_ne_zero i (Fin.succAbove_right_injective h')

/-- `reindexMap` never hits `Fin.succ j`. -/
lemma reindexMap_ne_succ {m : ℕ} (j : Fin (2 * m + 1)) (i : Fin (2 * m)) :
    reindexMap (m := m) j i ≠ Fin.succ j := by
  rw [reindexMap]
  have hrange := Fin.range_succAbove (Fin.succ j)
  have hmem : reindexMap (m := m) j i ∈ Set.range (Fin.succAbove (Fin.succ j)) := by
    rw [reindexMap]
    exact ⟨Fin.succ i, rfl⟩
  rw [hrange] at hmem
  exact hmem

/-- **The reindexing bijection** `Fin (2*m) ≃ {i // i ≠ 0 ∧ i ≠ Fin.succ j}` used by the
matching-sum induction: the two removed points are exactly `0` and `Fin.succ j`. -/
noncomputable def reindexEquiv {m : ℕ} (j : Fin (2 * m + 1)) :
    Fin (2 * m) ≃ {i : Fin (2 * (m + 1)) // i ≠ 0 ∧ i ≠ Fin.succ j} := by
  refine Equiv.ofBijective (fun i : Fin (2 * m) =>
    ⟨reindexMap (m := m) j i, reindexMap_ne_zero j i, reindexMap_ne_succ j i⟩) ?_
  constructor
  · intro a b hab
    exact reindexMap_injective j (Subtype.ext_iff.mp hab)
  · intro x
    let y : Fin (2 * m + 1) := Fin.predAbove j x.1
    have hy0 : y ≠ 0 := by
      intro hy
      have hsucc : Fin.succAbove (Fin.succ j) y = x.1 := by
        exact Fin.succ_succAbove_predAbove (p := j) (i := x.1) x.2.2
      have : x.1 = 0 := by
        rw [← hsucc, hy]
        simp [Fin.succAbove, Fin.succ_pos j]
      exact x.2.1 this
    let i : Fin (2 * m) := Fin.pred y hy0
    refine ⟨i, ?_⟩
    refine Subtype.ext ?_
    change Fin.succAbove (Fin.succ j) (Fin.succ i) = x.1
    have hsucc_i : Fin.succ i = y := Fin.succ_pred y hy0
    rw [hsucc_i]
    exact Fin.succ_succAbove_predAbove (p := j) (i := x.1) x.2.2

/-- For a matching, `0` is always in the upper support (its partner `τ 0` is `≠ 0`, hence `0 < τ 0`). -/
lemma upper_mem_zero {m : ℕ} (τ : Equiv.Perm (Fin (2 * (m + 1)))) (hm : IsMatching τ) :
    (0 : Fin (2 * (m + 1))) ∈ matchingUpperSupport τ := by
  rw [matchingUpperSupport]
  simp [Fin.pos_iff_ne_zero.mpr (hm.2 0)]

/-- The Pfaffian term factors out the edge `(0, τ 0)`: the `A 0 (τ 0)` factor and the product over the
remaining upper edges. This is the first half of the matching-sum induction step. -/
lemma pfaffianTerm_factor_zero {m : ℕ} (A : Matrix (Fin (2 * (m + 1))) (Fin (2 * (m + 1))) ℂ)
    (τ : Equiv.Perm (Fin (2 * (m + 1)))) (hm : IsMatching τ) :
    pfaffianTerm A τ hm = (shuffleSign τ hm : ℂ) * A 0 (τ 0) *
      (∏ i ∈ (matchingUpperSupport τ).erase 0, A i (τ i)) := by
  rw [pfaffianTerm]
  rw [← Finset.mul_prod_erase (matchingUpperSupport τ) (fun i => A i (τ i)) (upper_mem_zero τ hm)]
  ring

/-- The crossing condition on a pair of upper reps: `i < j < τ i < τ j`. -/
def crossingPred {m : ℕ} (τ : Equiv.Perm (Fin (2 * (m + 1)))) (p : Fin (2 * (m + 1)) × Fin (2 * (m + 1))) : Prop :=
  p.1 < p.2 ∧ p.2 < τ p.1 ∧ τ p.1 < τ p.2

/-- The crossings of a matching that do not involve the edge `(0, τ 0)`. -/
def crossingCountRest {m : ℕ} (τ : Equiv.Perm (Fin (2 * (m + 1)))) : ℕ :=
  (Finset.filter (crossingPred τ) (Finset.product ((matchingUpperSupport τ).erase 0) ((matchingUpperSupport τ).erase 0))).card

/-- The crossing pairs `(p.1, p.2)` with `p.1 = 0` are exactly `{0} ×ˢ` the zero-crossing indices. -/
lemma filter_crossing_zero_eq {m : ℕ} (τ : Equiv.Perm (Fin (2 * (m + 1)))) (hm : IsMatching τ) :
    Finset.filter (fun p => p.1 = 0) (Finset.filter (crossingPred τ) (Finset.product (matchingUpperSupport τ) (matchingUpperSupport τ)))
      = Finset.product ({0} : Finset (Fin (2 * (m + 1))))
          (Finset.filter (fun i => 0 < i ∧ i < τ 0 ∧ τ 0 < τ i) (Finset.univ : Finset (Fin (2 * (m + 1))))) := by
  have hzero : (0 : Fin (2 * (m + 1))) ∈ matchingUpperSupport τ := upper_mem_zero τ hm
  ext p
  simp only [Finset.mem_filter, Finset.mem_product, Finset.mem_singleton, Finset.product_eq_sprod, crossingPred]
  constructor
  · intro h
    rcases h with ⟨⟨hprod, hP⟩, h10⟩
    exact ⟨h10, by simpa [h10] using hP⟩
  · intro h
    rcases h with ⟨h10, hP⟩
    rcases hP with ⟨hu, hrest⟩
    rcases hrest with ⟨h01, h12, h21⟩
    exact ⟨⟨⟨by simpa [h10] using hzero, by simpa [matchingUpperSupport] using (lt_trans h12 h21)⟩,
      by simpa [h10] using ⟨h01, h12, h21⟩⟩, h10⟩

/-- The crossing pairs with `p.1 ≠ 0` are exactly the pairs of non-zero upper reps satisfying the
crossing condition. -/
lemma filter_crossing_ne_zero_eq {m : ℕ} (τ : Equiv.Perm (Fin (2 * (m + 1)))) :
    Finset.filter (fun p => p.1 ≠ 0) (Finset.filter (crossingPred τ) (Finset.product (matchingUpperSupport τ) (matchingUpperSupport τ)))
      = Finset.filter (crossingPred τ) (Finset.product ((matchingUpperSupport τ).erase 0) ((matchingUpperSupport τ).erase 0)) := by
  ext p
  aesop (add simp [Finset.mem_filter, Finset.mem_product, Finset.mem_erase, crossingPred, lt_trans])

/-- **Crossing-count decomposition**: crossings split into those through `0` and the rest. -/
lemma crossingCount_decomp {m : ℕ} (τ : Equiv.Perm (Fin (2 * (m + 1)))) (hm : IsMatching τ) :
    crossingCount τ = ((Finset.univ : Finset (Fin (2 * (m + 1)))).filter (fun i => 0 < i ∧ i < τ 0 ∧ τ 0 < τ i)).card + crossingCountRest τ := by
  let C := ((matchingUpperSupport τ).product (matchingUpperSupport τ)).filter (crossingPred τ)
  have hsplit : C = Finset.filter (fun p => p.1 = 0) C ∪ Finset.filter (fun p => p.1 ≠ 0) C := by
    ext p
    simp only [C, Finset.mem_filter, Finset.mem_union]
    by_cases h : p.1 = 0 <;> simp [h]
  have hdisj : Disjoint (Finset.filter (fun p => p.1 = 0) C) (Finset.filter (fun p => p.1 ≠ 0) C) := by
    rw [Finset.disjoint_left]
    intro p hp1 hp2
    exact (Finset.mem_filter.mp hp2).2 (Finset.mem_filter.mp hp1).2
  calc
    crossingCount τ = C.card := by
      apply congrArg Finset.card
      ext p
      simp [crossingCount, C, crossingPred]
    _ = (Finset.filter (fun p => p.1 = 0) C ∪ Finset.filter (fun p => p.1 ≠ 0) C).card := congrArg Finset.card hsplit
    _ = (Finset.filter (fun p => p.1 = 0) C).card + (Finset.filter (fun p => p.1 ≠ 0) C).card := Finset.card_union_of_disjoint hdisj
    _ = ((Finset.univ : Finset (Fin (2 * (m + 1)))).filter (fun i => 0 < i ∧ i < τ 0 ∧ τ 0 < τ i)).card + crossingCountRest τ := by
      rw [show Finset.filter (fun p => p.1 = 0) C = ({0} : Finset (Fin (2 * (m + 1)))).product
          ((Finset.univ : Finset (Fin (2 * (m + 1)))).filter (fun i => 0 < i ∧ i < τ 0 ∧ τ 0 < τ i)) by
        simpa [C, crossingPred] using filter_crossing_zero_eq τ hm]
      rw [show Finset.filter (fun p => p.1 ≠ 0) C = Finset.filter (crossingPred τ) (Finset.product ((matchingUpperSupport τ).erase 0) ((matchingUpperSupport τ).erase 0)) by
        simpa [C, crossingPred] using filter_crossing_ne_zero_eq τ]
      simp [Finset.card_product, crossingCountRest]

/-- `(-1)^a = (-1)^b` whenever `a - b` is even (with `b ≤ a`): `a = b + 2k`, and `(-1)^(2k) = 1`. -/
lemma neg_one_pow_eq_of_even_sub {a b : ℕ} (h : Even (a - b)) (hle : b ≤ a) :
    (-1 : ℤ) ^ a = (-1 : ℤ) ^ b := by
  rcases h with ⟨k, hk⟩
  have hEq : a = b + 2 * k := by omega
  rw [hEq, pow_add, pow_mul]
  simp

/-- **Sign factorization** (parity form): the shuffle sign splits as `(-1)^((τ 0).val - 1)` times
`(-1)^crossingCountRest` — the crossing count through `(0, τ 0)` has parity `(τ 0).val - 1` (by
`crossings_of_zero_edge_even_sub`), matching the `(-1)^j` in the recursive `pfaffian (m+1)`. -/
lemma shuffleSign_eq_neg_one_pow_mul {m : ℕ} (τ : Equiv.Perm (Fin (2 * (m + 1)))) (hm : IsMatching τ) :
    shuffleSign τ hm = (-1 : ℤ) ^ ((τ 0).val - 1) * (-1 : ℤ) ^ crossingCountRest τ := by
  unfold shuffleSign crossingCountRest
  rw [crossingCount_decomp τ hm]
  rw [pow_add]
  have hle : ((Finset.univ : Finset (Fin (2 * (m + 1)))).filter (fun i => 0 < i ∧ i < τ 0 ∧ τ 0 < τ i)).card ≤ (τ 0).val - 1 := by
    have hsub : ((Finset.univ : Finset (Fin (2 * (m + 1)))).filter (fun i => 0 < i ∧ i < τ 0 ∧ τ 0 < τ i))
        ⊆ ((Finset.univ : Finset (Fin (2 * (m + 1)))).filter (fun i => 0 < i ∧ i < τ 0)) := by
      intro i hi
      simpa [Finset.mem_filter, Finset.mem_univ] using ⟨(Finset.mem_filter.mp hi).2.1, (Finset.mem_filter.mp hi).2.2.1⟩
    have hcard : ((Finset.univ : Finset (Fin (2 * (m + 1)))).filter (fun i => 0 < i ∧ i < τ 0)).card = (τ 0).val - 1 := by
      rw [show (Finset.univ : Finset (Fin (2 * (m + 1)))).filter (fun i => 0 < i ∧ i < τ 0)
          = Finset.Ioo (0 : Fin (2 * (m + 1))) (τ 0) by
        ext i
        simp]
      simp
    exact (Finset.card_le_card hsub).trans_eq hcard
  simp [crossingCountRest, neg_one_pow_eq_of_even_sub (crossings_of_zero_edge_even_sub τ hm) hle]

/-- `reindexMap j` is strictly order-preserving: it is `Fin.succAbove (Fin.succ j) ∘ Fin.succ`. -/
lemma reindexMap_lt_iff {m : ℕ} (j : Fin (2 * m + 1)) (i i' : Fin (2 * m)) :
    reindexMap (m := m) j i < reindexMap (m := m) j i' ↔ i < i' := by
  rw [reindexMap, reindexMap]
  rw [Fin.succAbove_lt_succAbove_iff]
  exact Fin.succ_lt_succ_iff

/-- `τ^2 = 1`, so `τ (τ i) = i` for a matching. -/
lemma matching_sq {m : ℕ} (τ : Equiv.Perm (Fin (2 * (m + 1)))) (hm : IsMatching τ)
    (i : Fin (2 * (m + 1))) : τ (τ i) = i := by
  simpa [pow_two] using congrFun (congrArg Equiv.toFun hm.1) i

/-- The complement `{i // i ≠ 0 ∧ i ≠ τ 0}` is `τ`-invariant. -/
lemma complement_mem {m : ℕ} (τ : Equiv.Perm (Fin (2 * (m + 1)))) (hm : IsMatching τ)
    (j : Fin (2 * m + 1)) (hτ0 : τ 0 = Fin.succ j)
    (x : {i : Fin (2 * (m + 1)) // i ≠ 0 ∧ i ≠ Fin.succ j}) :
    τ x.1 ≠ 0 ∧ τ x.1 ≠ Fin.succ j := by
  constructor
  · intro h
    have : x.1 = Fin.succ j := by
      rw [← matching_sq τ hm x.1, h]
      simpa [hτ0] using matching_sq τ hm 0
    exact x.2.2 this
  · intro h
    have : x.1 = 0 := by
      rw [← matching_sq τ hm x.1, h]
      simpa [hτ0] using matching_sq τ hm 0
    exact x.2.1 this

/-- The restriction of a matching `τ` to the complement `{i // i ≠ 0 ∧ i ≠ τ 0}`. -/
noncomputable def complementPerm {m : ℕ} (τ : Equiv.Perm (Fin (2 * (m + 1)))) (hm : IsMatching τ)
    (j : Fin (2 * m + 1)) (hτ0 : τ 0 = Fin.succ j) :
    Equiv.Perm {i : Fin (2 * (m + 1)) // i ≠ 0 ∧ i ≠ Fin.succ j} :=
  { toFun := fun x => ⟨τ x.1, complement_mem τ hm j hτ0 x⟩
    invFun := fun x => ⟨τ x.1, complement_mem τ hm j hτ0 x⟩
    left_inv := fun x => Subtype.ext (matching_sq τ hm x.1)
    right_inv := fun x => Subtype.ext (matching_sq τ hm x.1) }

/-- The matching on `Fin (2*m)` obtained from a matching `τ` on `Fin (2*(m+1))` by deleting the
edge `(0, τ 0)` and reindexing the complement via `reindexEquiv`. -/
noncomputable def remainingMatching {m : ℕ} (τ : Equiv.Perm (Fin (2 * (m + 1)))) (hm : IsMatching τ) :
    Equiv.Perm (Fin (2 * m)) :=
  let j : Fin (2 * m + 1) := Fin.pred (τ 0) (hm.2 0)
  let hτ0 : τ 0 = Fin.succ j := (Fin.succ_pred (τ 0) (hm.2 0)).symm
  (reindexEquiv j).trans ((complementPerm τ hm j hτ0).trans (reindexEquiv j).symm)

/-- The remaining matching is again a matching (an involution with no fixed points). -/
lemma remainingMatching_isMatching {m : ℕ} (τ : Equiv.Perm (Fin (2 * (m + 1)))) (hm : IsMatching τ) :
    IsMatching (remainingMatching τ hm) := by
  let j : Fin (2 * m + 1) := Fin.pred (τ 0) (hm.2 0)
  let hτ0 : τ 0 = Fin.succ j := (Fin.succ_pred (τ 0) (hm.2 0)).symm
  constructor
  · ext i
    simp [remainingMatching, j, hτ0, complementPerm, pow_two, Equiv.trans_apply,
      Equiv.apply_symm_apply, Equiv.symm_apply_apply]
    simp [matching_sq τ hm]
  · intro i h
    simp [remainingMatching, j, hτ0, complementPerm, Equiv.trans_apply] at h
    have h' := congrArg (reindexEquiv j) h
    rw [Equiv.apply_symm_apply] at h'
    exact hm.2 (reindexEquiv j i) (by
      simpa [complementPerm] using congrArg Subtype.val h')

/-- Reindexing commutes with the remaining matching: `reindexMap j (σ i) = τ (reindexMap j i)`. -/
lemma reindexMap_remainingMatching {m : ℕ} (τ : Equiv.Perm (Fin (2 * (m + 1)))) (hm : IsMatching τ)
    (i : Fin (2 * m)) :
    reindexMap (m := m) (Fin.pred (τ 0) (hm.2 0)) (remainingMatching τ hm i) =
      τ (reindexMap (m := m) (Fin.pred (τ 0) (hm.2 0)) i) := by
  let j : Fin (2 * m + 1) := Fin.pred (τ 0) (hm.2 0)
  let hτ0 : τ 0 = Fin.succ j := (Fin.succ_pred (τ 0) (hm.2 0)).symm
  change ↑(reindexEquiv j (remainingMatching τ hm i)) = τ ↑(reindexEquiv j i)
  dsimp [remainingMatching]
  rw [Equiv.apply_symm_apply]
  simp [complementPerm, j]

end QM
