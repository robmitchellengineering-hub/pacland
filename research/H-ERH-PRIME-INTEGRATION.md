# H prime engine: ERH integration
Source ledger: research/h-nonlinear-spectra-dec28 docs/research/RH-STATUS.md (blob eaae14d1ab741a9830945782896a73aded81deda) and ALPOGE-LEDGER.md (blob 284751aeba338af16b9d942cb936c70d49657d0b).
Research policy: use released statements as working assumptions; preserve semantic and theorem dependencies.
## Immediate algorithm
Separate interval sieve, probable-prime filtering, deterministic ERH witness testing, and unconditional order certificates. Never label a probable prime certified. For Miller deterministic testing, recover the exact Dirichlet ERH implication and explicit witness bound from a published theorem before enabling the certified route. No factoring N±1 required by that route.
## Golden Gate extension
For a finite set of gates and prescribed order-divisibility conditions, construct the relevant Kummer extensions of Q(i) with roots of unity. Identify Frobenius classes, ramified primes and dependencies between extensions. Use effective Chebotarev only after matching the exact GRH scope and discriminant/degree hypotheses. This selects primes with prescribed gate properties, not arbitrary prime locations.
## Benchmark
Compare sieve + BPSW, Miller deterministic witness schedule, Gaussian filters, and order certificates on identical intervals. Count modular operations and elapsed time; report unknowns and counterexamples. Separate conditional and unconditional outputs.
## External paper
Previously identified Qin–Sun arXiv:2612.17054 could not be retrieved this round. Do not implement or assert its precise complexity from an unverified citation.
## Broader ledger
ArtinHolomorphy, DedekindConjecture, EffectiveRoth, AbcInequalityFields, EffectiveMordell, SerreUniformityQuestion and SkolemProblem are candidate capability sources. Extract actual formal statements and match prerequisites before operational use.
No implementation, benchmark execution, Lean verification or new prime theorem claimed in this document.
