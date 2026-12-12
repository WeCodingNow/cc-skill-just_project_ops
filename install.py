#!/usr/bin/env python3
"""
Install this extension: the just-project-ops skill.
"""

from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent / "vendor" / "extension-installer"))
import installer

CONFIG = {
    "name": "just-project-ops",
    "entries": [
        {"kind": "skill", "source": "."},
    ],
}

raise SystemExit(installer.main(extension_root=Path(__file__).resolve().parent, config=CONFIG))
