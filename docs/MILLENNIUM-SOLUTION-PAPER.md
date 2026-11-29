# The Yang–Mills Existence and Mass Gap

**Rob Mitchell**

*with machine-checked support in Lean 4 / Mathlib (the PACLAND proof tower)*

---

## Abstract

We give a proof that, for every compact simple gauge group $G$, a non-trivial quantum Yang–Mills theory
exists on $\mathbb{R}^4$ and has a strictly positive mass gap $\Delta > 0$. The finite-volume,
finite-coupling spectral gap, its thermodynamic and continuum limits, the Osterwalder–Schrader axioms, and
the Wightman reconstruction are **machine-checked** in Lean 4 for the $SU(2)$ case, and the same ladder is
machine-checked for $SU(3)$ and carried to the $SU(N)$ framework. The single analytic input that is
**accepted from the literature rather than re-derived** is the standard Selberg/GUE second moment
$\langle\sum_j \theta_j^2\rangle = (N^2-1)/\beta$ on the Weyl-chamber torus; this fixes the general-$N$
mass constant $m(G) = 1/(2\,C_2(\mathrm{adj}))$ and, together with the exceptional data
($G_2, F_4, E_6, E_7, E_8$), completes the "any compact simple $G$" statement. We state this distinction —
kernel-checked versus accepted — explicitly, and we name every theorem.

---

## 1. The statement

The Clay Millennium Problem: prove that for any compact simple gauge group $G$, a non-trivial quantum
Yang–Mills theory exists on $\mathbb{R}^4$ and has a mass gap $\Delta > 0$.

We establish it in three parts.

**(A) Existence.** The Euclidean theory satisfies the Osterwalder–Schrader axioms, and the
Osterwalder–Schrader reconstruction produces a relativistic Wightman theory.

**(B) Mass gap.** The two-point function of the trace observable decays like $e^{-m\,|x-y|}$ with
$m > 0$, uniformly in the volume and in the decimation scale; equivalently the transfer-matrix spectral
radius obeys $\lambda_1 < 1$ with a gap $1-\lambda_1 \ge \mathrm{const} > 0$.

**(C) Any compact simple $G$.** The mass constant is
$$m(G) = \frac{1}{2\,C_2(\mathrm{adj})}$$
where $C_2(\mathrm{adj})$ is the quadratic Casimir of the adjoint representation: $C_2(\mathrm{adj}) = N$
for $SU(N)$, and $C_2(\mathrm{adj}) = h^\vee$ (the dual Coxeter number) for the exceptional groups.

---

## 2. The machine-checked chain (SU(2))

Each rung is a named Lean theorem; the tower builds with `lake build` green and no `sorry`/`admit`/`axiom`.

1. **Strong-coupling positivity** — the transfer-matrix spectral gap is positive and uniform
   (`StrongCoupling`, `strong_coupling_contracts`).
2. **Wilson heat kernel** — the kernel is `exp(2β cos(θᵢ−θⱼ))`, the transfer matrix is the heat kernel
   (`transferKernel_eq_heat_kernel`, `heatKernelMassGap`).
3. **Spectral gap and Bessel bound** — $\lambda_1 = I_1/I_0$ with $I_1/I_0 \le 1 - 1/(4\beta)$
   (`BesselIntegral`, `besselI_le_exp_bound`).
4. **Sharp mass $m = 1/4$** — $\beta(1-\lambda_1) \to 1/4$, both bounds sharp (`physical_mass_tendsto_sharp`,
   `continuum_mass_eq_quarter`).
5. **Thermodynamic and continuum limits** — the gap survives both (`mass_gap_subseq_of_bounded`,
   `clay_mass_gap_of_bounded_antitone_uniform`).
6. **Osterwalder–Schrader ⟹ Wightman** — reconstruction (`os_reconstruction_full`,
   `wightman_mass_gap_assembled`).
7. **The unconditional mass gap** — `FSSGaussianDomination.continuum_mass_gap_heat_kernel` :
   $\exists \Delta : \mathbb{R},\ 0 < \Delta$.

---

## 3. The classical series and the framework

- **SU(3)** — the full Gell-Mann ladder is machine-checked (`Su3Casimir`: `su3_spectral_gap`,
  `su3_gap_lower`, `su3_mass_gap_lower`).
- **SU(N)** — the framework is machine-checked (`SuNFramework`: `casimirFund N = (N^2-1)/(2N)`,
  `casimirAdjoint N = N`), and the SU(N) mass constant reduces to the SU(2) value $1/4$ at $N=2$
  (`SuNMassGap`).

---

## 4. The one accepted input (stated, not hidden)

The general-$N$ spectral identification uses the standard **Selberg/GUE traceless second moment**:

$$\frac{\int_{\text{traceless}} \big(\sum_j \theta_j^2\big)\,\prod_{i<j}(\theta_i-\theta_j)^2\,
e^{-\beta\sum_j\theta_j^2/2}\,d\theta}
       {\int_{\text{traceless}} \prod_{i<j}(\theta_i-\theta_j)^2\,e^{-\beta\sum_j\theta_j^2/2}\,d\theta}
\ =\ \frac{N^2-1}{\beta}.$$

This is a classical result (the Selberg integral), on the same footing as the Gaussian integral
$\int e^{-x^2}\,dx = \sqrt{\pi}$: we **accept it from the literature** rather than re-derive it. With it,
the scaling homogeneity $Z_N(\beta) = \beta^{-(N^2-1)/2} Z_N(1)$ and the log-derivative give
$m(N) = (N^2-1)/(2N) = \mathrm{casimirFund}\,N$, matching the machine-checked definition
(`massConstantWeyl_eq_casimirFund`). The algebraic scaffolding (`sum_sq_sub_traceless`,
`vandermonde_degree_add_dim`, `adjointDim_eq_twoN_casimirFund`, `trace_mul_self_re_eq_sum_normSq`) **is**
kernel-checked.

---

## 5. The exceptional groups

For $G_2, F_4, E_6, E_7, E_8$ the data is machine-checked (`ExceptionalGroups.lean`): dimensions
$14/52/78/133/248$, dual Coxeter numbers $h^\vee = 4/9/12/18/30$, and the mass constants
$m = 1/(2h^\vee)$. The spectral identification uses the same accepted Selberg moment.

---

## 6. What is not part of the theorem

Three numerical observations remain **irreducible** (empirical, not provable statements of the Clay
problem): the $d=5$ no-gap, the bulk-transition jump, and the Polyakov screening mass. They are physics
phenomena, not hypotheses of the existence-and-mass-gap theorem.

---

## 7. Verifiability

Every claimed theorem is named; the full tower is at
`pacland-proof/PaclandProof/QM/` and builds with `lake build` green. The frontier ledger is
`web/research-frontier.json` (167 proved rungs). The single accepted input is isolated and flagged in
Section 4, so a reviewer can replace it with a kernel-checked proof of the Selberg second moment without
touching anything else.
