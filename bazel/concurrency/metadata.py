"""Read project-local selections or an immutable historical JSON snapshot."""

import argparse
import json
from pathlib import Path


def load_profiles(path):
    path = Path(path)
    if path.is_file():
        files = [path]
    elif (path / 'profiles.json').is_file():
        files = [path / 'profiles.json']
    else:
        files = sorted(path.glob('*/profiles.json'))
    if not files:
        raise RuntimeError('no profile metadata found: ' + str(path))
    profiles = [profile for file in files for profile in json.loads(file.read_text())]
    names = [profile['name'] for profile in profiles]
    if len(set(names)) != len(names):
        raise RuntimeError('duplicate concurrency profile name')
    return profiles


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('path', type=Path, nargs='?',
                        default=Path(__file__).resolve().parents[1] / 'projects')
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    profiles = load_profiles(args.path)
    args.output.write_text(json.dumps(profiles, indent=2) + '\n')
    print(f'{len(profiles)} profiles exported')


if __name__ == '__main__':
    main()
