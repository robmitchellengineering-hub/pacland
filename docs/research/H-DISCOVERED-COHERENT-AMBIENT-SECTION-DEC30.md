# Reconstruct quotient and coherent ambient normalizer section — 30 December
Continuation of 0278fd7e98004645adcb3abfed3738f2ba58420a on research/h-sample-normalizer-audit-dec30. The two old prescribed quotient sections are obstructed; instead reconstruct the actual quotient action from the exact normalizers. No active integration branch modified.

## Exact new results
All 512 full normalizers in each of the twelve 12-bit affine branches preserve K=ker Q. The replay evaluates Q(P k P)=0 on all 198 K basis elements, then repeats all 210 S-membership checks for every survivor. Construct 12 explicit preimages of the standard Q basis by binary elimination and recover all induced maps. Each branch has eight distinct invertible involutory maps, with 64 candidates per action. The four branches for a given generator produce the same eight actions, yielding 256 distinct 35x35 candidates per quotient action, 2,048 per generator. This yields the exact possibilities **within the prior integral-reduction and characteristic constraints**, not arbitrary GL(35,F2) maps.

The reconstructed quotient actions admit 16 triples satisfying the adjacent braid and distant commutation relations. Each has S4 image order 24, all deck covariance checks pass (16 triples * 3 generators * 16 deck masks = 768), and each generates a faithful order-384 semidirect image with the known deck group on Q.

## Actual coherent binary normalizer section
For each of the 16 quotient-compatible triples, enumerate the complete pair relation graph of 256 candidates per action. The C++ verifier uses exact packed 35-bit row matrices, ABAB=BA for adjacent involutions (equivalent to (AB)^3=I), AB=BA for distant involutions. Each quotient triple has pair counts 4096,4096,16384 and exactly 16,384 compatible ambient triples. Total **262,144 coherent binary sections** in the recovered families. These are actual rank-35 binary stabilizer-normalizing coherent sections, not merely quotient-level solutions. They consist of reductions of integral deck intertwiners, but no common integral coherent or unimodular lift is asserted.

One explicit witness is independently replayed by Python against the whole 210-dimensional S basis and exact Q on three generators (630+630 checks), 576 S4 products, 384 deck relations, and faithful semidirect order 384 in GL(35,F2). The old prescribed replacements are not silently reinstated; these are newly induced actions.

## Replay
From the pinned research checkout:
```sh
python scripts/h-reconstruction/discover_actual_quotient.py
python scripts/h-reconstruction/actual_quotient_coherence.py >/tmp/h-coherence-out.json
python scripts/h-reconstruction/prepare_ambient_coxeter.py
g++ -O3 -std=c++17 scripts/h-reconstruction/ambient_coxeter_scan.cpp -o /tmp/h-ambient-coxeter-scan
/tmp/h-ambient-coxeter-scan </tmp/h-ambient-coxeter-input.txt >/tmp/h-ambient-coxeter-out.json
python scripts/h-reconstruction/verify_discovered_ambient_section.py
```
All completed on cloud shell, exit 0. Exact integer/bit operations; prior deterministic affine reduction replayed. Python verified the actual ambient witness independently of the C++ compatibility scan. Independent native Mac replay remains pending. Source commits 3a75d713f07f2ae64f926b601d086770b7cae407 to d592bf592c7f807be6f8cd6cd9614f829030f027. [Parametric certificate](H-ACTUAL-QUOTIENT-ACTIONS-DEC30.json) at 2515ed1c85fedac53cfe993634a41b053efb0e1b; [coherent witness and counts](H-DISCOVERED-COHERENT-AMBIENT-SECTION-DEC30.json) at 527477f698cf3ce7eac69ab15fb0f405a02fe9b0.

## Remaining obligations
This closes the **existence of a coherent binary S-normalizer section with induced quotient action** when that action is reconstructed, not prescribed in advance. It does not prove preservation of the actual cubic tensor merely from normalizing its stabilizer; nor a coherent integral action, nor universal H. Next: test the actual cubic tensor on the reconstructed family, then constrain integral coherent lift using the character-block gluing at sufficient dyadic precision and the odd-prime controls on the same integral structure. Do not repeat the two excluded quotient sections.
