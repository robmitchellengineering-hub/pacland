# Faithful S4 action
Using actual reference relators at 063de3b8, enumerate each line permutation separately, extending all internal permutations linearly and checking quadratic relation preservation. Results:
[
  {
    "order": [
      0,
      1,
      2,
      3
    ],
    "count": 1,
    "cols": [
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
    "order": [
      0,
      1,
      3,
      2
    ],
    "count": 1,
    "cols": [
      1,
      101,
      4,
      33,
      57,
      9,
      14
    ]
  },
  {
    "order": [
      0,
      2,
      1,
      3
    ],
    "count": 1,
    "cols": [
      1,
      2,
      7,
      11,
      30,
      46,
      78
    ]
  },
  {
    "order": [
      0,
      2,
      3,
      1
    ],
    "count": 1,
    "cols": [
      1,
      102,
      7,
      47,
      58,
      10,
      14
    ]
  },
  {
    "order": [
      0,
      3,
      1,
      2
    ],
    "count": 1,
    "cols": [
      1,
      101,
      96,
      69,
      121,
      73,
      78
    ]
  },
  {
    "order": [
      0,
      3,
      2,
      1
    ],
    "count": 1,
    "cols": [
      1,
      102,
      96,
      72,
      116,
      68,
      64
    ]
  },
  {
    "order": [
      1,
      0,
      2,
      3
    ],
    "count": 1,
    "cols": [
      40,
      30,
      24,
      20,
      16,
      21,
      92
    ]
  },
  {
    "order": [
      1,
      0,
      3,
      2
    ],
    "count": 1,
    "cols": [
      40,
      121,
      24,
      61,
      57,
      60,
      18
    ]
  },
  {
    "order": [
      1,
      2,
      0,
      3
    ],
    "count": 1,
    "cols": [
      40,
      30,
      46,
      34,
      2,
      7,
      78
    ]
  },
  {
    "order": [
      1,
      2,
      3,
      0
    ],
    "count": 1,
    "cols": [
      40,
      79,
      46,
      47,
      15,
      10,
      18
    ]
  },
  {
    "order": [
      1,
      3,
      0,
      2
    ],
    "count": 1,
    "cols": [
      40,
      121,
      73,
      108,
      101,
      96,
      78
    ]
  },
  {
    "order": [
      1,
      3,
      2,
      0
    ],
    "count": 1,
    "cols": [
      40,
      79,
      73,
      72,
      65,
      68,
      92
    ]
  },
  {
    "order": [
      2,
      0,
      1,
      3
    ],
    "count": 1,
    "cols": [
      37,
      16,
      21,
      25,
      30,
      24,
      92
    ]
  },
  {
    "order": [
      2,
      0,
      3,
      1
    ],
    "count": 1,
    "cols": [
      37,
      116,
      21,
      61,
      58,
      60,
      28
    ]
  },
  {
    "order": [
      2,
      1,
      0,
      3
    ],
    "count": 1,
    "cols": [
      37,
      16,
      32,
      44,
      2,
      4,
      64
    ]
  },
  {
    "order": [
      2,
      1,
      3,
      0
    ],
    "count": 1,
    "cols": [
      37,
      65,
      32,
      33,
      15,
      9,
      28
    ]
  },
  {
    "order": [
      2,
      3,
      0,
      1
    ],
    "count": 1,
    "cols": [
      37,
      116,
      68,
      108,
      102,
      96,
      64
    ]
  },
  {
    "order": [
      2,
      3,
      1,
      0
    ],
    "count": 1,
    "cols": [
      37,
      65,
      68,
      69,
      79,
      73,
      92
    ]
  },
  {
    "order": [
      3,
      0,
      1,
      2
    ],
    "count": 1,
    "cols": [
      12,
      57,
      60,
      25,
      121,
      24,
      18
    ]
  },
  {
    "order": [
      3,
      0,
      2,
      1
    ],
    "count": 1,
    "cols": [
      12,
      58,
      60,
      20,
      116,
      21,
      28
    ]
  },
  {
    "order": [
      3,
      1,
      0,
      2
    ],
    "count": 1,
    "cols": [
      12,
      57,
      9,
      44,
      101,
      4,
      14
    ]
  },
  {
    "order": [
      3,
      1,
      2,
      0
    ],
    "count": 1,
    "cols": [
      12,
      15,
      9,
      8,
      65,
      32,
      28
    ]
  },
  {
    "order": [
      3,
      2,
      0,
      1
    ],
    "count": 1,
    "cols": [
      12,
      58,
      10,
      34,
      102,
      7,
      14
    ]
  },
  {
    "order": [
      3,
      2,
      1,
      0
    ],
    "count": 1,
    "cols": [
      12,
      15,
      10,
      11,
      79,
      46,
      18
    ]
  }
]
Each permutation has exactly one valid lift. The action homomorphism from the linear quadratic stabilizer to S4 is therefore bijective. This is the induced linear stabilizer, not the full group automorphism group (central shifts are additional). Higher-degree lift and latest branch reconciliation remain untested.
