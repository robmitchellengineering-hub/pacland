from fractions import Fraction as F

def rank_measurements(experiments):
    out=[]
    for name, predictions, radius, cost in experiments:
        p=list(map(F,predictions)); r=F(radius); c=F(cost)
        if not p or r<0 or c<=0: raise ValueError('invalid experiment')
        intervals=[(x-r,x+r) for x in p]
        worst=max(sum(a<=x<=b for a,b in intervals) for x,_ in intervals)
        separated=sum(b<c1 or d<a for i,(a,b) in enumerate(intervals) for c1,d in intervals[i+1:])
        out.append(dict(name=name,worst_remaining=worst,separated_pairs=separated,cost=c,score=F(separated)/c))
    return sorted(out,key=lambda x:(-x['score'],x['worst_remaining'],x['cost'],x['name']))

if __name__=='__main__':
    r=rank_measurements([('precise',[0,1,2,3,4],'0.4',2),('cheap',[0,1,2,3,4],'0.6',1),('uninformative',[0,0,0,0,0],0,1)])
    assert [(x['name'],x['worst_remaining'],x['separated_pairs']) for x in r]==[('cheap',2,6),('precise',1,10),('uninformative',5,0)]
    assert rank_measurements([('touch',[0,2],1,1)])[0]['worst_remaining']==2
    print(r);print('PASS uncertainty, cost, touching intervals')
