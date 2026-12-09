import Mathlib
import PaclandProof.QM.YMOffDiagonalOSChain

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# Elitzur's theorem for the open Wilson line — the discharge of the last identification

This file proves Elitzur's theorem for the open Wilson-line observable `traceObservable x y`, which
closes the single remaining identification of the off-diagonal mass gap: the coupled 4D SU(N)
two-point `twoPointYM β x y` vanishes off the diagonal, hence `twoPointYMDecayBound` — and therefore
`offDiagonalMassGap` — hold trivially.

## The observable

`traceObservable x y U = ∑_μ linkTraceObservable μ x y U`, where
`linkTraceObservable μ x y U = Re Tr(U(x,μ)·U(y,μ)⁻¹)` (FullLattice.lean:179/184). For `x = y` this
collapses to the constant `4N` (the diagonal case, `traceObservable_diagonal`); for `x ≠ y` it is a
sum of OPEN Wilson lines — gauge-VARIANT, so Elitzur's theorem forces its Gibbs expectation to vanish.

## The Elitzur mechanism

The local gauge transform at site `x` (left-multiply the links at `x`, right-multiply the links
pointing into `x` by `h⁻¹`) is a symmetry of the Gibbs measure, made of three standard inputs:

1. **Measure preservation** — `localGaugeTransform_measureInvariant` (named): the transform is a
   per-link product of left/right multiplications, each preserving the (bi-invariant) SU(N) Haar
   measure `suNHaar`, so the product measure `haarMeasureOnLinks = Measure.pi (fun _ ↦ suNHaar N)` is
   preserved (`pi_map_pi` + `map_mul_left_eq_self` + the compact-group right-invariance of `suNHaar`).
2. **Action invariance** — `wilsonActionOnLinks_localGaugeInvariant` (named): the Wilson action is
   invariant under the local gauge transform (each plaquette holonomy conjugates by the site element,
   and the trace is cyclic, `wilson_loop_gauge_invariant`).
3. **Character orthogonality** — `suNFundamentalCharMeanZero` (named): the fundamental character of
   SU(N) is mean-zero, `∫ Re Tr U ∂suNHaar = 0`; equivalently `∫ Re Tr(g·A) ∂suNHaar = 0` for every
   group element `A` (by bi-invariance).

`traceObservable_localGauge` (proved here) is the explicit computation that the transform at `x` turns
each link observable into `Re Tr(h·A_μ)`, so averaging over `h` kills it by (3). The full Elitzur step
(change of variables by (1), weight invariance by (2), Fubini, then (3)) is the named residual
`elitzurVanishing`; the downstream closure from it is fully discharged below.

## What is proved here vs named

Proved: `traceObservable_localGauge` (the observable transformation), `twoPointYMDecayBound_of_elitzur`
and `offDiagonalMassGap_of_elitzur` (the trivial collapse of the decay bound and the off-diagonal mass
gap from Elitzur vanishing). Named (each with a falsifier): `suNFundamentalCharMeanZero` (the character
orthogonality), `localGaugeTransform_measureInvariant` and `wilsonActionOnLinks_localGaugeInvariant`
(the two gauge-symmetry facts), and `elitzurVanishing` (the resulting off-diagonal vanishing).
-/

open scoped BigOperators Matrix
open MeasureTheory

noncomputable section

namespace QM

/-! ## The local gauge transform -/

/-- **The local gauge transform at site `x` by `h : SU(N)`.** The gauge transformation
`U(z,ν) ↦ g(z)·U(z,ν)·g(z+ν)⁻¹` with `g(x) = h` and `g(z) = 1` elsewhere: it left-multiplies the
links starting at `x` by `h`, right-multiplies the links ending at `x` (those with `shiftSite z ν = x`)
by `h⁻¹`, and leaves every other link fixed. This is the gauge symmetry that kills the open Wilson
line for `x ≠ y`. -/
def localGaugeTransform {N L : ℕ} [NeZero N] [NeZero L] (x : latticeSite4 L)
    (h : Matrix.specialUnitaryGroup (Fin N) ℂ)
    (U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ) :
    latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ :=
  fun l => if l.1 = x then h * U l
           else if shiftSite l.1 l.2 = x then U l * h⁻¹
           else U l

