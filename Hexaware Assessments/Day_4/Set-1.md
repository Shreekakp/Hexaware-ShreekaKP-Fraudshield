# Set 1 – Digital Wallet Application – Mid-Sprint Change

## Business Scenario

A fintech team of five developers is working on a 10-day sprint. The previous three sprint velocities were 21, 24 and 23 story points. On day 4, the business requests a refund-to-wallet feature.

## Q1. Calculate Average Velocity, Select Stories and Write a Sprint Goal

### Average Velocity

| Sprint | Story Points |
| --- | --- |
| Sprint 1 | 21 |
| Sprint 2 | 24 |
| Sprint 3 | 23 |
| Total | 68 |

Average Velocity = (21 + 24 + 23) / 3

Average Velocity = 22.67 story points

The team can plan approximately 23 story points for the next sprint.

### Sprint Backlog

Example backlog

| ID | User Story | Story Points | Priority |
| --- | --- | --- | --- |
| S1 | View wallet balance | 3 | High |
| S2 | Add money to wallet | 5 | High |
| S3 | Transfer money to another user | 8 | High |
| S4 | View transaction history | 3 | Medium |
| S5 | Receive transaction notifications | 2 | Medium |
| S6 | Filter transaction history | 2 | Low |
| Total | | 23 | |

### Sprint Goal

Enable users to add money, transfer money and view their wallet transactions within the 10-day sprint.

The goal is measurable through successful wallet balance, transfer and transaction history tests.

## Q2. Break Three Stories into Tasks

### S1 – View Wallet Balance

| Task | Estimated Hours |
| --- | --- |
| Design balance screen | 3 |
| Develop balance API | 5 |
| Connect screen to API | 3 |
| Test balance display | 2 |
| Total | 13 |

### S2 – Add Money to Wallet

| Task | Estimated Hours |
| --- | --- |
| Design add-money screen | 3 |
| Develop payment integration | 7 |
| Update wallet balance | 4 |
| Test successful and failed payments | 4 |
| Total | 18 |

### S3 – Transfer Money

| Task | Estimated Hours |
| --- | --- |
| Design transfer screen | 4 |
| Develop transfer API | 8 |
| Validate wallet balance | 4 |
| Test transfers | 5 |
| Total | 21 |

These tasks should be added under their respective stories on the sprint board.

## Q3. Daily Stand-up Updates on Day 3

| Team Member | Yesterday | Today | Impediment |
| --- | --- | --- | --- |
| Developer 1 | Designed balance screen | Develop balance API | None |
| Developer 2 | Created add-money screen | Integrate payment API | Waiting for test credentials |
| Developer 3 | Designed transfer API | Implement transfer validation | None |

The Scrum Master should help resolve the missing test credentials.

## Q4. Re-prioritise the Backlog After the Refund Request

On day 4, the business requests a refund-to-wallet feature.

| Action | Story | Story Points | Decision |
| --- | --- | --- | --- |
| Add | Refund money to wallet | 5 | High priority |
| Remove from current sprint if feasible | Transaction notifications | 2 | Move to product backlog |
| Remove from current sprint if feasible | Transaction history | 3 | Move to product backlog |

The Product Owner prioritises the product backlog with input from the developers.

The developers and Product Owner discuss whether the refund feature can fit into the remaining sprint.

Only unstarted work should be considered for this example swap.

If the refund feature threatens the Sprint Goal, schedule it for the next sprint.

## Q5. Prepare a 10-Day Sprint Burndown

Example completed-points data

| Day | Completed Today | Total Completed | Remaining Points |
| --- | --- | --- | --- |
| 0 | 0 | 0 | 23 |
| 1 | 2 | 2 | 21 |
| 2 | 3 | 5 | 18 |
| 3 | 3 | 8 | 15 |
| 4 | 1 | 9 | 14 |
| 5 | 2 | 11 | 12 |
| 6 | 3 | 14 | 9 |
| 7 | 2 | 16 | 7 |
| 8 | 3 | 19 | 4 |
| 9 | 2 | 21 | 2 |
| 10 | 2 | 23 | 0 |

### Burndown Interpretation

The remaining story points decrease from 23 to 0.

Progress slows on day 4 in this example. The team should discuss the impact of the new request.

The team completes all 23 points by day 10 in this example.

### Burndown Chart

- X-axis – Sprint days
- Y-axis – Remaining story points
- Starting point – 23
- Ending point – 0

The example assumes a five-point scope swap is agreed and the total scope remains 23 points.

## Impediment Log

| Impediment | Impact | Owner | Action | Status |
| --- | --- | --- | --- | --- |
| Missing payment test credentials | Payment integration delayed | Scrum Master | Contact payment team | Open |
| New refund request | Possible scope change | Product Owner | Review priority with developers | Under Review |

## Q6. Sprint Retrospective

### What Went Well

- Wallet balance and transfer features were developed successfully.
- Team members communicated during daily stand-ups.
- Testing helped identify payment errors.

### What to Improve

- Obtain payment test credentials earlier.
- Review new requests before changing sprint scope.

### Action Items

| Action | Owner | Deadline |
| --- | --- | --- |
| Check test credentials before sprint planning | Scrum Master | Before next sprint |
| Review new requests with developers | Product Owner | Within one working day of request |

## Definition of Done and Pipeline Mapping

| Pipeline Stage | Definition of Done Check |
| --- | --- |
| Build | Application builds successfully |
| Test | Unit and integration tests pass |
| Review | Another developer approves the code |
| Merge | Approved code is merged into the main branch |

### Pipeline Mapping Note

The build stage checks whether the application compiles. The test stage checks wallet functionality and detects defects. The review stage checks code quality and security. The merge stage combines approved changes with the main branch.

A story is complete when all agreed Definition of Done checks pass.
