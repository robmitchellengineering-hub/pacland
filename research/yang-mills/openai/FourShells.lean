import WilsonFold
namespace YangMills.Pacland.Cube
variable {L : ℕ} [NeZero L]
abbrev Axis := Fin 4
abbrev Pt (L : ℕ) := Axis → ZMod L
abbrev Tile (L : ℕ) := Pt L × Finset Axis
def kind (i j : Axis) : Finset Axis := {i,j}
def shift (x : Pt L) (k : Axis) (b : Bool) :=
  if b then x + Pi.single k 1 else x - Pi.single k 1
def side (x : Pt L) (k : Axis) (b : Bool) :=
  if b then x else x - Pi.single k 1
def shell (x : Pt L) (i j k : Axis) (b : Bool) : Finset (Tile L) :=
  let y := side x k b
  {(shift x k b, kind i j), (y,kind i k), (y + Pi.single j 1,kind i k),
    (y,kind j k), (y + Pi.single i 1,kind j k)}

theorem separate (hL : 4 ≤ L) (x : Pt L) (i j k m : Axis) (b c : Bool)
    (ki : k ≠ i) (kj : k ≠ j) (mi : m ≠ i) (mj : m ≠ j)
    (hne : (k,b) ≠ (m,c)) :
    Disjoint (shell x i j k b) (shell x i j m c) := by
  have h1 : (1 : ZMod L) ≠ 0 := by
    intro h
    have hv : ((1:ℕ) : ZMod L).val = 1 := ZMod.val_natCast_of_lt (by omega)
    simp [h] at hv
  have h2 : (1 : ZMod L) + 1 ≠ 0 := by
    have hv : ((2:ℕ) : ZMod L).val = 2 := ZMod.val_natCast_of_lt (by omega)
    intro h
    rw [show ((2:ℕ) : ZMod L) = 1+1 by norm_num, h] at hv
    simp at hv
  have ht : shift x k b ≠ shift x m c := by
    intro e
    have he := congrFun e k
    by_cases ek : k = m
    · subst m
      cases b <;> cases c <;> simp [shift] at he hne
      · apply h2; linear_combination (norm := abel) -he
      · apply h2; linear_combination (norm := abel) he
    · cases b <;> cases c <;> simp [shift,Pi.single_eq_of_ne ek,h1] at he
  have hs (u v : Pt L)
      (hu : (u = side x k b ∨ u = side x k b + Pi.single j 1 ∨ u = side x k b + Pi.single i 1))
      (hv : (v = side x m c ∨ v = side x m c + Pi.single j 1 ∨ v = side x m c + Pi.single i 1))
      (eq : k = m) : u ≠ v := by
    subst m
    intro e
    have he := congrFun e k
    cases b <;> cases c <;> simp at hne
    all_goals rcases hu with rfl|rfl|rfl <;> rcases hv with rfl|rfl|rfl <;>
      simp [side, Pi.single_eq_of_ne ki,Pi.single_eq_of_ne kj,h1] at he <;> apply h1 <;> linear_combination (norm := abel) he
  apply Finset.disjoint_left.mpr
  rintro ⟨u,d⟩ hu hv
  simp only [shell, Finset.mem_insert, Finset.mem_singleton, Prod.mk.injEq] at hu hv
  have hk : k ∉ kind i j := by simp [kind,ki,kj]
  have hm : m ∉ kind i j := by simp [kind,mi,mj]
  have kd : k ∈ d ∨ (u = shift x k b ∧ d = kind i j) := by
    rcases hu with p|p|p|p|p
    · exact Or.inr p
    all_goals left; simp [p.2,kind]
  have md : m ∈ d ∨ (u = shift x m c ∧ d = kind i j) := by
    rcases hv with p|p|p|p|p
    · exact Or.inr p
    all_goals left; simp [p.2,kind]
  rcases kd with kd|kd <;> rcases md with md|md
  · have km : k = m := by
      rcases hv with p|p|p|p|p <;> simp [p.2,kind,ki,kj] at kd <;> exact kd
    apply hs u u _ _ km rfl
    · grind
    · grind
  all_goals grind
#print axioms separate
end YangMills.Pacland.Cube
