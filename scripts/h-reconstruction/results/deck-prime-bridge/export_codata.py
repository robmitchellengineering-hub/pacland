"""Reproduce the decimal snapshots from SciPy 1.17.0's archived CODATA tables.

Only for re-export. Neither Sextant nor the replay imports SciPy.
"""
import json
from random import Random
import sys


def extract(text, year):
    start, end = (55,77) if year<2018 else (60,85)
    rows = {}
    for line in text.splitlines():
        if " relationship" not in line:
            continue
        name = line[:start].strip().removesuffix(" relationship")
        value = line[start:end].replace(" ","")
        exact = "(exact)" in line[end:]
        if "..." in value:
            if not exact:
                raise ValueError(name)
        elif exact:
            value = "="+value
        if name in rows:
            raise ValueError(name)
        rows[name] = value
    if len(rows)!=56:
        raise ValueError(year)
    return rows


def snapshot(include_test=False):
    from scipy.constants import _codata
    years = [2006,2010,2014]+([2018,2022] if include_test else [])
    raw = {y:extract(getattr(_codata,"txt"+str(y)),y) for y in years}
    order = sorted(raw[2006])
    Random(813).shuffle(order)
    if any(set(row)!=set(order) for row in raw.values()):
        raise ValueError("inconsistent labels")
    def blind(row):
        return {str(i):row[name] for i,name in enumerate(order,1)}
    result = dict(examples=[blind(raw[y]) for y in years[:3]])
    if include_test:
        result["targets"] = {str(y):blind(raw[y]) for y in years[3:]}
        result["key"] = {str(i):name.split("-") for i,name in enumerate(order,1)}
    return result


if __name__=="__main__":
    print(json.dumps(snapshot("--include-test" in sys.argv),indent=2))
