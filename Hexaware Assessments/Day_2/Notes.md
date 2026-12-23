# Set 1 – E-Commerce Catalogue and Traffic Analysis

## Decision Table

| Problem | Data Structure / Pattern | Reason |
| --- | --- | --- |
| Product category search | Binary Search Tree (BST) | Organises categories and supports searching. |
| SKU lookup | Hash Table | Provides fast product lookup. |
| Deployment dependencies | Graph, BFS, DFS | Helps identify dependencies and cycles. |
| Busiest 3-hour window | Sliding Window | Efficiently calculates traffic across consecutive hours. |
| Gift-card pairs | Two Pointers | Finds pairs efficiently in a sorted list. |

## Q1 – Binary Search Tree

A BST stores smaller values on the left and larger values on the right.

- Inorder — Left, Root, Right. Produces sorted values.
- Preorder — Root, Left, Right.
- Postorder — Left, Right, Root.

Search and insertion take O(log n) on average for a reasonably balanced tree and O(n) in the worst case.

## Q2 – Hash Table

A hash table maps SKUs to product information.

A collision occurs when two keys map to the same bucket. Chaining stores both entries in that bucket.

- Average lookup — O(1)
- Worst lookup — O(n)

## Q3 – Graph

A graph represents microservices and their dependencies.

- BFS — Visits neighbouring nodes level by level.
- DFS — Explores one path before backtracking.
- Cycle detection — Identifies circular dependencies.

A valid deployment order requires a topological ordering of an acyclic dependency graph.

## Q4 – Sliding Window

Sliding window finds the busiest consecutive 3-hour period by maintaining a running total.

- Time complexity — O(n)
- Extra space — O(1)

## Q5 – Two Pointers

Two pointers start at opposite ends of a sorted list and move according to the sum.

- Time complexity — O(n)
- Extra space — O(1), excluding stored results

---

# Set 2 – Insurance Claims Processing

## Q1 – BST Traversals

- Inorder — Returns claim IDs in sorted order.
- Preorder — Visits the root before its children.
- Postorder — Visits children before the root.

Inorder traversal is useful for displaying claim IDs in ascending order.

## Q2 – Hashing

A dictionary stores a normalised policy number and incident date.

Removing extra spaces and converting text to lowercase helps detect matching claims.

Hash collisions can be handled through chaining or other collision-resolution methods.

## Q3 – BFS and DFS

BFS finds the shortest path in an unweighted approval graph.

DFS can detect circular approval dependencies.

## Q4 – Sliding Window

Sliding window tracks consecutive days when claims exceed 100.

The current streak increases when claims exceed 100 and resets when they do not.

## Q5 – Two Pointers

Two pointers merge two sorted claim lists.

The smaller current value is added first, and its pointer advances.

Time complexity is O(n + m).

## Complexity Table

| Solution | Average Time | Worst Time | Extra Space |
| --- | --- | --- | --- |
| BST insert/search | O(log n) | O(n) | O(1) iterative |
| BST traversal | O(n) | O(n) | O(h) recursive |
| Hash lookup | O(1) | O(n) | O(n) table |
| BFS | O(V + E) | O(V + E) | O(V) |
| DFS | O(V + E) | O(V + E) | O(V) |
| Sliding window | O(n) | O(n) | O(1) |
| Two-pointer merge | O(n + m) | O(n + m) | O(n + m) for result |

h is tree height, V is the number of vertices and E is the number of edges.

## Test Cases to Document

| Test Case | Expected Behaviour |
| --- | --- |
| Empty BST | Search finds no claim |
| Duplicate claim | Flag matching policy and incident date |
| Empty claim lists | Merge returns an empty list |
| Repeated graph node | Avoid revisiting it |
| Circular dependency | DFS detects the cycle |
| Claims equal to 100 | Break the streak because the condition is above 100 |

---

# Set 3 – Logistics Network and Delivery Windows

## Q1 – Binary Search Tree

A BST stores hub codes in sorted order through its tree structure.

A balanced tree supports O(log n) search and insertion.

Sorted insertion can create a skewed tree with O(n) search and insertion.

Tree height depends on the insertion order. Use the height calculated by your program.

## Q2 – Hash Map

A hash map stores parcel tracking numbers and scan information.

If a tracking number is scanned again at the same hub, the system flags a duplicate.

- Average lookup — O(1)
- Worst lookup — O(n)

## Q3 – Graph

A graph represents hubs and direct routes.

- BFS — Finds the route with the fewest hops.
- DFS — Finds all hubs reachable from the central depot.

## Example Adjacency List

Use your program’s actual routes if they differ.

| Hub | Connected Hubs |
| --- | --- |
| H1 | H2, H3 |
| H2 | H1, H4, H5 |
| H3 | H1, H6 |
| H4 | H2, H7 |
| H5 | H2, H8 |
| H6 | H3, H9 |
| H7 | H4, H10 |
| H8 | H5 |
| H9 | H6, H10 |
| H10 | H7, H9 |

## Q4 – Sliding Window

Sliding window finds the 4-hour period with the highest average parcel count.

It updates the total by removing the oldest hour and adding the next hour.

- Time complexity — O(n)
- Extra space — O(1)

## Q5 – Two Pointers

Two pointers check whether a route description is a palindrome.

The description is normalised by ignoring case and separators.

The pointers compare matching characters from both ends.

- Time complexity — O(n)
- Extra space — O(1) for pointer comparison, with O(n) space if a cleaned string is created
