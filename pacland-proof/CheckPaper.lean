import PaclandProof.QM.WilsonEstimate
import PaclandProof.QM.StrictScaling
import PaclandProof.QM.PhaseGap
import PaclandProof.QM.CosineTests
import PaclandProof.QM.BoundaryReturns
import PaclandProof.QM.KernelDirichlet
import PaclandProof.QM.WilsonOscillation

#print axioms QM.normalizedWilsonLaw_eq
#print axioms QM.compact_dirichlet_identity
#print axioms QM.compact_dirichlet_gap
#print axioms QM.group_transfer_form_gap
#print axioms QM.PhaseGap.dropAt_eq
#print axioms QM.PhaseGap.spectrum_of_mean_decay
#print axioms QM.PhaseGap.spectrum_of_lattice_steps
#print axioms QM.PhaseGap.spectrum_of_three_readings
#print axioms QM.BoundaryReturns.weight_cos
#print axioms QM.BoundaryReturns.heat_of_cosine
#print axioms QM.BoundaryReturns.average_weight
#print axioms QM.BoundaryReturns.heat_of_boundary
#print axioms QM.BoundaryReturns.word_pairing
#print axioms QM.BoundaryReturns.pairSum_mean
#print axioms QM.BoundaryReturns.word_heat
#print axioms QM.CosineTests.reading_certificate
#print axioms QM.CosineTests.reading_witness
#print axioms QM.CosineTests.finite_certificate
#print axioms QM.CosineTests.finite_witness
#print axioms QM.CosineTests.heat_test
#print axioms QM.CosineTests.all_separations
#print axioms QM.CosineTests.spectrum_of_real_translates
#print axioms QM.CosineTests.spectrum_of_boundary_readings
#print axioms QM.StrictScaling.physical_mass_tendsto_sharp
#print axioms QM.StrictScaling.single_mode_strict
#print axioms QM.WilsonReturns.paired_nonneg
#print axioms QM.WilsonReturns.response_bounds
#print axioms QM.WordDecay.spectrum_of_word_readings
#print axioms QM.WilsonReturns.spectrum_iff_ordered_bands
#print axioms QM.WilsonReturns.response_wide
#print axioms QM.WilsonReturns.response_inverse_square
#print axioms QM.WilsonReturns.coupled_form
#print axioms QM.WilsonReturns.band_wide
#print axioms QM.WilsonReturns.ordered_band_heat
#print axioms QM.WilsonReturns.ordered_band_quadratic
#print axioms QM.WilsonReturns.large_support
#print axioms QM.WilsonReturns.vacuum_step
#print axioms QM.WilsonReturns.relative_large_support
#print axioms QM.WilsonReturns.vacuum_truncate
#print axioms QM.WilsonReturns.descent_same_coupling
#print axioms QM.WilsonReturns.flat_kernel_error
#print axioms QM.WilsonReturns.reset_summation
#print axioms QM.WilsonReturns.payment_prefix
#print axioms QM.WilsonReturns.weighted_reset_tail
#print axioms QM.WilsonReturns.cover_row_product
#print axioms QM.WilsonReturns.cover_diagonal
#print axioms QM.WilsonReturns.cover_rate
#print axioms QM.WilsonReturns.flat_reset_balance
#print axioms QM.WilsonReturns.early_flat_tail
#print axioms QM.WilsonReturns.torus_moment
#print axioms QM.WilsonReturns.reset_projection
#print axioms QM.WilsonReturns.flat_cluster
#print axioms QM.WilsonReturns.cluster_price
#check QM.CosineTests.spectrum_of_boundary_readings
#check QM.CosineTests.spectrum_of_real_translates
#check QM.BoundaryReturns.word_heat
#check QM.PhaseGap.spectrum_of_three_readings
#check QM.normalizedWilsonLaw_eq
#check QM.group_transfer_form_gap

#print axioms QM.WilsonReturns.neighbour_predictor
#print axioms QM.WilsonReturns.cylinder_deficit
#print axioms QM.WilsonReturns.cylinder_clock
#print axioms QM.WilsonReturns.thermal_input
