# GLN mining round: sharp fusion constants and disconnected gauge scope

2 January 2027. Parent 73f1a9e5 (WILSON-REPLICA-ORDERED-CORE-JAN02). Robert's instruction: continue mining the December 29 Lean release for operational H, prioritizing actual Yang–Mills dependencies. This round reads source of the audited GLN revision and extracts a new, independently argued fusion theorem. All group constants in the previous unnormalized ordered-core Fourier decay can be replaced by a single universal constant, including compact disconnected gauge images. No import of the external corpus, no new Lean replay or B claim.

## 1. Source pin and semantic boundary

GLN repository https://github.com/constantterm/gln at **2e2c0bfdd88ec0fd0bc137d3b503558aeb2d7474** (not current HEAD 9924a353...). Git tree index: 129,496 Lean files; MIT audit https://math.mit.edu/~drew/gln/ reports six passes, two checkers with no verdict due to export-size limits, and no rejection, as of its Jan 1 update. This is a kernel/comparator audit of the authors' challenge and dependency export, not independent confirmation of every semantic interpretation or of every mined source declaration. The following specific source files/declarations were read at the pinned commit; no claim of new native compilation or their inclusion in a specific exported dependency closure without checking it.

| External source (blob) | Exact declaration read / usable content | Transfer boundary |
|---|---|---|
| ForMathlib/Lie/CompactGroups/Theorems.lean (54ff87973edc82d65c2e27fc1b62e01095f7d1e7) | Science.CompactGroups.exists_commutator_of_finite_center: connected compact topological G, continuous injective monoid hom to finite-dimensional real algebra, finite center; every g is a single commutator. Also exists_commutator_of_isSemisimple for real GL subgroup with exact exponential Lie algebra. | Immediate improvement to §2 of WALSH-GAP: on connected finite-center faithful image use C_G=1, after establishing those typed hypotheses. Do not infer connectedness from upstream IsSimple. |
| ForMathlib/Lie/CompactGroups/Structure/Theorems.lean (8d0c5d1430b35a2a5860d96e8ed706a284b88109) | Science.CompactGroups.isOpen_connectedComponentOfOne for compact topological G with continuous faithful finite-dimensional real algebra representation; finite_orbit_isPerfect for closed connected perfect subgroups. | Candidate native bridge to finite component analysis and subgroup classification in H. Does not itself show simple Lie algebra implies connected G. |
| ForMathlib/Operators/QuantumControl/RankCondition.lean (cef39d9b32719399cda782603f1b061f0b11a6b5) | Science.QuantumControl.exists_interior: closed invertible algebra-valued submonoid, generators in its Lie algebra, their Lie-span contains full Lie algebra; reachable semigroup has relative interior. | Alternative native construction of generated group neighborhoods and H gate reachability. Derive actual Lie-span/closedness first; no uniform physical Wilson rate by name similarity. |
| ForMathlib/LinearAlgebra/PositiveForm/Basic.lean (a0782efb1abac58fcd0e3942576057dda088930b) | Matrix.PosSemidef.dotProduct_mulVec_sq_le, bessel; Matrix.mulVec_dotProduct_of_adjoint. | Exact metric Cauchy-Schwarz and orthogonal residual certificate, transferable to reflection-bank tests. |
| ForMathlib/LinearAlgebra/PositiveForm/Adjoint.lean (78fd357bd28dd509e15dc66bf49cd80472872ece) | Matrix.PosDef.form_mulVec_le_trace_mul with aᵀQ=Qb; trace_mul_adjoint_pos. | Positive Gram-adjoint trace control, not a normalized Wilson transfer comparison. |
| ForMathlib/LinearAlgebra/UnitaryFactors/Gram.lean (86035699367cf1e61b6798af4e6c5b66b4bf245f) | Science.PsdCompletion.exists_isometry_of_gram_eq and Science.UnitaryFactors.exists_unitary_mul_of_gram_eq. | Matched finite Gram data implies isometric span transport; does NOT show dynamics commute. Prototype for rigorous common-source identification once actual exporter supplies same-Gram data. |
| ForMathlib/Analysis/TensorPowerTrick.lean (7327a50d92aab6adf1a49cf70a1b2f57f2493566) | le_of_forall_pow_le_pow_mul_exp: for y≥0, bounds x^n≤y^n exp(c+d log(n+1)) all n imply x≤y. | Can remove subexponential replica overhead only if a genuine multiplicative rate and same normalized measure are proved at all replica powers. The full partition Z^-r is exponential in r, not removable this way. |
| GaussianModel/AllRanks/Ball/Gap/Quadratic.lean (f84bac1bbbe56edc2557a5a7219d7a8084b38f84) | Grand.Ball.Gap.IsQuad.exists_squares: nonnegative parallelogram form on additive group admits globally dominated map to finite Euclidean space with exact norm on any finite set. | Reusable H finite feature extraction from actual quadratic readings; native proof can support boundary projection. Not proof B because input nonnegative form must first be established. |
| ForMathlib/Probability/FibreResampling.lean (e636a9f84d9cc3124dd8ee1e22e5a251dd94f48e) | Discrete.Table.bijective_lookUp: finite map preserving fibres, lookup with a stored coordinate is bijective; Uniform.entropy_pair_add_le. | Exact fibre resampling/orbit grouping; uniform finite sample law not the coupled Wilson Gibbs law. Cannot transport measure merely from a bijection. |

