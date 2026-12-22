# Triple coherence audit — 22 December 2026

Inspected main src/pacland/operational_reconstruction.py: exchange_table uses qmul oracle and labels source_independent=False. braid_consistency enumerates 1512 triples, compares final labels, discards all six signs. This is not independent evidence for higher H.

Exact deduction: for each triple, if both reversal paths have same final labels, their sign products must agree, because associativity gives abc=s_left c' b' a'=s_right c' b' a' and the final quaternion is nonzero (norm 5*13*17). Thus the signed cube defect is identically zero for the oracle, regardless of implementation. Recording it is a useful consistency check, not discovery of H^3.

Define a formal vector space C2 over F2 on the 444 exchange cells and C3 on the 1512 triples; boundary B maps each triple to the mod-2 sum of the six exchange cells traversed, with multiplicity. D is the existing 444x38 generator-incidence matrix. Whenever final labels agree, D^T B=0 by telescoping word incidence. The sign vector s satisfies B^T s=0 for the associative oracle. Thus im D subset ker B^T and the quotient ker B^T/im D measures coherent sign assignments modulo generator rephasing for this truncated exchange complex. Its dimension is 444-rank B-rank D. It is not automatically group or Galois cohomology; further cells and a comparison theorem are needed.

Next independently compute ranks from the combinatorial exchange labels, with no quaternion coordinates used after table extraction. If quotient nonzero, produce explicit coherent sign alternatives and dual witnesses; if zero, all coherent sign assignments are gauge-equivalent on this complex. This measures presentation-level ambiguity, not universal H. Independently sourced exchange labels remain needed to make an empirical identification.

No code execution or Lean build in this round. Documentation only.
