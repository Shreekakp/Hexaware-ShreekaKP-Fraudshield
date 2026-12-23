# Set 3 – E-Learning Platform – Scope Change Handling

## Business Scenario

An e-learning company's team is on day 6 of a 10-day sprint.

The Product Owner requests a certificate download feature for an upcoming launch.

## Q1. Sprint Planning

The team's previous velocity is 30 story points.

### Sprint Backlog

Example backlog

| ID | User Story | Story Points | Priority |
| --- | --- | --- | --- |
| S1 | Browse available courses | 5 | High |
| S2 | Enrol in a course | 8 | High |
| S3 | Watch course lessons | 5 | High |
| S4 | Track learning progress | 8 | High |
| S5 | View course notifications | 4 | Medium |
| Total | | 30 | |

### Sprint Goal

Enable students to enrol in courses, watch lessons and track their learning progress.

The team can verify the goal through successful enrolment, lesson playback and progress tracking tests.

## Q2. Analyse the Scope Change

On day 6, the Product Owner requests a certificate download feature.

### Change Impact

| Feature | Action | Reason |
| --- | --- | --- |
| Certificate download | Evaluate for current sprint | Business priority |
| Course notifications | Consider moving to next sprint | Lower priority |
| Course enrolment | Keep | Required for Sprint Goal |
| Lesson playback | Keep | Required for Sprint Goal |
| Progress tracking | Keep | Required for Sprint Goal |

### Scope Decision

The Product Owner and developers should estimate the certificate feature.

If the certificate feature can be completed within the remaining capacity without affecting the Sprint Goal, the team may exchange lower-priority work.

If it cannot fit, place it in the next sprint.

### Protecting the Sprint Goal

The team should continue the essential course enrolment, lesson playback and progress tracking work.

Any change should be discussed with the developers and Product Owner.

## Q3. Daily Stand-up and Impediment

### Developer Update

Yesterday – I completed the progress tracking interface.

Today – I plan to connect it to the progress API.

Impediment – The API contract is missing, so I cannot complete the integration.

### Scrum Master Follow-up

1. Contact the API team.
2. Request the API contract.
3. Confirm when the contract will be available.
4. Inform the developers about the expected resolution.
5. Help the developer work on another ready task if possible.

### Impediment Log

| Item | Details |
| --- | --- |
| Impediment | Missing API contract |
| Impact | Progress tracking integration delayed |
| Owner | Scrum Master |
| Dependency | API team |
| Action | Request and confirm API contract |
| Status | Open |

## Q4. Calculate Sprint Velocity

Example completed-points data

| Story | Story Points | Completion | Counted Points |
| --- | --- | --- | --- |
| Browse courses | 5 | 100% | 5 |
| Course enrolment | 8 | 100% | 8 |
| Lesson playback | 5 | 100% | 5 |
| Progress tracking | 8 | 80% | 0 |
| Course notifications | 4 | 100% | 4 |
| Total | 30 | | 22 |

### Velocity Calculation

Velocity = Total Story Points of Done Stories

Velocity = 5 + 8 + 5 + 0 + 4

Velocity = 22 story points

### Partially Completed Work

The progress tracking story is only 80% complete.

It does not meet the Definition of Done, so it contributes 0 points to the current sprint velocity.

The unfinished story returns to the product backlog for further planning.

## Q5. Sprint Retrospective

### Start – Stop – Continue

| Category | Action |
| --- | --- |
| Start | Confirm API contracts before implementation |
| Stop | Starting stories with unresolved dependencies |
| Continue | Conducting daily stand-ups and regular testing |

### SMART Action Items

| Action | Owner | Measurement | Deadline |
| --- | --- | --- | --- |
| Verify API contracts | Backend Lead | Check all dependent stories | Before next sprint |
| Review story readiness | Product Owner | Review 100% of selected stories | Next sprint planning |
| Improve automated testing | Test Lead | Add tests for enrolment and progress APIs | End of next sprint |

SMART means Specific, Measurable, Achievable, Relevant and Time-bound.

## Q6. Automation and Definition of Done

### Unit Tests

Unit tests verify individual functions and help detect errors early.

### Linting

Linting checks code against agreed coding rules and identifies common mistakes.

### Build Pipeline

The pipeline automatically builds the application and runs checks whenever code changes are submitted.

### Definition of Done Mapping

| Automation | Purpose |
| --- | --- |
| Unit Tests | Verify application functions |
| Linting | Check code quality |
| Build | Confirm the application builds |
| Integration Tests | Verify connected components |
| Pipeline | Run automated checks consistently |

### Short Note

Automation supports the Definition of Done by checking code quality, functionality and build success.

The team should also complete required reviews and acceptance checks before marking a story as Done.

## Deliverables Summary

| Deliverable | Description |
| --- | --- |
| Sprint Plan | Five example stories totalling 30 points |
| Change-Impact Note | Certificate feature assessment |
| Velocity Calculation | 22 completed story points in the example |
| Retrospective Actions | Three SMART action items |
