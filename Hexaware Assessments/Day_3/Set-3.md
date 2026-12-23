# Set 3 – Hospital Appointment Booking Application

## Q1. Product Vision

Our vision is to develop a mobile application that allows patients to book, reschedule and cancel doctor appointments easily and receive timely reminders.

### Stakeholders

| Stakeholder | Role | Responsibility |
| --- | --- | --- |
| Hospital product representative | Product Owner | Prioritises application requirements |
| Scrum facilitator | Scrum Master | Supports Scrum and removes impediments |
| Software engineer | Developer | Builds the application |
| Test engineer | Developer | Tests application features |
| Patient | Customer | Books and manages appointments |
| Doctor | Customer/Stakeholder | Provides availability and appointment requirements |
| Receptionist | Stakeholder | Manages appointment information |

## Q2. Epics and User Stories

| Epic | ID | As a | I want | So that |
| --- | --- | --- | --- | --- |
| Booking | H1 | Patient | View doctors | I can choose a doctor |
| Booking | H2 | Patient | View available slots | I can choose a suitable time |
| Booking | H3 | Patient | Book a slot | I can reserve an appointment |
| Booking | H4 | Patient | View booking confirmation | I know my booking succeeded |
| Rescheduling and Cancellation | H5 | Patient | Reschedule an appointment | I can change the time |
| Rescheduling and Cancellation | H6 | Patient | Cancel an appointment | The slot can be released |
| Rescheduling and Cancellation | H7 | Patient | View cancellation confirmation | I know the cancellation succeeded |
| Reminders | H8 | Patient | Receive a reminder | I do not miss the visit |
| Reminders | H9 | Patient | Choose reminder preferences | I receive reminders through my preferred channel |
| Reminders | H10 | Patient | Receive an updated reminder | I remember the new appointment time |
| Doctor Schedule Management | H11 | Doctor | Set available hours | Patients can book open slots |
| Doctor Schedule Management | H12 | Doctor | Block unavailable time | Patients cannot book during that period |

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
| H1 | Doctor list is clear and testable |
| H2 | Available slots can be verified |
| H3 | Booking provides value and has testable outcomes |
| H4 | Booking confirmation can be checked |
| H5 | Rescheduling can be tested using an existing booking |
| H6 | Cancellation has a clear outcome |
| H7 | Cancellation confirmation is measurable |
| H8 | Reminder delivery can be verified |
| H9 | Reminder preferences can be checked |
| H10 | Updated reminder time can be verified |
| H11 | Doctor availability can be tested |
| H12 | Blocked slots can be checked |

The stories should remain negotiable, estimable and small enough for a sprint. Existing test bookings and schedules can support independent testing.

### Story Improvement

#### Before

As a patient, I want to manage all my appointments.

#### After

1. As a patient, I want to view my appointments so that I can check upcoming visits.
2. As a patient, I want to reschedule an appointment so that I can choose another time.
3. As a patient, I want to cancel an appointment so that I can release the slot.

These stories have smaller, clearer and testable outcomes.

## Q4. Acceptance Criteria

### H3 – Book Appointment

**Given** an appointment slot is available

**When** the patient books the slot

**Then** the appointment should be confirmed.

### H3 – Slot Already Taken Scenario

**Given** another patient has already booked the slot

**When** the patient attempts to book it

**Then** the booking should be rejected and available alternatives should be displayed.

### H4 – Booking Confirmation

**Given** an appointment is booked successfully

**When** the patient opens booking details

**Then** the doctor name, date and time should be displayed.

### H6 – Cancel Appointment

**Given** the patient has a valid booking

**When** the patient confirms cancellation

**Then** the appointment should be cancelled and the slot released.

### H7 – Cancellation Confirmation

**Given** the appointment has been cancelled

**When** the patient opens booking details

**Then** the cancellation status should be displayed.

## Q5. Business Value vs Effort

| ID | User Story | Business Value | Effort | Points |
| --- | --- | --- | --- | ---: |
| H1 | View doctors | High | Low | 2 |
| H2 | View available slots | High | Medium | 3 |
| H3 | Book appointment | High | High | 8 |
| H4 | Booking confirmation | High | Low | 2 |
| H5 | Reschedule appointment | High | Medium | 5 |
| H6 | Cancel appointment | High | Medium | 3 |
| H7 | Cancellation confirmation | Medium | Low | 1 |
| H8 | Appointment reminder | High | Medium | 3 |
| H9 | Reminder preferences | Medium | Medium | 3 |
| H10 | Updated reminder | Medium | Low | 2 |
| H11 | Set doctor availability | High | Medium | 5 |
| H12 | Block unavailable time | High | Low | 2 |
| **Total** | **12 stories** | | | **39** |

### Suggested Priority Order

1. Set doctor availability.
2. Block unavailable time.
3. View doctors.
4. View available slots.
5. Book appointment.
6. View booking confirmation.
7. Cancel appointment.
8. Reschedule appointment.
9. Send appointment reminders.
10. Add cancellation confirmation and reminder preferences.
11. Send updated reminders.

### Example Planning Poker Round

| Story | Suggested Estimate | Reason |
| --- | ---: | --- |
| H1 – View doctors | 2 | Simple list display |
| H2 – View available slots | 3 | Requires availability checks |
| H3 – Book appointment | 8 | Handles simultaneous bookings and confirmation |
| H6 – Cancel appointment | 3 | Updates the booking and releases the slot |

The team should discuss how to prevent two patients from booking the same slot before agreeing on the estimate for H3.

### Story Points vs Hours

| Story Points | Hours |
| --- | --- |
| Measure relative effort | Measure duration |
| Consider complexity and uncertainty | Express time spent |
| Estimated comparatively by the team | Can vary by person and task |
| Example – 5 points | Example – 6 hours |

Story points have no fixed conversion to hours.

## Q6. Definition of Ready and Definition of Done

### Definition of Ready (DoR)

- [ ] The user story is clearly written.
- [ ] Business value is understood.
- [ ] Acceptance criteria are documented.
- [ ] Dependencies are identified.
- [ ] Story points are estimated.
- [ ] Required designs are available where needed.
- [ ] The story fits within a sprint.

### Definition of Done (DoD)

- [ ] Development is complete.
- [ ] Code review is complete.
- [ ] Unit tests pass.
- [ ] Acceptance criteria are met.
- [ ] Security and privacy checks pass.
- [ ] Critical defects are resolved.
- [ ] Documentation is updated where required.

### Jira Backlog Structure

| Epic | Stories |
| --- | --- |
| Booking | H1–H4 |
| Rescheduling and Cancellation | H5–H7 |
| Reminders | H8–H10 |
| Doctor Schedule Management | H11–H12 |
