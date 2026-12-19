import csv
import time
from pathlib import Path
p=Path("orders.csv")
if not p.exists():
 with p.open("w",newline="") as f:
  w=csv.writer(f)
  w.writerow(["orderId","customerId","amount","createdAt"])
  for i in range(50000):
   w.writerow([i,i%1000,100+i%900,"2026-10-14T10:00:00"])
with p.open(newline="") as f:
 orders=list(csv.DictReader(f))
def linear(a,k):
 for r in a:
  if int(r["orderId"])==k:
   return r
 return None
def binary(a,k):
 l=0
 h=len(a)-1
 while l<=h:
  m=(l+h)//2
  v=int(a[m]["orderId"])
  if v==k:
   return a[m]
  if v<k:
   l=m+1
  else:
   h=m-1
 return None
orders.sort(key=lambda r:int(r["orderId"]))
for fn in [linear,binary]:
 t=time.perf_counter()
 r=fn(orders,49999)
 elapsed=(time.perf_counter()-t)*1000
 print(fn.__name__,r)
 print("Time",round(elapsed,3),"ms")

'''import random
import time
def bubble(a):
 a=a[:]
 for i in range(len(a)-1):
  changed=False
  for j in range(len(a)-1-i):
   if a[j]["amount"]<a[j+1]["amount"]:
    a[j],a[j+1]=a[j+1],a[j]
    changed=True
  if not changed:
   break
 return a
def merge(a):
 if len(a)<2:
  return a[:]
 m=len(a)//2
 l,r=merge(a[:m]),merge(a[m:])
 out=[]
 i=0
 j=0
 while i<len(l) and j<len(r):
  if l[i]["amount"]>=r[j]["amount"]:
   out.append(l[i])
   i+=1
  else:
   out.append(r[j])
   j+=1
 return out+l[i:]+r[j:]
r=random.Random(1)
orders=[{"orderId":i,"amount":r.randrange(1,10000)} for i in range(10000)]
for f in [bubble,merge,lambda a:sorted(a,key=lambda x:x["amount"],reverse=True)]:
 t=time.perf_counter()
 b=f(orders)
 print(f.__name__,[x["amount"] for x in b[:5]])
 print("Time",round(time.perf_counter()-t,3),"s")
v=[3,1,4,2]
for i in range(3):
 for j in range(3-i):
  if v[j]<v[j+1]:
   v[j],v[j+1]=v[j+1],v[j]
 print("Pass",i+1,v)

orders=[(1,7,100,"10:00:10"),(2,7,100,"10:00:45"),(3,8,100,"10:01:00")]
seen=set()
for i,c,a,t in orders:
 k=(c,a,t[:5])
 if k in seen:
  print("Duplicate",i)
 seen.add(k)

from collections import deque
class Stack:
 def __init__(self):
  self.a=[]
 def push(self,x):
  self.a.append(x)
 def pop(self):
  return self.a.pop()
class Queue:
 def __init__(self):
  self.a=[]
 def put(self,x):
  self.a.append(x)
 def get(self):
  return self.a.pop(0)
s=Stack()
s.push("edit1")
s.push("edit2")
q=Queue()
q.put(101)
q.put(102)
print("Undo",s.pop())
print("Dispatch",q.get())
s=["edit1","edit2"]
q=deque([101,102])
print("Built-in",s.pop(),q.popleft())'''

def greedy(n,c):
 count=0
 for x in sorted(c,reverse=True):
  q,n=divmod(n,x)
  count+=q
 if n==0:
  return count
 return -1
def dp(n,c):
 d=[0]+[float("inf")]*n
 for i in range(1,n+1):
  for x in c:
   if x<=i:
    d[i]=min(d[i],1+d[i-x])
 if d[n]!=float("inf"):
  return d[n]
 return -1
print("Greedy",greedy(6,[1,3,4]))
print("DP",dp(6,[1,3,4]))
