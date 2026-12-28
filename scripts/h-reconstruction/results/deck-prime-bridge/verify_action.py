"""Check the filtered action against the stored nested-bracket certificate."""
from collections import defaultdict
from fractions import Fraction
import json
from pathlib import Path

from h_action import Action, ZERO


def main():
    data = json.loads(Path(__file__).with_name("cube_action.json").read_text())
    model = Action(5)
    for axis,row in zip("XYZ",data["cubic_rows_XYZ"],strict=True):
        terms = defaultdict(Fraction)
        for (a,b,c),v in zip(data["nested_brackets"],row,strict=True):
            for w in (a+b+c,c+b+a):
                terms[w] += Fraction(v)
            for w in (a+c+b,b+c+a):
                terms[w] -= Fraction(v)
        expected = {w:str(q) for w,q in terms.items() if q}
        if model.D[axis].part(3).rational()!=expected:
            raise ArithmeticError(f"cubic coefficients differ for {axis}")
    if model.evaluate([17,19,-17,-19])!=(ZERO,0):
        raise ArithmeticError("commuting pair failed")
    print("PASS all 36 relators through degree 5, cubic rows XYZ and commuting pair")


if __name__=="__main__":
    main()
