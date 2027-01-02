# Differential of the Wilson filter and two obstructions to absolute estimates

2 January 2027. Parent b75df37c. Continuation of WILSON-REVERSE-BAND-JAN02.md. The finite-volume identities in sections 1 and 2 are written arguments. The scalar inequalities in FilterCost.lean and the exact finite controls in check_filter_response.py have separate scopes. B is open.

## 1. Differentiate the normalized amplitude once for all shifts

Fix one finite Wilson lattice with even time extent, site seams at 0 and half-period, and a finite list of interior translates F_i of the same probe. Freeze the calibrated insertions while varying face weights. Use a real deformation parameter t, with reflection-related faces having identical coefficients. Choose the positive half action S_+ to include one half of each seam-only face. The negative half is its reflection. This splits the full plaquette action because no plaquette uses open links from both halves. Product Haar then factors, with spatial links b on the two seams shared. Write

    A_i(b) = Z^(-1/2) ∫ F_i(b,u) exp(−S_+(b,u)) du.

The real Gram of these functions in boundary Haar is exactly the real reflected correlation matrix, including BOTH planes. For finite volume, compact group and bounded fixed sources, C¹ bounded action variations on a compact parameter interval permit differentiation inside this integral. If D=∂_t S_+ and μ is the full normalized Wilson law, reflection gives ∂_t log Z=−2 E_μ D. Therefore

    V_i = A'_i = −Z^(-1/2) ∫ F_i (D−E_μ D) exp(−S_+) du.

Thus ∂_t Gram(i,j) = Re(⟨V_i,A_j⟩+⟨A_i,V_j⟩), equivalently the negative full connected covariance with the action derivative. D is a sum over marked faces. This derivation is valid before mesh or volume limits. If insertions move, include their derivative. Never differentiate the selected extraction itself.

For the polynomial filter use coefficient maps J y=(x−c)^m y, E y=y padded by zeros, e the constant polynomial. Write

    R=(A(e−Jy), r^m A E y),    M z=(−A Jz, r^m A E z),
    W=(V(e−Jy), r^m V E y),    f=‖R‖².

At a minimum R is real-orthogonal to every M z, even with a singular Gram. The frozen coefficient slope is 2 Re⟨R,W⟩. This is also the optimized slope along any differentiable minimizing branch, for instance on a constant-rank interval. No differentiability through a rank change is assumed. For every z,

    |slope|² ≤ 4 f ‖W−M z‖².

Subtract the tangent BEFORE bounding individual connected animals. The normal equations for z use the same matrix M* M as the original fit. This is a direct response computation on the original law with no Gram inverse required as a hypothesis. The Lean theorem projected proves the real Gram inequality from positivity and stationarity. The experiment checks V by differentiating the full periodic trace independently. It tests frozen slopes, without assuming the pseudoinverse varies smoothly.

## 2. A quantitative failure of early absolute values

Write P(x)=1−(x−c)^m y(x)=Σ p_i x^i for m≥1. Since P(c)=1, for every ρ≥c≥0 we have Σ |p_i|ρ^i ≥ 1. Hence any entrywise nonnegative charge B_ij ≥ a ρ^(i+j) with a≥0 incurs Σ |p_i p_j| B_ij ≥ a. Taking ρ=1 rules out driving such an estimated cost to zero by increasing the degree if a stays positive. This concerns an upper-bound method, not a lower bound on the true residual. It does not exclude estimates with a shrinking prefactor, stronger decay or signed grouping. Lean checks charge and entry_floor.

At z=3, c=3/4, r=1/8, m=3 in the control below, taking absolute values of the already normalized Gram derivative terms costs about 1.206×10¹¹ times the signed slope. The projected squared derivative norm is about 0.00010978 times the original. These are separate ratios. Neither is extrapolated to four dimensions.

## 3. A second failure even after optimizing

Use the actual 1+1 periodic S3 Wilson cylinder with one spatial link, permutation trace source, z=exp(β/3)>1 and weight z^(tr−3). The Haar thread average gives transfer eigenvalues in the trivial, standard and sign character basis

    λ = (z³+3z+2, z³−1, z³−3z+2)/(6z³).

This follows by averaging conjugates, hence each character picks the central Fourier coefficient divided by its dimension. The orthogonal complement of class functions is killed. The probe starts one step from the seam. For order m take H=m+7, period P=4H+2. The two-step Hankel nodes are (λ_i/λ_j)² and weights |F_ij|² λ_i² λ_j^(P−2) / Σ λ_l^P. There are at most seven distinct nodes. Degree-six interpolation therefore attains the independent scalar minima simultaneously. For c=3/4 and r=1/8 the optimized cost equals

    f_m(z) = Σ w_x / (1+((x−c)/r)^(2m)).

