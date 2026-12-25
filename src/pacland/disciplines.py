"""The discipline registry — each discipline is its own thing within PACLAND.

The string landscape is the founding discipline; every expansion (climate, drug
discovery, epidemiology, AI safety, ...) is a *discipline* with its own
subpackage, its own docs, and its own CLI command — all sharing the one
verification spine (two-level certificate, verification deficit, constraint-first,
the four-walls map). This module is the single source of truth both the CLI and
the site read from, so a new discipline is added here, not hard-coded in two places.
"""
from __future__ import annotations

from dataclasses import dataclass


@dataclass(frozen=True)
class Discipline:
    slug: str
    name: str
    status: str
    package: str | None   # python subpackage under pacland; None = not built yet
    docs: str             # primary doc (repo-relative) or "—"
    blurb: str


DISCIPLINES: tuple[Discipline, ...] = (
    Discipline(
        slug="energy",
        name="Energy — ceilings, and the vacuum",
        status="registered — five energy claims; SEXTANT referee built, 6 of 7 bounds read, every verdict UNKNOWN",
        package="pacland.energy",
        docs="docs/energy-sextant.md",
        blurb="Two arms under one wall. Stored-energy ceilings (lithium mass, Li–S electrolyte, fusion scaling, the joule "
              "cost of verification) and the SEXTANT referee for candidate quantum-gravity frameworks: 13 conditions x 6 "
              "frameworks, KILLED/SURVIVES/UNKNOWN, with UNKNOWN wherever no verifier has run against a read bound. "
              "The discipline's own bound was written before any framework was scored, so a verdict cannot be softened after the fact.",
    ),
    Discipline(
        slug="edna",
        name="eDNA detection theory",
        status="new — methods only, falsifier-fired and narrowed",
        package="pacland.edna",
        docs="docs/edna-detection-limit.md",
        blurb="The limit, not a survey: how many species N samples and a read budget distinguish at a stated error rate. "
              "Makes no biological claim; the field already has mock communities, so this arm is narrowed to the limit curve.",
    ),
    Discipline(
        slug="landscape",
        name="String landscape",
        status="core (built)",
        package="pacland",
        docs="docs/",
        blurb="The founding discipline: PAC verification of the flux landscape and the Standard Model.",
    ),
    Discipline(
        slug="climate",
        name="Climate / Earth-system",
        status="built — deficit + guard-suite",
        package="pacland.climate",
        docs="docs/climate-verification-deficit.md",
        blurb="m = 4 on the historical record (≈68% radius), m = 0 for 2100 projections — extrapolation, not verification.",
    ),
    Discipline(
        slug="drugs",
        name="Drug discovery / protein science",
        status="built — deficit + guard-suite",
        package="pacland.drugs",
        docs="docs/drugs-verification-deficit.md",
        blurb="Chemical space as a landscape; falsification guards over docking and folding predictions.",
    ),
    Discipline(
        slug="economics",
        name="Economics / macro-finance",
        status="built — deficit + guard-suite",
        package="pacland.economics",
        docs="docs/economics-verification-deficit.md",
        blurb="Accounting identities as the always-true oracle; a policy forecast is extrapolation, not verification.",
    ),
    Discipline(
        slug="epi",
        name="Epidemiology / disease modelling",
        status="queued",
        package=None,
        docs="—",
        blurb="The identifiability problem as the underdetermined wall.",
    ),
    Discipline(
        slug="ai",
        name="Valiant Verification (software & AI)",
        status="the verified-badge lane",
        package=None,
        docs="docs/ai-verified-badge.md",
        blurb="The SDK applied to repos and models — the badge is the product.",
    ),
    Discipline(
        slug="animal",
        name="Animal communication",
        status="new — branch opened; C1 learnability split pending",
        package=None,
        docs="—",
        blurb="Decoding animal communication as the underdetermined wall: measure the constraints, not the meaning "
              "— the Rosetta-Stone framing is the wall; the move is to compute the set's invariants.",
    ),
    Discipline(
        slug="h-reconstruction",
        name="H-reconstruction (the Rosetta / primes thread)",
        status="built — 10 Sextant claims registered; H₀ calibrated (SU(2)), H₁ reconstructed (shared pro-2 shadow), H∞ OPEN",
        package="pacland.h_reconstruction",
        docs="docs/h-reconstruction-sextant.md",
        blurb="The hidden object H behind the five marked shadow presentations. Calibrated H₀ = SL₁(B) ≅ SU(2) "
              "(kernel-checked); operational H₁ = the deck group (Z/2)⁴ with H₁ = Z⁴⊕(Z/2)³, class-2 quotient 2²⁸, "
              "and the shared pro-2 shadow (mod-2 LCS 7,21,85,365,1709); universal H∞ OPEN. The primes thread is the "
              "ERH-for-Dedekind backbone (externally verified) over K = ℚ(√5,√13,√17,√29).",
    ),
)

__all__ = ["Discipline", "DISCIPLINES"]
