import SiteMoment
namespace YangMills.Pacland.WilsonAnimals.SiteMoment
noncomputable section
set_option autoImplicit false

variable {L : ℕ} [NeZero L]

def axisMirror (j : Fin 4) (p : ZMod L) (f : Face L) : Face L :=
  (Function.update f.1 j (2*p - f.1 j - (2 - (stride f.2 j : ZMod L))), f.2)

omit [NeZero L] in
theorem mirror_twice (j : Fin 4) (p : ZMod L) : Function.Involutive (axisMirror j p) := by
  rintro ⟨x,d⟩
  simp only [axisMirror, Function.update_self, Function.update_idem]
  rw [show 2*p - (2*p-x j-(2 - (stride d j : ZMod L))) - (2 - (stride d j : ZMod L)) =
    x j by ring, Function.update_eq_self]

def keep (j : Fin 4) (p : ZMod L) (f : Face L) : Prop :=
  0 < (p-f.1 j).val ∧ (p-f.1 j).val ≤ L/2

open Classical in
def copied (j : Fin 4) (p : ZMod L) (s : Pat (Face L)) (side : Bool) :=
  Finset.univ.filter fun f =>
    (if decide (keep j p f) = side then f else axisMirror j p f) ∈ s

theorem sum_sizes (j : Fin 4) (p : ZMod L) (s : Pat (Face L)) :
    (copied j p s true).card + (copied j p s false).card = 2*s.card := by
  classical
  let e := (mirror_twice j p).toPerm
  let I (f : Face L) := if f ∈ s then (1:ℕ) else 0
  have hh : ∑ f, I f = s.card := by simp [I]
  have he : ∑ f, I (e f) = s.card := (Equiv.sum_comp e I).trans hh
  have eq : (copied j p s true).card + (copied j p s false).card =
      ∑ f, (I f + I (e f)) := by
    unfold copied
    rw [Finset.card_filter, Finset.card_filter, ← Finset.sum_add_distrib]
    apply Finset.sum_congr rfl
    intro f _
    change _ = I f + I (axisMirror j p f)
    by_cases h : keep j p f <;> simp [h,I, Nat.add_comm]
  rw [eq, Finset.sum_add_distrib, hh, he, two_mul]

def FoldGram (Z : Pat (Face L) → ℝ) : Prop :=
  ∀ j p s, Gram (Z (copied j p s true)) (Z s) (Z (copied j p s false))

theorem site_from_fold {Z : Pat (Face L) → ℝ} {n : ℕ} (hL : L = 4*n)
    (h : FoldGram Z) : SiteCopies Z n := by
  classical
  intro s d j o k hk
  let a := stride d j
  let p := o + ((a*k+1 : ℕ) : ZMod L)
  refine ⟨copied j p s true, ⟨copied j p s false, sum_sizes j p s, h j p s⟩, ?_⟩
  intro x i hi hm
  let F (u : ℕ) : Face L := (Function.update x j (o + ((a*u : ℕ) : ZMod L)),d)
  change F (min i k) ∈ s at hm
  change F i ∈ copied j p s true
  refine Finset.mem_filter.mpr ⟨Finset.mem_univ _, ?_⟩
  have ha : a = 1 ∨ a = 2 := by unfold a stride; split <;> simp
  by_cases hi' : i ≤ k
  · have hp : p - (F i).1 j = ((a*(k-i)+1 : ℕ) : ZMod L) := by
      simp only [F,Function.update_self,p,Nat.cast_add,Nat.cast_mul,Nat.cast_sub hi']
      ring
    have hs : 0 < a*(k-i)+1 ∧ a*(k-i)+1 ≤ L/2 := by rcases ha with e|e <;> subst_vars <;> simp [e] <;> omega
    have he : keep j p (F i) := by
      unfold keep
      rw [hp,ZMod.val_natCast_of_lt (by omega)]
      exact hs
    simpa [he, min_eq_left hi'] using hm
  · have hi'' : i = k+1 := by omega
    subst i
    rw [min_eq_right (by omega)] at hm
    have em : axisMirror j p (F (k+1)) = F k := by
      simp only [axisMirror,F,Function.update_self,Function.update_idem,p,Nat.cast_add,Nat.cast_mul]
      unfold a
      congr 2
      ring
    have hp : p - (F (k+1)).1 j = 1 - (a : ZMod L) := by
      simp only [F, Function.update_self,p,Nat.cast_add,Nat.cast_mul,Nat.cast_one]
      ring
    have he : ¬ keep j p (F (k+1)) := by
      unfold keep
      rw [hp]
      rcases ha with e|e
      · simp [e]
      · rw [e, Nat.cast_ofNat, show (1:ZMod L) - 2 = -1 by ring]
        have val (m : ℕ) (h : 0 < m) : (-1 : ZMod m).val = m-1 := by
          cases m with
          | zero => omega
          | succ j => exact ZMod.val_neg_one j
        rw [val L (by omega)]
        omega
    simp [he,em,hm]

#print axioms mirror_twice
#print axioms sum_sizes
#print axioms site_from_fold
end
end YangMills.Pacland.WilsonAnimals.SiteMoment
