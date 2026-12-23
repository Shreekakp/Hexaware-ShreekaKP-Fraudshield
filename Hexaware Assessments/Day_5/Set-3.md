# Set 3 – Hospital Patient Records and Clinical Notes

## Q1. Normalisation to 3NF

### First Normal Form (1NF)

Each column should contain a single value. Each patient visit should be stored separately.

### Second Normal Form (2NF)

Remove partial dependencies. Patient, doctor and visit information should be separated appropriately.

### Third Normal Form (3NF)

Remove transitive dependencies.

Patient details depend on PatientID.

Doctor details depend on DoctorID.

Department details depend on DepartmentID.

Billing details are associated with a visit.

### Normalised Tables

| Table | Primary Key | Attributes |
| --- | --- | --- |
| Department | DepartmentID | DepartmentName |
| Doctor | DoctorID | DoctorName, DepartmentID |
| Patient | PatientID | PatientName, Address |
| Visit | VisitID | PatientID, DoctorID, VisitDate, Diagnosis, Prescription, Status |
| Billing | BillingID | VisitID, Amount |

### Benefits of Normalisation

| Benefit | Explanation |
| --- | --- |
| Reduced Duplication | Patient and doctor details are stored once. |
| Better Consistency | Changes are made in one place. |
| Data Integrity | Foreign keys maintain valid relationships. |
| Easy Maintenance | Records are easier to update. |
| Better Organisation | Each table stores related information. |

### ER Diagram Relationships

| Parent Table | Relationship | Child Table |
| --- | --- | --- |
| Department | One to Many | Doctor |
| Patient | One to Many | Visit |
| Doctor | One to Many | Visit |
| Visit | One to Zero or One | Billing |

## Q2. Database Constraints

| Constraint | Purpose |
| --- | --- |
| Primary Key | Uniquely identifies records. |
| Foreign Key | Maintains valid relationships. |
| UNIQUE | Prevents duplicate department names and duplicate bills for a visit. |
| CHECK | Prevents negative bill amounts. |
| NOT NULL | Ensures mandatory fields contain values. |
| DEFAULT | Sets the default visit status to Open. |

### Visit Date Validation

For completed hospital visits, the visit date should not be in the future.

The database should enforce this rule.

### Billing Validation

A bill amount must be greater than or equal to zero.

Negative bill amounts should not be allowed.

### Default Status

When a visit is created without an explicit status, the default status should be Open.

## Q3. ALTER TABLE, Rename Table and Drop Constraint

### Add Insurance Column

| Item | Description |
| --- | --- |
| Table | Patient |
| New Column | insurance_id |
| Data Type | VARCHAR(40) |
| Nullable | Yes |

Adding the insurance column allows the hospital to store patient insurance identifiers.

Existing records remain available.

### Rename Table

| Old Name | New Name |
| --- | --- |
| Billing | VisitBilling |

Renaming the table changes its name while preserving existing data.

Related queries and application references may need to be updated.

### Drop Constraint

| Item | Description |
| --- | --- |
| Constraint | CK_BillAmount |
| Purpose | Prevents negative bill amounts. |
| Effect of Removal | The database no longer enforces this check. |

A constraint should be removed only when the business rule is changed or replaced.

### Summary

| Operation | Effect |
| --- | --- |
| Add Column | Adds a new field. |
| Rename Table | Changes the table name. |
| Drop Constraint | Removes a validation rule. |

## Q4. Data Manipulation and Retrieval

| Operation | Purpose |
| --- | --- |
| INSERT | Adds patient, doctor and visit records. |
| UPDATE | Modifies existing records. |
| DELETE | Removes eligible records. |
| SELECT | Retrieves hospital information. |

### Patients Visited in a Given Month

The retrieval identifies patients whose visit dates fall within the selected month.

The date range should start on the first day of the month and end before the first day of the next month.

### Doctors of a Department

The retrieval identifies doctors belonging to a selected department.

The WHERE clause filters records, and LIKE supports pattern-based text searches.

### Query Conditions

| Requirement | Purpose |
| --- | --- |
| WHERE | Filters matching records. |
| LIKE | Searches using a text pattern. |
| JOIN | Combines related tables. |
| Date Range | Retrieves visits in a selected month. |

## Q5. Clinical Notes in MongoDB

Clinical notes may have different structures depending on the patient's condition and treatment.

MongoDB allows documents to contain additional fields.

### Clinical Notes Fields

| Field | Purpose |
| --- | --- |
| PatientID | Identifies the patient. |
| VisitID | Identifies the visit. |
| Diagnosis | Stores the diagnosis. |
| NoteDate | Records the note date. |
| DoctorNotes | Stores doctor observations. |
| Prescription | Stores prescribed medication. |
| TestResults | Stores optional test information. |

### Two Document Shapes

| Document Type | Fields |
| --- | --- |
| General Consultation | PatientID, VisitID, Diagnosis, DoctorNotes, Prescription |
| Lab Follow-up | PatientID, VisitID, Diagnosis, TestResults, DoctorNotes |

### Collection Validation

JSON Schema validation should require essential fields such as PatientID, VisitID and Diagnosis.

Optional fields can vary according to the clinical note type.

### Query by Diagnosis

Clinical notes can be retrieved by matching the required diagnosis.

### Why MongoDB?

| Benefit | Explanation |
| --- | --- |
| Flexible Structure | Supports different clinical note formats. |
| Nested Data | Supports grouped test results and observations. |
| Easy Extension | Allows additional fields when required. |
| Validation | Ensures required fields are present. |

## ER Diagram Assumptions

### Assumption 1

Each doctor belongs to one department.

A department can have multiple doctors.

### Assumption 2

Each visit belongs to one patient and one doctor.

A patient can have multiple visits.

### Assumption 3

Each visit has at most one billing record.

A unique VisitID in the billing table enforces this relationship.

## Conclusion

Normalisation reduces duplication in hospital records and improves consistency. SQL Server manages structured patient and billing information, while MongoDB supports flexible clinical notes.
