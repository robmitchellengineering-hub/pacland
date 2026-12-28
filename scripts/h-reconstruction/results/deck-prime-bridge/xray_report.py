"""Emit the row-level review table. Exact rational values remain available via verify_xray.py --json."""
import csv
from fractions import Fraction
import sys

from verify_xray import verify


def write_report(file):
    result = verify()
    out = csv.writer(file,lineterminator="\n")
    out.writerow(["source","element","line","published_eV","predicted_eV","absolute_error_eV",
                  "combined_radius_eV","within_one","within_three","scaled_baseline_error_eV","recipe"])
    for group,key in (("SRD128","cases"),("Fowler","study")):
        for element,case in result[key].items():
            for label,r in sorted(case["withheld"].items()):
                def dec(name):
                    return f'{float(Fraction(r[name])):.6f}'
                formula = " ".join(("plus " if v=="1" else "minus ")+k
                                   for k,v in r["recipe"].items())
                if not set(r["recipe"].values())<={"1","-1"}:
                    raise ArithmeticError("expected signed unit weights")
                out.writerow([group,"U-238" if element=="U" else element,label,
                              r["published"],dec("value"),dec("error"),dec("combined_radius"),
                              r["within_one"],r["within_threshold"],dec("baseline_error"),formula])


if __name__=="__main__":
    write_report(sys.stdout)
