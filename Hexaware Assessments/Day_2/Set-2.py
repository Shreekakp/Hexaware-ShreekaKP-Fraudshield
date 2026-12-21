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
root=None
for x in [40,20,60,10,30,50,70]:
 root=insert(root,x)
print('Inorder:',inorder(root))
print('Preorder:',preorder(root))
print('Postorder:',postorder(root))
print('Search 30:',search(root,30))

def duplicates(claims):
 seen=set()
 result=[]
 for policy,date in claims:
  p=''.join(policy.split()).casefold()
  d=''.join(date.split()).casefold()
  key=(p,d)
  if key in seen:
   result.append((policy,date))
  else:
   seen.add(key)
 return result
claims=[('AB 12','2026-01-01'),('ab12','2026-01-01'),('XY','2026-02-01')]
print('Duplicates:',duplicates(claims))
print('Empty:',duplicates([]))

from collections import deque
def shortest(g,start,end):
 if start not in g or end not in g:return None
 q=deque([start])
 parent={start:None}
 while q:
  u=q.popleft()
  if u==end:
   path=[]
   while u is not None:
    path.append(u)
    u=parent[u]
   return path[::-1]
  for v in g[u]:
   if v not in parent:
    parent[v]=u
    q.append(v)
 return None
def cycle(g):
 active=set()
 done=set()
 def dfs(u):
  if u in active:return True
  if u in done:return False
  active.add(u)
  for v in g[u]:
   if dfs(v):return True
  active.remove(u)
  done.add(u)
  return False
 return any(dfs(u) for u in g)
g={'registration':['assessment'],'assessment':['surveyor','settlement'],'surveyor':['settlement'],'settlement':[]}
print('Shortest:',shortest(g,'registration','settlement'))
print('Cycle:',cycle(g))
g['settlement']=['registration']
print('Cycle after return:',cycle(g))

def longest(a):
 left=0
 best=0
 start=None
 for right,x in enumerate(a):
  if x<=100:
   left=right+1
  elif right-left+1>best:
   best=right-left+1
   start=left
 return start,best
print('Result:',longest([90,110,120,130,80,150,160]))
print('Empty:',longest([]))
print('Duplicates:',longest([101,101,100,101]))'''

def merge(a,b):
 i=0
 j=0
 result=[]
 while i<len(a) and j<len(b):
  if a[i]<=b[j]:
   result.append(a[i])
   i+=1
  else:
   result.append(b[j])
   j+=1
 return result+a[i:]+b[j:]
print(merge([1,3,3,7],[2,3,8]))
print('Empty:',merge([],[]))
print('One empty:',merge([],[2,4,6]))