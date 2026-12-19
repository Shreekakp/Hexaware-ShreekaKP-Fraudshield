'''import random
import time
patients=[{"patientId":i,"name":"Patient"+str(i)} for i in range(20000)]
keys=random.Random(1).sample(range(20000),1000)
def linear(k):
 for p in patients:
  if p["patientId"]==k:
   return p
 return None
def binary(k):
 l=0
 h=len(patients)-1
 while l<=h:
  m=(l+h)//2
  v=patients[m]["patientId"]
  if v==k:
   return patients[m]
  if v<k:
   l=m+1
  else:
   h=m-1
 return None
for f in [linear,binary]:
 t=time.perf_counter()
 for k in keys:
  f(k)
 print(f.__name__,round(time.perf_counter()-t,4),"s")

import time,random
def selection(a):
 a=a[:]
 s=0
 for i in range(len(a)):
  m=i
  for j in range(i+1,len(a)):
   if a[j]<a[m]:
    m=j
  if m!=i:
   a[i],a[m]=a[m],a[i]
   s+=1
 return a,s
def quick(a):
 a=a[:]
 s=0
 def sort(l,h):
  nonlocal s
  if l>=h:
   return
  p=a[h]
  i=l
  for j in range(l,h):
   if a[j]<p:
    if i!=j:
     a[i],a[j]=a[j],a[i]
     s+=1
    i+=1
  if i!=h:
   a[i],a[h]=a[h],a[i]
   s+=1
  sort(l,i-1)
  sort(i+1,h)
 sort(0,len(a)-1)
 return a,s
r=random.Random(1)
a=[(r.randrange(1,6),i) for i in range(1000)]
for f in [selection,quick]:
 t=time.perf_counter()
 b,s=f(a)
 print(f.__name__,s,time.perf_counter()-t)

slots=[(101,"09:00"),(102,"09:00"),(101,"09:00")]
booked=set()
for k in slots:
 if k in booked:
  print("Double booking",k)
 else:
  booked.add(k)

class Queue:
 def __init__(self):
  self.a=[]
  self.front=0
 def put(self,x):
  self.a.append(x)
 def get(self):
  if self.front==len(self.a):
   raise IndexError("Empty")
  x=self.a[self.front]
  self.front+=1
  return x
class Stack:
 def __init__(self):
  self.a=[]
 def push(self,x):
  self.a.append(x)
 def pop(self):
  return self.a.pop()
q=Queue()
q.put(1)
q.put(2)
s=Stack()
s.push(101)
s.push(102)
print("Token",q.get())
print("Recent",s.pop())'''

from bisect import bisect_right
slots=[(0,60),(0,20),(20,40),(40,60),(60,90),(70,100)]
a=sorted(slots,key=lambda x:x[1])
ends=[e for s,e in a]
d=[0]*(len(a)+1)
for i,(s,e) in enumerate(a):
 p=bisect_right(ends,s,0,i)
 d[i+1]=max(d[i],1+d[p])
last=-1
count=0
for s,e in a:
 if s>=last:
  count+=1
  last=e
print("DP",d[-1])
print("Greedy",count)