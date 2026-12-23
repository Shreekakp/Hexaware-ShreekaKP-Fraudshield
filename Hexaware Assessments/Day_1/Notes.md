# Set 1 – Retail Order Desk

## 1. Linear Search vs Binary Search

Linear search checks orders one by one. Binary search divides the search range in half and requires sorted data.

Binary search is generally faster for 50,000 sorted orders because it performs fewer comparisons.

## 2. Sorting Trace – First Three Passes

Example using Bubble Sort in descending order.

| Pass | Order amounts |
| --- | --- |
| Initial | 10, 40, 20, 30 |
| Pass 1 | 40, 20, 30, 10 |
| Pass 2 | 40, 30, 20, 10 |
| Pass 3 | 40, 30, 20, 10 |

Bubble sort swaps adjacent elements. Merge sort divides the list and merges sorted parts.

## 3. Duplicate Order Detection

A hash set identifies duplicate orders using customer ID, amount and the same minute.

- Time complexity — O(n) expected
- Space complexity — O(n)
- Reason — Fast duplicate checking.

## 4. Stack and Queue

- Stack — Follows LIFO and helps undo the latest order edit.
- Queue — Follows FIFO and processes orders in arrival order.

Python lists support stack operations. collections.deque supports efficient queue operations.

## 5. Greedy vs Dynamic Programming

Greedy selects the largest suitable coin first. Dynamic programming finds the minimum number of coins.

Example

- Denominations — 1, 3, 4
- Refund amount — 6
- Greedy — 4 + 1 + 1 = 3 coins
- Dynamic programming — 3 + 3 = 2 coins

Greedy does not always produce the optimal solution.

## One-Page Complexity and Data-Structure Note

| Technique | Time complexity | Extra space | Reason |
| --- | --- | --- | --- |
| Linear search | O(n) | O(1) | Checks each order |
| Binary search | O(log n) | O(1) | Halves the search range |
| Bubble sort | O(n²) worst | O(1) | Swaps adjacent elements |
| Merge sort | O(n log n) | O(n) | Efficient for large datasets |
| Hash set | O(n) expected total | O(n) | Detects duplicates |
| Stack | O(1) amortized per operation | O(n) | Supports undo |
| Queue | O(1) per operation | O(n) | Maintains dispatch order |
| Dynamic programming | O(A × k) | O(A) | Finds minimum coins |

A is the refund amount and k is the number of denominations.

---

# Set 2 – Retail Banking Transaction Review

## 1. Binary Search vs Linear Search

Binary search is faster for sorted transaction IDs because it eliminates half of the search range at each step.

For 100,000 IDs, assuming successful searches with equally likely target positions

| Case | Binary search | Linear search |
| --- | --- | --- |
| Best | 1 | 1 |
| Average | About 15.69 | 50,000.5 |
| Worst | 17 | 100,000 |

## 2. Sorting Stability

Stable sorting preserves the original order of transactions with equal timestamps.

For example, if transactions A and B both occur at 10:00, A remains before B if A originally appeared first.

Insertion sort and merge sort can both be stable.

## 3. Duplicate Transaction Detection

A dictionary stores account, amount, merchant and the latest matching timestamp.

If matching transactions occur within 60 seconds, they can be flagged.

- Time — O(n) expected for time-ordered records
- Space — O(n)
- Reason — Fast lookup of previous transactions

## 4. Queue and Stack

- Queue — Reviews the oldest transaction first.
- Stack — Reverses the most recent adjustment first.

A linked queue and an array-based stack support efficient basic operations.

## 5. Divide and Conquer vs Brute Force

Divide and conquer splits transactions into smaller groups and combines their minimum and maximum values.

Brute force checks every transaction directly.

Both take O(n) time. Brute force requires less extra memory.

## Complexity Table

| Algorithm | Best | Average | Worst | Extra space |
| --- | --- | --- | --- | --- |
| Linear search | O(1) | O(n) | O(n) | O(1) |
| Binary search | O(1) | O(log n) | O(log n) | O(1) iterative |
| Insertion sort | O(n) | O(n²) | O(n²) | O(1) |
| Merge sort | O(n log n) | O(n log n) | O(n log n) | O(n) |
| Brute-force min/max | O(n) | O(n) | O(n) | O(1) |
| Divide-and-conquer min/max | O(n) | O(n) | O(n) | O(log n) |

## Data-Structure Justification

| Structure | Reason |
| --- | --- |
| Sorted list | Supports binary search |
| Dictionary | Detects duplicate transactions |
| Queue | Maintains review order |
| Stack | Supports reversal of the latest adjustment |

---

# Set 3 – Hospital Appointment Desk

## 1. Search Performance

Linear search checks patient IDs one by one.

Binary search halves the search range and requires sorted patient IDs.

Binary search generally performs better for 1,000 lookups over 20,000 sorted patient records.

## 2. Sorting Trace

Selection sort selects the highest-priority appointment. Quick sort partitions appointments around a pivot.

Selection sort trace

Higher numbers represent higher urgency.

| Pass | Urgency |
| --- | --- |
| Initial | 2, 1, 3 |
| Pass 1 | 3, 1, 2 |
| Pass 2 | 3, 2, 1 |

For equal urgency, the earlier arrival receives priority.

## 3. Double-Booking Detection

A hash set stores patient ID and appointment slot pairs.

If the same pair appears again, the system detects a double booking.

- Lookup — O(1) expected
- Total time — O(n) expected
- Space — O(n)

A list scan can take O(n) for each booking check.

## 4. Queue and Stack

- Queue — Manages walk-in patients in arrival order.
- Stack — Stores recently viewed patients, with the latest patient retrieved first.

## 5. Dynamic Programming vs Greedy

Dynamic programming finds the maximum number of non-overlapping appointments.

Choosing the earliest finishing compatible appointment also gives an optimal result when maximizing the appointment count.

Example

| Appointment | Time |
| --- | --- |
| A | 9:00–12:00 |
| B | 11:00–13:00 |
| C | 12:00–15:00 |

Choosing the shortest appointment first selects B only.

Choosing A and C allows two appointments.

DP formula

`DP[i] = max(DP[i-1], 1 + DP[p(i)])`

p(i) is the last compatible appointment.

- Time — O(n log n) with sorting and binary search
- Space — O(n)

## Short Complexity and Data-Structure Note

| Technique | Time complexity | Reason |
| --- | --- | --- |
| Linear search | O(n) | Checks patients individually |
| Binary search | O(log n) | Searches sorted patient IDs |
| Selection sort | O(n²) | Selects the next priority |
| Quick sort | O(n log n) average | Partitions appointments |
| Hash set | O(1) expected lookup | Detects double bookings |
| Queue | O(1) with suitable implementation | Manages walk-in tokens |
| Stack | O(1) amortized | Tracks recent patients |
| Dynamic programming | O(n log n) with binary search | Finds an optimal schedule |
