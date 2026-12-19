'''def binary(a,k):
 l=0
 h=len(a)-1
 c=0
 while l<=h:
  m=(l+h)//2
  c+=1
  if a[m]==k:
   return c
  if a[m]<k:
   l=m+1
  else:
   h=m-1
 return c
def linear(a,k):
 c=0
 for x in a:
  c+=1
  if x==k:
   return c
 return c
n=100000
a=list(range(n))
print("Binary Search")
print("Best",binary(a,49999))
print("Average",round(sum(binary(a,i) for i in a)/n,2))
print("Worst",max(binary(a,i) for i in a))
print()
print("Linear Search")
print("Best",linear(a,0))
print("Average",(n+1)/2)
print("Worst",linear(a,n-1))

def insertion(a):
 a=a[:]
 for i in range(1,len(a)):
  x=a[i]
  j=i-1
  while j>=0 and a[j][0]>x[0]:
   a[j+1]=a[j]
   j-=1
  a[j+1]=x
 return a
def merge(a):
 if len(a)<2:
  return a
 m=len(a)//2
 l,r=merge(a[:m]),merge(a[m:])
 out=[]
 i=j=0
 while i<len(l) and j<len(r):
  if l[i][0]<=r[j][0]:
   out.append(l[i])
   i+=1
  else:
   out.append(r[j])
   j+=1
 return out+l[i:]+r[j:]
a=[("10:02","A"),("10:01","B"),("10:02","C")]
print(insertion(a))
print(merge(a))

from datetime import datetime
a=[(1,100,"Shop","10:00:00"),(1,100,"Shop","10:00:45"),(1,100,"Shop","10:02:00")]
last={}
for acc,amt,shop,t in sorted(a,key=lambda x:x[3]):
 k=(acc,amt,shop)
 h,m,s=map(int,t.split(":"))
 now=h*3600+m*60+s
 if k in last and now-last[k]<=60:
  print("Duplicate",k,t)
 last[k]=now

class Queue:
 def __init__(self):
  self.a=[]
 def put(self,x):
  self.a.append(x)
 def get(self):
  return self.a.pop(0)
class Stack:
 def __init__(self):
  self.a=[]
 def push(self,x):
  self.a.append(x)
 def pop(self):
  return self.a.pop()
q=Queue()
q.put("T1")
q.put("T2")
s=Stack()
s.push("A1")
s.push("A2")
print("Review",q.get())
print("Reverse",s.pop())'''

import csv
from pathlib import Path
p=Path("transactions.csv")
if not p.exists():
 with p.open("w",newline="") as f:
  w=csv.writer(f)
  w.writerow(["amount"])
  for x in [120,40,900,75,310]:
   w.writerow([x])
with p.open(newline="") as f:
 a=[int(r["amount"]) for r in csv.DictReader(f)]
def divide(a,l,h):
 if l==h:
  return a[l],a[l]
 m=(l+h)//2
 x,y=divide(a,l,m)
 u,v=divide(a,m+1,h)
 return min(x,u),max(y,v)
def scan(a):
 low=a[0]
 high=a[0]
 for x in a:
  if x<low:
   low=x
  if x>high:
   high=x
 return low,high
if a:
 print("Divide",divide(a,0,len(a)-1))
 print("Scan",scan(a))
else:
 print("No transactions")
