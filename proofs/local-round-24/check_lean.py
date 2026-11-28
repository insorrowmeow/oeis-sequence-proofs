"""Check the Lean sources with the local cache or under 'lake env python'."""
import argparse
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile


ROOT = Path(__file__).resolve().parent
GROUPS = {
    "separated": ["Cone", "SeparatedTrees", "Colorings"],
    "algebra": ["Bridge", "Marczyk", "PathCertificate", "Subdivision", "UniformSubdivision"],
    "structural": ["EvenTree", "CutMasks", "EvenWitness", "ConnectedWitness", "SmallOrders"],
}


def toolchain():
    workspace = ROOT.parent.parent / "work"
    tools = workspace / "round2" / "tools"
    lean = tools / "lean-4.19.0-windows" / "bin" / "lean.exe"
    mathlib = tools / "mathlib"
    if lean.is_file() and mathlib.is_dir():
        libraries = sorted((mathlib / ".lake" / "packages").glob("*/.lake/build/lib/lean"))
        libraries += [workspace / "round20-build" / "lib", mathlib / ".lake" / "build" / "lib" / "lean"]
        return str(lean), list(map(str, libraries))
    lean = shutil.which("lean")
    if lean is None:
        sys.exit("Run under lake env with Lean 4.19.0 and the mathlib revision in README.md.")
    return lean, []


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--group", choices=GROUPS)
    group = parser.parse_args().group
    chosen = {group: GROUPS[group]} if group else GROUPS
    lean, libraries = toolchain()
    env = os.environ.copy()
    inherited = env.get("LEAN_PATH", "").split(os.pathsep)
    # Lean paths supplied by lake may be relative to the caller's directory.
    libraries += [str(Path(p).resolve()) for p in inherited if p]
    subprocess.run([lean, "--version"], check=True)
    with tempfile.TemporaryDirectory() as build:
        env["LEAN_PATH"] = os.pathsep.join([build, *libraries])
        for group, modules in chosen.items():
            source = ROOT / group
            for module in modules:
                print(f"Checking {group}/{module}.lean", flush=True)
                subprocess.run(
                    [lean, "-s", "131072", "-j", "1", "-R", str(source), "-o",
                     str(Path(build) / (module + ".olean")), str(source / (module + ".lean"))],
                    env=env, check=True,
                )
    total = sum(len(modules) for modules in chosen.values())
    print(f"Checked {total} Lean modules.")


if __name__ == "__main__":
    main()