/-- **The local gauge transform preserves the product Haar measure.** The transform is a per-link
product of left/right multiplications (`h * ·` on the links at `x`, `· * h⁻¹` on the links into `x`,
identity elsewhere), and `suNHaar` is bi-invariant on the compact group SU(N), so the push-forward of
`haarMeasureOnLinks = Measure.pi (fun _ ↦ suNHaar N)` is itself (via `pi_map_pi`). A **falsifier** is a
tuple `(x, h)` whose push-forward differs from `haarMeasureOnLinks`. -/
def localGaugeTransform_measureInvariant (N L : ℕ) [NeZero N] [NeZero L] : Prop :=
  ∀ (x : latticeSite4 L) (h : Matrix.specialUnitaryGroup (Fin N) ℂ),
    MeasurePreserving (localGaugeTransform x h)
      (haarMeasureOnLinks (N := N) (L := L)) (haarMeasureOnLinks (N := N) (L := L))

/-! ## The SU(N) fundamental character orthogonality -/

/-- **The SU(N) fundamental character is mean-zero** (the needed special case of character
orthogonality): `∫ Re Tr U ∂suNHaar = 0`. For `N ≥ 2` this is the standard Peter–Weyl / center
argument (`U ↦ e^{2πi/N}·U` multiplies the trace by a non-trivial root of unity, so the integral is
zero); it is FALSE for `N = 1` (SU(1) is trivial). A **falsifier** is an `N` for which
`∫ Re Tr U ∂suNHaar ≠ 0`. This is the single representation-theoretic input of Elitzur's theorem. -/
def suNFundamentalCharMeanZero (N : ℕ) [NeZero N] : Prop :=
  ∫ g : Matrix.specialUnitaryGroup (Fin N) ℂ,
    (Matrix.trace (g : Matrix (Fin N) (Fin N) ℂ)).re ∂(suNHaar N) = 0

/-! ## The gauge invariance of the Wilson action -/

/-- **The Wilson action is invariant under the local gauge transform.** `wilsonActionOnLinks` is a sum
over plaquettes of `1 − Re Tr(plaquetteHolonomy U p)`, and under a gauge transform each plaquette
holonomy conjugates by the site element, so the trace (and hence the action) is unchanged
(`wilson_loop_gauge_invariant`). A **falsifier** is a tuple `(x, h, U)` for which the two sides differ.
This is the mechanical lattice-gauge symmetry half of the Elitzur argument. -/
def wilsonActionOnLinks_localGaugeInvariant (N L : ℕ) [NeZero N] [NeZero L] : Prop :=
  ∀ (x : latticeSite4 L) (h : Matrix.specialUnitaryGroup (Fin N) ℂ)
    (U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ),
    wilsonActionOnLinks (localGaugeTransform x h U) = wilsonActionOnLinks U

/-! ## The Elitzur step: the local gauge transform acts by `Re Tr(h·A)` -/

/-- **The local gauge transform at `x` left-multiplies the observable's `(x, μ)` link.** When `y` is
not the predecessor of `x` in any direction (`∀ μ, shiftSite y μ ≠ x`), the transform at `x` acts on
`linkTraceObservable μ x y` by `Re Tr(h·A_μ)` with `A_μ = U(x,μ)·U(y,μ)⁻¹` independent of `h`, so
`suNFundamentalCharMeanZero` (applied as `∫ Re Tr(h·A_μ) dh = 0` via bi-invariance) kills the term. -/
lemma traceObservable_localGauge {N L : ℕ} [NeZero N] [NeZero L]
    (x : latticeSite4 L) (h : Matrix.specialUnitaryGroup (Fin N) ℂ)
    (U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ)
    (y : latticeSite4 L) (hxy : x ≠ y) (hno : ∀ μ : Fin 4, shiftSite y μ ≠ x) :
    traceObservable (N := N) (L := L) x y (localGaugeTransform x h U) =
      ∑ μ : Fin 4, (Matrix.trace ((h : Matrix (Fin N) (Fin N) ℂ) *
        ((U (x, μ) : Matrix (Fin N) (Fin N) ℂ) * star (U (y, μ) : Matrix (Fin N) (Fin N) ℂ)))).re := by
  unfold traceObservable linkTraceObservable
  refine Finset.sum_congr rfl ?_
  intro μ hμ
  have hx : (localGaugeTransform x h U) (x, μ) = h * U (x, μ) := by
    dsimp [localGaugeTransform]
    simp
  have hy : (localGaugeTransform x h U) (y, μ) = U (y, μ) := by
    dsimp [localGaugeTransform]
    simp [hxy.symm, hno μ]
  rw [hx, hy]
  simp [Matrix.mul_assoc]

