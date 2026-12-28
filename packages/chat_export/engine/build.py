"""Packs the engine into one folder that runs without Python, for the computer it is built on.

    python build.py <folder>      makes <folder>/chat-export-engine/chat-export-engine[.exe]

PyInstaller cannot build for another system, so CI runs this once on each.
"""

import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).parent

# Pulled in by imports of pymobiledevice3 that a backup never reaches (its shell, its web server, its screen recording).
NOT_NEEDED = [
    "IPython", "jedi", "PIL", "av", "tkinter", "uvicorn", "fastapi", "starlette", "matplotlib", "numpy", "pytest",
    "setuptools", "pip",
]  # fmt: skip


def main() -> None:
    destination = Path(sys.argv[1]).resolve()
    with tempfile.TemporaryDirectory() as scratch:
        launcher = Path(scratch) / "chat-export-engine.py"
        launcher.write_text("from chat_export_engine.__main__ import main\n\nmain()\n", encoding="utf-8")
        command = [
            sys.executable, "-m", "PyInstaller", str(launcher), "--noconfirm", "--clean", "--onedir", "--console",
            "--name", "chat-export-engine", "--paths", str(HERE),
            "--distpath", str(destination), "--workpath", str(Path(scratch) / "work"), "--specpath", scratch,
        ]  # fmt: skip
        # Several of the libraries read their own version when they start, and their licences travel with it.
        command += ["--recursive-copy-metadata", "pymobiledevice3", "--copy-metadata", "whatsapp-chat-exporter"]
        for module in NOT_NEEDED:
            command += ["--exclude-module", module]
        subprocess.run(command, check=True)
    shutil.copy(HERE / "LICENSE", destination / "chat-export-engine")


if __name__ == "__main__":
    main()
