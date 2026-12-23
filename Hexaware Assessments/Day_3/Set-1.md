# Set 1 – Online Grocery Delivery Application

## Q1. Product Vision

Our vision is to develop an easy-to-use grocery delivery application that allows customers to search for groceries, place orders, make payments and track deliveries.

### Scrum Roles

| Role | Responsibility | Anti-pattern |
| --- | --- | --- |
| Product Owner | Prioritises the product backlog | Frequently changing priorities without discussing the impact |
| Scrum Master | Supports the team and removes obstacles | Assigning every task like a manager |
| Developers | Design, develop and test the application | Working without communicating with the team |

## Q2. Epics and User Stories

| Epic | ID | As a | I want | So that |
| --- | --- | --- | --- | --- |
| Browse and Search | S1 | Customer | Browse grocery categories | I can find products easily |
| Browse and Search | S2 | Customer | Search for products | I can quickly find groceries |
| Browse and Search | S3 | Customer | View product details | I can make a purchase decision |
| Browse and Search | S4 | Customer | Filter products by price | I can stay within my budget |
| Cart and Checkout | S5 | Customer | Add products to my cart | I can purchase them |
| Cart and Checkout | S6 | Customer | Change cart quantities | I can adjust my order |
| Cart and Checkout | S7 | Customer | Select a delivery address | My groceries reach the correct location |
| Cart and Checkout | S8 | Customer | Pay using UPI | I can complete my order |
| Delivery Tracking | S9 | Customer | View order confirmation | I know my order was received |
| Delivery Tracking | S10 | Customer | Track my order | I know its current status |
| Delivery Tracking | S11 | Customer | View estimated delivery time | I can plan my schedule |
| Delivery Tracking | S12 | Customer | Receive a delivery notification | I know my groceries have arrived |

## Q3. INVEST Review

| Letter | Meaning | Explanation |
| --- | --- | --- |
| I | Independent | Stories should be reasonably independent |
| N | Negotiable | Implementation details can be discussed |
| V | Valuable | Each story provides customer value |
| E | Estimable | The team can estimate the effort |
| S | Small | The story fits within a sprint |
| T | Testable | The result can be verified |

### Story Review

| Story | INVEST Review |
| --- | --- |
| S1 | Category browsing is clear and testable |
| S2 | Search behaviour is clear and testable |
| S3 | Product details are a small, measurable feature |
| S4 | Price filtering can be tested |
| S5 | Cart additions can be verified |
| S6 | Quantity changes can be tested |
| S7 | Address selection has clear acceptance criteria |
| S8 | Refined to one payment method |
| S9 | Order confirmation can be verified |
| S10 | Order status can be checked |
| S11 | Delivery estimate display can be tested |
| S12 | Refined to a delivery completion notification |

Stories should remain negotiable and estimable. Dependencies can be managed during planning.

### Two Revised Stories

#### S8 – Before

As a customer, I want to pay using cards, wallets, UPI and cash so that I can complete my order.

#### S8 – After

As a customer, I want to pay using UPI so that I can complete my order.

#### S12 – Before

As a customer, I want notifications for every delivery activity so that I can track everything.

#### S12 – After

As a customer, I want a notification when my order is delivered so that I know it has arrived.

These changes make the stories smaller and easier to test.

## Q4. Acceptance Criteria

### S1 – Browse Categories

**Given** grocery categories exist

**When** the customer opens the catalogue

**Then** the grocery categories should be displayed.

### S2 – Search Products

**Given** products are available

**When** the customer searches for rice

**Then** matching rice products should be displayed.

### S5 – Add to Cart

**Given** a product is in stock

**When** the customer adds it to the cart

**Then** the product should appear in the cart.

### S8 – UPI Payment

**Given** the customer is at checkout

**When** the UPI payment succeeds

**Then** the order should be confirmed.

### S8 – Negative Scenario

**Given** the customer is at checkout

**When** the UPI payment fails

**Then** an error should be displayed and the order should remain unconfirmed.

### S10 – Track Order

**Given** the customer has placed an order

**When** the customer opens order tracking

**Then** the current order status should be displayed.

## Q5. Prioritised and Estimated Backlog

| ID | User Story | MoSCoW Priority | Story Points |
| --- | --- | --- | ---: |
| S1 | Browse grocery categories | Must Have | 3 |
| S2 | Search products | Must Have | 5 |
| S3 | View product details | Must Have | 2 |
| S4 | Filter products by price | Should Have | 3 |
| S5 | Add products to cart | Must Have | 3 |
| S6 | Change cart quantity | Must Have | 2 |
| S7 | Select delivery address | Must Have | 3 |
| S8 | Pay using UPI | Must Have | 8 |
| S9 | View order confirmation | Must Have | 3 |
| S10 | Track order status | Should Have | 5 |
| S11 | View estimated delivery time | Should Have | 3 |
| S12 | Receive delivery notification | Could Have | 2 |
| **Total** | **12 stories** | | **42** |

### MoSCoW Prioritisation

| Priority | Meaning |
| --- | --- |
| Must Have | Essential features |
| Should Have | Important features |
| Could Have | Optional features if time permits |
| Won't Have | Features outside the current scope |

### Planning Poker

Planning Poker helps the team estimate the relative effort, complexity and uncertainty of user stories.

The team uses Fibonacci values such as 1, 2, 3, 5, 8 and 13.

**Reference Story**

View product details – 2 story points.

This story has clear requirements and relatively low complexity.

### Suggested Estimation Discussion

| Story | Suggested Points | Reason |
| --- | ---: | --- |
| View product details | 2 | Simple display |
| Search products | 5 | Requires search functionality |
| Pay using UPI | 8 | Requires payment integration and failure handling |

The team should discuss different estimates and record the agreed points. The estimates above are suggestions.

## Q6. Definition of Ready and Definition of Done

### Definition of Ready (DoR)

A story is ready when

- [ ] The user story is clearly written.
- [ ] Business value is understood.
- [ ] Acceptance criteria are defined.
- [ ] Dependencies are identified.
- [ ] Story points are agreed.
- [ ] The story fits within a sprint.

### Definition of Done (DoD)

A story is done when

- [ ] Development is complete.
- [ ] Code review is complete.
- [ ] Unit tests pass.
- [ ] Acceptance criteria are met.
- [ ] Critical defects are resolved.
- [ ] Documentation is updated where required.

### Jira Backlog Structure

| Epic | Stories |
| --- | --- |
| Browse and Search | S1–S4 |
| Cart and Checkout | S5–S8 |
| Delivery Tracking | S9–S12 |
