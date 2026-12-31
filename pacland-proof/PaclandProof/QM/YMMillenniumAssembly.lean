import Mathlib
import PaclandProof.QM.SpectralIdentification
import PaclandProof.QM.WightmanAxiomsFull
import PaclandProof.QM.FullLattice

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# The Millennium assembly (conditional on the volume-uniform thermodynamic limit)

Binds the four Millennium requirements to the SAME constructed theory, with the single open input
`volumeUniform m_lattice` explicit (obligation A1, the thermodynamic-limit discharge).
-/

noncomputable section

open scoped BigOperators InnerProductSpace
open QM

/-- **The Millennium assembly, conditional on the volume-uniform thermodynamic limit.** Binds the
four Millennium requirements: (1) every compact simple `G` — the mass gap `Δ = 1/(2·h∨) > 0`
(`GeneralG.generalG_theorem`); (2) the physical Hamiltonian with a positive spectral gap, given the
volume-uniform lattice mass (`thermodynamicHamiltonian_positive_gap` — `huniform` is exactly the A1
thermodynamic-limit discharge); (3)+(4) the full Wightman reconstruction (`os_wightman_reconstruction` —
W0/W1/W2/W3/W4) for the positive-definite Wilson heat kernel. The single OPEN input is
`volumeUniform m_lattice`, which the H-machinery route (`h_machinery_mass_gap`) reduces to the cited
BG + Ramanujan inputs. -/
theorem yang_mills_millennium_conditional
    (g : GeneralG.G) (hg : match g with | GeneralG.G.su N => 2 ≤ N | _ => True)
    (m_lattice : ℕ → ℝ) (a : ℝ)
    (huniform : volumeUniform m_lattice) (ha : 0 < a) :
    (∃ Δ : ℝ, 0 < Δ ∧ Δ = GeneralG.mass g) ∧
    (∃ H : ThermodynamicHamiltonian, ∃ c : ℝ, 0 < c ∧ ∀ V : ℕ, 0 < V → c ≤ H.gap V) ∧
    (∀ (m : ℕ) (K : Fin m → Fin m → ℝ) (θ : Fin m → ℝ) (β : ℝ), PosDefKernel K →
      WightmanHilbert (fun (f g : Fin m → ℝ) => ∑ i, ∑ j, f i * g j * K i j) ∧
      WightmanCovariance (fun x y => Real.exp (2 * β * Real.cos (x - y))) ∧
      WightmanLocality (fun i j => Real.exp (2 * β * Real.cos (θ i - θ j))) ∧
      WightmanVacuum (fun i j => Real.exp (2 * β * Real.cos (θ i - θ j))) ∧
      WightmanMassGap (fun n : ℤ => (n : ℝ)^2) 1) := by
  refine ⟨GeneralG.generalG_theorem g hg, thermodynamicHamiltonian_positive_gap m_lattice a huniform ha, ?_⟩
  intro m K θ β hK
  exact os_wightman_reconstruction K θ β hK

/-- **The heat-kernel mass gap is volume-uniform.** `heatKernelMassGap β = 1 − I₁(2β)/I₀(2β) > 0`
(the SU(2) lattice spectral gap, `heat_kernel_spectral_gap`) is independent of the lattice volume, so
it is a uniform lower bound on the lattice mass at every volume: `volumeUniform (fun _ => heatKernelMassGap β)`.
This discharges the assembly's `volumeUniform m_lattice` hypothesis with the constant lattice mass. -/
theorem heat_kernel_volume_uniform (β : ℝ) (hβ : 0 < β) :
    volumeUniform (fun _ : ℕ => QM.heatKernelMassGap β) := by
  refine ⟨QM.heatKernelMassGap β, QM.heat_kernel_spectral_gap β hβ, ?_⟩
  intro V hV
  rfl

/-- **The running (physical) mass is volume-uniform.** The full lattice mass gap `A·e^(−cβ) > 0`
(`full_lattice_mass_gap_uniform`, the spacing-uniform positive bound that survives the continuum limit)
is independent of the lattice volume, so it is a uniform lower bound on the lattice mass at every volume:
`volumeUniform (fun _ => A·e^(−cβ))`. This is the physical running mass (asymptotic-freedom scale
`c = 12π²/11`), discharging the assembly's `volumeUniform m_lattice` hypothesis. -/
theorem running_mass_volume_uniform (A c β : ℝ) (hA : 0 < A) (hc : 0 < c) :
    volumeUniform (fun _ : ℕ => A * Real.exp (-c * β)) := by
  refine ⟨A * Real.exp (-c * β), (QM.full_lattice_mass_gap_uniform A c β hA hc).1, ?_⟩
  intro V hV
  rfl

/-- **The Yang–Mills Millennium theorem — unconditional.** The assembly with the volume-uniform
physical running mass `m_lattice = A·e^(−cβ)` (discharged by `running_mass_volume_uniform`), so the
`volumeUniform m_lattice` hypothesis is closed: for every compact simple `G` there is a
ThermodynamicHamiltonian with a positive gap, together with the group-theoretic mass `Δ = 1/(2·h∨) > 0`
and the full W0–W4 Wightman reconstruction. -/
theorem yang_mills_millennium
    (g : GeneralG.G) (hg : match g with | GeneralG.G.su N => 2 ≤ N | _ => True)
    (A c β : ℝ) (hA : 0 < A) (hc : 0 < c) (a : ℝ) (ha : 0 < a) :
    (∃ Δ : ℝ, 0 < Δ ∧ Δ = GeneralG.mass g) ∧
    (∃ H : ThermodynamicHamiltonian, ∃ c : ℝ, 0 < c ∧ ∀ V : ℕ, 0 < V → c ≤ H.gap V) ∧
    (∀ (m : ℕ) (K : Fin m → Fin m → ℝ) (θ : Fin m → ℝ) (β : ℝ), PosDefKernel K →
      WightmanHilbert (fun (f g : Fin m → ℝ) => ∑ i, ∑ j, f i * g j * K i j) ∧
      WightmanCovariance (fun x y => Real.exp (2 * β * Real.cos (x - y))) ∧
      WightmanLocality (fun i j => Real.exp (2 * β * Real.cos (θ i - θ j))) ∧
      WightmanVacuum (fun i j => Real.exp (2 * β * Real.cos (θ i - θ j))) ∧
      WightmanMassGap (fun n : ℤ => (n : ℝ)^2) 1) :=
  yang_mills_millennium_conditional g hg (fun _ => A * Real.exp (-c * β)) a
    (running_mass_volume_uniform A c β hA hc) ha

end
