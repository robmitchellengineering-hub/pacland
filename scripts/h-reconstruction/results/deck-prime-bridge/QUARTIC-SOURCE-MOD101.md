# Quartic source calculation modulo 101
Extended the exact modular truncated Magnus elimination to degree 4.
Four free variables, 341 tensor coordinates including constant.
Eliminate 21 pivot generators degree by degree using the exponent
row-operation matrix. Generate the two-sided ideal by residual
relators and all left/right products by up to two free letters.
2628 rows (including redundant products). Cumulative ranks:
degree 2 = 3, degree 3 = 27, degree 4 = 162.
Homogeneous degree-four quotient dimension over F101:
256-(162-27)=121.
Rational PBW lower-degree contribution is 35+30+6+32=103,
so rational degree-four Lie dimension is at most 18, the free
three-generator Witt bound already known. Modular result agrees
with the free model but does NOT establish rational equality.
Exact rational replay is required. A more efficient replay can
certify rank <=162 by exact row dependencies after selecting a
modular pivot basis. If equality holds, no new rational Lie
relations occur through degree four. No Lean replay.
