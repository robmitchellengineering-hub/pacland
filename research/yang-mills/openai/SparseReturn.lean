import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Tactic.Linarith
namespace YangMills.Pacland.Sparse
open Filter Topology

-- Squared RP norm of the translated difference minus q times its predecessor.
def Local (a : ℕ → ℝ) (q : ℝ) (L : ℕ) : Prop :=
  ∀ i, i+2 ≤ L → 0 ≤ a (i+2) - 2*q*a (i+1) + q^2*a i

theorem back {a : ℕ → ℝ} {q B : ℝ} (hq : 0 < q) {L : ℕ}
    (h : Local a q L) (start : a 0 ≤ B) (far : a L ≤ B*q^L) :
    ∀ n ≤ L, a n ≤ B*q^n := by
  intro n hn
  induction n with
  | zero => simpa using start
  | succ n ih =>
    by_contra! bad
    have inc : q*a n < a (n+1) := by
      rw [pow_succ] at bad
      nlinarith [mul_le_mul_of_nonneg_left (ih (by omega)) hq.le]
    have aux (k : ℕ) (hk : n+1+k ≤ L) :
        B*q^(n+1+k) < a (n+1+k) ∧ q*a (n+k) < a (n+1+k) := by
      induction k with
      | zero => exact ⟨bad,inc⟩
      | succ k prev =>
        obtain ⟨p,r⟩ := prev (by omega)
        have s := h (n+k) (by omega)
        rw [show n+k+1 = n+1+k by omega, show n+k+2 = n+1+k.succ by omega] at s
        have u : q*a (n+1+k) < a (n+1+k.succ) := by
          nlinarith [mul_lt_mul_of_pos_left r hq]
        constructor
        · rw [Nat.add_succ,pow_succ]
          apply lt_trans _ u
          simpa only [mul_assoc, mul_left_comm, mul_comm] using (mul_lt_mul_of_pos_left p hq)
        · rwa [show n+k.succ = n+1+k by omega]
    have e := (aux (L-(n+1)) (by omega)).1
    rw [Nat.add_sub_of_le hn] at e
    exact not_lt_of_ge far e

theorem moving {a : ℕ → ℕ → ℝ} {q B : ℝ} {L : ℕ → ℕ} {A : ℕ → ℝ}
    (hq : 0 < q) (grow : Tendsto L atTop atTop)
    (fixed : ∀ n, Tendsto (fun p => a p n) atTop (𝓝 (A n)))
    (localRP : ∀ᶠ p in atTop, Local (a p) q (L p))
    (fin : ∀ᶠ p in atTop, a p (L p) ≤ B*q^(L p)) :
    ∀ n, A n ≤ max (A 0 + 1) B*q^n := by
  intro n
  apply le_of_tendsto (fixed n)
  filter_upwards [grow.eventually (eventually_ge_atTop n),localRP,fin,
    (fixed 0).eventually (gt_mem_nhds (show A 0 < A 0 + 1 by linarith))] with p hn hp hf hs
  exact back hq hp (le_trans hs.le (le_max_left _ _))
    (hf.trans (mul_le_mul_of_nonneg_right (le_max_right _ _) (pow_nonneg hq.le _))) n hn

#print axioms back
#print axioms moving
end YangMills.Pacland.Sparse

namespace YangMills.Pacland.Sparse
open Filter Topology

theorem strip {a : ℕ → ℝ} {q : ℝ} (hq : 0 < q) {L : ℕ}
    (h : Local a q (L+1)) {n : ℕ} (hn : n ≤ L) :
    q^(L-n)*(a (n+1)-q*a n) ≤ a (L+1)-q*a L := by
  induction L, hn using Nat.le_induction with
  | base => simp
  | succ k hk ih =>
    have hr : Local a q (k+1) := fun i hi => h i (by omega)
    have t := mul_le_mul_of_nonneg_left (ih hr) hq.le
    rw [show k+1-n = k-n+1 by omega, pow_succ]
    linarith [h k le_rfl]

theorem one_cut {a : ℕ → ℕ → ℝ} {q : ℝ} {A : ℕ → ℝ}
    (hq : 0 < q) (fixed : ∀ n, Tendsto (fun p => a p n) atTop (𝓝 (A n)))
    (good : ∀ m, ∃ᶠ p in atTop, ∃ L ≥ m, Local (a p) q (L+1) ∧ a p (L+1) ≤ q*a p L)
    (n : ℕ) : A (n+1) ≤ q*A n := by
  by_contra! bad
  have late := (tendsto_const_nhds.mul (fixed n) : Tendsto (fun p => q*a p n) atTop
    (𝓝 (q*A n))).eventually_lt (fixed (n+1)) bad
  obtain ⟨p,⟨L,hL,hc,he⟩,hp⟩ := ((good n).and_eventually late).exists
  exact not_lt_of_ge ((strip hq hc hL).trans (sub_nonpos.mpr he))
    (mul_pos (pow_pos hq _) (sub_pos.mpr hp))
