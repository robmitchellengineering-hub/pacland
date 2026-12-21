"""Compatibility entry points for the historical Clay inventory."""
from .clay_reverse_audit import LEGACY, PAPER, reverse_audit


def certificate() -> str:
    """Static index. Verification is a separate, explicitly requested operation."""
    rows = ["# Yang–Mills inventory", "", "**Open.** Static index only. See docs/PROOF-MAP.md.",
            "", "| Declaration | Scope |", "|---|---|"]
    rows.extend(f"| `{name}` | {note} |" for name, note in PAPER.items())
    rows.extend(f"| `{name}` | {scope} |" for scope, names in LEGACY.items() for name in names)
    return "\n".join(rows) + "\n"


def certificate_with_statements() -> str:
    """Read the full inventory with exact types and axiom reports."""
    return reverse_audit()
