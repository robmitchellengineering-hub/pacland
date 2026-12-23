"""Run with --audit pointing at checked-out audit-dec23 directory.
Writes exact coefficient matrix and monomial indexing; does not claim rank-one recovery."""
import argparse,json,sys
from pathlib import Path
import sympy as s
from itertools import combinations
from sparse_polarized_lift import sparse_lift

def main():
    p=argparse.ArgumentParser()
    p.add_argument("--audit",type=Path,required=True)
    p.add_argument("--target",type=int,default=2)
    p.add_argument("--output",type=Path,required=True)
    args=p.parse_args()
    root=args.audit.resolve()
    sys.path.insert(0,str(root))
    from run_derived_intertwiners import load
    from linear_intertwiner import intertwiner_space
    # Reuse exact audit extraction, stopping before its reporting loop.
    source=(root/"multiplication_image_audit.py").read_text().split(" result={}")[0]
    source=source.replace("P=Path(__file__).parent/'files'","P=Path(__file__).parent")
    source=source.replace("out=[]","out=[]; tensors={}")
    source+="\n tensors[d['index']]=[(ps,s.Matrix.hstack(*cs)) for ps,cs in zip(pairs,cols)]\n"
    ns={"__file__":str(root/"multiplication_image_audit.py")}
    exec(compile(source,str(root/"multiplication_image_audit.py"),"exec"),ns)
    def full(index):
        sectors=ns["tensors"][index]
        ps=list(combinations(range(35),2)); pos={p:k for k,p in enumerate(ps)}
        M=s.zeros(sum(A.rank() for _,A in sectors),595)
        off=0
        for pairs,A in sectors:
            rows=s.Matrix.vstack(*A.rowspace())
            for j,pair in enumerate(pairs):
                M[off:off+rows.rows,pos[pair]]=rows[:,j]
            off+=rows.rows
        assert M.shape==(35,595) and M.rank()==35
        return M
    chars,active,N=load(root/"stabilizer--1.json")
    chars2,active2,T=load(root/f"stabilizer-{args.target}.json")
    assert active==active2
    basis=intertwiner_space(N,T,chars,chars2)
    A,B=full(-1),full(args.target)
    L,mons=sparse_lift(A,B,basis)
    args.output.mkdir(parents=True,exist_ok=True)
    def save(name,obj):
        (args.output/name).write_text(json.dumps(obj))
    save("inputs.json",{"target":args.target,"basis":[[[str(x) for x in row] for row in M.tolist()] for M in basis],"mu_ref":[list(map(str,row)) for row in A.tolist()],"mu_target":[list(map(str,row)) for row in B.tolist()]})
    save("lift.json",{"shape":L.shape,"monomials":mons,"entries":[[i,j,str(v)] for (i,j),v in L.todok().items()]})
    rank=L.rank()
    save("rank.json",{"rank":rank,"nullity":L.cols-rank,"basis_dimension":len(basis),"status":"linear lift only; rank-one recovery outstanding"})
if __name__=="__main__":main()
