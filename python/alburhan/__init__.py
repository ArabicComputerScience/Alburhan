"""AlBurhan (البرهان): Arabic programming and proofs on Lean 4.

    pip install alburhan
    katib alburhan            # Katib, the editor, on this folder

This package holds the AlBurhan library, built for one Lean version, and the
bridge that lets Katib on GitHub Pages use Lean on this computer.
"""
from pathlib import Path

__version__ = "0.1.2"

# The built AlBurhan library (.olean files) and its sources (.lean files).
LIB = Path(__file__).parent / "lib"


def _lean_version() -> str:
    try:
        return (LIB / "lean-toolchain").read_text(encoding="utf-8").strip()
    except OSError:
        return "leanprover/lean4:v4.36.0"


# The Lean version AlBurhan was built with: Lean reads .olean files of its own version only.
LEAN_VERSION = _lean_version()
