# PACLAND — Complete H Reconstruction and Operational Discovery (MASTER DIRECTIVE)

Saved from the user's directive. The operative sequence:

1. Recover inputs: decode PACLAND-integral-gluing-DEC23.zip.b64, PACLAND-gluing-witnesses.zip.b64 into an
   isolated working dir. Replay certificates (cup_profiles.py, kernel_compare.py) — remove /mnt/data deps.
2. Run the 81-variable stabilizer solver: extract multiplication tensors from the Fox presentation, build
   16 sector matrices, 81 elementary character-preserving endomorphisms of V, impose m·L_D·K = 0, compute
   nullspace, recover W-endomorphisms, Lie brackets, compare the 5 Lie algebras.
   Control: identity → 2·id on W; remove scalar direction; test basis-change/isomorphism/corruption invariance.
3. Full nonlinear reconstruction: T·S_i = S'_i·T, U·m = m'·exterior²(T), T(L)=L', T invertible, integral.
4. Integral gluing: modulus 16 bound, reported exponent 4; embedded gluing subgroups, HNF/SNF certificates.
5. Recover the complete object (generators, relations, higher cohomology, incidence geometry, covers).
6. Build the Sextant engine (shadow ingestion, constraint extraction, joint reconstruction, symmetry, active
   discovery, operational reconstruction, verification).
7. Report the reconstruction deficit at every stage.

Levels: A = Operational H (verified common operations); B = Reconstructed H (explicit representative +
certified compatibility); C = Identified H (uniqueness proof + justified connection). Target C; deliver A/B
as established.

Checkpoints: 92512dce (original computation), f1990adc (Sextant handoff), 88b260cf (derivation reduction).
Research dir: docs/research/h-reconstruction/. Branch: research/sextant-joint-reconstruction-handoff-dec23.

Never overwrite concurrent work; isolated branch; H stays OPEN until Level C.
