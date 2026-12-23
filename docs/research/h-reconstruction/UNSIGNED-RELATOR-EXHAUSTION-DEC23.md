# Unsigned relator exhaustion
Executed all 36864 compatible bijections per surviving deck map per target 0,2, total147456. Filter absent generators, free and cyclic reduce signed words BEFORE forgetting signs. Compare unsigned cyclic words up to reversal and rotation with multiplicities. Exactly one survivor per map per target. Zero-based indices in stored generators arrays (source index -> target index):
0 map [1,4,2,8]: [0,6,14,19,22,17,1,15,16,20,24,11,18,21,2,7,8,5,12,3,9,13,4,23,10]
0 map [4,1,2,8]: [11,19,14,6,21,5,3,15,12,9,10,0,8,22,2,7,18,17,16,1,20,4,13,23,24]
2 map [1,4,2,8]: [0,6,14,19,22,17,1,15,18,9,24,11,16,21,2,7,12,5,8,3,20,13,4,23,10]
2 map [4,1,2,8]: [11,19,14,6,21,5,3,15,8,20,10,0,12,22,2,7,16,17,18,1,9,4,13,23,24]
Each matches all 36 unsigned relators. Next solve sign variables with cyclic orientation and multiplicity constraints. Not yet signed presentation equivalence. No Lean replay. H open.