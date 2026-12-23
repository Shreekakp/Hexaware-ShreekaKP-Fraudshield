# Functions, Aggregation, Grouping and Joins

# Set 1 – Retail Sales Reporting

## Q2. String, Date and Mathematical Functions

| Function | Purpose |
| --- | --- |
| UPPER | Converts text to uppercase. |
| CONCAT | Combines multiple text values. |
| DATEDIFF | Calculates the difference between two dates. |
| FORMAT | Formats dates or numbers for display. |
| ROUND | Rounds a number to a specified number of decimal places. |

These functions help present customer information in a readable format.

## Q3. NULL Behaviour in COUNT and AVG

NULL represents a missing or unknown value.

| Function | Behaviour |
| --- | --- |
| COUNT(*) | Counts all rows, including rows containing NULL values. |
| COUNT(column) | Counts only non-NULL values in the specified column. |
| AVG | Calculates the average of non-NULL values. |

### Example

Suppose a retail order has no payment amount recorded.

COUNT(*) includes the order row.

COUNT on the payment amount excludes the missing payment amount.

AVG ignores NULL payment amounts when calculating the average.

### Important Note

NULL is different from zero.

A zero value is included in an average, while a NULL value is ignored.

## Additional Theory Notes

### Aggregate Functions

Aggregate functions perform calculations on multiple records.

| Function | Purpose |
| --- | --- |
| SUM | Calculates the total value. |
| AVG | Calculates the average value. |
| COUNT | Counts records or non-NULL values. |
| MAX | Finds the highest value. |
| MIN | Finds the lowest value. |

### GROUP BY

GROUP BY groups records that share the same values.

For example, sales can be grouped by month or product category.

### HAVING

HAVING filters groups after aggregation.

It can identify customers who have placed more than three orders.

### LEFT JOIN

A LEFT JOIN includes all records from the left table and matching records from the right table.

It can help identify orders without payments and customers without orders.

### MongoDB Aggregation

MongoDB aggregation processes documents through stages to generate summaries.

| Stage | Purpose |
| --- | --- |
| $match | Filters matching documents. |
| $group | Groups documents and calculates summaries. |
| $sort | Arranges documents in a specified order. |

These stages support monthly sales, top-product and average-basket reports.

---

# Set 2 – Insurance Policy Reporting

## Q2. Date, Conditional and String Functions

| Function | Purpose |
| --- | --- |
| DATEADD | Adds a specified time interval to a date. |
| DATEDIFF | Calculates the difference between dates in the specified time unit. |
| CASE | Returns a value based on specified conditions. |
| String Functions | Modify or combine text values. |

These functions help calculate policy age, categorise policies and mask policy numbers.

### Policy Age Bands

Age bands group policies according to how long they have been active.

| Age Band | Meaning |
| --- | --- |
| Under 1 Year | Policy is less than one year old. |
| 1 Year or More | Policy is at least one year old. |

### Masked Policy Numbers

Masking hides part of a policy number to protect sensitive information.

It allows reports to identify policies while limiting exposure of their full numbers.

## Q3. Difference Between WHERE and HAVING

| Feature | WHERE | HAVING |
| --- | --- | --- |
| Purpose | Filters individual rows. | Filters groups. |
| Processing Stage | Before grouping. | After grouping. |
| Aggregate Conditions | Cannot directly filter aggregate results at the same query level. | Can filter aggregate results. |
| Example Use | Select active policies. | Select customers with more than one active policy. |

### WHERE

WHERE filters records based on a condition before grouping takes place.

For example, it can select only active insurance policies.

### HAVING

HAVING filters grouped records based on a condition.

For example, it can identify customers who have more than one active policy.

### Using Both Together

WHERE first selects active policies.

GROUP BY groups the policies by customer.

HAVING keeps customers whose active policy count is greater than one.

## Additional Theory Notes

### Premium

A premium is the amount paid by a customer for insurance coverage.

### Claim Ratio

A claim ratio compares claim amounts with premium amounts.

It helps an insurer understand claim costs relative to collected premiums.

### MongoDB Aggregation for Claims

MongoDB can group claim documents to produce management summaries.

| Report | Purpose |
| --- | --- |
| Claims per Status | Counts claims in each status. |
| Average Settlement Time | Measures the average time taken to settle eligible claims. |
| Top Damage Categories | Identifies the three most frequent damage categories. |

### Conclusion

Filtering, grouping and date functions help insurers monitor policy activity, premiums and claims.

---

# Set 3 – Telecom Usage and Billing Reporting

## Q2. String and Date Functions

String functions help format invoice numbers.

Date functions help determine whether an invoice is due, overdue or still within its payment period.

| Function | Purpose |
| --- | --- |
| UPPER | Converts invoice text to uppercase. |
| CONCAT | Combines invoice number components. |
| FORMAT | Displays dates in a readable format. |
| DATEDIFF | Calculates the difference between the due date and another date. |
| CASE | Assigns a due-date status based on conditions. |

### Invoice Due-Date Status

| Status | Meaning |
| --- | --- |
| Upcoming | The payment due date is in the future. |
| Due Today | The payment is due today. |
| Overdue | The due date has passed and payment is outstanding. |
| Paid | The invoice has been fully paid. |

## Q3. Effect of NULL on SUM and AVG

NULL represents a missing or unknown value.

| Function | Behaviour |
| --- | --- |
| SUM | Ignores NULL values when adding values. |
| AVG | Ignores NULL values when calculating the average. |
| COUNT(*) | Counts all rows. |
| COUNT(column) | Counts only non-NULL values. |

### Example

A subscriber may have no matching usage record.

A LEFT JOIN can retain the subscriber while the usage fields contain NULL.

SUM and AVG ignore NULL values.

If there are no non-NULL values to aggregate, SUM and AVG return NULL.

### Handling NULL Values

A missing usage value can be replaced with zero when the business rule treats missing usage as zero consumption.

Replacing NULL with zero before calculating AVG can change the average because zero values are included in the calculation.

## Additional Theory Notes

### Average Revenue per User

Average Revenue per User (ARPU) measures the average revenue generated per subscriber.

ARPU helps telecom companies compare revenue across regions or customer groups.

### JOIN

A JOIN combines related records from different tables.

For example, subscribers can be joined with plans to identify their subscribed services.

### LEFT JOIN

A LEFT JOIN can identify subscribers who have no matching usage records.

### MongoDB Aggregation for Usage Events

MongoDB can summarise usage-event documents using aggregation stages.

| Report | Purpose |
| --- | --- |
| Hourly Usage | Groups usage events by hour. |
| Average Session Length | Calculates the average duration of sessions. |
| Busiest Cell Tower | Identifies the tower handling the most usage events. |

### Conclusion

Aggregate functions and joins help telecom companies understand usage, billing, revenue and subscriber activity.

---

# Overall Theory Summary

| Concept | Purpose |
| --- | --- |
| String Functions | Format and combine text. |
| Date Functions | Perform date calculations. |
| Mathematical Functions | Perform numeric calculations. |
| Aggregate Functions | Summarise multiple records. |
| GROUP BY | Groups related records. |
| WHERE | Filters individual records. |
| HAVING | Filters grouped results. |
| JOIN | Combines related tables. |
| NULL | Represents missing or unknown data. |
| MongoDB Aggregation | Processes documents to produce summaries. |
