# ClusteringGap
## Overview: M2 — the clustering ⟺ transfer-operator gap bridge (algebraic heart)

The Eriksson "clustering ⟺ transfer-operator gap" bridge (machine-checked elsewhere) reduces the
mass gap to the exponential decay of the connected 2-point function. Its algebraic heart is that the
connected 2-point function of a transfer operator `T = S + P` (vacuum projection `P`, `S Ω = 0`,
`P S = 0`) equals the `S`-power matrix element:

```
`G_v(k) = ⟪v, T^k v⟫ − |⟪Ω, v⟫|² = ⟪v, S^k v⟫`   (k ≥ 1)
```

So "the mass gap (‖S‖ < 1)" is literally equivalent to "the connected 2-point function decays as
`‖S‖^k`". This file kernel-checks the identity; the operator-norm bound `|⟪v, S^k v⟫| ≤ ‖v‖² ‖S‖^k`
(Cauchy–Schwarz + submultiplicativity) is the next step.

### `connected2pt`  [def]

**Statement.**

\texttt{connected2pt}

$${H : \mathrm{Type}} [NormedAddCommGroup H] [InnerProductSpace \mathbb{C} H] (T : H \to L[\mathbb{C}] H) (\Omega v : H) (k : \mathbb{N}) : \mathbb{C}$$

The connected 2-point function of the transfer operator T with vacuum Ω: `G_v(k) = ⟪v, T^k v⟫ − |⟪Ω, v⟫|²`.

### `connected2pt_eq_spower`  [theorem]

**Statement.**

\texttt{connected2pt\_eq\_spower}

$${H : \mathrm{Type}} [NormedAddCommGroup H] [InnerProductSpace \mathbb{C} H] (T S P : H \to L[\mathbb{C}] H) (\Omega : H) (h\Omega : \| \Omega \| = 1) (hT : T = S + P) (hP : \forall w, P w = inner \mathbb{C} \Omega w • \Omega ) (hS\Omega : S \Omega = 0) (hPS : \forall w, P (S w) = 0) (v : H) (k : \mathbb{N}) (hk : 1 \le k) : connected2pt T \Omega v k = inner \mathbb{C} v ((S ^ k) v)$$

**M2, the algebraic heart of the clustering ⟺ gap bridge.** If `T = S + P` with `P` the rank-one projection onto the unit vacuum `Ω`, `S Ω = 0`, and `P S = 0` pointwise, then the connected 2-point function equals the `S`-power matrix element: `G_v(k) = ⟪v, S^k v⟫` for `k ≥ 1`.

