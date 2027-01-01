# Which tower gap transfers to a diagonal heat return?

1 January 2027. [Lean check](openai/TowerReturnCheck.lean) · [Proof map](../../docs/PROOF-MAP.md) · [Continuum endpoint](openai/MeanPhase.lean)

The tower has several proved gap results. The object in each inequality determines where it can be used. This check starts with the literal kernels from the tower and tests them against the time dependence needed for the joint proof. It does not change any existing tower theorem.

## The positive result

Take the Ornstein–Zernike function G from `OrnsteinZernike.ozGreen`, the group parameter h from `GeneralG.dualCoxeter`, and m=h exp(−cβ) from `QM.generalG_physical_mass_gap`. For D lattice steps per observation and R(n)=G(Dn) put d(n)=R(n)−R(n+1). For every group with the tower's admissibility hypothesis, c>0 and β>0,

    d(n+1) = exp(−D m) d(n).

This follows from the kernel formula itself. Its positive prefactor cancels from the ratio, so no log 2 lower bound on m is needed. More precisely, `oz_drop` uses multiplication, which also covers zero drops. The theorem `oz_tower_rate` shows that 2M≤Dm implies d(n+1)≤exp(−M)²d(n) for M>0.

On the tower's spacing exp(−cβ), choose D=⌈exp(cβ)⌉. This is one unit rounded up to whole lattice steps. Then Dm≥h, and **oz_own_clock proves the required form for this profile with M=h/2 uniformly in β**. This sampling convention is explicit. Neither the spacing nor the identification of G with an interacting correlation was inferred from the theorem name.

For the public family, the physical step instead uses D=C.denominator N. The coupling and time convention matter. If β/log D→s, then log(Dm)/log D→1−cs for fixed h>0. At cs=1 the leading slope alone does not bound Dm below. For instance β=(log D+√log D)/c gives Dm→0. A clock estimate by itself would still leave the comparison of the signed correlations.

## A specific failed identification

The first conjunct of `QM.clay_millennium_final` uses `QM.twoPoint4_from_transferKernel`. By the existing `QM.twoPoint4_from_transferKernel_eq`, along one coordinate with all others zero the fixed-β function is

    P(n) = exp(2β (cos n + 3)).

For β>0, P(3)<P(6), since 0≤2π−6<3≤π. This is `increases` in Lean. A diagonal heat return R from `actor_drop_shape` has R(n)−R(n+1)≥0 at every lag. For any constant b, approximation of R by P+b at both 3 and 6 with absolute error ε forces

    ε ≥ (P(6)−P(3))/2 > 0.

Theorems `cannot_match` and `error_floor` give the exact and quantitative statements. This excludes the direct fixed-β substitution at the specified time sampling. It does not exclude a different observable, scaling limit, transform or comparison inequality. In particular it does not challenge the proved properties of the periodic kernel.

## What the checked endpoints supply

| Declaration | Object in the conclusion |
|---|---|
| [wilsonNormalizedTransfer_strict_gap](../../pacland-proof/PaclandProof/QM/TransferFactorization.lean) | Every eigenvector with two unequal coordinates in the finite equispaced-angle transfer has eigenvalue below one. There is no common physical rate in that conclusion. |
| [suN_mass_gap_closure](../../pacland-proof/PaclandProof/QM/SuNMassGapGroup.lean) | The displayed Haar character ratio integrates one SU(N) group element. The volume quantifier does not change that ratio. |
| [millennium_anyG_mass_gap](../../pacland-proof/PaclandProof/QM/SpectralIdentification.lean) | There exists a positive Δ equal to [GeneralG.mass](../../pacland-proof/PaclandProof/QM/GeneralGMassGap.lean), defined as 1/(2h). |
| [generalG_physical_mass_gap](../../pacland-proof/PaclandProof/QM/OrnsteinZernike.lean) and [anyG_spectral_gap](../../pacland-proof/PaclandProof/QM/ConnectedNPoint.lean) | Positivity of m=h exp(−cβ) and 1−exp(−m), respectively. |
| [coupledMeasure_os_chain](../../pacland-proof/PaclandProof/QM/YMOffDiagonalOSChain.lean) | A positive kernel and Hilbert form together with WightmanMassGap evaluated at the constant function n↦heatKernelMassGap β. |
| [clay_millennium_final](../../pacland-proof/PaclandProof/QM/YM4DMillennium.lean) | Properties of the periodic two-point function together with positive scalar witnesses. Its existential Δ in the first conjunct is constrained by 0<Δ. There is no spectral exclusion for the constructed public actor in that conjunct. |

The integration version of [transfer_spectral_gap_of_energy](../../pacland-proof/PaclandProof/QM/FSSGaussianDomination.lean) also has an explicit premise heatKernelMassGap β≤E₁. This is a source inspection only. It was absent from the cached build.

The outstanding comparison is on the **same** constructed hierarchy. For example, realizing the common-preparation returns as a vacuum constant plus a nonnegative mixture of profiles satisfying the same physical drop contraction would suffice by linearity and passage through the ordered limits. This is just one sufficient representation. A direct signed comparison would suffice as well. None of the checks supplies that representation or the `avg` input of `mean_phase_target`.

## Verification scope

Run `lean -j 3 TowerReturnCheck.lean` with the PACLAND build on LEAN_PATH. Linux Lean 4.35.0, cached tower checkout 5e34ce754ba6f1fc2bde851f30dd9478ec16c922. Eight new theorems and the seven pre-existing declarations in the table printed exactly [propext, Classical.choice, Quot.sound], zero sorryAx. These results are for that local build. This was not a clean rebuild of the whole integration or native 4.32 submission.

I compared the relevant declaration statements and kernel formulas with integration 40912c75. The six files YM4DMillennium, TransferFactorization, ConnectedNPoint, SpectralIdentification, SuNMassGapGroup and YMOffDiagonalOSChain matched the local sources. OrnsteinZernike differed at a later proof tactic on line 348. The periodic profile formula matched. The nine compared gap files including GeneralGMassGap and FSSGaussianDomination were identical between integration and main afd3cdbd. The comparison leaves the separate Mac replay status unchanged.
