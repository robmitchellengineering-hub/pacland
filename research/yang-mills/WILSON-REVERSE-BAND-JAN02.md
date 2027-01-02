# Isolating the periodic reverse contribution on the Wilson law

2 January 2027. Follows 1be4c000. The statement below bounds the reverse contribution to the signed reflected defect. It does not bound the entire far-plane conditional innovation. Those quantities have no proved identification. B remains open.

## 1. Physical coordinates and the Wilson input

Use the same C from YangMills.constructed, a positive-time smeared Banks.stem F, site reflection θ and integer physical translations τ. Pin the two planes, and set

    v_i = τ_(2i) F,    R_j = Re E[(θF)* τ_(2j)F].

Here * denotes complex conjugation. Keep all translates up through 2H strictly in the half-cell, allowing for the stencil. Use the real part of the Hermitian Gram form, or realify the space. This round deliberately uses a two-unit step to avoid half-site rounding. The matrix (R_(i+j)) for 0≤i,j≤H is PSD by reflecting the v_i. The shifted matrix (R_(i+j+1)) for 0≤i,j<H is PSD by reflecting the τ_1 v_i. Both assertions use invariance under an integral translation and θτ_t = τ_(-t)θ. No cutoff transfer spectrum or positivity of a finite temperature energy difference is assumed.

Source audit of the local OpenAI submission: YM/Extraction/Banks.lean plane, stem, kept; YM/Extraction/Pairs.lean Banks.at_cut (not in Banks.lean); YM/Slice/Reflection.lean reflected_positive and YM/Cells/Certificate.lean laws. The separate shifted-stem support, sufficient token index, and physical translation identifications still need a Lean adapter. For any fixed finite translate list the strict supports can be arranged by choosing the period first and then the mesh. The proof uses original normalized Wilson form, including both periodic halves. No boundary law is replaced.

## 2. Finite Gram compression including singular rows (written proof)

Realize the first PSD matrix by vectors v_0 through v_H. Let P project onto the span W of v_0 through v_(H−1), H≥1. Define T v_i=P v_(i+1) on W. For a relation ∑ c_i v_i=0 the shifted combination is orthogonal to W, since its pairing with v_j is the pairing of the original combination with v_(j+1). This proves well-definedness even when the initial Gram matrix is singular. Hankel symmetry makes T symmetric, and the shifted PSD matrix makes T positive. Diagonalize on W with weights w=‖P_x v_0‖² and eigenvalues x≥0. Then

    R_j = ∑ w x^j for 0≤j≤2H−1,     ∑ w x^(2H) ≤ R_(2H).

Indeed T^i v_0=v_i up to H−1 and T^H v_0=P v_H. Pair the two powers with indices differing by at most one. At the final even index projection can only decrease the norm. Zero space gives the zero sum. These nodes are finite quadrature coordinates, not identified with physical energy levels.

## 3. Removing the reverse contribution

Use X=F−τ_2 F and a(n)=RP(τ_(2n)X,τ_(2n)X)=R_(2n)−2R_(2n+1)+R_(2n+2). Set q=e^(−2M) as in CommonPlant, Q=q^4. For n+2 < H put k=H−n−1. The signed defect is exactly

    a(n+1)−Q a(n) = ∑ w x^(2n) (1−x)^2 (x²−Q).

Compression may have x>1. For these nodes k(x−1)≤x^k−1 gives

    ∑_(x>1) w x^(2n)(1−x)^2(x²−Q) ≤ R_(2H)/k².

No inverse of a small partition function enters. This is one-sided control on the signed defect. It does not justify dropping the far gain in the earlier projection identity. For fixed n one can even take fixed H first, mesh then volume, then H→∞. The limiting terminal return is bounded by R_0 by the chamber contraction. For H varying with the volume one must instead control R_(2H)/k² explicitly. Never infer this from fixed-lag convergence.

## 4. A test using only two squared Wilson forms

