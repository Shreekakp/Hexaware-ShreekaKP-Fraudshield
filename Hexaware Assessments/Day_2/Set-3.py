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
def height(n):
 if n is None:return 0
 return 1+max(height(n.l),height(n.r))
seq=['H04','H02','H06','H01','H03','H05','H07']
root=None
for x in seq:
 root=insert(root,x)
print('Height:',height(root))
print('Search H05:',search(root,'H05'))
root=None
for x in sorted(seq):
 root=insert(root,x)
print('Sorted height:',height(root))

def scans(records):
 seen=set()
 duplicates=[]
 for tracking,hub in records:
  key=(tracking,hub)
  if key in seen:
   duplicates.append(key)
  else:
   seen.add(key)
 return duplicates
records=[('P1','H1'),('P1','H2'),('P1','H1'),('P2','H1')]
print('Duplicates:',scans(records))
print('Empty:',scans([]))

from collections import deque
g={'H0':['H1','H2'],'H1':['H0','H3'],'H2':['H0','H4'],'H3':['H1','H5'],'H4':['H2','H5'],'H5':['H3','H4','H6'],'H6':['H5','H7'],'H7':['H6','H8'],'H8':['H7','H9'],'H9':['H8']}
def bfs(start,end):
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
def dfs(u,seen):
 if u in seen:return
 seen.add(u)
 for v in g[u]:
  dfs(v,seen)
seen=set()
dfs('H0',seen)
print('Route:',bfs('H0','H9'))
print('Reachable:',sorted(seen))

def peak(a,k=4):
 if len(a)<k:return None
 total=sum(a[:k])
 best=total
 start=0
 for i in range(k,len(a)):
  total+=a[i]-a[i-k]
  if total>best:
   best=total
   start=i-k+1
 return start,start+k,best/k
a=[20,30,40,50,80,100,90,70,40,30]
start,end,average=peak(a)
print('Start hour:',start)
print('End hour:',end)
print('Average:',average)'''

import re
def palindrome(route):
 if isinstance(route,str):
  route=re.findall(r'[A-Za-z0-9]+',route)
 a=[x.casefold() for x in route]
 l=0
 r=len(a)-1
 while l<r:
  if a[l]!=a[r]:return False
  l+=1
  r-=1
 return True
print(palindrome('A1 - B2 - a1'))
print(palindrome('A1 / B2 / C3'))
print(palindrome(['H1','H2','h1']))
print(palindrome(''))