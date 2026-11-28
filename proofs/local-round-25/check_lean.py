"""Rebuild the proof in a fresh directory, locally or under lake env."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent
MODULES = ["Laguerre", "Jet", "Counterexample", "Counting", "IDP", "Numerator",
           "LatticeIdentity", "FromLattice", "HullCounterexample", "SmallClass", "LimitSign",
           "Interior"]


def main():
    work = ROOT.parent.parent / "work"
    install = work / "round2" / "tools"
    mathlib = install / "mathlib"
    binary = install / "lean-4.19.0-windows" / "bin" / "lean.exe"
    if binary.is_file() and mathlib.is_dir():
        lean = str(binary)
        libraries = [work / "round25-poly" / "lib",
                     *sorted((mathlib / ".lake" / "packages").glob("*/.lake/build/lib/lean")),
                     work / "round20-build" / "lib", mathlib / ".lake" / "build" / "lib" / "lean"]
    else:
        lean = shutil.which("lean")
        if lean is None:
            raise SystemExit("Run under lake env with the Lean and mathlib versions in README.md.")
        libraries = []
    libraries += [Path(p).resolve() for p in os.environ.get("LEAN_PATH", "").split(os.pathsep) if p]
    subprocess.run([lean, "--version"], check=True)
    with tempfile.TemporaryDirectory() as build:
        env = dict(os.environ, LEAN_PATH=os.pathsep.join([build, *map(str, libraries)]))
        for module in MODULES:
            print(f"Checking {module}.lean", flush=True)
            subprocess.run([lean, "-s", "131072", "-j", "1", "-R", str(ROOT),
                            "-o", str(Path(build) / (module + ".olean")),
                            str(ROOT / (module + ".lean"))], env=env, check=True)
    print(f"Rebuilt {len(MODULES)} Lean modules.")


if __name__ == "__main__":
    main()
