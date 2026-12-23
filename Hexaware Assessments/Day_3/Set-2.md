# Set 2 – Insurance Claims Portal

## Q1. Product Vision

Our vision is to build a secure self-service insurance portal that allows customers to register claims, upload documents, track claim progress and receive settlement notifications.

### Waterfall vs Agile

| Waterfall | Agile |
| --- | --- |
| Sequential development phases | Short development iterations |
| Changes can be difficult to manage | Changes can be accommodated during planning |
| Testing often follows development | Testing occurs throughout development |
| Delivery usually happens in larger releases | Features can be delivered incrementally |
| Feedback often comes later | Feedback is collected frequently |

### Why Agile Is Suitable

Agile allows the insurance company to deliver features gradually, collect customer feedback and improve the portal during each sprint. It also helps identify problems early.

## Q2. Epics and User Stories

| Epic | ID | As a | I want | So that |
| --- | --- | --- | --- | --- |
| Claim Registration | C1 | Customer | Submit a claim | I can request insurance coverage |
| Claim Registration | C2 | Customer | Save a claim draft | I can complete it later |
| Claim Registration | C3 | Customer | View a claim reference number | I can identify my claim |
| Document Upload | C4 | Customer | Upload a receipt | I can provide proof |
| Document Upload | C5 | Customer | View uploaded documents | I can verify my submissions |
| Document Upload | C6 | Customer | Replace an incorrect document | I can correct my claim |
| Claim Tracking | C7 | Customer | View claim status | I can track progress |
| Claim Tracking | C8 | Customer | View claim history | I can review previous claims |
| Claim Tracking | C9 | Customer | View pending actions | I know what to do next |
| Settlement Notifications | C10 | Customer | Receive settlement notifications | I know when my claim is settled |
| Settlement Notifications | C11 | Customer | Receive rejection notifications | I know the claim was rejected |
| Settlement Notifications | C12 | Customer | View settlement amount | I can verify the payment |

## Q3. INVEST Review

| Letter | Meaning |
| --- | --- |
| I | Independent |
| N | Negotiable |
| V | Valuable |
| E | Estimable |
| S | Small |
| T | Testable |

### Story Review

| Story | INVEST Review |
| --- | --- |
| C1 | Claim submission provides value and can be tested |
| C2 | Saving a draft is a small, testable feature |
| C3 | Reference number generation is testable |
| C4 | Receipt upload can be estimated and tested |
| C5 | Document viewing has clear requirements |
| C6 | Document replacement can be verified |
| C7 | Claim status display can be checked |
| C8 | Claim history provides customer value |
| C9 | Pending actions can be verified |
| C10 | Settlement notification is testable |
| C11 | Rejection notification is testable |
| C12 | Settlement amount display can be verified |

The stories remain open for discussion and can be estimated individually. Existing claims can be used as test data.

### Vertical Story Splitting

#### Original Large Story

As a customer, I want to register a claim, upload documents and receive settlement updates so that I can complete my insurance claim.

#### Split Stories

1. Submit a basic claim.
2. Upload a supporting receipt.
3. View claim status.
4. Receive a settlement notification.

Each smaller story delivers a usable customer-facing feature.

## Q4. Acceptance Criteria

### C1 – Submit Claim

**Given** the customer has a valid policy

**When** the customer submits valid claim details

**Then** the claim should be registered.

### C1 – Negative Scenario

**Given** required claim information is missing

**When** the customer submits the claim

**Then** validation errors should be displayed.

### C2 – Save Draft

**Given** the customer has entered partial claim details

**When** the customer selects Save Draft

**Then** the draft should be saved for later editing.

### C3 – Claim Reference Number

**Given** a claim has been registered

**When** the customer opens the confirmation

**Then** a unique claim reference number should be displayed.

## Q5. Planning Poker and Estimated Backlog

| ID | User Story | Priority | Story Points |
| --- | --- | --- | ---: |
| C1 | Submit claim | High | 5 |
| C2 | Save claim draft | Medium | 3 |
| C3 | View reference number | High | 2 |
| C4 | Upload receipt | High | 5 |
| C5 | View uploaded documents | Medium | 3 |
| C6 | Replace document | Medium | 2 |
| C7 | View claim status | High | 5 |
| C8 | View claim history | Medium | 3 |
| C9 | View pending actions | Medium | 2 |
| C10 | Settlement notification | High | 3 |
| C11 | Rejection notification | High | 2 |
| C12 | View settlement amount | Medium | 1 |
| **Total** | **12 stories** | | **36** |

### Example Planning Poker Discussion

| Story | Estimate | Reason |
| --- | ---: | --- |
| C4 – Developer 1 | 3 | Basic upload functionality |
| C4 – Developer 2 | 8 | File validation, storage and error handling |
| Suggested agreement | 5 | Includes upload validation and error handling |

These are example estimates. Record the actual team agreement after Planning Poker.

## Q6. Jira Board and Definition of Done

### Board Structure

| To Do | In Progress | In Review | Done |
| --- | --- | --- | --- |
| C1–C12 initially | As work starts | As work is reviewed | As work meets DoD |

### Definition of Done

- [ ] Development is complete.
- [ ] Code review is complete.
- [ ] Unit tests pass.
- [ ] Acceptance criteria are satisfied.
- [ ] Security checks pass.
- [ ] Critical defects are fixed.
- [ ] Documentation is updated.

## One-Page Scrum Note

Scrum helps the insurance team deliver the claims portal in short, manageable sprints.

### Scrum Roles

| Role | Responsibility |
| --- | --- |
| Product Owner | Prioritises insurance portal features |
| Scrum Master | Supports Scrum and helps remove impediments |
| Developers | Design, develop and test the portal |

### Scrum Events

| Event | Purpose |
| --- | --- |
| Sprint | Fixed-length period for delivering value |
| Sprint Planning | Establishes the Sprint Goal and plans work |
| Daily Scrum | Developers inspect progress and adapt their plan |
| Sprint Review | Inspects the outcome with stakeholders |
| Sprint Retrospective | Identifies improvements to quality and effectiveness |

### Scrum Artifacts

| Artifact | Purpose |
| --- | --- |
| Product Backlog | Ordered list of work needed for the product |
| Sprint Backlog | Sprint Goal, selected work and delivery plan |
| Increment | Usable product work meeting the Definition of Done |

The associated commitments are the Product Goal, Sprint Goal and Definition of Done.