The full source list was indexed without downloading the 100 GB export. The compact-group source gives a formal route to the previous bounded-commutator input; its positive Gram and isometry architecture suggests checking the actual pair-projector overlap rather than bounding a long commutator word. The following sharper proof is our own application/extension, not a theorem claimed to appear in GLN.

**Scope correction from the actual upstream source.** At yang-mills-group/YM@319ecd5274241200b27bb5b143a59133fd670ea6, submissions/openai-20261028/submission/PublicTheory.lean, GaugeGroup.IsSimple means nonabelian simple real Lie algebra. GaugeGroup carries a closed unitary image and exact exponential Lie-algebra description, but no ConnectedSpace field. For instance a faithful block image SU(2) × C₂ has simple Lie algebra and disconnected image. Previous connected-group arguments must not be advertised as covering this entire predicate. The new selected-channel bound below needs neither connectedness nor perfectness, and explicitly handles one-dimensional component characters.

## 2. Exact Gram angle for exchanging two replica slots

Fix a compact group G, any number of face incidences m, and their fixed irreducible unitary slots. Let P_s be the all-positive independent lane invariant projections of WALSH-GAP. Choose one face f with label pair (π,τ), and let t be s with just that face bit flipped. All other slots in the two lanes are unaffected. Call their tensor representations B_0,B_1. Then the two pre-swap invariant spaces factor as Inv(Vπ⊗B_0) and Inv(Vτ⊗B_1), whereas post-swap they are Inv(Vτ⊗B_0) and Inv(Vπ⊗B_1).

If π and τ are inequivalent, the corresponding B_0 factors must lie in inequivalent dual isotypes; the ranges are orthogonal, so P_s P_t=0.

If π=τ up to unitary equivalence of dimension d, split B_0 and B_1 into irreducible spaces with multiplicity labels. Every invariant vector in an affected lane is a normalized coevaluation (maximally entangled vector d^(-1/2)Σ_i e_i⊗e_i*) times a multiplicity basis vector. Pair the pre-/post-swap basis vectors. Summing the four delta constraints at the two exchanged slots gives exactly overlap 1/d, times the two multiplicity Kronecker deltas. Hence in arbitrary multiplicities

    P_s P_t P_s = d^-2 P_s,    ||P_s P_t|| ≤ 1/d.               (1)

This uses Gram isometry, not a coefficient trace multiplied by the dimension of the invariant space. The equality is on the common fixed representation slots even in a nonorthogonal computational basis (replace adjoints by the actual metric). For any orthogonal projections P,Q, norm of P+Q≤1+||PQ||: consider v↦(Pv,Qv) into the direct sum of ranges, whose product with its adjoint has diagonal identities and off-diagonal overlap. Pair all masks by the selected single slot exchange. Whenever a pair is inequivalent, or equal with d≥2,

    avg_s P_s ≤ (1/2) I        (inequivalent),
    avg_s P_s ≤ (3/4) I        (equal, d≥2).                   (2)

The complete Walsh map therefore has squared norm at most 3/4 on such an assignment. This estimate is independent of G, m, β and representation rank. For a connected compact simple group the only one-dimensional irrep is trivial, so every nontrivial tuple has at least one such face pair. For arbitrary compact (including disconnected) G the residual tuple with each pair equal one-dimensional may have common invariant sector; its P_s is independent of s, so all nonempty Fourier labels vanish. The previous Abelian common-sector counterexample is therefore consistent with (2). A two-page defining SU2 pair attains 3/4 exactly (replay below); the all-positive constant cannot be improved generally.

## 3. Actual inverse traversals, including finite component characters

The physical ordered-core link operators T_s are the mixed sign Haar averages, not P_s. Decompose each lane's sign-plus and sign-minus representation into irreps, as in ORDERED-CORE §2. Schur gives zero for mismatched irreps and flip/d for equivalent irreps. Define Q_s to be the projector onto the **unit squared-singular-value** sector of T_s: in each lane the plus and minus parts must carry the same one-dimensional character χ; multiplicities are retained. Empty parts count as trivial. This gives for every compact group, with no assumption on its one-dimensional characters,

    T_s*T_s ≤ (1/4)1 + (3/4) Q_s.                              (3)

For two masks differing by a single face slot exchange, both slots have the same traversal sign. The other-sign representation in each lane is unchanged. Decompose it into its one-dimensional character isotypes and restrict to a fixed pair χ_0,χ_1; outside these sectors Q_s,Q_t vanish. The chosen sign group must carry matching χ_i in lane i. Its pre-/post-swap overlap is exactly the same normalized coevaluation calculation as §2, but the spectator irrep in B_i is now χ_i⊗π* or χ_i⊗τ*. Tensoring by a fixed character is an equivalence, so inequivalence is preserved. Therefore

    Q_s Q_t Q_s = 0              if π≠τ,
                = d^-2 Q_s       if π=τ of dimension d.        (4)

