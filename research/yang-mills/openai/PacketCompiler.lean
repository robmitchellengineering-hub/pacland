import PacketCore
import Mathlib.MeasureTheory.Integral.Bochner.Set

/-! Explicit compiler. Input polynomials are squared, both lags share every
coefficient, and the reflected pair is always one final letter. -/
set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland.Packet
open MeasureTheory Topology
variable {X W U : Type} [MetricSpace X] [CompactSpace X]
variable (χ : W → C(X,ℂ))

def times (p q : Poly W) : Poly W :=
  p.flatMap fun a => q.map fun b => (a.1*b.1, a.2 ++ b.2)

theorem ev_times (p q : Poly W) : ev χ (times p q) = ev χ p * ev χ q := by
  induction p with
  | nil => simp [times,ev]
  | cons a p ih =>
    let m := fun b : ℂ × List W => (a.1*b.1, a.2 ++ b.2)
    have h : val χ ∘ m = fun b => val χ a * val χ b := by
      funext b
      simp [m,val,mono,smul_smul,mul_comm a.1 b.1]
    change ((q.map m ++ times p q).map (val χ)).sum = _
    rw [List.map_append,List.sum_append,List.map_map,h,List.sum_map_mul_left]
    change val χ a * ev χ q + ev χ (times p q) = _
    rw [ih]; simp [ev,add_mul]

def dagger (v : W → W) (p : Poly W) : Poly W :=
  p.map fun a => (star a.1, a.2.map v)

theorem ev_dagger (v : W → W) (hv : ∀ w, χ (v w) = star (χ w)) (p : Poly W) :
    ev χ (dagger v p) = star (ev χ p) := by
  have hs (l : List W) : mono χ (l.map v) = star (mono χ l) := by
    induction l with
    | nil => simp [mono]
    | cons a l ih =>
      simp only [mono,List.map_cons,List.prod_cons,star_mul] at *
      rw [hv,ih,mul_comm]
  induction p with
  | nil => simp [ev,dagger]
  | cons a p ih =>
    change val χ (star a.1,a.2.map v) + ev χ (dagger v p) = star (val χ a + ev χ p)
    rw [ih,star_add]
    simp [val,hs,star_smul]

def many {ι : Type} [Fintype ι] (p : ι → Poly W) : Poly W :=
  Finset.univ.toList.flatMap p

theorem ev_many {ι : Type} [Fintype ι] (p : ι → Poly W) :
    ev χ (many p) = ∑ i, ev χ (p i) := by
  have h (l : List ι) : ev χ (l.flatMap p) = (l.map fun i => ev χ (p i)).sum := by
    induction l with
    | nil => simp [ev]
    | cons a l ih =>
      simp only [List.flatMap_cons,List.map_cons,List.sum_cons]
      unfold ev at *
      rw [List.map_append,List.sum_append,ih]
  rw [many,h,Finset.sum_map_toList]

structure Prep (U : Type) where
  size : ℕ
  u : Fin size → U
  c : Fin size → ℂ

variable (pair : U → U → ℕ → W) (n : ℕ)

def diff (b : Prep U) : Poly W :=
  many fun a => many fun k =>
    let z := star (b.c a) * b.c k
    [(z,[pair (b.u a) (b.u k) n]),(-z,[pair (b.u a) (b.u k) (n+1)])]

theorem ev_diff (b : Prep U) (x : X) :
    ev χ (diff pair n b) x =
    (∑ a, ∑ k, star (b.c a) * b.c k * χ (pair (b.u a) (b.u k) n) x) -
    (∑ a, ∑ k, star (b.c a) * b.c k * χ (pair (b.u a) (b.u k) (n+1)) x) := by
  simp only [diff,ev_many,ContinuousMap.sum_apply,← Finset.sum_sub_distrib]
  simp [ev,val,mono,sub_eq_add_neg]

def compile (v : W → W) (s : Finset (Prep U)) (p : s → Poly W) : Poly W :=
  many fun i : s => times (times (dagger v (p i)) (p i)) (diff pair n i.val)

theorem ev_compile (v : W → W) (hv : ∀ w, χ (v w) = star (χ w))
    (s : Finset (Prep U)) (p : s → Poly W) :
    ev χ (compile pair n v s p) =
    patch (fun i : s => ev χ (diff pair n i.val)) (fun i => ev χ (p i)) := by
  simp only [compile,ev_many,ev_times,ev_dagger χ v hv,patch]

variable [MeasurableSpace X] [BorelSpace X] (μ : Measure X) [IsProbabilityMeasure μ]
variable {T : Type} (train : ℂ → List W → T) (read : T → ℝ)

def issue (D : ℝ) (p : Poly W) : List T :=
  p.map fun a => train (a.1 / (D : ℂ)) a.2

theorem issued_integral
    (hread : ∀ z l, read (train z l) = (z * ∫ x, mono χ l x ∂μ).re)
    (D : ℝ) (hD : 0 < D) (p : Poly W) :
    ((issue train D p).map read).sum * D = ∫ x, (ev χ p x).re ∂μ := by
  have hi (g : C(X,ℂ)) : Integrable (fun x => (g x).re) μ :=
    (Complex.continuous_re.comp g.continuous).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  induction p with
  | nil => simp [issue,ev]
  | cons a p ih =>
    change (read (train (a.1 / (D : ℂ)) a.2) + ((issue train D p).map read).sum) * D =
      ∫ x, ((val χ a x).re + (ev χ p x).re) ∂μ
    rw [add_mul,ih,integral_add (hi _) (hi _),hread]
    congr 1
    erw [integral_re ((val χ a).continuous.integrable_of_hasCompactSupport (μ := μ)
      (HasCompactSupport.of_compactSpace _))]
    change _ = (∫ x, a.1 * mono χ a.2 x ∂μ).re
    have hmul (y : ℂ) : y.re * D = (y * ↑D).re := by simp [Complex.mul_re]
    rw [integral_const_mul,hmul]
    congr 1
    rw [mul_right_comm,div_mul_cancel₀ _ (by exact_mod_cast hD.ne')]

/-- The finite output satisfies the relative budget, with explicit provenance
through the same polynomial square and preparation for each pair of lags. -/
theorem packet_budget (v : W → W) (hv : ∀ w, χ (v w) = star (χ w))
    (sep : ∀ x y : X, x ≠ y → ∃ w, χ w x ≠ χ w y)
    (hread : ∀ z l, read (train z l) = (z * ∫ x, mono χ l x ∂μ).re)
    (d : X → ℝ) (hd : Continuous d) (w : X → ℝ) (hw : Continuous w)
    (pos : ∀ x, 0 ≤ w x) (mass : 0 < ∫ x, w x ∂μ) (ε : ℝ) (he : 0 < ε)
    (hit : ∀ x, ∃ b, |(ev χ (diff pair n b) x).re - d x| < ε/2) :
    ∃ (s : Finset (Prep U)) (p : s → Poly W),
      let D := ∫ x, w x ∂μ
      let ts := issue train D (compile pair n v s p)
      |(ts.map read).sum * D - (∫ x, w x * d x ∂μ)| ≤ ε * D := by
  obtain ⟨s,p,h⟩ := weighted_budget μ χ (fun a => ⟨_,hv a⟩) sep
    (fun b => ev χ (diff pair n b)) d hd w hw pos mass ε he hit
  refine ⟨s,p,?_⟩
  dsimp only
  rw [issued_integral χ μ train read hread _ mass,ev_compile χ pair n v hv]
  exact h

#print axioms ev_diff
#print axioms ev_compile
#print axioms issued_integral
#print axioms packet_budget
end YangMills.Pacland.Packet
