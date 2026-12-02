# RefereeScalingLaw
## Overview: The transport bridge: spectral radius → `refereeScalingLaw`

The mass gap is `m = -log ρ` where `ρ` is the transfer-matrix spectral radius. `refereeScalingLaw`
(the Milestone-3 target, `QM.refereeScalingLaw`) asks for `∃ A > 0, ∀ β > 0, A·e^{-(12π²/11)β} ≤ m(β)`.
These lemmas are the *provable* log/exp transport that turns a bound on the spectral radius into that
scaling law. The bridge is closed here; the open physics is the radius bound itself (the
running-coupling structure `ρ(β) ≤ e^{-A·e^{-(12π²/11)β}}`), which sits one rung above these lemmas.

### `mass_gap_of_radius_bound`  [theorem]

**Statement.**

\texttt{mass\_gap\_of\_radius\_bound}

$${\rho m B : \mathbb{R}} (hm : m = -\log \rho ) (h\rho : \rho \le \exp (-B)) (h\rho 0 : 0 < \rho ) : B \le m$$

**`m = -log ρ` and `ρ ≤ e^{-B}` give `B ≤ m`.** The log is antitone on `(0, ∞)`, so a radius bound transfers to a mass-gap bound. This is the single transport step behind the scaling law.

### `mass_gap_of_radius_exponential`  [theorem]

**Statement.**

\texttt{mass\_gap\_of\_radius\_exponential}

$${\rho m A c \beta : \mathbb{R}} (hm : m = -\log \rho ) (h\rho : \rho \le \exp (-(A \cdot \exp (-c \cdot \beta )))) (h\rho 0 : 0 < \rho ) : A \cdot \exp (-c \cdot \beta ) \le m$$

**The radius bound `ρ ≤ e^{-A·e^{-cβ}}` implies `A·e^{-cβ} ≤ m(β)`.** The mass gap inherits the exponential lower bound from the spectral radius — the double exponential in the radius is the single exponential in the gap.

### `refereeScalingLaw_of_radius_bound`  [theorem]

**Statement.**

\texttt{refereeScalingLaw\_of\_radius\_bound}

$${\rho : \mathbb{R} \to \mathbb{R}} {A : \mathbb{R}} (hA0 : 0 < A) (h\rho : \forall \beta : \mathbb{R}, 0 < \beta \to \rho \beta \le \exp (-(A \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta )))) (h\rho 0 : \forall \beta : \mathbb{R}, 0 < \beta \to 0 < \rho \beta ) : QM.refereeScalingLaw (\lambda \beta .\ -\log (\rho \beta ))$$

**The scaling law from a radius bound.** If for every `β > 0` the transfer-matrix spectral radius satisfies `ρ(β) ≤ e^{-A·e^{-(12π²/11)β}}`, then the mass gap `m(β) = -log ρ(β)` satisfies `QM.refereeScalingLaw`. This is the closed bridge: the *radius* bound carries the running-coupling exponential, and the mass gap inherits it.

