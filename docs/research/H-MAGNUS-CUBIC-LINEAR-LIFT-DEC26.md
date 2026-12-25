# Cubic linear lift test
Source 063de3b8, first 400 words (degrees 0–3). For each target build truncated two-sided ideal from relators and all single-letter left/right multiples. Substitute the explicit linear columns from 9101e8b4 into every reference relator and reduce against target ideal via exact GF2 elimination.
[
  {
    "index": -1,
    "idealRank": 104,
    "failedRelators": 0
  },
  {
    "index": 0,
    "idealRank": 104,
    "failedRelators": 16
  },
  {
    "index": 2,
    "idealRank": 104,
    "failedRelators": 16
  },
  {
    "index": 8,
    "idealRank": 104,
    "failedRelators": 16
  },
  {
    "index": 10,
    "idealRank": 104,
    "failedRelators": 16
  }
]
Failure means this particular purely linear substitution does not lift; it does not rule out quadratic corrections or other linear transporters. Identity is a control. Next solve for quadratic corrections by linear equations in degree three, after checking existing quadratic correction work. No Lean run or newer branch reconciliation.
