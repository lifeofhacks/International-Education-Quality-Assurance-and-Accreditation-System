;; Curriculum Assessment Contract
;; Handles course evaluation, learning outcomes assessment, and curriculum quality metrics

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u300))
(define-constant ERR-CURRICULUM-EXISTS (err u301))
(define-constant ERR-CURRICULUM-NOT-FOUND (err u302))
(define-constant ERR-COURSE-NOT-FOUND (err u303))
(define-constant ERR-INVALID-STATUS (err u304))
(define-constant ERR-INVALID-RATING (err u305))
(define-constant ERR-INVALID-INPUT (err u306))
(define-constant ERR-ASSESSMENT-EXISTS (err u307))

;; Data Variables
(define-data-var next-curriculum-id uint u1)
(define-data-var next-course-id uint u1)
(define-data-var next-assessment-id uint u1)

;; Data Maps
(define-map curriculum-programs
  { curriculum-id: uint }
  {
    program-name: (string-ascii 100),
    institution-id: uint,
    department: (string-ascii 100),
    degree-level: (string-ascii 50),
    duration-years: uint,
    total-credits: uint,
    accreditation-body: (string-ascii 100),
    program-coordinator: principal,
    created-at: uint,
    updated-at: uint,
    status: (string-ascii 20)
  }
)

(define-map courses
  { course-id: uint }
  {
    curriculum-id: uint,
    course-code: (string-ascii 20),
    course-name: (string-ascii 100),
    credits: uint,
    semester: uint,
    prerequisites: (string-ascii 200),
    learning-objectives: (string-ascii 500),
    assessment-methods: (string-ascii 300),
    faculty-id: uint,
    created-at: uint,
    updated-at: uint
  }
)

(define-map learning-outcomes
  { curriculum-id: uint, outcome-id: (string-ascii 20) }
  {
    outcome-description: (string-ascii 300),
    outcome-category: (string-ascii 50),
    assessment-criteria: (string-ascii 400),
    target-proficiency: uint,
    current-achievement: uint,
    last-assessed: uint,
    assessor: principal
  }
)

(define-map curriculum-assessments
  { assessment-id: uint }
  {
    curriculum-id: uint,
    assessment-type: (string-ascii 50),
    assessor: principal,
    assessment-date: uint,
    overall-quality: uint,
    content-relevance: uint,
    industry-alignment: uint,
    learning-effectiveness: uint,
    resource-adequacy: uint,
    recommendations: (string-ascii 500),
    improvement-areas: (string-ascii 400),
    strengths: (string-ascii 400)
  }
)

(define-map course-evaluations
  { course-id: uint, evaluator: principal }
  {
    content-quality: uint,
    teaching-effectiveness: uint,
    assessment-fairness: uint,
    workload-appropriateness: uint,
    resource-availability: uint,
    overall-satisfaction: uint,
    feedback: (string-ascii 500),
    evaluation-date: uint,
    evaluator-type: (string-ascii 20)
  }
)

(define-map improvement-plans
  { curriculum-id: uint, plan-id: (string-ascii 20) }
  {
    improvement-area: (string-ascii 100),
    current-state: (string-ascii 300),
    target-state: (string-ascii 300),
    action-items: (string-ascii 500),
    timeline: uint,
    responsible-party: principal,
    priority-level: uint,
    status: (string-ascii 20),
    created-at: uint
  }
)

(define-map authorized-assessors
  { assessor: principal }
  { authorized: bool, organization: (string-ascii 100), specialization: (string-ascii 100) }
)

