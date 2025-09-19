;; Educational Credential Tracker
;; Blockchain-based system for verifying and tracking educational achievements and certifications

;; Administrative Constants
(define-constant EDUCATION_BOARD tx-sender)
(define-constant ERR_ACCESS_FORBIDDEN (err u300))
(define-constant ERR_CREDENTIAL_NOT_FOUND (err u301))
(define-constant ERR_INVALID_INSTITUTION (err u302))
(define-constant ERR_INPUT_VALIDATION_FAILED (err u303))
(define-constant ERR_ACCREDITATION_EXPIRED (err u304))
(define-constant ERR_DUPLICATE_CREDENTIAL (err u305))
(define-constant ERR_VERIFICATION_INCOMPLETE (err u306))

;; System State Management
(define-data-var next-credential-id uint u1)
(define-data-var system-operational bool true)
(define-data-var minimum-accreditation-score uint u85)
(define-data-var credential-validity-period uint u262800) ;; ~5 years in blocks

;; Core Educational Data Structures
(define-map academic-credentials
  { credential-id: uint }
  {
    student-identifier: (buff 32),
    credential-title: (string-ascii 100),
    issuing-institution: principal,
    current-stage: (string-ascii 70),
    issue-date: uint,
    last-verification: uint,
    verification-attempts: uint,
    accreditation-level: uint
  }
)

(define-map credential-milestones
  { credential-id: uint, milestone-id: uint }
  {
    milestone-name: (string-ascii 70),
    evaluating-authority: principal,
    institution-details: (string-ascii 120),
    completion-date: uint,
    achievement-score: uint,
    is-authenticated: bool,
    verification-hash: (buff 32)
  }
)

(define-map accredited-institutions
  { institution: principal }
  {
    institution-title: (string-ascii 120),
    education-category: (string-ascii 70),
    accreditation-tier: uint,
    is-recognized: bool,
    credentials-issued: uint,
    last-review: uint
  }
)

(define-map student-achievements
  { student-identifier: (buff 32), institution: principal }
  {
    enrollment-status: bool,
    enrollment-date: uint,
    academic-standing: uint,
    completion-date: (optional uint)
  }
)

;; Input Validation Functions
(define-private (validate-text-100 (input (string-ascii 100)))
  (and (> (len input) u0) (<= (len input) u100))
)

(define-private (validate-text-120 (input (string-ascii 120)))
  (and (> (len input) u0) (<= (len input) u120))
)

(define-private (validate-text-70 (input (string-ascii 70)))
  (and (> (len input) u0) (<= (len input) u70))
)

(define-private (validate-achievement-score (score uint))
  (and (>= score u0) (<= score u100))
)

