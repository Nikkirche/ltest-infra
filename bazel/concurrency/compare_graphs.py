"""Check that a layout refactor preserves rules and execution attributes.

Inputs are Docker Bazel query //... --output=xml snapshots. Exported source-file
declarations may move. Rule inputs may change only through explicit source-label
relocations; other build attributes must remain identical apart from provenance.
The structured-launcher option permits only its two new private input files.
"""

import argparse
import json
from pathlib import Path
import xml.etree.ElementTree as ET


PROVENANCE = {'generator_name', 'generator_function', 'generator_location'}
LAUNCHER_INPUTS = {'//rules:launch.py', '//rules:launch.py.tpl'}


def canonical(node, relocations):
    return (node.tag, tuple(sorted((key, relocations.get(value, value))
                                  for key, value in node.attrib.items())),
            tuple(canonical(child, relocations) for child in node))


def rules(path, launcher_change, relocations=None):
    relocations = relocations or {}
    result = {}
    for rule in ET.parse(path).findall('rule'):
        attributes = {}
        inputs = set()
        for child in rule:
            if child.tag == 'rule-input':
                inputs.add(relocations.get(child.get('name'), child.get('name')))
            elif child.get('name') not in PROVENANCE:
                attributes[(child.tag, child.get('name'))] = canonical(child, relocations)
        if launcher_change and rule.get('class') == '_ltest_test':
            inputs -= LAUNCHER_INPUTS
        result[rule.get('name')] = (rule.get('class'), attributes, inputs)
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('before', type=Path)
    parser.add_argument('after', type=Path)
    parser.add_argument('--structured-launcher', action='store_true')
    parser.add_argument('--relocations', type=Path,
                        help='JSON map of old source-file labels to their relocated labels')
    args = parser.parse_args()
    before = rules(args.before, args.structured_launcher)
    relocations = json.loads(args.relocations.read_text()) if args.relocations else {}
    if len(set(relocations.values())) != len(relocations):
        raise RuntimeError('source-file relocations must be one-to-one')
    after = rules(args.after, args.structured_launcher,
                  {new: old for old, new in relocations.items()})
    if before.keys() != after.keys():
        raise RuntimeError('rule labels changed: ' + repr(dict(
            removed=sorted(before.keys() - after.keys()),
            added=sorted(after.keys() - before.keys()))))
    differences = [name for name in before if before[name] != after[name]]
    if differences:
        raise RuntimeError('rule attributes or dependencies changed: ' + repr(differences))
    print(json.dumps(dict(preserved_rules=len(before),
                          preserved_tests=sum(value[0] in ('_ltest_test', 'sh_test')
                                              for value in before.values()))))


if __name__ == '__main__':
    main()
