# Generator counts and simultaneous marking

The five stored generating lists have bit counts (3,3,3,15). This distinguishes bit 3 within those lists. It cannot pin bit 3 to prime 5. Word automorphisms may replace generators by longer words.

The [free-word verifier](verify.py) certifies lifts of all 24 coordinate permutations. Applying them to the generating list moves the high count to any of the four positions. Run `python3 simultaneous_marking.py` here for the explicit check. The [marking audit](MARKING-DEFICIT.md) gives the intrinsic obstruction and the residual reflection if a path is independently supplied.

The [flat quaternion construction](FLAT-HOLONOMY.md) gives an exact common character. The norm-5 and norm-17 valuation parities on the quaternion image both pull back to the sum of all four deck bits. All eight even masks occur in its kernel. An additional observable must therefore separate those masks to recover a full marking.
