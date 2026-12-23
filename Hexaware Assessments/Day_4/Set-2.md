# Set 2 – Airline Web Check-in – Blocked Dependency

## Business Scenario

An airline web check-in team is in the middle of a sprint. The payment-gateway sandbox required for the seat-upgrade story becomes unavailable.

## Q1. Calculate Team Capacity

### Given Information

| Item | Value |
| --- | --- |
| Team Members | 6 |
| Working Days | 8 |
| Focus Factor | 70% |

### Calculation

Total Capacity = Team Members × Working Days

Total Capacity = 6 × 8

Total Capacity = 48 person-days

Effective Capacity = 48 × 0.70

Effective Capacity = 33.6 person-days

The effective team capacity is 33.6 person-days.

### Sprint Commitment

The team should use previous velocity and story estimates to decide how many story points to select.

For this example, the team selects 21 story points, assuming its previous velocity supports this amount.

Story points cannot be directly calculated from person-days.

## Q2. Sprint Goal and Selected Stories

### Sprint Goal

Allow passengers to complete web check-in and receive a boarding pass successfully.

### Sprint Plan

| ID | User Story | Story Points | Priority |
| --- | --- | --- | --- |
| S1 | Enter booking details | 3 | High |
| S2 | Verify passenger details | 5 | High |
| S3 | Select an available seat | 5 | High |
| S4 | Generate boarding pass | 5 | High |
| S5 | View check-in confirmation | 3 | Medium |
| Total | | 21 | |

### Definition of Ready Check

| Story | Clear Description | Acceptance Criteria | Dependencies Ready | Estimated | Ready |
| --- | --- | --- | --- | --- | --- |
| S1 | Yes | Yes | Yes | Yes | Yes |
| S2 | Yes | Yes | Yes | Yes | Yes |
| S3 | Yes | Yes | Yes | Yes | Yes |
| S4 | Yes | Yes | Yes | Yes | Yes |
| S5 | Yes | Yes | Yes | Yes | Yes |

The seat-upgrade payment story should remain blocked until its sandbox dependency is available.

## Q3. Impediment Log

| Item | Details |
| --- | --- |
| Impediment | Payment-gateway sandbox unavailable |
| Description | The team cannot test seat-upgrade payments |
| Impact | Seat-upgrade development and testing are delayed |
| Owner | Scrum Master |
| Escalation Path | Payment provider support team |
| Expected Resolution | Request an estimate from the provider |
| Status | Open |

### How the Scrum Master Removes the Impediment

1. Contact the payment provider support team.
2. Request the reason for the outage and expected recovery time.
3. Inform the Product Owner and developers.
4. Discuss testing with a mock payment service.
5. Help developers work on other ready stories.
6. Follow up until the sandbox is restored.

## Q4. Backlog Refinement

### Next Sprint's Top Five Stories

| ID | Story | Original Points | Priority |
| --- | --- | --- | --- |
| N1 | Paid seat upgrades | 13 | High |
| N2 | Send boarding pass by email | 3 | High |
| N3 | Add baggage information | 5 | Medium |
| N4 | Display flight status | 5 | Medium |
| N5 | Update passenger contact details | 3 | Low |

### Split the Oversized Story

The paid seat-upgrade story is too large.

| New Story | Story Points |
| --- | --- |
| Display upgrade options | 3 |
| Process upgrade payment | 5 |
| Confirm upgraded seat | 5 |
| Total | 13 |

### Refinement Result

The team splits the large story into smaller, testable stories.

The developers should re-estimate each story during refinement.

The payment story remains dependent on the sandbox.

## Q5. Sprint Review Agenda

| Activity | Duration |
| --- | --- |
| Introduce Sprint Goal | 5 minutes |
| Demonstrate completed stories | 15 minutes |
| Review acceptance criteria | 10 minutes |
| Discuss stakeholder feedback | 10 minutes |
| Review next priorities | 5 minutes |
| Total | 45 minutes |

### Demonstration Script

| Step | Demonstration | Expected Result |
| --- | --- | --- |
| 1 | Enter valid booking details | Booking is found |
| 2 | Verify passenger details | Passenger is verified |
| 3 | Select an available seat | Seat is assigned |
| 4 | Complete check-in | Boarding pass is generated |
| 5 | Open confirmation | Check-in confirmation is displayed |

The team should explain that the paid seat-upgrade story remains blocked.

## Q6. Written Async Stand-up

### Team Member 1 – India

Yesterday – Completed booking validation.

Today – Testing passenger verification.

Impediment – None.

### Team Member 2 – United Kingdom

Yesterday – Worked on seat selection.

Today – Testing available seat display.

Impediment – Payment sandbox unavailable.

### Team Member 3 – India

Yesterday – Created boarding pass template.

Today – Integrating boarding pass generation.

Impediment – None.

### Async and Live Stand-up Comparison

| Feature | Async Stand-up | Live Stand-up |
| --- | --- | --- |
| Communication | Written updates | Spoken updates |
| Timing | Flexible | Fixed time |
| Time Zones | Easier to manage | Requires coordination |
| Discussion | Comments and replies | Immediate discussion |
| Main Benefit | Flexible participation | Quick clarification |

### Conclusion

An asynchronous stand-up helps distributed team members share updates across time zones.

Urgent blockers should be followed up through a direct discussion.

## Deliverables Summary

| Deliverable | Description |
| --- | --- |
| Impediment Log | Payment sandbox outage and resolution plan |
| Sprint Plan | Five stories totalling 21 example points |
| Review Agenda | Demonstration and feedback plan |
| Async Stand-up | Written updates from distributed team members |
