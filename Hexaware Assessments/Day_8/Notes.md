# Day 08 – CTEs, Window Functions and Transactions

# Set 1 – Bank Funds Transfer

## Q1. Funds Transfer Transaction

A transaction groups related database operations into one unit.

A bank transfer must debit one account and credit the other successfully.

| Transaction Element | Purpose |
| --- | --- |
| BEGIN TRAN | Starts a transaction. |
| COMMIT | Saves successful changes. |
| ROLLBACK | Reverses uncommitted changes. |
| TRY...CATCH | Handles errors. |
| THROW | Raises or rethrows an error. |

### Validation

- Check that both accounts exist.
- Check that the accounts are active.
- Check that the transfer amount is positive.
- Check that the sender has sufficient balance.
- Prevent conflicting concurrent updates.

### ACID Properties

| Property | Meaning |
| --- | --- |
| Atomicity | Both debit and credit succeed, or both are reversed. |
| Consistency | The transfer preserves database rules. |
| Isolation | Concurrent transactions follow the selected isolation rules. |
| Durability | Committed changes remain saved. |

## Q2. Rollback

A rollback reverses changes made within an uncommitted transaction.

If a failure occurs after the debit, rolling back the transfer restores the original balance.

This protects the bank from incomplete transfers.

## Q3. Savepoint

A savepoint marks a position inside a transaction.

It allows a transaction to roll back to that position when the transaction remains eligible for partial rollback.

### Fee Posting

A savepoint can be placed before an optional fee-posting step.

If fee posting fails and partial rollback is possible, the fee step can be reversed while retaining the transfer.

The business must allow the transfer to proceed without that fee.

## Q4. CTE and Window Functions

A Common Table Expression (CTE) is a named temporary result used within a single SQL statement.

| Function | Purpose |
| --- | --- |
| ROW_NUMBER | Assigns a sequence number to rows. |
| LAG | Retrieves a value from a previous row. |
| PARTITION BY | Separates rows into groups for window calculations. |
| ORDER BY | Defines the sequence for the calculation. |

### Monthly Statement

A CTE can organise transaction records for the report.

ROW_NUMBER numbers transactions within each account.

LAG retrieves the previous recorded balance according to transaction order.

Use a consistent ordering, such as transaction time and transaction ID.

## Q5. Isolation Levels

| Feature | READ COMMITTED | SNAPSHOT |
| --- | --- | --- |
| Dirty Reads | Prevented | Prevented |
| Read Consistency | Can vary between statements | Uses a transaction-level snapshot |
| Concurrent Updates | May affect later reads | May cause an update conflict |
| Requirement | Standard isolation option | Snapshot isolation must be enabled |

### Two-Session Example

Session A reads an account balance.

Session B updates the balance and commits.

Under READ COMMITTED, a later read in Session A may see the new committed balance.

Under SNAPSHOT, Session A continues to see its transaction's consistent snapshot, provided the snapshot has already been established.

### MongoDB Multi-document Transaction

A MongoDB transaction can group the debit and credit updates across account documents.

The operations use the same session and transaction.

### Transaction Cost

Multi-document transactions require additional coordination and can increase latency and resource usage.

---

# Set 2 – Airline Seat Booking

## Q1. Booking Transaction

A booking transaction ensures that a seat reservation and its booking record are saved together.

### Main Steps

1. Check whether the seat is available.
2. Reserve the seat safely.
3. Insert the booking record.
4. Commit the transaction.
5. Roll back if an error occurs.

### Data Integrity

A unique constraint on the relevant flight and seat booking combination can help prevent duplicate active bookings.

The application should also use a concurrency-safe reservation method.

## Q2. Concurrent Seat Booking

Two customers may attempt to reserve the same seat at the same time.

| Isolation Level | Behaviour |
| --- | --- |
| READ COMMITTED | Both sessions may initially read the seat as available. Additional protection is needed. |
| SERIALIZABLE | Protects qualifying reads against conflicting changes through stronger locking. Blocking or deadlocks may occur. |

### Preventing Double Booking

Use an atomic conditional seat update and verify that exactly one seat was reserved.

A suitable unique constraint provides additional protection.

The application should handle failed reservations and retry eligible deadlocks when appropriate.

## Q3. RANK and DENSE_RANK

Both functions rank passengers by fare within each flight.

| Function | Behaviour |
| --- | --- |
| RANK | Gives equal fares the same rank and may leave gaps. |
| DENSE_RANK | Gives equal fares the same rank without gaps. |

### Tie Example

If two passengers have the same highest fare, both receive rank 1.

With RANK, the next passenger receives rank 3.

With DENSE_RANK, the next passenger receives rank 2.

## Q4. CTE and Running Revenue

A CTE can organise passenger booking data for the ranking report.

A running total adds fares in a defined order within each flight.

| Concept | Purpose |
| --- | --- |
| CTE | Organises the report's intermediate data. |
| PARTITION BY | Calculates each flight separately. |
| SUM with OVER | Calculates the running revenue total. |
| ORDER BY | Defines the order in which fares accumulate. |

## Q5. MongoDB Booking Transaction

A MongoDB session can group the seat update and booking insertion into one transaction.

### Benefits

- Prevents incomplete booking records.
- Keeps seat status and booking data consistent.
- Allows failed operations to be rolled back.

A conditional seat update is needed to ensure the seat is still available.

Multi-document transactions require a supported deployment, such as a replica set or sharded cluster.

---

# Set 3 – Retail Inventory Reservation

## Q1. Stock Reservation Transaction

A stock reservation transaction reduces available inventory and creates the order and order lines together.

### Main Steps

1. Check the requested quantity.
2. Reduce stock only when sufficient stock is available.
3. Create the order.
4. Create the order lines.
5. Commit if all steps succeed.
6. Roll back if any required step fails.

### Insufficient Stock

If stock is insufficient, the transaction should fail.

A rollback prevents partial orders and incorrect stock reductions.

### Payment Failure

If payment fails after the reservation has been committed, the system should release the reserved stock through a separate, controlled operation.

Prevent the same reservation from being released twice.

## Q2. Correlated Subquery

A correlated subquery compares each product's stock with the average stock of products in its category.

The category is taken from the current product.

Products below their category average can be identified for replenishment review.

## Q3. CTE and Product Ranking

A CTE can calculate product sales and organise the ranking report.

ROW_NUMBER assigns a unique sequence number within each category.

PARTITION BY separates products by category.

The top three products in each category can then be selected.

Use a consistent tie-breaker when products have equal sales.

## Q4. LEAD and LAG

| Function | Purpose |
| --- | --- |
| LAG | Retrieves a previous row's value. |
| LEAD | Retrieves a following row's value. |

### Month-on-Month Sales

LAG helps compare current monthly sales with the previous month's sales.

LEAD helps compare current sales with the following month's sales.

Group sales by product and month before applying the window functions.

Missing months need special handling if the report requires consecutive calendar months.

## Q5. MongoDB Transactions and Atomic Updates

### Single-document Atomic Update

MongoDB updates to a single document are atomic.

The increment operator can reduce stock within one product document.

The update should check that enough stock remains before decrementing it.

### Multi-document Transaction

A transaction is useful when stock changes, order creation and order-line changes must succeed together across multiple documents.

| Requirement | Suitable Approach |
| --- | --- |
| Update Stock in One Product Document | Single-document atomic update |
| Update Multiple Product Documents | Transaction when all changes must succeed together |
| Update Stock and Create Order | Multi-document transaction |
| Release a Failed Reservation | Controlled update that prevents duplicate release |

### Conclusion

Transactions protect consistency across related operations.

Single-document atomic updates are useful for isolated stock changes.
