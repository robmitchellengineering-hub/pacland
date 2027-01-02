import Mathlib
namespace YangMills.Pacland.Shell
variable {V : Type} [DecidableEq V]
-- A deterministic frontier selector may use a queue order. Only its
-- dependence on the explored state is needed for this version.
variable (next : Finset V → Finset V → V)
def decode : ℕ → Finset ℕ → Finset V → Finset V → Finset V
  | 0, _, A, _ => A
  | n+1, C, A, B =>
    if n ∈ C then decode n C A (insert (next A B) B)
    else decode n C (insert (next A B) A) B

theorem ignore_high (n k : ℕ) (h : n ≤ k) (C : Finset ℕ) (A B : Finset V) :
    decode next n (insert k C) A B = decode next n C A B := by
  induction n generalizing A B with
  | zero => rfl
  | succ n ih =>
    simp only [decode, Finset.mem_insert, show n ≠ k by omega, false_or]
    split <;> exact ih (by omega) _ _

-- S is the target component, T its shell. The only graph obligation
-- is to pick an untested element of S ∪ T until both have been exhausted.
theorem encode {r : V} (S T : Finset V)
    (step : ∀ A B, r ∈ A → A ⊆ S → B ⊆ T → A ≠ S ∨ B ≠ T →
      (next A B ∈ S ∧ next A B ∉ A) ∨ (next A B ∈ T ∧ next A B ∉ B))
    (n : ℕ) (A B : Finset V) (ha : A ⊆ S) (hb : B ⊆ T)
    (hn : n + A.card + B.card = S.card + T.card) (har : r ∈ A) :
    ∃ C ∈ (Finset.range n).powersetCard (T.card-B.card), decode next n C A B = S := by
  induction n generalizing A B with
  | zero =>
    have := Finset.card_le_card ha
    have := Finset.card_le_card hb
    refine ⟨∅,Finset.mem_powersetCard.mpr ⟨Finset.empty_subset _, by simp; omega⟩,?_⟩
    change A = S
    exact Finset.eq_of_subset_of_card_le ha (by omega)
  | succ n ih =>
    have neq : A ≠ S ∨ B ≠ T := by
      by_contra! e
      rw [e.1,e.2] at hn
      omega
    rcases step A B har ha hb neq with ⟨hs,h⟩|⟨ht,h⟩
    · obtain ⟨C,hc,e⟩ := ih (insert (next A B) A) B (Finset.insert_subset hs ha) hb
        (by rw [Finset.card_insert_of_notMem h]; omega) (by simp [har])
      obtain ⟨hsub,hcard⟩ := Finset.mem_powersetCard.mp hc
      have hnc : n ∉ C := fun h' => (lt_irrefl n) (Finset.mem_range.mp (hsub h'))
      refine ⟨C,Finset.mem_powersetCard.mpr ⟨hsub.trans (Finset.range_mono (by omega)),hcard⟩,?_⟩
      simpa only [decode,if_neg hnc] using e
    · have hbt := Finset.insert_subset ht hb
      have hc' := Finset.card_le_card hbt
      rw [Finset.card_insert_of_notMem h] at hc'
      obtain ⟨C,hc,e⟩ := ih A _ ha hbt (by rw [Finset.card_insert_of_notMem h]; omega) (by simp [har])
      obtain ⟨hsub,hcard⟩ := Finset.mem_powersetCard.mp hc
      rw [Finset.card_insert_of_notMem h] at hcard
      have hnc : n ∉ C := fun h' => (lt_irrefl n) (Finset.mem_range.mp (hsub h'))
      refine ⟨insert n C,Finset.mem_powersetCard.mpr ⟨?_,?_⟩,?_⟩
      · rw [Finset.range_add_one]; exact Finset.insert_subset_insert _ hsub
      · rw [Finset.card_insert_of_notMem hnc]; omega
      · rw [decode, if_pos (Finset.mem_insert_self _ _),ignore_high next n n le_rfl]; exact e

-- code bound follows

variable (R : V → V → Prop) (r : V)
def fresh (A B : Finset V) (v : V) :=
  v ∉ A ∧ v ∉ B ∧ ∃ u ∈ A, R u v

open Classical in
noncomputable def pick (A B : Finset V) :=
  if h : ∃ v, fresh R A B v then h.choose else r

def rooted (S T : Finset V) :=
  r ∈ S ∧ (∀ v, v ∈ T ↔ v ∉ S ∧ ∃ u ∈ S, R u v) ∧
  (∀ A : Finset V, r ∈ A → A ⊆ S → A ≠ S → ∃ v ∈ S, v ∉ A ∧ ∃ u ∈ A, R u v)

theorem count (F : Finset (Finset V)) (f b : ℕ)
    (valid : ∀ S ∈ F, ∃ T, rooted R r S T ∧ S.card = f ∧ T.card = b) :
    F.card ≤ (f+b-1).choose b := by
  classical
  let codes := (Finset.range (f+b-1)).powersetCard b
  have sub : F ⊆ codes.image (fun C => decode (pick R r) (f+b-1) C {r} ∅) := by
    intro S hS
    obtain ⟨T,⟨hr,shell,conn⟩,hf,hb⟩ := valid S hS
    have step (A B : Finset V) (har : r ∈ A) (ha : A ⊆ S) (ht : B ⊆ T)
        (ne : A ≠ S ∨ B ≠ T) :
        (pick R r A B ∈ S ∧ pick R r A B ∉ A) ∨
        (pick R r A B ∈ T ∧ pick R r A B ∉ B) := by
      have ex : ∃ v, fresh R A B v := by
        by_cases e : A = S
        · subst A
          obtain ⟨v,hv,hn⟩ := Finset.exists_of_ssubset (show B ⊂ T from
            ⟨ht,fun h => (ne.resolve_left (not_not.mpr rfl)) (Finset.Subset.antisymm ht h)⟩)
          exact ⟨v,((shell v).mp hv).1,hn,((shell v).mp hv).2⟩
        obtain ⟨v,hv,hn,he⟩ := conn A har ha e
        exact ⟨v,hn,fun h => ((shell v).mp (ht h)).1 hv,he⟩
      have h : fresh R A B (pick R r A B) := by
        unfold pick
        rw [dif_pos ex]
        exact ex.choose_spec
      by_cases e : pick R r A B ∈ S
      · exact Or.inl ⟨e,h.1⟩
      obtain ⟨u,hu,he⟩ := h.2.2
      exact Or.inr ⟨(shell _).mpr ⟨e,u,ha hu,he⟩,h.2.1⟩
    have hs : 0 < S.card := Finset.card_pos.mpr ⟨r,hr⟩
    obtain ⟨C,hC,he⟩ := encode (pick R r) S T step (f+b-1) {r} ∅
      (by simp [hr]) (Finset.empty_subset _) (by simp; omega) (by simp)
    exact Finset.mem_image.mpr ⟨C,by simpa [codes,hb] using hC,he⟩
  exact (Finset.card_le_card sub).trans (Finset.card_image_le.trans
    (by simp [codes,Finset.card_powersetCard]))

#print axioms encode
#print axioms count
end YangMills.Pacland.Shell
