"""Reserve exact free site intervals for delay cells, minimizing Manhattan displacement."""
from bisect import bisect_left,bisect_right
from collections import defaultdict
import re
import sys


class Segment:
    def __init__(self,x,y,step,sites,height,orient):
        self.x,self.y,self.step,self.height,self.orient=x,y,step,height,orient
        self.occupancy=bytearray(sites)

    def obstruct(self,x1,x2):
        left=max(0,(x1-self.x)//self.step)
        right=min(len(self.occupancy),-((self.x-x2)//self.step))
        if left<right:self.occupancy[left:right]=b"\1"*(right-left)

    def finish(self,width):
        self.size=-(-width//self.step)
        self.spans=[m.span() for m in re.finditer(b"\0+",self.occupancy) if m.end()-m.start()>=self.size]
        del self.occupancy

    def candidate(self,x):
        site=(x-self.x+self.step//2)//self.step
        pos=bisect_right(self.spans,(site,sys.maxsize))
        best=None
        for j in (pos-1,pos):
            if 0<=j<len(self.spans):
                low,high=self.spans[j]
                place=min(max(site,low),high-self.size)
                distance=abs(self.x+self.step*place-x)
                if best is None or distance<best[0]:best=(distance,j,place)
        return best

    def reserve(self,j,site):
        low,high=self.spans[j]
        self.spans[j:j+1]=[(a,b) for a,b in [(low,site),(site+self.size,high)] if b-a>=self.size]
        return self.x+site*self.step


def place(geometry,outputs):
    rows=defaultdict(list); boxes=[]; requests=[]
    with open(geometry) as f:
        for line in f:
            kind,*v=line.split()
            if kind=="w":width,height=map(int,v)
            elif kind=="r":
                x,y,step,n,h=map(int,v[:-1])
                if h==height:rows[y].append(Segment(x,y,step,n,h,v[-1]))
            elif kind=="b":boxes.append(tuple(map(int,v)))
            elif kind=="n":requests.append(tuple(map(int,v)))
    ys=sorted(rows)
    for x1,y1,x2,y2 in boxes:
        for j in range(bisect_right(ys,y1-height),bisect_left(ys,y2)):
            for row in rows[ys[j]]:row.obstruct(x1,x2)
    del boxes
    for rowlist in rows.values():
        for row in rowlist:row.finish(width)
    with open(outputs,"w") as result:
        for ident,x,y in requests:
            hi=bisect_left(ys,y);lo=hi-1
            best=None
            while lo>=0 or hi<len(ys):
                if hi==len(ys) or lo>=0 and y-ys[lo]<=ys[hi]-y:
                    level=ys[lo];lo-=1
                else:level=ys[hi];hi+=1
                dy=abs(level-y)
                if best is not None and dy>best[0]:break
                for row in rows[level]:
                    candidate=row.candidate(x)
                    if candidate is None:continue
                    dx,j,site=candidate
                    if best is None or dx+dy<best[0]:best=(dx+dy,row,j,site)
            if best:
                _,row,j,site=best
                print(ident,row.reserve(j,site),row.y,row.orient,file=result)
if __name__=="__main__":place(*sys.argv[1:])
