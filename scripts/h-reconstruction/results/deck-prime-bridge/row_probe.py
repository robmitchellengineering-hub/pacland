"""Scan positive observations of the six by fourteen exchange. Standard library only."""
from pathlib import Path
import json
import sys


def find_patterns(rows):
    """Positive observations only. Columns are (small,large,large,small)."""
    if not isinstance(rows,list) or any(
            not isinstance(r,(list,tuple)) or len(r)!=4
            or any(type(i) not in (int,str) for i in r) for r in rows):
        raise ValueError("Expected four integer or string identifiers per row")
    rows = set(map(tuple,rows))
    X = {x for x,_,_,_ in rows}|{v for _,_,_,v in rows}
    Y = {y for _,y,_,_ in rows}|{a for _,_,a,_ in rows}
    if X&Y or len(X)>6 or len(Y)>14:
        raise ValueError("Expected disjoint IDs for the six and fourteen directions")
    if len({(x,y) for x,y,_,_ in rows})!=len(rows) or len({(a,v) for _,_,a,v in rows})!=len(rows):
        raise ValueError("Conflicting exchange observations")
    table = {(x,y):(a,v) for x,y,a,v in rows}
    for u,y,a,v in rows:
        for x in X-{u,v}:
            if (x,a) not in table:
                continue
            b,w = table[x,a]
            if len({y,a,b})==3 and w==v and table.get((x,b))==(y,u):
                yield (x,u,v,y,a,b)


def scan(rows):
    witnesses = sorted(find_patterns(rows),key=repr)
    data = set(map(tuple,rows))
    swaps = [(x,y,a,v) for x,y,a,v in data
             if x!=v and y!=a and (v,a,y,x) in data]
    return {"pattern_present":bool(witnesses), "witnesses":witnesses,
            "swap_rows_requiring_full_completion":sorted(swaps,key=repr)}


if __name__=="__main__":
    if len(sys.argv)!=2:
        raise SystemExit("Usage: row_probe.py observations.json")
    try:
        result = scan(json.loads(Path(sys.argv[1]).read_text())["rows"])
    except (ValueError,KeyError,TypeError,OSError) as exc:
        raise SystemExit(f"Invalid observations ({exc})")
    print(json.dumps(result))