For δ>0 cover 0≤x<1−δ, x²>Q+δ by |x−c|≤r, r≥0. For example use the endpoints √(Q+δ), 1−δ if ordered. Choose a real polynomial y of degree at most H−1−m with integer m≥1. Put Y=y(τ_2)F, and write ‖ · ‖² for the finite reflected form.

    a(n+1)−Q a(n) ≤ δ R_0 + R_(2H)/k²
      + 2 ( ‖F−(τ_2−c)^m Y‖² + r^(2m) ‖Y‖² ).                    (1)

For x≤1 outside the band the positive integrand costs at most δ, by x²−Q≤δ or (1−x)^2≤1−x≤δ. Inside the band use 1≤2[(1−(x−c)^m y)^2+(r^m y)^2]. Polynomial degrees ensure both squared forms use only exact moments. No eigenvector estimation or inverse is required to certify a candidate y. The Lean theorem filtered proves the finite weighted inequality after multiplication by k². Compression and the Wilson identification above are written.

For a finite search take B=(R_(i+j)) on the first H coordinates, J the coefficient map y→(t−c)^m y, E the zero-padding map and e the constant polynomial. Minimize the quadratic with matrix JᵀBJ+r^(2m)EᵀBE and right side JᵀBe. A null vector annihilates the right side by positivity. Any candidate gives a valid upper bound even if optimization is incomplete. With uncertain moments use the full coefficient-weighted error, not just the fit residual. This is a concrete H operation on correlated source translates.

## 5. What would suffice, and what has not been established

For each stage s≥1, request arbitrarily large periods with arbitrarily fine common meshes carrying certificates for the first s probes of the countable list in SPARSE-PHYSICAL-CUTS-JAN02. Allow separate H≥s+3, δ,c,r,m,y per probe. Require (1)'s right side ≤1/s with k replaced by H−s−1, which works simultaneously for 0≤n≤s. Thus no exponential precision in the lag is required by this schedule. Polynomial coefficient conditioning may still be severe. Select the increasing periods before invoking constructed. On the refined order each fixed probe and fixed n inherits the inequality by full mesh convergence first and volume convergence second. This uses an ordinary fixed-lag limit, not the previous moving-lag error hypothesis.

In the resulting chamber x=e^(−2E) and a(n) has multiplier x^(2n)(1−x)^2. Hence a(n)≤Q^n a(0) excludes x²>Q below x=1 by positivity, precisely exp(−E)>q below 1. The dense-probe argument then gives the common prepared-vector form. Preserve reg, h and the actual selected actor. The uniform four-dimensional estimate making the two squared forms small on cofinal finite lists remains the central unproved physical input. The variance derivative and animal estimates do not by themselves supply it. A genuine interior spectral mass obstructs every such fit. No claim that this is easier in the continuum.

## 6. Evidence

check_wrap.py uses the genuine 1+1 dimensional periodic one-spatial-link S3 Wilson weight 2^(tr−3) in the permutation representation (β=3 log 2). It integrates the temporal links by normalized Haar counting and takes the normalized trace around the periodic direction. This is a finite control, outside the target group and dimension. The source does not commute with the transfer matrix. Periods 34,42,50 yield rank 5 with nullities 3,5,7. All 72 exact signed splits and 27 filter checks pass, with both forward and reverse nodes. The center 3/4 radius 1/8 test has zero band weight, while the center 1/4 radius 1/8 test has positive band weight. Output decimals are for display only.

Lean 4.35.0 Linux. The seven printed reports are scalar and finite-sum results only.

```
'YangMills.Pacland.Wrap.ramp' depends on axioms: [propext, Classical.choice, Quot.sound]
'YangMills.Pacland.Wrap.wrap_cost' depends on axioms: [propext, Classical.choice, Quot.sound]
'YangMills.Pacland.Wrap.penalty' depends on axioms: [propext, Classical.choice, Quot.sound]
'YangMills.Pacland.Wrap.split_bound' depends on axioms: [propext, Classical.choice, Quot.sound]
'YangMills.Pacland.Wrap.band' depends on axioms: [propext, Classical.choice, Quot.sound]
'YangMills.Pacland.Wrap.filter_cost' depends on axioms: [propext, Classical.choice, Quot.sound]
'YangMills.Pacland.Wrap.filtered' depends on axioms: [propext, Classical.choice, Quot.sound]
```
