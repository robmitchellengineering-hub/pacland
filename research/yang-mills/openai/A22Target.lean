import PublicGap
import PhaseSelector

/-! A2.2 on the actual public test type. The sample function remains an explicit
argument. The same function must be used for every estimate below. -/
set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland
open MeasureTheory Filter Topology

variable {g : GaugeGroup} {C : WilsonFamily g} (T : Hierarchy C)
abbrev Samples := Word T → ℕ → ℕ → List (Term C)
abbrev PhaseData := Word T → ℕ → T.Character → ℝ

def selectorMass (j : ℕ) : ℝ :=
  ∫ i, tent T.selected j i ^ 2 ∂T.phaseMeasure

def numerator (f : PhaseData T) (w : Word T) (n j : ℕ) : ℝ :=
  ∫ i, tent T.selected j i ^ 2 * f w n i ∂T.phaseMeasure

/-- The relative error target, with a separate rate allowed for each word and lag. -/
def RelativeApprox (f : PhaseData T) (xs : Samples T) : Prop :=
  ∀ (w : Word T) (n : ℕ), ∃ e : ℕ → ℝ, Tendsto e atTop (𝓝 0) ∧
    ∀ᶠ j in atTop,
      |averaged T (xs w n j) * selectorMass T j - numerator T f w n j| ≤
        e j * selectorMass T j

/-- The independent estimate B. No change to the order of the quantifiers. -/
def SampleSmall (xs : Samples T) (order : ℕ → ℕ) (M : ℝ) : Prop :=
  ∀ w, ∀ δ : ℝ, 0 < δ → ∃ n : ℕ,
    ∃ᶠ j : ℕ in atTop, ∃ᶠ L : ℕ in atTop, ∃ᶠ k : ℕ in atTop,
      finite (xs w n j) k (order L) ≤ δ * Real.exp (-M) ^ n

theorem identify_of_approx [IsFiniteMeasure T.phaseMeasure] [T.phaseMeasure.IsOpenPosMeasure]
    (f : PhaseData T) (hc : ∀ w n, Continuous (f w n))
    (ha : ∀ w n, reading T w n = f w n T.selected)
    (xs : Samples T) (hr : RelativeApprox T f xs) (w : Word T) (n : ℕ) :
    Tendsto (fun j => averaged T (xs w n j)) atTop (𝓝 (reading T w n)) := by
  obtain ⟨e, he, h⟩ := hr w n
  rw [ha w n]
  exact selectMean_transfer T.phaseMeasure T.selected (f w n) (hc w n)
    (fun j => averaged T (xs w n j)) e he h

def sourceOfApprox [IsFiniteMeasure T.phaseMeasure] [T.phaseMeasure.IsOpenPosMeasure]
    (f : PhaseData T) (hc : ∀ w n, Continuous (f w n))
    (ha : ∀ w n, reading T w n = f w n T.selected)
    (xs : Samples T) (hr : RelativeApprox T f xs)
    {order : ℕ → ℕ} {M : ℝ} (hb : SampleSmall T xs order M) : SourceTest T order M where
  samples := xs
  identify := identify_of_approx T f hc ha xs hr
  small := hb

/-- Split the error between the continuum word polynomial and its Wilson realization.
Each term has budget D_j/(j+1). The lists xs already include normalization by D_j. -/
theorem relative_of_budgets (f : PhaseData T) (xs : Samples T)
    (packet : Word T → ℕ → ℕ → ℝ)
    (hpoly : ∀ w n, ∀ᶠ j : ℕ in atTop,
      |packet w n j - numerator T f w n j| ≤ (1 / ((j : ℝ)+1)) * selectorMass T j)
    (hreal : ∀ w n, ∀ᶠ j : ℕ in atTop,
      |averaged T (xs w n j) * selectorMass T j - packet w n j| ≤
        (1 / ((j : ℝ)+1)) * selectorMass T j) :
    RelativeApprox T f xs := by
  intro w n
  let r := fun j : ℕ => 1 / ((j : ℝ)+1)
  have ht : Tendsto r atTop (𝓝 0) := tendsto_one_div_add_atTop_nhds_zero_nat
  refine ⟨fun j => r j + r j, by simpa using ht.add ht, ?_⟩
  filter_upwards [hreal w n, hpoly w n] with j h₁ h₂
  rw [add_mul]
  exact (abs_sub_le _ (packet w n j) _).trans (add_le_add h₁ h₂)

#print axioms identify_of_approx
#print axioms sourceOfApprox
#print axioms relative_of_budgets
end YangMills.Pacland