;; Authorization Functions
(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

(define-private (is-program-coordinator (curriculum-id uint))
  (match (map-get? curriculum-programs { curriculum-id: curriculum-id })
    program (is-eq tx-sender (get program-coordinator program))
    false
  )
)

(define-private (is-authorized-assessor)
  (default-to false (get authorized (map-get? authorized-assessors { assessor: tx-sender })))
)

;; Public Functions

;; Create curriculum program
(define-public (create-curriculum-program
  (program-name (string-ascii 100))
  (institution-id uint)
  (department (string-ascii 100))
  (degree-level (string-ascii 50))
  (duration-years uint)
  (total-credits uint)
  (accreditation-body (string-ascii 100))
)
  (let ((curriculum-id (var-get next-curriculum-id)))
    (asserts! (> (len program-name) u0) ERR-INVALID-INPUT)
    (asserts! (> institution-id u0) ERR-INVALID-INPUT)
    (asserts! (> duration-years u0) ERR-INVALID-INPUT)
    (asserts! (<= duration-years u10) ERR-INVALID-INPUT)
    (asserts! (> total-credits u0) ERR-INVALID-INPUT)
    (asserts! (<= total-credits u300) ERR-INVALID-INPUT)

    (map-set curriculum-programs
      { curriculum-id: curriculum-id }
      {
        program-name: program-name,
        institution-id: institution-id,
        department: department,
        degree-level: degree-level,
        duration-years: duration-years,
        total-credits: total-credits,
        accreditation-body: accreditation-body,
        program-coordinator: tx-sender,
        created-at: block-height,
        updated-at: block-height,
        status: "active"
      }
    )

    (var-set next-curriculum-id (+ curriculum-id u1))
    (ok curriculum-id)
  )
)

;; Add course to curriculum
(define-public (add-course
  (curriculum-id uint)
  (course-code (string-ascii 20))
  (course-name (string-ascii 100))
  (credits uint)
  (semester uint)
  (prerequisites (string-ascii 200))
  (learning-objectives (string-ascii 500))
  (assessment-methods (string-ascii 300))
  (faculty-id uint)
)
  (let ((course-id (var-get next-course-id)))
    (asserts! (is-program-coordinator curriculum-id) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (map-get? curriculum-programs { curriculum-id: curriculum-id })) ERR-CURRICULUM-NOT-FOUND)
    (asserts! (> (len course-code) u0) ERR-INVALID-INPUT)
    (asserts! (> (len course-name) u0) ERR-INVALID-INPUT)
    (asserts! (> credits u0) ERR-INVALID-INPUT)
    (asserts! (<= credits u10) ERR-INVALID-INPUT)
    (asserts! (> semester u0) ERR-INVALID-INPUT)
    (asserts! (<= semester u12) ERR-INVALID-INPUT)

    (map-set courses
      { course-id: course-id }
      {
        curriculum-id: curriculum-id,
        course-code: course-code,
        course-name: course-name,
        credits: credits,
        semester: semester,
        prerequisites: prerequisites,
        learning-objectives: learning-objectives,
        assessment-methods: assessment-methods,
        faculty-id: faculty-id,
        created-at: block-height,
        updated-at: block-height
      }
    )

    (var-set next-course-id (+ course-id u1))
    (ok course-id)
  )
)

;; Define learning outcome
(define-public (define-learning-outcome
  (curriculum-id uint)
  (outcome-id (string-ascii 20))
  (outcome-description (string-ascii 300))
  (outcome-category (string-ascii 50))
  (assessment-criteria (string-ascii 400))
  (target-proficiency uint)
)
  (begin
    (asserts! (is-program-coordinator curriculum-id) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (map-get? curriculum-programs { curriculum-id: curriculum-id })) ERR-CURRICULUM-NOT-FOUND)
    (asserts! (> (len outcome-description) u0) ERR-INVALID-INPUT)
    (asserts! (<= target-proficiency u100) ERR-INVALID-INPUT)
    (asserts! (> target-proficiency u0) ERR-INVALID-INPUT)

    (map-set learning-outcomes
      { curriculum-id: curriculum-id, outcome-id: outcome-id }
      {
        outcome-description: outcome-description,
        outcome-category: outcome-category,
        assessment-criteria: assessment-criteria,
        target-proficiency: target-proficiency,
        current-achievement: u0,
        last-assessed: u0,
        assessor: tx-sender
      }
    )
    (ok true)
  )
)

;; Assess learning outcome
(define-public (assess-learning-outcome
  (curriculum-id uint)
  (outcome-id (string-ascii 20))
  (current-achievement uint)
)
  (let ((outcome (unwrap! (map-get? learning-outcomes { curriculum-id: curriculum-id, outcome-id: outcome-id }) ERR-CURRICULUM-NOT-FOUND)))
    (asserts! (is-authorized-assessor) ERR-NOT-AUTHORIZED)
    (asserts! (<= current-achievement u100) ERR-INVALID-INPUT)

    (map-set learning-outcomes
      { curriculum-id: curriculum-id, outcome-id: outcome-id }
      (merge outcome {
        current-achievement: current-achievement,
        last-assessed: block-height,
        assessor: tx-sender
      })
    )
    (ok true)
  )
)

;; Conduct curriculum assessment
(define-public (conduct-curriculum-assessment
  (curriculum-id uint)
  (assessment-type (string-ascii 50))
  (overall-quality uint)
  (content-relevance uint)
  (industry-alignment uint)
  (learning-effectiveness uint)
  (resource-adequacy uint)
  (recommendations (string-ascii 500))
  (improvement-areas (string-ascii 400))
  (strengths (string-ascii 400))
)
  (let ((assessment-id (var-get next-assessment-id)))
    (asserts! (is-authorized-assessor) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (map-get? curriculum-programs { curriculum-id: curriculum-id })) ERR-CURRICULUM-NOT-FOUND)
    (asserts! (<= overall-quality u100) ERR-INVALID-RATING)
    (asserts! (<= content-relevance u100) ERR-INVALID-RATING)
    (asserts! (<= industry-alignment u100) ERR-INVALID-RATING)
    (asserts! (<= learning-effectiveness u100) ERR-INVALID-RATING)
    (asserts! (<= resource-adequacy u100) ERR-INVALID-RATING)
    (asserts! (> overall-quality u0) ERR-INVALID-RATING)

    (map-set curriculum-assessments
      { assessment-id: assessment-id }
      {
        curriculum-id: curriculum-id,
        assessment-type: assessment-type,
        assessor: tx-sender,
        assessment-date: block-height,
        overall-quality: overall-quality,
        content-relevance: content-relevance,
        industry-alignment: industry-alignment,
        learning-effectiveness: learning-effectiveness,
        resource-adequacy: resource-adequacy,
        recommendations: recommendations,
        improvement-areas: improvement-areas,
        strengths: strengths
      }
    )

    (var-set next-assessment-id (+ assessment-id u1))
    (ok assessment-id)
  )
)