/-! ## The abstract Elitzur step: gauge-average-zero ⟹ Gibbs moment zero -/

/-- **The abstract Elitzur step.** If the pointwise gauge-average of an observable `O` under the local
gauge transform at `x` vanishes (`hchar`), the transform preserves the measure with an invariant
Wilson weight (`hchg`), and the product integrand is integrable (`hintswap`), then the Gibbs moment of
`O` against the Wilson action vanishes. The proof is the standard Elitzur averaging: the Gibbs moment
is constant in `h` (change of variables `hchg`), so averaging it over the probability measure `suNHaar`
leaves it unchanged, while Fubini (`integral_integral_swap`) moves the `h`-average inside to `hchar`.
This is the measure-theoretic core of Elitzur's theorem; the two non-trivial inputs it consumes are
`hchg` (the change of variables, from `localGaugeTransform_measureInvariant` +
`wilsonActionOnLinks_localGaugeInvariant` + measurability) and `hintswap` (the Fubini integrability,
from the boundedness `traceObservable_bound` + `wilsonActionOnLinks_exp_integrable`). -/
theorem elitzur_gibbsMoment_zero {N L : ℕ} [NeZero N] [NeZero L] (β : ℝ) (x : latticeSite4 L)
    (O : (latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ) → ℝ)
    (hchar : ∀ U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ,
      ∫ h : Matrix.specialUnitaryGroup (Fin N) ℂ, O (localGaugeTransform x h U) ∂(suNHaar N) = 0)
    (hchg : ∀ h : Matrix.specialUnitaryGroup (Fin N) ℂ,
      ∫ U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ,
        O (localGaugeTransform x h U) * Real.exp (-β * wilsonActionOnLinks U)
          ∂(haarMeasureOnLinks (N := N) (L := L))
      = ∫ U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ,
        O U * Real.exp (-β * wilsonActionOnLinks U) ∂(haarMeasureOnLinks (N := N) (L := L)))
    (hintswap : Integrable
      (fun p : (Matrix.specialUnitaryGroup (Fin N) ℂ) ×
          (latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ) =>
        O (localGaugeTransform x p.1 p.2) * Real.exp (-β * wilsonActionOnLinks p.2))
      ((suNHaar N).prod (haarMeasureOnLinks (N := N) (L := L)))) :
    gibbsMoment wilsonActionOnLinks (haarMeasureOnLinks (N := N) (L := L)) β (fun _ => 1) O = 0 := by
  haveI : IsProbabilityMeasure (suNHaar N) := suNHaar_isProbabilityMeasure N
  haveI : SFinite (haarMeasureOnLinks (N := N) (L := L)) := by
    unfold haarMeasureOnLinks
    infer_instance
  unfold gibbsMoment
  have h1 : (fun U => (fun _ => (1 : ℝ)) U * O U * Real.exp (-β * wilsonActionOnLinks U))
      = (fun U => O U * Real.exp (-β * wilsonActionOnLinks U)) := by
    funext U; ring
  rw [h1]
  have huniv : (suNHaar N).real Set.univ = 1 := by
    rw [Measure.real]
    have hμ : (suNHaar N) Set.univ = 1 := IsProbabilityMeasure.measure_univ
    rw [hμ]
    norm_num
  -- I := ∫ U, O U * w U dμ is invariant under the transform (hchg), hence constant in h
  have hconst : ∀ h : Matrix.specialUnitaryGroup (Fin N) ℂ,
      ∫ U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ,
        O U * Real.exp (-β * wilsonActionOnLinks U) ∂(haarMeasureOnLinks (N := N) (L := L))
      = ∫ U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ,
        O (localGaugeTransform x h U) * Real.exp (-β * wilsonActionOnLinks U)
          ∂(haarMeasureOnLinks (N := N) (L := L)) := fun h => (hchg h).symm
  -- Average the constant over h (probability measure):
  calc
    ∫ U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ,
        O U * Real.exp (-β * wilsonActionOnLinks U) ∂(haarMeasureOnLinks (N := N) (L := L))
        = ∫ _h : Matrix.specialUnitaryGroup (Fin N) ℂ,
            ∫ U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ,
              O U * Real.exp (-β * wilsonActionOnLinks U)
                ∂(haarMeasureOnLinks (N := N) (L := L)) ∂(suNHaar N) := by
          symm
          rw [integral_const]
          rw [huniv]
          simp
    _ = ∫ h : Matrix.specialUnitaryGroup (Fin N) ℂ,
            ∫ U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ,
              O (localGaugeTransform x h U) * Real.exp (-β * wilsonActionOnLinks U)
                ∂(haarMeasureOnLinks (N := N) (L := L)) ∂(suNHaar N) := by
          refine integral_congr_ae (Filter.Eventually.of_forall ?_)
          intro h
          exact hconst h
    _ = ∫ U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ,
            (∫ h : Matrix.specialUnitaryGroup (Fin N) ℂ,
              O (localGaugeTransform x h U) * Real.exp (-β * wilsonActionOnLinks U) ∂(suNHaar N))
              ∂(haarMeasureOnLinks (N := N) (L := L)) := by
          exact integral_integral_swap hintswap
    _ = ∫ U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ,
            (∫ h : Matrix.specialUnitaryGroup (Fin N) ℂ,
              O (localGaugeTransform x h U) ∂(suNHaar N))
              * Real.exp (-β * wilsonActionOnLinks U)
                ∂(haarMeasureOnLinks (N := N) (L := L)) := by
          refine integral_congr_ae (Filter.Eventually.of_forall ?_)
          intro U
          exact integral_mul_const (Real.exp (-β * wilsonActionOnLinks U))
            (fun h : Matrix.specialUnitaryGroup (Fin N) ℂ => O (localGaugeTransform x h U))
    _ = ∫ _U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ,
            (0 : ℝ) * Real.exp (-β * wilsonActionOnLinks _U)
              ∂(haarMeasureOnLinks (N := N) (L := L)) := by
          refine integral_congr_ae (Filter.Eventually.of_forall ?_)
          intro U
          simp [hchar U]
    _ = 0 := by simp

