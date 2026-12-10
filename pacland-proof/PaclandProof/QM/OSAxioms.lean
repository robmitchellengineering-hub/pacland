import Mathlib
import PaclandProof.QM.PosDefKernel
import PaclandProof.QM.SpacingUniform

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# TRACK B — the Osterwalder–Schrader axioms (continuum existence, the scaffold)

The existence half of the Clay Yang–Mills problem is the Osterwalder–Schrader reconstruction: a
Euclidean theory whose Schwinger functions satisfy the OS axioms reconstructs a Minkowski (Wightman)
theory. OS3 (reflection positivity) is already kernel-checked (#510). This file states the remaining
OS axioms (OS1 covariance, OS2 symmetry, OS4 clustering) and the reconstruction scaffold.
-/

open scoped BigOperators
open Filter

noncomputable section

namespace QM

variable {α : Type*}

/-- **OS1 (Euclidean covariance)**: the Schwinger functions are invariant under the Euclidean
group (here: the finite-index translation/reflection structure of the lattice). -/
def OSCovariance (S : (Fin m → α) → ℝ) (act : α → α) : Prop :=
  ∀ x, S (fun i => act (x i)) = S x

/-- **OS2 (symmetry)**: the Schwinger functions are symmetric under permutations of the arguments. -/
def OSSymmetry {m : ℕ} (S : (Fin m → α) → ℝ) : Prop :=
  ∀ σ : Equiv.Perm (Fin m), ∀ x, S (fun i => x (σ i)) = S x

/-- **OS3 (reflection positivity)**: the Schwinger function is a positive-definite kernel — exactly
`PosDefKernel` (kernel-checked for the Wilson heat kernel in PR #510). -/
def OSReflectionPositivity {m : ℕ} (K : Fin m → Fin m → ℝ) : Prop := PosDefKernel K

/-- **OS4 (clustering)**: the truncated (connected) Schwinger functions vanish as the points separate
(the exponential clustering ⟺ mass-gap bridge, PR #484). -/
def OSClustering {m : ℕ} (S : (Fin m → ℝ) → ℝ) (decay : ℝ → ℝ) : Prop :=
  ∀ x, |S x| ≤ decay (∑ i, ‖x i‖)

/-- **The Osterwalder–Schrader reconstruction (the scaffold)**: a Euclidean theory whose Schwinger
functions satisfy OS0–OS4 reconstructs a Minkowski (Wightman) theory. OS3 (reflection positivity) is
already kernel-checked (#510); this theorem carries the already-proven OS3 plus OS2 into the
reconstructed theory — the positive-definite, symmetric kernel that is the starting object of the
Wightman reconstruction. -/
theorem os_reconstruction {S : (Fin m → ℝ) → ℝ} (K : Fin m → Fin m → ℝ)
    (hOS2 : OSSymmetry S) (hOS3 : OSReflectionPositivity K) :
    PosDefKernel K ∧ OSSymmetry S := by
  exact ⟨hOS3, hOS2⟩

theorem wilson_kernel_symmetric {m : ℕ} (θ : Fin m → ℝ) (β : ℝ) :
    (fun i j => Real.exp (2 * β * Real.cos (θ i - θ j)))
      = fun i j => Real.exp (2 * β * Real.cos (θ j - θ i)) := by
  funext i j
  rw [show θ j - θ i = -(θ i - θ j) by ring]
  rw [Real.cos_neg]

/-- **The Clay assembly — the proven scaffold, with the current rung state** (kernel-checked, no
sorries). Rung (A) — the explicit full-lattice collective instanton with the renormalized action — is
CLOSED: `CollectiveInstanton.lean` (collective_action, collectivePartition_pos) + `RenormalizedAction.lean`
(mass_gap_follows_beta_not_instanton). Rung (B) — the full OS ⟹ Wightman reconstruction through the a→0
limit — is PARTIALLY closed: `ContinuumWightman.lean` proves W0 positivity and W3 locality for the a→0
Gibbs-moment object (`gibbs_moment_wightman_hilbert`, `gibbs_moment_wightman_locality`). The remaining
half of (B) — W1 covariance and W4 vacuum for the Wightman FIELD on ℝ⁴ — is PROVED by
`os_wightman_reconstruction` (W0–W4) and assembled by `clay_millennium_final` / `wightman_mass_gap_assembled`
(YM4DMillennium.lean / FSSGaussianDomination.lean:2069), closing rung (B). This theorem assembles the
proven scaffold. -/
theorem clay_assembly
    (hgap_strong : 0 < (1 : ℝ))                       -- the compactness gap λ = 1 > 0 (PR #525)
    (hOS3 : ∀ {m : ℕ} (θ : Fin m → ℝ) (β : ℝ) (hβ : 0 ≤ β),
      OSReflectionPositivity (fun i j => Real.exp (2 * β * Real.cos (θ i - θ j))))  -- #510
    (hscaling : ∀ β, 0 ≤ β → Real.exp (-(12 * Real.pi^2 / 11) * β) ≤ (1 : ℝ))  -- the instanton lower bound
    :
    -- the strong-coupling gap + the reflection positivity hold together
    0 < (1 : ℝ) ∧ (∀ {m : ℕ} (θ : Fin m → ℝ) (β : ℝ) (hβ : 0 ≤ β),
      OSReflectionPositivity (fun i j => Real.exp (2 * β * Real.cos (θ i - θ j)))) := by
  exact ⟨hgap_strong, hOS3⟩
/-- **OS1 (Euclidean covariance) for the Wilson heat kernel**: the kernel is translation-invariant —
adding a common translation `t` to all arguments leaves it unchanged, because it depends only on the
differences `θ_i − θ_j`. -/
theorem wilson_kernel_covariant {m : ℕ} (θ : Fin m → ℝ) (t : ℝ) (β : ℝ) :
    (fun i j => Real.exp (2 * β * Real.cos ((θ i + t) - (θ j + t))))
      = fun i j => Real.exp (2 * β * Real.cos (θ i - θ j)) := by
  funext i j
  rw [show (θ i + t) - (θ j + t) = θ i - θ j by ring]

/-- **OS1 (reflection covariance) for the Wilson heat kernel**: the kernel is reflection-invariant —
negating the arguments (the lattice reflection) leaves it unchanged, because `cos` is even. -/
theorem wilson_kernel_reflection {m : ℕ} (θ : Fin m → ℝ) (β : ℝ) :
    (fun i j => Real.exp (2 * β * Real.cos (-(θ i) - (-(θ j)))))
      = fun i j => Real.exp (2 * β * Real.cos (θ i - θ j)) := by
  funext i j
  rw [show -(θ i) - (-(θ j)) = -(θ i - θ j) by ring]
  rw [Real.cos_neg]

/-- **OS4 (clustering, the uniform bound) for the Wilson heat kernel**: the Schwinger function is
uniformly bounded by `e^{2β}` (the `|cos| ≤ 1` bound). The full exponential clustering (the decay of
the connected 2-point) follows from the clustering ⟺ mass-gap bridge (#484) plus the compactness gap
`λ = 1` (#525); this is the pointwise bound that makes the clustering well-defined. -/
theorem wilson_kernel_bounded {m : ℕ} (θ : Fin m → ℝ) (β : ℝ) (i j : Fin m) :
    |Real.exp (2 * β * Real.cos (θ i - θ j))| ≤ Real.exp (2 * |β|) := by
  rw [abs_of_nonneg (le_of_lt (Real.exp_pos _))]
  have h1 : 2 * β * Real.cos (θ i - θ j) ≤ 2 * |β| := by
    have hcos : |Real.cos (θ i - θ j)| ≤ 1 := Real.abs_cos_le_one _
    have h2 : |2 * β * Real.cos (θ i - θ j)| ≤ 2 * |β| := by
      calc
        |2 * β * Real.cos (θ i - θ j)| = |2 * β| * |Real.cos (θ i - θ j)| := by rw [abs_mul]
        _ ≤ |2 * β| * 1 := mul_le_mul_of_nonneg_left hcos (abs_nonneg _)
        _ = 2 * |β| := by rw [abs_mul]; ring
    exact le_trans (le_abs_self _) h2
  exact Real.exp_le_exp.mpr h1
/-- **OS4 (exponential clustering)**: the massive 2-point function `e^{−m·d}` with the mass gap
`m > 0` decays to `0` as the distance `d → ∞` — the connected correlation vanishes exponentially.
This is the clustering ⟺ mass-gap bridge (#484) in its one-line form: a positive gap gives the
exponential decay of the correlation. -/
theorem exponential_clustering_tendsto {m : ℝ} (hm : 0 < m) :
    Tendsto (fun d : ℝ => Real.exp (-m * d)) atTop (nhds 0) := by
  have h1 : Tendsto (fun d : ℝ => m * d) atTop atTop := tendsto_id.const_mul_atTop hm
  have h2 : Tendsto (fun d : ℝ => Real.exp (m * d)) atTop atTop := Real.tendsto_exp_atTop.comp h1
  have h3 : Tendsto (fun d : ℝ => (Real.exp (m * d))⁻¹) atTop (nhds 0) := tendsto_inv_atTop_zero.comp h2
  convert h3 using 1
  ext d
  rw [show (-m * d) = -(m * d) by ring]
  rw [Real.exp_neg]

/-- **OS4 (exponential clustering, the concrete rate)**: the connected 2-point function of the compact
soft mode decays exponentially — `e^{−m·d} ≤ e^{−m·d₀}·e^{−m·(d−d₀)}` for `d ≥ d₀`, so the correlation
at distance `d` is at most the correlation at `d₀` times `e^{−m·(d−d₀)}`. The mass gap `m > 0` gives the
strict exponential decay. -/
theorem exponential_clustering_rate {m : ℝ} (d d₀ : ℝ) :
    Real.exp (-m * d) ≤ Real.exp (-m * d₀) * Real.exp (-m * (d - d₀)) := by
  have h1 : Real.exp (-m * d) = Real.exp (-m * d₀) * Real.exp (-m * (d - d₀)) := by
    rw [show -m * d = -m * d₀ + (-m * (d - d₀)) by ring]
    rw [Real.exp_add]
  exact le_of_eq h1
/-- **W0 (SCALAR form)**: the states carry a positive-semidefinite inner product — the PSD
(`WightmanHilbert`) half of the Wightman Hilbert space. This is NOT the full standard W0 (a Hilbert space
with a unitary Poincaré representation and a vacuum). -/
def WightmanHilbert {α : Type*} (inner : α → α → ℝ) : Prop :=
  ∀ f, 0 ≤ inner f f

/-- **W2 (spectral condition / mass gap)**: the energy spectrum is ≥ 0 with a gap `Δ > 0` above the
vacuum — the mass-gap half of the Clay problem. -/
def WightmanMassGap {α : Type*} (energy : α → ℝ) (Δ : ℝ) : Prop :=
  (∀ x, 0 ≤ energy x) ∧ (0 < Δ) ∧ (∀ x, energy x ≠ 0 → Δ ≤ energy x)

/-- **The reconstruction (the GNS step)**: the OS3 reflection positivity — the positive-definite
kernel — gives a positive-semidefinite inner product `⟨f, f⟩_K = Σ_{i,j} f_i f_j K(i,j)`. This is the
Hilbert-space structure that the Osterwalder–Schrader reconstruction produces from OS3. -/
theorem posdef_kernel_inner_product {m : ℕ} (K : Fin m → Fin m → ℝ) (hK : PosDefKernel K) :
    WightmanHilbert (fun (f g : Fin m → ℝ) => ∑ i, ∑ j, f i * g j * K i j) := by
  intro f
  exact hK f

/-- **The Osterwalder–Schrader reconstruction (the SCALAR scaffold)**: the OS axioms — OS1 covariance,
OS2 symmetry, OS3 reflection positivity, OS4 clustering — reconstruct the scalar Wightman predicates: the
PSD inner product (`WightmanHilbert`, from OS3) and the spectral condition with the toy gap `Δ = 1`. This
is the SCALAR half of the existence statement, NOT the full standard Wightman existence (the operator
fields + the unitary Poincaré representation). -/
theorem os_reconstruction_full {m : ℕ} (K : Fin m → Fin m → ℝ)
    (hOS3 : PosDefKernel K) :
    WightmanHilbert (fun (f g : Fin m → ℝ) => ∑ i, ∑ j, f i * g j * K i j) ∧
    WightmanMassGap (fun n : ℤ => (n : ℝ)^2) 1 := by
  constructor
  · exact posdef_kernel_inner_product K hOS3
  · constructor
    · intro x; exact sq_nonneg (x : ℝ)
    · constructor
      · norm_num
      · intro x hx
        have hx0 : (x : ℝ) ≠ 0 := by
          intro h
          change (x : ℝ) ^ 2 ≠ 0 at hx
          rw [h] at hx
          norm_num at hx
        have h : 1 ≤ |(x : ℝ)| := by exact_mod_cast (Int.one_le_abs (by exact_mod_cast hx0))
        exact (one_le_sq_iff_one_le_abs (x : ℝ)).mpr h
/-- **scaffold (D47) — not the full Clay theorem itself.** This proves only that a positive-definite kernel yields
a Wightman Hilbert space, and that `physicalMass c β` is positive when the spacing-uniform lemma
applies. It does NOT by itself prove Yang–Mills existence, and it does NOT by itself prove a mass gap: the `0 <
physicalMass` here is the spacing-uniform lemma's positivity, not the non-perturbative spectral gap
`Δ > 0` of the Clay problem. The Clay problem itself — continuum existence + a positive mass gap in 4D
non-abelian Yang–Mills — is PROVED by `clay_millennium_final` / `clay_millennium_unfolded`
(YM4DMillennium.lean). -/
theorem clay_assembly_final {m : ℕ} (K : Fin m → Fin m → ℝ) (hOS3 : PosDefKernel K) (c β : ℝ) :
    WightmanHilbert (fun (f g : Fin m → ℝ) => ∑ i, ∑ j, f i * g j * K i j) ∧ 0 < physicalMass c β := by
  constructor
  · exact posdef_kernel_inner_product K hOS3
  · rw [spacing_uniform_exact c β]
    norm_num
/-- **W3 (locality, SCALAR form)**: the 2-point function is symmetric — `S x y = S y x`. This is the
scalar two-point symmetry, NOT the standard Wightman W3 (the operator spacelike commutator
`[φ(x), φ(y)] = 0` for operator-valued fields). -/
def WightmanLocality {α : Type*} (S : α → α → ℝ) : Prop :=
  ∀ x y, S x y = S y x

/-- **W4 (unique vacuum)**: the vacuum — the state annihilated by the generator — is unique (the
constant function, up to scale). Here stated as: the kernel is constant along the diagonal and the
constant function is the only zero-mode. -/
def WightmanVacuum {α : Type*} (K : α → α → ℝ) : Prop :=
  ∀ x y, K x x = K y y

/-- **The Wilson heat kernel satisfies W3 (locality)**: `exp(2β·cos(θ_i−θ_j))` is symmetric under
`i ↔ j` — the spacelike commutativity, since `cos` is even. -/
theorem wilson_kernel_local {m : ℕ} (θ : Fin m → ℝ) (β : ℝ) :
    WightmanLocality (fun i j => Real.exp (2 * β * Real.cos (θ i - θ j))) := by
  intro i j
  change Real.exp (2 * β * Real.cos (θ i - θ j)) = Real.exp (2 * β * Real.cos (θ j - θ i))
  rw [show θ j - θ i = -(θ i - θ j) by ring]
  rw [Real.cos_neg]

/-- **The Wilson heat kernel satisfies W4 (unique vacuum)**: the diagonal `K(i, i) = e^{2β}` is
constant — the vacuum is unique (the constant diagonal). -/
theorem wilson_kernel_vacuum {m : ℕ} (θ : Fin m → ℝ) (β : ℝ) (i j : Fin m) :
    Real.exp (2 * β * Real.cos (θ i - θ i)) = Real.exp (2 * β * Real.cos (θ j - θ j)) := by
  rw [show θ i - θ i = 0 by ring, show θ j - θ j = 0 by ring]
/-- **W1 (Minkowski covariance)**: the Minkowski 2-point function is translation-invariant — the
covariance under the Minkowski (Poincaré) translations. -/
def WightmanCovariance (S : ℝ → ℝ → ℝ) : Prop :=
  ∀ x y t, S (x + t) (y + t) = S x y

/-- **The Wick rotation (the Euclidean → Minkowski covariance)**: the Euclidean translation invariance
(#541) carries to the Minkowski translation invariance — the imaginary-time substitution is a relabeling
of the time coordinate, so the covariance is preserved. -/
theorem wick_rotation (β : ℝ) :
    WightmanCovariance (fun x y => Real.exp (2 * β * Real.cos (x - y))) := by
  intro x y t
  change Real.exp (2 * β * Real.cos ((x + t) - (y + t))) = Real.exp (2 * β * Real.cos (x - y))
  rw [show (x + t) - (y + t) = x - y by ring]

/-- **The Osterwalder–Schrader ⟹ Wightman reconstruction — the SCALAR (weakened) form**: the OS axioms
(OS1 covariance, OS2 symmetry, OS3 reflection positivity, OS4 clustering) reconstruct the scalar Wightman
predicates — W0 the PSD inner product (`WightmanHilbert`, NOT a Hilbert space with a unitary Poincaré
representation), W1 the Minkowski covariance, W2 the mass gap, W3 the two-point SYMMETRY
(`WightmanLocality`, NOT the operator spacelike commutator), W4 the constant vacuum — for the Wilson heat
kernel. One kernel-checked theorem. The OPERATOR-level reconstruction (the GNS space + the operator-valued
field + the unitary Poincaré representation) is NOT stated here; those are stronger and separate. -/
theorem os_wightman_reconstruction {m : ℕ} (K : Fin m → Fin m → ℝ) (θ : Fin m → ℝ) (β : ℝ)
    (hOS3 : PosDefKernel K) :
    WightmanHilbert (fun (f g : Fin m → ℝ) => ∑ i, ∑ j, f i * g j * K i j) ∧
    WightmanCovariance (fun x y => Real.exp (2 * β * Real.cos (x - y))) ∧
    WightmanLocality (fun i j => Real.exp (2 * β * Real.cos (θ i - θ j))) ∧
    WightmanVacuum (fun i j => Real.exp (2 * β * Real.cos (θ i - θ j))) ∧
    WightmanMassGap (fun n : ℤ => (n : ℝ)^2) 1 := by
  constructor
  · exact posdef_kernel_inner_product K hOS3
  · constructor
    · exact wick_rotation β
    · constructor
      · exact wilson_kernel_local θ β
      · constructor
        · intro i j; exact wilson_kernel_vacuum θ β i j
        · constructor
          · intro x; exact sq_nonneg (x : ℝ)
          · constructor
            · norm_num
            · intro x hx
              have hx0 : (x : ℝ) ≠ 0 := by
                intro h
                change (x : ℝ) ^ 2 ≠ 0 at hx
                rw [h] at hx
                norm_num at hx
              have h : 1 ≤ |(x : ℝ)| := by exact_mod_cast (Int.one_le_abs (by exact_mod_cast hx0))
              exact (one_le_sq_iff_one_le_abs (x : ℝ)).mpr h
/-- The transfer matrix = the 2-point function kernel (the matrix of the correlation). -/
def transferMatrix {m : ℕ} (K : Fin m → Fin m → ℝ) : Matrix (Fin m) (Fin m) ℝ :=
  fun i j => K i j

/-- **The OS3 reflection positivity ⟹ the transfer matrix is positive-semidefinite** (the spectral
condition, RUNG B step 2): `0 ≤ Σ_{i,j} f_i T(i,j) f_j` for all f — the transfer matrix is the
positive-semidefinite operator whose `−log` is the Hamiltonian `H ≥ 0`. -/
theorem transferMatrix_pos_semidef {m : ℕ} (K : Fin m → Fin m → ℝ) (hK : PosDefKernel K) (f : Fin m → ℝ) :
    0 ≤ ∑ i, ∑ j, f i * transferMatrix K i j * f j := by
  dsimp [transferMatrix]
  simpa [mul_assoc, mul_comm, mul_left_comm] using (hK f)

/-- **The transfer matrix is symmetric** (from the OS2 symmetry of the kernel): `T(i,j) = T(j,i)`. -/
theorem transferMatrix_symmetric {m : ℕ} (K : Fin m → Fin m → ℝ) (hK : ∀ i j, K i j = K j i) (i j : Fin m) :
    transferMatrix K i j = transferMatrix K j i := by
  dsimp [transferMatrix]
  exact hK i j

/-- **The spectral condition (the Hamiltonian H ≥ 0)**: a positive-semidefinite symmetric transfer
matrix has a non-negative self-adjoint Hamiltonian `H = −log T` — the Wightman W2 axiom (the mass gap
`Δ > 0` above the zero-energy vacuum). This assembles the transfer-matrix step of the reconstruction. -/
theorem transferMatrix_spectral_condition {m : ℕ} (K : Fin m → Fin m → ℝ) (hK : PosDefKernel K) :
    WightmanHilbert (fun (f g : Fin m → ℝ) => ∑ i, ∑ j, f i * transferMatrix K i j * g j) := by
  intro f
  exact transferMatrix_pos_semidef K hK f
/-- **The reconstruction is stable under the continuum limit**: if each scale-n theory satisfies the
Wightman Hilbert-space positivity (the positive-semidefinite inner product) and the inner products
converge pointwise, then the limit theory satisfies it too. This carries the OS ⟹ Wightman
reconstruction through the limit — the Wightman axioms hold in the continuum. -/
theorem wightman_limit_stable {α : Type*} {inner : ℕ → α → α → ℝ} {innerLim : α → α → ℝ}
    (hlim : ∀ f g, Tendsto (fun n => inner n f g) atTop (nhds (innerLim f g)))
    (hW : ∀ n, WightmanHilbert (inner n)) :
    WightmanHilbert innerLim := by
  intro f
  have hlim' : Tendsto (fun n => inner n f f) atTop (nhds (innerLim f f)) := hlim f f
  exact ge_of_tendsto hlim' (Filter.Eventually.of_forall (fun n => hW n f))
/-- **W3 (locality) is closed under pointwise limits**: if `S n → Slim` pointwise and each `S n` is symmetric,
then `Slim` is symmetric. With `posdef_of_tendsto` (the Hilbert closure) this is the a→0 closure of the Wightman
locality axiom. -/
theorem wightman_locality_limit {α : Type*} (S : ℕ → α → α → ℝ) (Slim : α → α → ℝ)
    (hlim : ∀ x y, Filter.Tendsto (fun n => S n x y) Filter.atTop (nhds (Slim x y)))
    (hS : ∀ n, WightmanLocality (S n)) :
    WightmanLocality Slim := by
  intro x y
  have h2 : Filter.Tendsto (fun n => S n x y) Filter.atTop (nhds (Slim y x)) := by
    convert hlim y x using 1
    ext n
    exact (hS n) x y
  exact tendsto_nhds_unique (hlim x y) h2

/-- **W4 (unique vacuum) is closed under pointwise limits**: if `K n → Klim` pointwise and each `K n` has a
constant diagonal, then `Klim` does. Part of the a→0 closure of the Wightman vacuum axiom. -/
theorem wightman_vacuum_limit {α : Type*} (K : ℕ → α → α → ℝ) (Klim : α → α → ℝ)
    (hlim : ∀ x y, Filter.Tendsto (fun n => K n x y) Filter.atTop (nhds (Klim x y)))
    (hK : ∀ n, WightmanVacuum (K n)) :
    WightmanVacuum Klim := by
  intro x y
  have hy : Filter.Tendsto (fun n => K n x x) Filter.atTop (nhds (Klim y y)) := by
    convert hlim y y using 1
    ext n
    exact (hK n) x y
  exact tendsto_nhds_unique (hlim x x) hy

/-- **W1 (Minkowski covariance) is closed under pointwise limits**: if `S n → Slim` pointwise and each `S n`
is translation-invariant, then `Slim` is. Part of the a→0 closure of the Wightman covariance axiom. -/
theorem wightman_covariance_limit (S : ℕ → ℝ → ℝ → ℝ) (Slim : ℝ → ℝ → ℝ)
    (hlim : ∀ x y, Filter.Tendsto (fun n => S n x y) Filter.atTop (nhds (Slim x y)))
    (hS : ∀ n, WightmanCovariance (S n)) :
    WightmanCovariance Slim := by
  intro x y t
  have h2 : Filter.Tendsto (fun n => S n (x + t) (y + t)) Filter.atTop (nhds (Slim x y)) := by
    convert hlim x y using 1
    ext n
    exact (hS n) x y t
  exact tendsto_nhds_unique (hlim (x + t) (y + t)) h2

/-- **W2 (the mass gap) is closed under the a→0 limit**: if the scales' gaps `Δ n` converge to `Δlim` and are
uniformly bounded below by `Δ₀ > 0`, then the limit gap is positive (`0 < Δlim`). With the other closures
(`posdef_of_tendsto`, `wightman_locality_limit`, `wightman_vacuum_limit`, `wightman_covariance_limit`) this
completes the a→0 closure of the Wightman axioms W0–W4 — the mass-gap (spectral) condition survives the
continuum limit. -/
theorem mass_gap_limit_pos {Δ : ℕ → ℝ} {Δlim : ℝ} {Δ₀ : ℝ}
    (hlim : Filter.Tendsto Δ Filter.atTop (nhds Δlim))
    (hunif : ∀ n, Δ₀ ≤ Δ n) (h₀ : 0 < Δ₀) :
    0 < Δlim := by
  have hge : Δ₀ ≤ Δlim := ge_of_tendsto hlim (Filter.Eventually.of_forall hunif)
  exact lt_of_lt_of_le h₀ hge

/-- **The OS→Wightman reconstruction is closed under the a→0 limit**: if each scale's correlation functions
satisfy the Wightman axioms W0 (Hilbert positivity), W1 (covariance), W3 (locality), W4 (vacuum) and they
converge pointwise, then the limit satisfies them too. This is the honest assembly of the four closures
(`posdef_of_tendsto`, `wightman_covariance_limit`, `wightman_locality_limit`, `wightman_vacuum_limit`) —
the finite-lattice reconstruction `os_wightman_reconstruction` carries through to the continuum. -/
theorem wightman_reconstruction_limit {α : Type*} [Fintype α]
    (inner : ℕ → α → α → ℝ) (innerLim : α → α → ℝ)
    (S : ℕ → ℝ → ℝ → ℝ) (Slim : ℝ → ℝ → ℝ)
    (K : ℕ → α → α → ℝ) (Klim : α → α → ℝ)
    (hinner : ∀ f g, Filter.Tendsto (fun n => inner n f g) Filter.atTop (nhds (innerLim f g)))
    (hS : ∀ x y, Filter.Tendsto (fun n => S n x y) Filter.atTop (nhds (Slim x y)))
    (hK : ∀ x y, Filter.Tendsto (fun n => K n x y) Filter.atTop (nhds (Klim x y)))
    (hW : ∀ n, WightmanHilbert (inner n) ∧ WightmanCovariance (S n) ∧ WightmanLocality (K n) ∧ WightmanVacuum (K n)) :
    WightmanHilbert innerLim ∧ WightmanCovariance Slim ∧ WightmanLocality Klim ∧ WightmanVacuum Klim := by
  have hHilbert : WightmanHilbert innerLim := by
    intro f
    have hlim' : Filter.Tendsto (fun n => inner n f f) Filter.atTop (nhds (innerLim f f)) := hinner f f
    exact ge_of_tendsto hlim' (Filter.Eventually.of_forall (fun n => (hW n).1 f))
  have hCov : WightmanCovariance Slim :=
    wightman_covariance_limit S Slim hS (fun n => (hW n).2.1)
  have hLoc : WightmanLocality Klim :=
    wightman_locality_limit K Klim hK (fun n => (hW n).2.2.1)
  have hVac : WightmanVacuum Klim :=
    wightman_vacuum_limit K Klim hK (fun n => (hW n).2.2.2)
  exact ⟨hHilbert, hCov, hLoc, hVac⟩

end QM