This proof avoids the invalid assertion Q_s≤P_s on a disconnected image where a nontrivial one-dimensional χ may occur. On each fixed sector the Gram overlap is zero or 1/d; orthogonal direct sums preserve the bound. Hence the normalized mixed signed Fourier bank J_j has

    Σ_j J_j*J_j = average T_s*T_s ≤ (5/8)1
          if some face pair inequivalent,
    Σ_j J_j*J_j ≤ (13/16)1
          if some face pair equal of dimension ≥2.             (5)

The first bound uses avg Q≤1/2, the second avg Q≤3/4. If every pair consists of equal one-dimensional representations, every T_s is a scalar independent of the swap mask (the same character at either slot); therefore only J_0 can survive and it has norm≤1. Call other links *distinguishable*. This exactly isolates the finite-component/Abelian residual sector without discarding its empty background.

## 4. Sharpen and extend the actual ordered periodic Wilson result

Use the exact global cyclic order and one representation slot per face/lane of ORDERED-CORE. For fixed assignment, complete bank l² on nontrivial **distinguishable** links contracts with q=13/16 by (5), while other links preserve at most the empty channel. Close the ordered core by trace; dimension weight is still one dπ per face lane, absorbed by w(1)=1. Group assignments into face lane-exchange orbits before parity. In any nonzero signed orbit containing two odd source marks, even incidence degree everywhere else forces a selected incidence path linking the marks. Every link on that path has a nonempty Fourier label and hence must be distinguishable. This property is constant on the orbit. Thus N_distinguishable≥d_inc(p,r).

The exact improvement to ORDERED-CORE (4), for **any compact matrix gauge group, connected or disconnected**, is

    ||C_hat||_l² ≤ 4 W(O_p) W(O_r) (13/16)^[d_inc(p,r)/2].    (6)

This is the *full unnormalized* actual Wilson exponential local-central-source bank, for all periodic faces, no volume/β factor or group-specific commutator constant. It does not assume simple Lie algebra for the algebraic bound. The original global Z_β² and coherent sum C(0)=Σ C_hat are still not bounded by (6), so it is not a physical normalized decay result or estimate B. General pairWord stencils still need actual lowering. The disconnected scope at the operator-bank stage is now covered, but no claim of full proof on disconnected theory.

## 5. Higher replica extension for H and the GLN tensor-power strategy

For r≥2 replicas choose an independent permutation of r slots at each incidence, rather than a bit. Keep all fixed slots and all r independent Haar lane variables. Pair the permutation masks by a transposition of any two specified slots at one face. It is fixed-point free. All unaffected lanes factor; in the two affected lanes the calculation (1) or (4) is unchanged. Therefore uniform complete-bank contraction holds for any replica count whenever such a pair is distinguishable. More strongly choose k disjoint distinguishable pairs of slots in a single face. Average over the free subgroup generated by these disjoint transpositions; in each permutation coset they act on disjoint pairs of lanes, so the projection/Gram averages tensor-factor. Each pair contributes ≤3/4 for ordinary Haar, ≤13/16 for the mixed ordered operator squared form (or 1/2,5/8 for unequal representations). Thus the averaged squared operator is at most (13/16)^k for the mixed case, and (3/4)^k for all-positive case. This is genuinely rank- and replica-independent per distinguishable pair. A complete normalized Fourier transform on the finite permutation group is unitary (noncommutative matrix coefficients with their Plancherel weights), hence the same complete l² map bound. No specific grouping of r physical sources is assumed.

This is a new operational H tensor pairing mechanism. It gives the correct kind of multiplicative contraction to combine with GLN's le_of_forall_pow_le_pow_mul_exp if a subexponential overhead can be proved on actual *normalized* exterior data. The current normalizer Z^-r is exponential in the replica count, so the tensor trick by itself does not eliminate it. Do not treat a Fourier bank l² bound as its coherent return, or assume every r-replica source gives k distinguishable pairs on every link.

## 6. Replay, scope and next actual extraction

python3 -O research/yang-mills/check_gln_sharp_walsh.py independently computes actual mixed orientation Haar matrices using the previous verified 48-node continuous SU2 cubature, with independent uniform C₂ component. Tests: exact Q_s Q_t Q_s relations on multiple degree-two, three and six link tuples; PSD 5/8 or 13/16 bank bounds via exact rational elimination; all-equal one-dimensional residual mask independence; SU2 irreps with equal connected type but distinct finite component chars; exact 3/4 eigenvalue in all-positive two-face case and four-replica independent-pair 9/16 product. These are controls on the written theorem, not a claim that GLN or the Wilson files were newly Lean-compiled.

Next priority: use the mined Gram-isometry and quadratic-space constructions for actual reflected boundary/source bank, with common normalized Wilson metric, and determine whether replicated exterior overhead is subexponential. Formalize (1),(3),(4),(5) and the exact disconnected scope first; a direct use of GLN's compact-group commutator theorem is optional for the superseded weaker constant. Keep original law, source scales and Z². Mac handles native source exporter/moment closure; Dot continues targeted GLN/H mining. No B, continuum gap or completed H reconstruction claim.
