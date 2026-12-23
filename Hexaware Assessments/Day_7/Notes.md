# Day 07 – Joins, Subqueries and Lookups

# Set 1 – Logistics Shipment Analysis

## Q1. Types of Joins

| Join Type | Purpose | Logistics Example |
| --- | --- | --- |
| INNER JOIN | Returns matching records from both tables. | Shipments with matching carriers. |
| LEFT JOIN | Returns all left-table records and matching right-table records. | Hubs with no outbound shipments. |
| FULL JOIN | Returns matching and unmatched records from both tables. | Compare hubs and shipment records, including unmatched records. |
| SELF JOIN | Joins a table with itself. | Employees and their supervisors. |

### Join Selection Notes

- Use INNER JOIN when matching records are required.
- Use LEFT JOIN when records without a match must be included.
- Use FULL JOIN when unmatched records from both sides are needed.
- Use SELF JOIN when records in the same table are related.

## Q2. Subqueries

A subquery is a query written inside another query.

| Type | Purpose |
| --- | --- |
| IN | Checks whether a value matches any value in a list or subquery. |
| EXISTS | Checks whether a matching record exists. |
| ANY | Checks whether a comparison is true for at least one returned value. |
| ALL | Checks whether a comparison is true for every returned value. |

### Customers Who Shipped to Every Hub

Compare the distinct hubs used by each customer with the complete set of hubs.

Nested EXISTS checks can also identify customers who have no missing hub.

### Carriers With Above-Average Delay

Compare each carrier's average delay with the overall shipment delay average.

## Q3. Subquery Versus Join

| Feature | Subquery | Join |
| --- | --- | --- |
| Purpose | Performs a nested check or calculation. | Combines related tables. |
| Readability | Useful for existence and comparison checks. | Often clearer when columns from multiple tables are needed. |
| Performance | Depends on the query and execution plan. | Depends on the query and execution plan. |

### Readability Note

A join is often easier to read when showing shipment and carrier details.

EXISTS is often clearer when checking whether a shipment has a delivery event.

## Q4. Second-Highest Shipping Cost per Hub

A nested query can identify the highest cost for each hub and then find the greatest distinct cost below it.

A hub with fewer than two distinct shipping costs has no second-highest cost.

## Q5. MongoDB Lookup and Embedding

MongoDB lookup combines documents from related collections.

| Report | Relationship |
| --- | --- |
| Shipments with Delivery Events | Connect shipments with their delivery events. |
| Customers with Shipments | Connect customers with their shipments. |
| Carriers with Delay Statistics | Connect carriers with shipment delay summaries. |

### When Embedding Is Better

Embedding is useful when related information is usually read together and the number of related items remains manageable.

For example, a shipment may contain a small, bounded list of delivery milestones.

### When Lookup Is Better

Lookup is useful when related documents are managed separately, shared by multiple records or grow independently.

---

# Set 2 – Bank Loan Portfolio

## Q1. Join Selection

| Requirement | Suitable Join | Reason |
| --- | --- | --- |
| Loans and Customer Details | INNER JOIN | Returns matching loan and customer records. |
| Loans Overdue by More Than Three Instalments | INNER JOIN | Connects qualifying loans with related information. |
| Customers With Loans in Multiple Branches | INNER JOIN | Combines loan and branch information for grouping. |
| Guarantors Who Are Also Borrowers | SELF JOIN | Compares related people in the same customer data. |
| Branches With No Loans | LEFT JOIN | Includes branches without matching loans. |

## Q2. Correlated and Uncorrelated Subqueries

### Correlated Subquery

A correlated subquery refers to a value from the outer query.

It can compare a customer's loan exposure with the average exposure in that customer's branch.

### Uncorrelated Subquery

An uncorrelated subquery can run independently of the outer query.

It can calculate an overall benchmark used by the main query.

| Feature | Correlated | Uncorrelated |
| --- | --- | --- |
| Dependency | Uses values from the outer query. | Can run independently. |
| Example | Compare with the current customer's branch average. | Calculate a bank-wide average. |

## Q3. EXISTS and NOT EXISTS

EXISTS checks whether at least one matching record is present.

NOT EXISTS checks whether no matching record is present.

### Customers With No Recent Repayment

Identify customers who have at least one loan and have no matching repayment within the last 60 days.

The date filter must apply to the repayment check.

## Q4. Nested Subquery

A nested subquery can calculate the highest loan amount in each branch.

The branch maximum is then compared with the average of all branch maximums.

Branches with no loans have no maximum loan amount and need separate handling.

## Q5. MongoDB Lookup

| Report | Purpose |
| --- | --- |
| Loans and Customers | Retrieve customer details for each loan. |
| Loans and Repayments | Retrieve repayments associated with each loan. |
| Latest Repayment | Retrieve the most recent repayment for each loan. |

### Join Selection Note

SQL Server joins are useful for structured banking records with defined relationships.

MongoDB lookup combines related documents for reporting.

The latest repayment should be selected using repayment date ordering.

---

# Set 3 – Retail Returns and Refunds

## Q1. Join Selection

| Requirement | Suitable Join | Reason |
| --- | --- | --- |
| Products With Return Rate Above 10% | INNER JOIN | Connects products with return and sales information. |
| Customers With Returns but No Refund | LEFT JOIN | Identifies returns without matching refunds. |
| Stores With Highest Refund Value | INNER JOIN | Combines store and refund information for aggregation. |
| Employees and Managers | SELF JOIN | Connects employees to managers in the same table. |

### Return Rate

Return rate compares returned units with sold units.

A product with no sales needs special handling to avoid division by zero.

## Q2. IN, NOT IN and NULL

| Operator | Purpose |
| --- | --- |
| IN | Checks whether a value matches a returned value. |
| NOT IN | Checks whether a value is absent from a list. |
| NOT EXISTS | Checks whether no matching record exists. |

### NULL Pitfall in NOT IN

If the subquery contains NULL, NOT IN can produce an unknown comparison for values without a match.

This may cause expected records to be excluded.

### Safer Approach

Use NOT EXISTS with a matching condition when checking for missing related records.

## Q3. ANY and ALL

ANY compares a value with at least one value in a set.

ALL compares a value with every value in a set.

### Store Refund Comparison

A store's refund total can be compared with other stores in the same region.

ANY can identify a total greater than at least one other store's total.

ALL can identify a total greater than every other store's total.

Exclude the current store from the comparison and define how to handle regions without other stores.

## Q4. Nested Subqueries

Nested subqueries help perform multi-step comparisons.

For example, calculate refund totals per store and compare them with a regional average.

A second example is comparing a product's return rate with its category's average return rate.

## Q5. MongoDB Lookup Versus SQL Server Joins

| Feature | SQL Server Join | MongoDB Lookup |
| --- | --- | --- |
| Data Model | Tables and rows | Collections and documents |
| Relationship | Matching columns | Matching document fields or a lookup pipeline |
| Result | Combined rows | Related documents in an array |
| Typical Use | Structured reporting | Combining related document collections |

### Returns Feedback

Returns feedback can be connected with return records, products and customers using shared identifiers.

### Join and Subquery Choice

Use joins when the report needs related fields.

Use EXISTS or NOT EXISTS when the report only needs to check whether related records exist.

Use nested subqueries for comparisons that require intermediate calculations.