This is a smooth function even at node collisions since the sum over ordered index pairs does not require distinct nodes. At z=2 and 12 every node lies strictly outside [5/8,7/8]. Total weight is bounded by the squared operator norm of F via weighted AM-GM on λ_i² λ_j^(P−2). Both endpoint costs tend to zero. At z=4 the standard/trivial node is (63/78)² inside that interval, its source matrix entry is one, and its weight tends to (63/78)². Thus liminf of the total variation along [2,12] is at least 2(63/78)²>1. The order-48 exact comparison already gives variation >1.

Consequently a bound integrating absolute response magnitudes across a fixed band can fail even for arbitrarily small optimized endpoint costs. This falsifies a universal interpolation shortcut, not the requested physical gap. This interval is a single subband. The large-z endpoint has other slow modes. The example supplies no 4D asymptotic conclusion.

## 4. Consequence for the next physical estimate

If an interpolation is used, control the signed sum on each connected support with both residual components and the normalization included. Also preserve cancellation between rising and falling portions of the fitted response, or prove absence of crossings on the chosen path. A nonnegative animal bound for each raw time entry or a total variation bound alone is insufficient in general. Nothing here establishes small endpoint cost on the constructed four-dimensional family. The sparse extraction and the reg and h inputs of CommonPlant remain unchanged.

## Replays

Lean 4.35 Linux, FilterCost.lean

```
'YangMills.Pacland.FilterCost.charge' depends on axioms: [propext, Classical.choice, Quot.sound]
'YangMills.Pacland.FilterCost.entry_floor' depends on axioms: [propext, Classical.choice, Quot.sound]
'YangMills.Pacland.FilterCost.projected' depends on axioms: [propext, Classical.choice, Quot.sound]
```

Python 3.12 with SymPy, python3 -O check_filter_response.py. Algebraic checks use exact rationals. Decimals below are for display.

```
2 3/4 1 cost 0.20913 slope 0.046871 absolute/signed 1324 projected/raw 0.17634
2 3/4 2 cost 0.059302 slope 0.0035214 absolute/signed 8286 projected/raw 0.025935
2 3/4 3 cost 0.015409 slope 0.00022817 absolute/signed 9.447e+07 projected/raw 3.1671e-05
2 1/4 1 cost 0.18395 slope 1.0615 absolute/signed 671 projected/raw 0.21486
2 1/4 2 cost 0.18336 slope 0.90876 absolute/signed 309.8 projected/raw 0.89242
2 1/4 3 cost 0.18942 slope 0.70956 absolute/signed 2.617e+05 projected/raw 0.0015959
3 3/4 1 cost 0.27694 slope 0.43408 absolute/signed 7.231e+05 projected/raw 0.17428
3 3/4 2 cost 0.07626 slope 0.19268 absolute/signed 8.019e+07 projected/raw 0.021067
3 3/4 3 cost 0.01892 slope 0.057527 absolute/signed 1.206e+11 projected/raw 0.00010978
3 1/4 1 cost 0.14275 slope -0.3857 absolute/signed 3822 projected/raw 0.64114
3 1/4 2 cost 0.046331 slope -0.45934 absolute/signed 9.22e+05 projected/raw 0.3507
3 1/4 3 cost 0.016027 slope -0.27345 absolute/signed 1.46e+08 projected/raw 0.0047944
4 3/4 1 cost 0.60585 slope 2.133 absolute/signed 7.476e+04 projected/raw 0.14806
4 3/4 2 cost 0.53455 slope 3.3927 absolute/signed 2.728e+09 projected/raw 0.092524
4 3/4 3 cost 0.54721 slope 3.8691 absolute/signed 1.022e+11 projected/raw 0.071502
4 1/4 1 cost 0.084505 slope -0.096244 absolute/signed 5.799e+04 projected/raw 0.80648
4 1/4 2 cost 0.006791 slope -0.028226 absolute/signed 2.972e+07 projected/raw 0.42483
4 1/4 3 cost 0.00060712 slope -0.004417 absolute/signed 6.405e+09 projected/raw 0.0083274
PASS signed Wilson response: 18 exact fits and 192 normalized derivative entries
order 48 1.262177448353619e-29 0.6523668638727819 1.2164867823905798e-21
PASS Wilson response and exact interior crossing obstruction
```
