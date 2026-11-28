"""Check the bundled Lean proofs against mathlib v4.19.0."""
import os
from pathlib import Path
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parent

def main():
    work = ROOT.parent.parent / "work"
    tools = work / "round2" / "tools"
    mathlib = tools / "mathlib"
    local = tools / "lean-4.19.0-windows" / "bin" / "lean.exe"
    env = os.environ.copy()
    if local.is_file():
        binary = str(local)
        libraries = [work / "round25-poly" / "lib", work / "round20-build" / "lib",
                     mathlib / ".lake" / "build" / "lib" / "lean"]
        libraries.extend((mathlib / ".lake" / "packages").glob("*/.lake/build/lib/lean"))
        if env.get("LEAN_PATH"):
            libraries.append(env["LEAN_PATH"])
        env["LEAN_PATH"] = os.pathsep.join(map(str,libraries))
    else:
        binary = shutil.which("lean")
        if binary is None:
            raise SystemExit("Run from an environment with Lean 4.19.0 and matching mathlib.")
    modules = sys.argv[1:] or ["graph/Corona.lean", "delannoy/Delannoy.lean", "delannoy/Alternation.lean"]
    files = [ROOT / module for module in modules]
    for path in files:
        print(f"Checking {path.name}", flush=True)
        subprocess.run([binary, "-s", "131072", "-j", "1", str(path)], env=env, check=True)

if __name__ == "__main__":
    main()
