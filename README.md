

# Educational Credential Tracker

A blockchain-based system for **verifying, issuing, and tracking educational achievements and certifications**. This contract ensures secure credential management, prevents forgery, and enables trusted academic record-keeping across institutions.

---

## Key Features

* **Accredited Institutions**

  * Only verified institutions can issue credentials.
  * Accreditation includes institution title, education category, and tier.
  * Institutions undergo periodic reviews before credentials expire.

* **Student Enrollment Tracking**

  * Records enrollment status, academic standing, and completion dates.
  * Prevents credentials from being issued to non-enrolled students.

* **Credential Issuance**

  * Assigns unique IDs to each credential.
  * Credentials include student identifier, title, issuing institution, accreditation level, and issue date.
  * Supports multiple verification attempts for authenticity.

* **Milestone-Based Achievements**

  * Credentials can be enhanced with additional milestones (e.g., exams, thesis defense, certifications).
  * Each milestone records authority, institution details, scores, and authentication.

* **System State Management**

  * System can be activated or deactivated by the **Education Board**.
  * Minimum accreditation score and validity period (\~5 years) are enforced.

* **Verification & Authenticity**

  * Credentials expire after the validity period.
  * Verification checks accreditation level, score thresholds, and review history.

---

## Data Structures

* **Academic Credentials**
  Stores issued credentials with student ID, title, institution, stage, accreditation, and verification history.

* **Credential Milestones**
  Tracks progress and achievements linked to credentials.

* **Accredited Institutions**
  Contains institution title, category, accreditation tier, recognition status, and issued credentials count.

* **Student Achievements**
  Manages enrollment, standing, and program completion records.

---

## Core Functions

### Institution Management

* `accredit-educational-institution (institution title category tier)`
* `deactivate-system`
* `reactivate-system`

### Enrollment & Credentials

* `register-student-enrollment (student-id institution standing)`
* `issue-academic-credential (student-id title accreditation-level)`
* `add-achievement-milestone (credential-id milestone-name details score hash)`
* `complete-student-program (student-id institution)`

### Verification & Queries

* `get-academic-credential (credential-id)`
* `get-achievement-milestone (credential-id milestone-id)`
* `get-student-enrollment (student-id institution)`
* `is-accredited-institution (institution)`
* `get-institution-profile (institution)`
* `verify-credential-authenticity (credential-id)`
* `check-enrollment-status (student-id institution)`
* `get-system-configuration`

---

## Error Codes

* `u300` – Access forbidden
* `u301` – Credential not found
* `u302` – Invalid institution
* `u303` – Input validation failed
* `u304` – Accreditation expired
* `u305` – Duplicate credential
* `u306` – Verification incomplete

---

## Usage Flow

1. **Education Board** accredits an institution.
2. **Institution** registers student enrollment.
3. **Institution** issues academic credentials.
4. **Milestones** are added as achievements are verified.
5. **Program completion** is recorded upon graduation.
6. **Credentials** can be queried and verified for authenticity.

