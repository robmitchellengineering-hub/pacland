"""Conventional baseline, not an H acceleration or primality certificate."""
from sympy import primerange,isprime
from time import perf_counter
for digits in (100,1000):
    N=10**(digits-1); W=10000
    t=perf_counter(); mask=bytearray(b'\1')*W
    for p in primerange(2,1000):
        k=(-N)%p; mask[k::p]=b'\0'*len(mask[k::p])
    offsets=[i for i in range(W) if mask[i]]; sieve=perf_counter()-t
    t=perf_counter(); first=next(i for i in offsets if isprime(N+i)); elapsed=perf_counter()-t
    print(digits,len(offsets),first,sieve,elapsed,flush=True)
    assert (len(offsets),first)=={100:(816,289),1000:(812,7)}[digits]
