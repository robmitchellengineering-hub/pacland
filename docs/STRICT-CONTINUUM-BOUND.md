# Where the strict continuum bound enters

PACLAND distinguishes the bare inverse-coupling scale from the running confinement scale. The question is which spectral modes a bound controls after the change of units. See [Mass Gap Methods §2](MASS-GAP-METHODS.md), [Millennium Journey §2.6](MILLENNIUM-JOURNEY.md), [Mass Gap Final Plan](MASS-GAP-FINAL-PLAN.md) and [the scale-separation commit](https://github.com/robmitchellengineering-hub/pacland/commit/fb1b971eb96538b1b37eb3412e5e7ca8c635fe71).

## Read the scales separately

- The cosine coefficient of the normalised circle kernel is r = I₁(2β)/I₀(2β). The one-step loss 1 − r has an inverse-coupling scale. It is distinct from the energy −log r, though −log r ≥ 1 − r for 0 < r ≤ 1.
- The running scale in the SU(2) convention of `AssemblyGap.lean` is s = exp(−cβ), c = 12π²/11. Its `su2_confinement_scale_separation` proves s ≤ 1/β. The constant depends on the convention for the coupling. Use the spacing supplied by the chosen construction in any application.
- A lower bound of order s can hold for a quantity of order 1/β. No equality of rates is required. `heat_kernel_gap_exp_bound` gives (1/2 − 1/π)s ≤ 1 − r. `single_plaquette_radius_bound` gives r ≤ exp(−(1/2 − 1/π)s). Those are concrete estimates in [Bessel.lean](../pacland-proof/PaclandProof/QM/Bessel.lean).
- `mass_gap_join`, `physical_mass_gap_constant` and `tHooftRenormalizable_confinement_scale` show the cancellation when mass and spacing have the same exponential factor. `massGapTwoMechanisms` in the Gaussian domination file specifies the desired inequality. `su2_running_mass_momentum_bound` receives the running mass through its argument hmβ. `assembly_gap_two_sides` proves positivity of the two expressions separately. The [connected map](PROOF-MAP.md) identifies the required theory.

## The zero vector tests one route

In [WightmanAxiomsFull.lean](../pacland-proof/PaclandProof/QM/WightmanAxiomsFull.lean), `continuumSpectralGap Δ` means 0 < Δ. The thermodynamic and continuum Hamiltonian structures carry a field `gap_uniform`. The two gap positivity theorems project that field. The concrete torus constructor also asks for g(V) ≤ E(V,f) for every f. At V = 1 and f = 0 the displayed quadratic form is zero. Volume uniformity gives 0 < c ≤ g(1), a contradiction. Thus the two input conditions cannot hold together. The theorem with those hypotheses remains logically valid. This problem is specific to this constructor.

A usable inequality for a normalised positive transfer T compares ⟨f,(I−T)f⟩ with a constant times ‖(I−P)f‖², where P projects onto the fixed space. Both sides vanish at zero. One still needs to prove the estimate for the relevant T.


## Restored limit and the new calculation

In [StrictScaling.lean](../pacland-proof/PaclandProof/QM/StrictScaling.lean), `polynomial_loss` gives 1/(4β+1) ≤ 1−r. An integral identity and a monotone barrier yield `quarter_bounds` and `physical_mass_tendsto_sharp`. Thus β(1−r) tends to 1/4. In contrast, `running_loss_tendsto` shows (1−r)/s tends to infinity. The existing Bessel lower envelope implies `single_mode_strict`, a uniform contraction after m steps whenever m s ≥ τ > 0.

[One Wilson Weight](ONE-WILSON-WEIGHT.pdf), pages 8–11, turns to arbitrary compact connected matrix groups and the full periodic slice. Propositions 5–8 are mathematical arguments in the manuscript. In particular the minimum in (13) cannot yield a uniform physical estimate. Equation (15) avoids taking this minimum. The signed bound on the actual renormalised observables is still required. See the [source guide](INTEGRATED-PAPER-SOURCES.md).
