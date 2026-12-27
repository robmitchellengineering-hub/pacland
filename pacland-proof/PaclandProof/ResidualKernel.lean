import Mathlib.GroupTheory.Finiteness
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Algebra.Order.Archimedean.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
Abstract group arguments for the H reconstruction. The finite word and matrix
identities for presentation 0 are separate certificates in residual_jet.py and
free_deck.py. No specific Lie group or presentation is assumed by this file.
-/
namespace ResidualKernel

variable {G : Type*} [Group G]

/-- The 17 measured preimages give a section once the projection into the
free group of cube chords is supplied. -/
theorem section_of_chords (p : G →* FreeGroup (Fin 17))
    (u : Fin 17 → G) (h : ∀ i, p (u i) = FreeGroup.of i) :
    ∃ s : FreeGroup (Fin 17) →* G, Function.LeftInverse p s ∧ Function.Injective s := by
  let s := FreeGroup.lift u
  have eq : p.comp s = MonoidHom.id (FreeGroup (Fin 17)) := by
    apply FreeGroup.ext_hom
    intro i
    simp [s, h]
  have left : Function.LeftInverse p s := fun x => DFunLike.congr_fun eq x
  exact ⟨s, left, left.injective⟩

omit [Group G] in
/-- Clear the denominators on a finite set. -/
theorem clear (f : G → ℚ) (S : Finset G) :
    ∃ d : ℕ, 0 < d ∧ ∀ x ∈ S, ∃ k : ℤ, f x * (d:ℚ) = k := by
  classical
  induction S using Finset.induction_on with
  | empty => exact ⟨1, Nat.one_pos, by simp⟩
  | @insert a s _ ih =>
    obtain ⟨d, hd, H⟩ := ih
    refine ⟨(f a).den * d, Nat.mul_pos (Rat.den_pos _) hd, ?_⟩
    intro x hx
    rcases Finset.mem_insert.mp hx with rfl | hx
    · refine ⟨(f x).num * (d:ℤ), ?_⟩
      rw [Nat.cast_mul, ← mul_assoc, Rat.mul_den_eq_num, Int.cast_mul, Int.cast_natCast]
    · obtain ⟨k,hk⟩ := H x hx
      refine ⟨k * ((f a).den:ℤ), ?_⟩
      rw [Nat.mul_comm, Nat.cast_mul, ← mul_assoc, hk, Int.cast_mul, Int.cast_natCast]

theorem bounded_denominator (f : G → ℚ) (mul : ∀ x y, f (x*y) = f x + f y)
    (fg : Group.FG G) : ∃ d : ℕ, 0 < d ∧ ∀ x, ∃ k : ℤ, f x * (d:ℚ) = k := by
  obtain ⟨S,hS⟩ := fg.out
  obtain ⟨d,hd,h⟩ := clear f S
  refine ⟨d,hd,fun x => ?_⟩
  have hx : x ∈ Subsemigroup.closure (S : Set G) := by rw [hS]; trivial
  induction hx using Subsemigroup.closure_induction with
  | mem x hx => exact h x hx
  | mul x y _ _ ix iy =>
    obtain ⟨a,ha⟩ := ix
    obtain ⟨b,hb⟩ := iy
    exact ⟨a+b, by rw [mul, add_mul, ha, hb, Int.cast_add]⟩

/-- The conjugacy sum scales by -414/1105. Bézout permits exact division
by 1105 in the additive image. -/
theorem division (f : G → ℚ) (mul : ∀ x y, f (x*y) = f x + f y)
    (avg : ∀ x, ∃ y, f y = (-414/1105) * f x) :
    ∀ x, ∃ y, f y = f x / 1105 := by
  have unit : f 1 = 0 := by
    have h := mul 1 1
    rw [one_mul] at h
    linarith
  have powers (x : G) (n : ℕ) : f (x^n) = (n:ℚ)*f x := by
    induction n with
    | zero => simp [unit]
    | succ n ih => rw [pow_succ, mul, ih, Nat.cast_succ]; ring
  intro x
  obtain ⟨y,hy⟩ := avg x
  refine ⟨y^371 * x^139, ?_⟩
  rw [mul, powers, powers, hy]
  push_cast
  ring

/-- A nonzero rational coordinate with the indicated conjugacy sum
rules out finite generation of the source group. -/
theorem not_fg (f : G → ℚ) (mul : ∀ x y, f (x*y) = f x + f y)
    (avg : ∀ x, ∃ y, f y = (-414/1105) * f x)
    (pos : ∃ x, 0 < f x) : ¬ Group.FG G := by
  intro fg
  obtain ⟨d,hd,hd'⟩ := bounded_denominator f mul fg
  obtain ⟨x,hx⟩ := pos
  have steps (n : ℕ) : ∃ z, f z = f x / 1105^n := by
    induction n with
    | zero => exact ⟨x, by simp⟩
    | succ n ih =>
      obtain ⟨y,hy⟩ := ih
      obtain ⟨z,hz⟩ := division f mul avg y
      exact ⟨z, by rw [hz,hy,pow_succ,div_div]⟩
  obtain ⟨n,hn⟩ := pow_unbounded_of_one_lt (f x * (d:ℚ)) (show (1:ℚ) < 1105 by norm_num)
  obtain ⟨y,hy⟩ := steps n
  obtain ⟨k,hk⟩ := hd' y
  rw [hy,div_mul_eq_mul_div] at hk
  have pn : 0 < (1105:ℚ)^n := pow_pos (by norm_num) _
  have kl : 0 < (k:ℚ) := hk ▸ div_pos (mul_pos hx (Nat.cast_pos.mpr hd)) pn
  have ku : (k:ℚ) < 1 := hk ▸ (div_lt_one pn).mpr hn
  have h1 : (0:ℤ) < k := by exact_mod_cast kl
  have h2 : k < (1:ℤ) := by exact_mod_cast ku
  omega

/-- Two evaluated adjoint rows suffice. The second coordinate f is additive.
The two group elements encode conjugation by [11] and [-15,-13,-27].
The word and derivative calculations are checked separately. -/
theorem two_conjugates (X f Z : G → ℚ) (a b : G → G)
    (mul : ∀ x y, f (x*y) = f x + f y)
    (row_a : ∀ g, 1105 * f (a g) = 576 * X g - 207 * f g + 920 * Z g)
    (row_b : ∀ g, 1105 * f (b g) = -576 * X g - 207 * f g - 920 * Z g)
    (w : G) (value : 3757 * f w = 2304) : ¬ Group.FG G := by
  apply not_fg f mul
  · intro g
    refine ⟨a g * b g, ?_⟩
    rw [mul]
    linarith only [row_a g, row_b g]
  · exact ⟨w, by linarith only [value]⟩

end ResidualKernel
#print axioms ResidualKernel.section_of_chords
#print axioms ResidualKernel.bounded_denominator
#print axioms ResidualKernel.division
#print axioms ResidualKernel.not_fg
#print axioms ResidualKernel.two_conjugates
