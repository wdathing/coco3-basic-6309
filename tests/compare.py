"""Compare benchmark results: tests/compare.py BASE NEW [NEW...]

Each argument is a label from tests/results/.  Prints milliseconds and the
speedup of each run over BASE, at each speed, and the overall speedup (the
geometric mean over the tests).
"""
import math
import os
import sys

dir = os.path.join(os.path.dirname(__file__), 'results')


def load(label):
    r = {}
    for line in open(os.path.join(dir, label + '.txt')):
        speed, *pairs = line.split()
        r[speed] = dict((k, int(v)) for k, v in (p.split('=') for p in pairs))
    return r


labels = sys.argv[1:]
runs = [load(x) for x in labels]
base = runs[0]
for speed in base:
    print(f'\n== {speed} (ms; speedup over {labels[0]} at {speed} speed)')
    print(f'{"test":10}' + ''.join(f'{x[:16]:>18}' for x in labels))
    logs = [[] for _ in runs]
    for test, b in base[speed].items():
        row = f'{test:10}{b:>18}'
        for k, run in enumerate(runs[1:], 1):
            v = run.get(speed, {}).get(test)
            if v:
                logs[k].append(math.log(b / v))
                row += f'{v:>10} {b / v:6.2f}x'
            else:
                row += f'{"-":>18}'
        print(row)
    if len(runs) > 1:
        print(f'{"overall":10}{"":>18}' + ''.join(
            f'{"":>10} {math.exp(sum(l) / len(l)):6.2f}x' if l else f'{"-":>18}'
            for l in logs[1:]))
