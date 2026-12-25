# Exceptional line transporters
Source 063de3b8. Four disjoint triples spanning rank seven in every marking:
[[[1,48,49],[5,40,45],[6,35,37],[12,97,109]],[[3,72,75],[8,34,42],[32,90,122],[38,66,100]],[[5,34,39],[6,74,76],[32,68,100],[54,64,118]],[[4,25,29],[6,16,22],[14,70,72],[26,34,56]],[[1,20,21],[7,42,45],[8,33,41],[36,77,105]]]
Enumerated all 4! 6^4 line assignments per target, extended linearly and tested each source quadratic relation under T tensor T against target relation space by GF2 elimination. Columns encoded as seven-bit integers, source index -1.
[
  {
    "index": -1,
    "linear": 384,
    "valid": 24,
    "first": [
      1,
      2,
      4,
      8,
      16,
      32,
      64
    ]
  },
  {
    "index": 0,
    "linear": 384,
    "valid": 24,
    "first": [
      72,
      58,
      64,
      2,
      43,
      40,
      70
    ]
  },
  {
    "index": 2,
    "linear": 384,
    "valid": 24,
    "first": [
      34,
      78,
      110,
      46,
      45,
      40,
      124
    ]
  },
  {
    "index": 8,
    "linear": 384,
    "valid": 24,
    "first": [
      4,
      90,
      18,
      8,
      5,
      24,
      62
    ]
  },
  {
    "index": 10,
    "linear": 384,
    "valid": 24,
    "first": [
      1,
      10,
      43,
      15,
      54,
      34,
      110
    ]
  }
]
The line assignments are bijections on spanning sets, hence consistent linear extensions are invertible. Equal relation ranks imply equality when inclusion passes. These are explicit degree-two algebra and generated-group isomorphisms; not integral or higher-degree transport certificates. No latest branch reconciliation or Lean run performed.
