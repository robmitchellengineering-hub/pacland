"""Independent chain controls for cyclic word reconstruction."""
import sympy as s
from pacland.h_word_reconstruction import reconstruct, words

def main():
    for n in range(2,7):
        A=s.diag(*range(1,n+1)); B=s.zeros(n)
        for i in range(n-1): B[i,i+1]=B[i+1,i]=1
        v=s.eye(n)[:,0]; original={'A':A,'B':B}
        def moment(w):
            z=v
            for a in reversed(w): z=original[a]*z
            return (v.T*z)[0]
        K,M,z=reconstruct(('A','B'),n-1,moment)
        assert K.rows==n
        for w in words(('A','B'),5):
            y=z
            for a in reversed(w): y=M[a]*y
            assert (z.T*K*y)[0]==moment(w)
        try: reconstruct(('A','B'),n-2,moment)
        except ValueError: pass
        else: raise AssertionError('incomplete span accepted')
        print(n,K.rows,'63 words verified; incomplete rejected')
    print('PASS cyclic chain controls')

if __name__=='__main__': main()