;; Evaluate course
(define-public (evaluate-course
  (course-id uint)
  (content-quality uint)
  (teaching-effectiveness uint)
  (assessment-fairness uint)
  (workload-appropriateness uint)
  (resource-availability uint)
  (overall-satisfaction uint)
  (feedback (string-ascii 500))
  (evaluator-type (string-ascii 20))
)
  (begin
    (asserts! (is-some (map-get? courses { course-id: course-id })) ERR-COURSE-NOT-FOUND)
    (asserts! (<= content-quality u5) ERR-INVALID-RATING)
    (asserts! (<= teaching-effectiveness u5) ERR-INVALID-RATING)
    (asserts! (<= assessment-fairness u5) ERR-INVALID-RATING)
    (asserts! (<= workload-appropriateness u5) ERR-INVALID-RATING)
    (asserts! (<= resource-availability u5) ERR-INVALID-RATING)
    (asserts! (<= overall-satisfaction u5) ERR-INVALID-RATING)
    (asserts! (> overall-satisfaction u0) ERR-INVALID-RATING)

    (map-set course-evaluations
      { course-id: course-id, evaluator: tx-sender }
      {
        content-quality: content-quality,
        teaching-effectiveness: teaching-effectiveness,
        assessment-fairness: assessment-fairness,
        workload-appropriateness: workload-appropriateness,
        resource-availability: resource-availability,
        overall-satisfaction: overall-satisfaction,
        feedback: feedback,
        evaluation-date: block-height,
        evaluator-type: evaluator-type
      }
    )
    (ok true)
  )
)

;; Create improvement plan
(define-public (create-improvement-plan
  (curriculum-id uint)
  (plan-id (string-ascii 20))
  (improvement-area (string-ascii 100))
  (current-state (string-ascii 300))
  (target-state (string-ascii 300))
  (action-items (string-ascii 500))
  (timeline uint)
  (responsible-party principal)
  (priority-level uint)
)
  (begin
    (asserts! (is-program-coordinator curriculum-id) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (map-get? curriculum-programs { curriculum-id: curriculum-id })) ERR-CURRICULUM-NOT-FOUND)
    (asserts! (> (len improvement-area) u0) ERR-INVALID-INPUT)
    (asserts! (<= priority-level u5) ERR-INVALID-INPUT)
    (asserts! (> priority-level u0) ERR-INVALID-INPUT)
    (asserts! (> timeline u0) ERR-INVALID-INPUT)

    (map-set improvement-plans
      { curriculum-id: curriculum-id, plan-id: plan-id }
      {
        improvement-area: improvement-area,
        current-state: current-state,
        target-state: target-state,
        action-items: action-items,
        timeline: timeline,
        responsible-party: responsible-party,
        priority-level: priority-level,
        status: "planned",
        created-at: block-height
      }
    )
    (ok true)
  )
)

;; Authorize assessor (only contract owner)
(define-public (authorize-assessor (assessor principal) (organization (string-ascii 100)) (specialization (string-ascii 100)))
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (map-set authorized-assessors
      { assessor: assessor }
      { authorized: true, organization: organization, specialization: specialization }
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get curriculum program
(define-read-only (get-curriculum-program (curriculum-id uint))
  (map-get? curriculum-programs { curriculum-id: curriculum-id })
)

;; Get course
(define-read-only (get-course (course-id uint))
  (map-get? courses { course-id: course-id })
)

;; Get learning outcome
(define-read-only (get-learning-outcome (curriculum-id uint) (outcome-id (string-ascii 20)))
  (map-get? learning-outcomes { curriculum-id: curriculum-id, outcome-id: outcome-id })
)

;; Get curriculum assessment
(define-read-only (get-curriculum-assessment (assessment-id uint))
  (map-get? curriculum-assessments { assessment-id: assessment-id })
)

;; Get course evaluation
(define-read-only (get-course-evaluation (course-id uint) (evaluator principal))
  (map-get? course-evaluations { course-id: course-id, evaluator: evaluator })
)

;; Get improvement plan
(define-read-only (get-improvement-plan (curriculum-id uint) (plan-id (string-ascii 20)))
  (map-get? improvement-plans { curriculum-id: curriculum-id, plan-id: plan-id })
)

;; Check if assessor is authorized
(define-read-only (is-assessor-authorized (assessor principal))
  (default-to false (get authorized (map-get? authorized-assessors { assessor: assessor })))
)

;; Get next curriculum ID
(define-read-only (get-next-curriculum-id)
  (var-get next-curriculum-id)
)

;; Get next course ID
(define-read-only (get-next-course-id)
  (var-get next-course-id)
)

;; Get next assessment ID
(define-read-only (get-next-assessment-id)
  (var-get next-assessment-id)
)
