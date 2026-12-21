'''class Node:
 def __init__(self,x):
  self.x=x
  self.l=None
  self.r=None
def insert(n,x):
 if n is None:return Node(x)
 if x<n.x:n.l=insert(n.l,x)
 elif x>n.x:n.r=insert(n.r,x)
 return n
def search(n,x):
 if n is None:return False
 if n.x==x:return True
 return search(n.l if x<n.x else n.r,x)
def inorder(n):
 if n is None:return []
 return inorder(n.l)+[n.x]+inorder(n.r)
def preorder(n):
 if n is None:return []
 return [n.x]+preorder(n.l)+preorder(n.r)
def postorder(n):
 if n is None:return []
 return postorder(n.l)+postorder(n.r)+[n.x]
categories=['Headphones','Dresses','Laptops','Books','Fans','Jeans','Phones','Accessories','Clocks','Earbuds','Games','Kettles','Printers','Monitors','Shoes']
root=None
for x in categories:
 root=insert(root,x)
print('Inorder:',inorder(root))
print('Preorder:',preorder(root))
print('Postorder:',postorder(root))
print('Search Phones:',search(root,'Phones'))

from time import perf_counter
class HashTable:
 def __init__(self,n):
  self.b=[[] for _ in range(n)]
 def index(self,k):
  return int(k[3:])%len(self.b)
 def put(self,k,v):
  bucket=self.b[self.index(k)]
  for i,(key,value) in enumerate(bucket):
   if key==k:
    bucket[i]=(k,v)
    return
  bucket.append((k,v))
 def get(self,k):
  for key,value in self.b[self.index(k)]:
   if key==k:return value
  return None
h=HashTable(10)
h.put('SKU0',100)
h.put('SKU10',200)
print('Collision:',h.b[0])
h=HashTable(100003)
d={}
keys=['SKU'+str(i) for i in range(100000)]
for i,k in enumerate(keys):
 h.put(k,i)
 d[k]=i
start=perf_counter()
for k in keys:h.get(k)
print('Chaining ms:',round((perf_counter()-start)*1000,2))
start=perf_counter()
for k in keys:d.get(k)
print('Dict ms:',round((perf_counter()-start)*1000,2))

from collections import deque
def deploy(g):
 degree={v:0 for v in g}
 for u in g:
  for v in g[u]:
   degree[v]+=1
 q=deque(v for v in g if degree[v]==0)
 result=[]
 while q:
  u=q.popleft()
  result.append(u)
  for v in g[u]:
   degree[v]-=1
   if degree[v]==0:q.append(v)
 if len(result)!=len(g):return None
 return result
g={'inventory':['pricing'],'pricing':['cart'],'cart':[]}
print('Deployment:',deploy(g))
g['cart']=['inventory']
print('Circular dependency:',deploy(g) is None)

def busiest(a,k=180):
 if len(a)<k:return None
 total=sum(a[:k])
 best=total
 start=0
 for i in range(k,len(a)):
  total+=a[i]-a[i-k]
  if total>best:
   best=total
   start=i-k+1
 return start,start+k,best
a=[50]*1440
a[720:900]=[120]*180
start,end,total=busiest(a)
print('Start:',f'{start//60:02d}:{start%60:02d}')
print('End:',f'{end//60:02d}:{end%60:02d}')
print('Requests:',total)'''

def pairs(a,target):
 l=0
 r=len(a)-1
 result=[]
 while l<r:
  total=a[l]+a[r]
  if total==target:
   result.append((a[l],a[r]))
   x=a[l]
   y=a[r]
   while l<r and a[l]==x:l+=1
   while l<r and a[r]==y:r-=1
  elif total<target:l+=1
  else:r-=1
 return result
a=[10,20,30,40,50,60,70,80]
print(pairs(a,90))