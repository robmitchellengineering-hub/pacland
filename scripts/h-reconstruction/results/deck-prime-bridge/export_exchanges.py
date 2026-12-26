"""Write only the four symbol IDs in each exchange, stripping all arithmetic."""
from pathlib import Path
import sys
import json

sys.path.insert(0, str(Path(__file__).resolve().parents[4] / "src"))
from pacland import operational_reconstruction as op

def bare():
    off = op.SHELL_OFFSET
    return [[off[p]+i,off[q]+j,off[r]+k,off[s]+l]
            for p,i,q,j,r,k,s,l in op.exchange_table().data["rows"]]

if __name__ == "__main__":
    print('{\n "rows": [\n'+',\n'.join('  '+json.dumps(r) for r in bare())+'\n ]\n}')
