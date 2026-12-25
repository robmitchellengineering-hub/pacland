# Actual Magnus comparison

Source: 063de3b8, docs/research/h-reconstruction/DEGREE4-MAGNUS-ALGEBRA-DEC24.json. Parsed actual hex bitsets using the supplied word index, projected to degree two, and performed exact GF(2) elimination independently.

Results:
[
  {
    "index": -1,
    "rank": 7,
    "diagonalRank": 3,
    "offDiagonalRank": 7,
    "pureCommutatorRelationRank": 4
  },
  {
    "index": 0,
    "rank": 7,
    "diagonalRank": 3,
    "offDiagonalRank": 7,
    "pureCommutatorRelationRank": 4
  },
  {
    "index": 2,
    "rank": 7,
    "diagonalRank": 3,
    "offDiagonalRank": 7,
    "pureCommutatorRelationRank": 4
  },
  {
    "index": 8,
    "rank": 7,
    "diagonalRank": 3,
    "offDiagonalRank": 7,
    "pureCommutatorRelationRank": 4
  },
  {
    "index": 10,
    "rank": 7,
    "diagonalRank": 3,
    "offDiagonalRank": 7,
    "pureCommutatorRelationRank": 4
  }
]

The degree-two relators are symmetric tensors (the diagonal plus paired off-diagonal coordinates); the rank-seven relation space has diagonal projection rank as above. The kernel of that projection is the pure commutator relation space. This is a mod-2 Magnus filtration result, not automatically the integral lower-central quotient. The unrestricted 28-bit candidate has seven independent degree-two square relations in its marked involutory presentation, with diagonal rank seven and no pure commutator relations. The observed relation space must be compared to that fingerprint; any mismatch obstructs identifying the candidate with the same marked Magnus quotient. Do not conflate augmentation filtration and lower central filtration. Recover actual integral relators and compute their collected class-two normal forms next. Earlier candidate commits remain useful as negative controls, not a verified identification.