(define-private (validate-institution-principal (institution principal))
  (not (is-eq institution 'SP000000000000000000002Q6VF78))
)

(define-private (validate-credential-exists (credential-id uint))
  (is-some (map-get? academic-credentials { credential-id: credential-id }))
)

(define-private (validate-system-active)
  (var-get system-operational)
)

(define-private (validate-accreditation-tier (tier uint))
  (and (>= tier u1) (<= tier u8))
)

(define-private (validate-student-hash (hash (buff 32)))
  (> (len hash) u0)
)

(define-private (validate-academic-standing (standing uint))
  (and (>= standing u1) (<= standing u4))
)

;; Added validation functions for credential-id, milestone-id, and verification-hash
(define-private (validate-credential-id (credential-id uint))
  (and (> credential-id u0) (<= credential-id u1000000))
)

(define-private (validate-milestone-id (milestone-id uint))
  (and (>= milestone-id u0) (<= milestone-id u100))
)

(define-private (validate-verification-hash (hash (buff 32)))
  (and (> (len hash) u0) (is-eq (len hash) u32))
)

;; Institution Accreditation System
(define-public (accredit-educational-institution 
  (institution principal) 
  (institution-title (string-ascii 120)) 
  (education-category (string-ascii 70))
  (accreditation-tier uint))
  (begin
    (asserts! (is-eq tx-sender EDUCATION_BOARD) ERR_ACCESS_FORBIDDEN)
    (asserts! (validate-system-active) ERR_ACCESS_FORBIDDEN)
    (asserts! (validate-institution-principal institution) ERR_INPUT_VALIDATION_FAILED)
    (asserts! (validate-text-120 institution-title) ERR_INPUT_VALIDATION_FAILED)
    (asserts! (validate-text-70 education-category) ERR_INPUT_VALIDATION_FAILED)
    (asserts! (validate-accreditation-tier accreditation-tier) ERR_INPUT_VALIDATION_FAILED)
    
    (ok (map-set accredited-institutions
      { institution: institution }
      { 
        institution-title: institution-title, 
        education-category: education-category,
        accreditation-tier: accreditation-tier,
        is-recognized: true,
        credentials-issued: u0,
        last-review: stacks-block-height
      }
    ))
  )
)

(define-public (deactivate-system)
  (begin
    (asserts! (is-eq tx-sender EDUCATION_BOARD) ERR_ACCESS_FORBIDDEN)
    (var-set system-operational false)
    (ok true)
  )
)

(define-public (reactivate-system)
  (begin
    (asserts! (is-eq tx-sender EDUCATION_BOARD) ERR_ACCESS_FORBIDDEN)
    (var-set system-operational true)
    (ok true)
  )
)

;; Student Enrollment Management
(define-public (register-student-enrollment 
  (student-identifier (buff 32))
  (institution principal)
  (academic-standing uint))
  (begin
    (asserts! (validate-system-active) ERR_ACCESS_FORBIDDEN)
    (asserts! (validate-student-hash student-identifier) ERR_INPUT_VALIDATION_FAILED)
    (asserts! (validate-institution-principal institution) ERR_INPUT_VALIDATION_FAILED)
    (asserts! (is-accredited-institution institution) ERR_INVALID_INSTITUTION)
    (asserts! (validate-academic-standing academic-standing) ERR_INPUT_VALIDATION_FAILED)
    
    (ok (map-set student-achievements
      { student-identifier: student-identifier, institution: institution }
      {
        enrollment-status: true,
        enrollment-date: stacks-block-height,
        academic-standing: academic-standing,
        completion-date: none
      }
    ))
  )
)

;; Core Credential Functions
(define-public (issue-academic-credential 
  (student-identifier (buff 32))
  (credential-title (string-ascii 100))
  (accreditation-level uint))
  (let ((credential-id (var-get next-credential-id)))
    (asserts! (validate-system-active) ERR_ACCESS_FORBIDDEN)
    (asserts! (is-accredited-institution tx-sender) ERR_ACCESS_FORBIDDEN)
    (asserts! (validate-student-hash student-identifier) ERR_INPUT_VALIDATION_FAILED)
    (asserts! (validate-text-100 credential-title) ERR_INPUT_VALIDATION_FAILED)
    (asserts! (validate-achievement-score accreditation-level) ERR_INPUT_VALIDATION_FAILED)
    (asserts! (has-student-enrollment student-identifier tx-sender) ERR_ACCESS_FORBIDDEN)
    
    (map-set academic-credentials
      { credential-id: credential-id }
      {
        student-identifier: student-identifier,
        credential-title: credential-title,
        issuing-institution: tx-sender,
        current-stage: "issued",
        issue-date: stacks-block-height,
        last-verification: stacks-block-height,
        verification-attempts: u0,
        accreditation-level: accreditation-level
      }
    )
    
    (map-set credential-milestones
      { credential-id: credential-id, milestone-id: u0 }
      {
        milestone-name: "credential-issuance",
        evaluating-authority: tx-sender,
        institution-details: "Initial credential issuance",
        completion-date: stacks-block-height,
        achievement-score: accreditation-level,
        is-authenticated: true,
        verification-hash: student-identifier
      }
    )
    
    ;; Update institution statistics
    (map-set accredited-institutions
      { institution: tx-sender }
      (merge (unwrap-panic (map-get? accredited-institutions { institution: tx-sender }))
             { credentials-issued: (+ (get credentials-issued (unwrap-panic (map-get? accredited-institutions { institution: tx-sender }))) u1) })
    )
    
    (var-set next-credential-id (+ credential-id u1))
    (ok credential-id)
  )
)

(define-public (add-achievement-milestone 
  (credential-id uint) 
  (milestone-name (string-ascii 70)) 
  (institution-details (string-ascii 120)) 
  (achievement-score uint)
  (verification-hash (buff 32)))
  (let ((milestone-id (+ (get-milestone-count credential-id) u1))
        (credential-data (unwrap! (map-get? academic-credentials { credential-id: credential-id }) ERR_CREDENTIAL_NOT_FOUND)))
    (asserts! (validate-system-active) ERR_ACCESS_FORBIDDEN)
    (asserts! (is-accredited-institution tx-sender) ERR_ACCESS_FORBIDDEN)
    ;; Added input validation for credential-id and verification-hash
    (asserts! (validate-credential-id credential-id) ERR_INPUT_VALIDATION_FAILED)
    (asserts! (validate-verification-hash verification-hash) ERR_INPUT_VALIDATION_FAILED)
    (asserts! (validate-text-70 milestone-name) ERR_INPUT_VALIDATION_FAILED)
    (asserts! (validate-text-120 institution-details) ERR_INPUT_VALIDATION_FAILED)
    (asserts! (validate-achievement-score achievement-score) ERR_INPUT_VALIDATION_FAILED)
    (asserts! (>= achievement-score (var-get minimum-accreditation-score)) ERR_VERIFICATION_INCOMPLETE)
    (asserts! (has-student-enrollment (get student-identifier credential-data) tx-sender) ERR_ACCESS_FORBIDDEN)
    
    (map-set credential-milestones
      { credential-id: credential-id, milestone-id: milestone-id }
      {
        milestone-name: milestone-name,
        evaluating-authority: tx-sender,
        institution-details: institution-details,
        completion-date: stacks-block-height,
        achievement-score: achievement-score,
        is-authenticated: true,
        verification-hash: verification-hash
      }
    )
    
    (map-set academic-credentials
      { credential-id: credential-id }
      (merge credential-data
             { 
               current-stage: milestone-name,
               last-verification: stacks-block-height,
               verification-attempts: (+ (get verification-attempts credential-data) u1)
             })
    )
    
    (ok milestone-id)
  )
)

(define-public (complete-student-program (student-identifier (buff 32)) (institution principal))
  (let ((enrollment-data (unwrap! (map-get? student-achievements { student-identifier: student-identifier, institution: institution }) ERR_CREDENTIAL_NOT_FOUND)))
    (asserts! (validate-system-active) ERR_ACCESS_FORBIDDEN)
    (asserts! (is-eq tx-sender institution) ERR_ACCESS_FORBIDDEN)
    ;; Added input validation for student-identifier
    (asserts! (validate-student-hash student-identifier) ERR_INPUT_VALIDATION_FAILED)
    (asserts! (get enrollment-status enrollment-data) ERR_ACCESS_FORBIDDEN)
    
    (map-set student-achievements
      { student-identifier: student-identifier, institution: institution }
      (merge enrollment-data
             { 
               enrollment-status: false,
               completion-date: (some stacks-block-height)
             })
    )
    
    (ok true)
  )
)

;; Query and Verification Functions
(define-read-only (get-academic-credential (credential-id uint))
  ;; Added validation before map access
  (if (validate-credential-id credential-id)
    (map-get? academic-credentials { credential-id: credential-id })
    none
  )
)

(define-read-only (get-achievement-milestone (credential-id uint) (milestone-id uint))
  ;; Added validation before map access
  (if (and (validate-credential-id credential-id) (validate-milestone-id milestone-id))
    (map-get? credential-milestones { credential-id: credential-id, milestone-id: milestone-id })
    none
  )
)

(define-read-only (get-student-enrollment (student-identifier (buff 32)) (institution principal))
  (map-get? student-achievements { student-identifier: student-identifier, institution: institution })
)

(define-read-only (is-accredited-institution (institution principal))
  (match (map-get? accredited-institutions { institution: institution })
    institution-data (and (get is-recognized institution-data) 
                         (< (- stacks-block-height (get last-review institution-data)) (var-get credential-validity-period)))
    false
  )
)

(define-read-only (get-institution-profile (institution principal))
  (map-get? accredited-institutions { institution: institution })
)

(define-read-only (has-student-enrollment (student-identifier (buff 32)) (institution principal))
  (match (map-get? student-achievements { student-identifier: student-identifier, institution: institution })
    enrollment-data (get enrollment-status enrollment-data)
    false
  )
)

(define-read-only (get-milestone-count (credential-id uint))
  (match (map-get? academic-credentials { credential-id: credential-id })
    credential-data (get verification-attempts credential-data)
    u0
  )
)

(define-read-only (get-system-configuration)
  {
    is-operational: (var-get system-operational),
    next-credential-id: (var-get next-credential-id),
    minimum-accreditation-score: (var-get minimum-accreditation-score),
    validity-period: (var-get credential-validity-period)
  }
)

(define-read-only (verify-credential-authenticity (credential-id uint))
  (let ((credential-data (map-get? academic-credentials { credential-id: credential-id })))
    (match credential-data
      credential (and (> (get verification-attempts credential) u0)
                     (>= (get accreditation-level credential) (var-get minimum-accreditation-score))
                     (< (- stacks-block-height (get issue-date credential)) (var-get credential-validity-period)))
      false
    )
  )
)

(define-read-only (check-enrollment-status (student-identifier (buff 32)) (institution principal))
  (map-get? student-achievements { student-identifier: student-identifier, institution: institution })
)
