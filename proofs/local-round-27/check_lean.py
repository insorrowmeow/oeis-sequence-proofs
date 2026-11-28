"""Check both sources in the cached workspace or a matching Lake environment."""
import os
from pathlib import Path
import shutil
import subprocess


def main():
    root = Path(__file__).resolve().parent
    work = root.parent.parent / 'work'
    tools = work / 'round2' / 'tools'
    mathlib = tools / 'mathlib'
    lean = tools / 'lean-4.19.0-windows' / 'bin' / 'lean.exe'
    env = os.environ.copy()
    if lean.is_file():
        libraries = [work / 'round25-poly' / 'lib', work / 'round20-build' / 'lib',
                     mathlib / '.lake' / 'build' / 'lib' / 'lean']
        libraries.extend((mathlib / '.lake' / 'packages').glob('*/.lake/build/lib/lean'))
        env['LEAN_PATH'] = os.pathsep.join([*(str(path) for path in libraries),
                                          *([env['LEAN_PATH']] if env.get('LEAN_PATH') else [])])
    else:
        lean = shutil.which('lean')
        if lean is None:
            raise SystemExit('Use Lean 4.19.0 with the mathlib revision pinned in lakefile.toml.')
    for source in ('Sampling.lean', 'WeightedObstruction.lean'):
        print(f'Checking {source}', flush=True)
        subprocess.run([str(lean), '-s', '131072', '-j', '1', str(root / source)],
                       env=env, check=True)


if __name__ == '__main__':
    main()