#print axioms strip
#print axioms one_cut
end YangMills.Pacland.Sparse

namespace YangMills.Pacland.Sparse
open Filter Topology
-- k indexes the refined volume sequence. Mesh clusters first at fixed volume.
theorem ordered {a : ℕ → ℕ → ℕ → ℝ} {row : ℕ → ℕ → ℝ} {A : ℕ → ℝ}
    {q : ℝ} (hq : 0 < q)
    (mesh : ∀ n, ∀ᶠ k in atTop, Tendsto (fun N => a k N n) atTop (𝓝 (row k n)))
    (volume : ∀ n, Tendsto (fun k => row k n) atTop (𝓝 (A n)))
    (cuts : ∀ r : ℕ, ∃ᶠ k in atTop, ∃ᶠ N in atTop,
      ∃ L ≥ r, Local (a k N) q (L+1) ∧ a k N (L+1) ≤ q*a k N L)
    (n : ℕ) : A (n+1) ≤ q*A n := by
  by_contra! bad
  have hv := (tendsto_const_nhds.mul (volume n) : Tendsto (fun k => q*row k n) atTop
    (𝓝 (q*A n))).eventually_lt (volume (n+1)) bad
  obtain ⟨k,hk,hm,hm',ht⟩ := ((cuts n).and_eventually
    ((mesh n).and ((mesh (n+1)).and hv))).exists
  have hn := (tendsto_const_nhds.mul hm : Tendsto (fun N => q*a k N n) atTop
    (𝓝 (q*row k n))).eventually_lt hm' ht
  obtain ⟨N,⟨L,hL,hc,he⟩,hp⟩ := (hk.and_eventually hn).exists
  exact not_lt_of_ge ((strip hq hc hL).trans (sub_nonpos.mpr he))
    (mul_pos (pow_pos hq _) (sub_pos.mpr hp))
#print axioms ordered
end YangMills.Pacland.Sparse

namespace YangMills.Pacland.Sparse
open Filter Topology
theorem error_back {a : ℕ → ℝ} {q ε : ℝ} (hq : 0 < q) {L : ℕ}
    (h : Local a q (L+1)) {n : ℕ} (hn : n ≤ L)
    (far : a (L+1)-q*a L ≤ q^L*ε) :
    a (n+1)-q*a n ≤ q^n*ε := by
  apply le_of_mul_le_mul_left _ (pow_pos hq (L-n))
  rw [← mul_assoc, ← pow_add, Nat.sub_add_cancel hn]
  exact (strip hq h hn).trans far

theorem sparse_ordered {a : ℕ → ℕ → ℕ → ℝ} {row : ℕ → ℕ → ℝ} {A : ℕ → ℝ}
    {q : ℝ} (hq : 0 < q)
    (mesh : ∀ n, ∀ᶠ k in atTop, Tendsto (fun N => a k N n) atTop (𝓝 (row k n)))
    (volume : ∀ n, Tendsto (fun k => row k n) atTop (𝓝 (A n)))
    (cuts : ∀ r : ℕ, ∀ ε : ℝ, 0 < ε → ∃ᶠ k in atTop, ∃ᶠ N in atTop,
      ∃ L ≥ r, Local (a k N) q (L+1) ∧ a k N (L+1)-q*a k N L ≤ q^L*ε)
    (n : ℕ) : A (n+1) ≤ q*A n := by
  by_contra! bad
  let ε := (A (n+1)-q*A n) / (2*q^n)
  have ep : 0 < ε := div_pos (sub_pos.mpr bad) (by positivity)
  have e : q^n*ε < A (n+1)-q*A n := by
    have h : 2*q^n*ε = A (n+1)-q*A n := mul_div_cancel₀ _ (by positivity)
    linarith
  have hv := ((volume (n+1)).sub ((volume n).const_mul q)).eventually (lt_mem_nhds e)
  obtain ⟨k,hk,hm,hm',ht⟩ := ((cuts n ε ep).and_eventually
    ((mesh n).and ((mesh (n+1)).and hv))).exists
  have hn := (hm'.sub (hm.const_mul q)).eventually (lt_mem_nhds ht)
  obtain ⟨N,⟨L,hL,hc,he⟩,hp⟩ := (hk.and_eventually hn).exists
  exact not_lt_of_ge (error_back hq hc hL he) hp
#print axioms error_back
#print axioms sparse_ordered
end YangMills.Pacland.Sparse
