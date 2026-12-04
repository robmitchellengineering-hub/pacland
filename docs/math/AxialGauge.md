# AxialGauge
## Overview: M3 — the axial gauge (the first piece of the weak-coupling multiscale RG scaffolding)

Balaban's multiscale RG (the weak-coupling route to the mass gap) uses the **axial gauge**: fix the
links in one lattice direction to the identity, which is a *global* gauge (no Gribov copies). This is
the gauge-fixing that makes the low-temperature cluster expansion well-defined.

On a chain, the axial gauge is a cumulative product: `g (i+1) = g i · U i`. This file kernel-checks
the two facts that make it a genuine gauge-fixing:

1. `axial_gauge_fixes` — the transform sets every link to the identity (existence);
2. `axial_gauge_unique` — any such transform equals `g 0 · axialGauge U` (uniqueness up to the global
   constant gauge `g 0`).

### `axialGauge`  [def]

**Statement.**

\texttt{axialGauge}

$$(U : \mathbb{N} \to G) : \mathbb{N} \to G | 0 \Rightarrow 1 | i+1 \Rightarrow axialGauge U i \cdot U i /-- \cdot \cdot The axial-gauge-fixing theorem \cdot \cdot : the transform `axialGauge U` sets every link to the identity — `g i \cdot U i \cdot g (i+1)⁻^1 = 1`. Every connection is gauge-equivalent to the trivial one. -/ theorem axial_gauge_fixes (U : \mathbb{N} \to G) (i : \mathbb{N}) : axialGauge U i \cdot U i \cdot (axialGauge U (i+1))⁻^1 = 1$$

The cumulative-product gauge transform on the infinite chain: `g (i+1) = g i · U i`, with `g 0 = 1`. This is the axial-gauge construction.

### `axial_gauge_fixes`  [theorem]

**Statement.**

\texttt{axial\_gauge\_fixes}

$$(U : \mathbb{N} \to G) (i : \mathbb{N}) : axialGauge U i \cdot U i \cdot (axialGauge U (i+1))⁻^1 = 1$$

**The axial-gauge-fixing theorem**: the transform `axialGauge U` sets every link to the identity — `g i · U i · g (i+1)⁻¹ = 1`. Every connection is gauge-equivalent to the trivial one.

### `axial_gauge_unique`  [theorem]

**Statement.**

\texttt{axial\_gauge\_unique}

$$(U : \mathbb{N} \to G) (g : \mathbb{N} \to G) (h : \forall i, g i \cdot U i \cdot (g (i+1))⁻^1 = 1) (i : \mathbb{N}) : g i = g 0 \cdot axialGauge U i$$

**Uniqueness up to a constant**: any gauge transform that fixes the links equals `g 0 · axialGauge U` — the axial gauge is unique up to the global constant gauge `g 0`.