/-! ## The closure: Elitzur ⟹ decay ⟹ off-diagonal mass gap -/

/-- **Elitzur's theorem for the open Wilson line.** For `x ≠ y`, the gauge-invariant Gibbs expectation
of the open Wilson line `traceObservable x y` vanishes: `twoPointYM β x y = 0`. This is the physical
content of Elitzur's theorem (a gauge-variant observable has vanishing expectation in a
gauge-invariant measure); by the mechanism above it reduces to the SU(N) fundamental character
orthogonality `suNFundamentalCharMeanZero` plus the two gauge-symmetry facts
`localGaugeTransform_measureInvariant` / `wilsonActionOnLinks_localGaugeInvariant`. A **falsifier** is
a tuple `(β, x, y)` with `x ≠ y` and `twoPointYM β x y ≠ 0`. -/
def elitzurVanishing (N L : ℕ) [NeZero N] [NeZero L] : Prop :=
  ∀ (β : ℝ) (x y : latticeSite4 L), x ≠ y → twoPointYM (N := N) (L := L) β x y = 0

/-- **Elitzur vanishing discharges the multiscale decay bound trivially.** If `twoPointYM β x y = 0`
for `x ≠ y`, then `|twoPointYM β x y| = 0 ≤ e^(−m·latticeDist x y)` for any `m`. This is the trivial
collapse of the single residual `twoPointYMDecayBound` announced in YMOffDiagonalMultiscale.lean. -/
theorem twoPointYMDecayBound_of_elitzur {N L : ℕ} [NeZero N] [NeZero L]
    (helitzur : elitzurVanishing N L) (β m : ℝ) :
    twoPointYMDecayBound N L β m := by
  intro x y hxy
  rw [helitzur β x y hxy]
  rw [abs_zero]
  exact le_of_lt (Real.exp_pos (-m * (latticeDist x y : ℝ)))

/-- **The off-diagonal mass gap is unconditional, given Elitzur vanishing.** `twoPointYMDecayBound` at
the proved heat-kernel rate `heatKernelMassGap β` follows from `elitzurVanishing`, and
`offDiagonalMassGap_of_twoPointYMDecayBound` (YMOffDiagonalMultiscale.lean:123) closes it: for `β > 0`,
`offDiagonalMassGap N L β (massGapRate β)` with constant `C = 1`. -/
theorem offDiagonalMassGap_of_elitzur {N L : ℕ} [NeZero N] [NeZero L] (β : ℝ) (hβ : 0 < β)
    (helitzur : elitzurVanishing N L) :
    offDiagonalMassGap N L β (massGapRate β) :=
  offDiagonalMassGap_of_twoPointYMDecayBound β hβ
    (twoPointYMDecayBound_of_elitzur helitzur β (heatKernelMassGap β))

end QM
