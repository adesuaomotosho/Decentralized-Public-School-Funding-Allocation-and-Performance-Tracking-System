;; Student Achievement Outcomes Contract
;; Tracks academic performance, test scores, and educational outcomes

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u400))
(define-constant ERR-INVALID-SCORE (err u401))
(define-constant ERR-STUDENT-NOT-FOUND (err u402))
(define-constant ERR-INVALID-GRADE (err u403))
(define-constant ERR-INVALID-DATE (err u404))

;; Data Variables
(define-data-var current-academic-year uint u2024)
(define-data-var min-test-score uint u0)
(define-data-var max-test-score uint u100)
(define-data-var contract-paused bool false)

;; Data Maps
(define-map students
  { student-id: uint }
  {
    school-id: uint,
    grade-level: uint,
    enrollment-date: uint,
    demographic-group: (string-ascii 30),
    special-programs: (list 5 (string-ascii 20))
  }
)

(define-map test-scores
  { student-id: uint, test-type: (string-ascii 30), academic-year: uint }
  {
    subject: (string-ascii 20),
    raw-score: uint,
    scaled-score: uint,
    percentile-rank: uint,
    proficiency-level: (string-ascii 20),
    test-date: uint
  }
)

(define-map academic-progress
  { student-id: uint, subject: (string-ascii 20), academic-year: uint }
  {
    beginning-score: uint,
    mid-year-score: uint,
    end-year-score: uint,
    growth-target: uint,
    growth-achieved: uint,
    on-track: bool
  }
)

(define-map graduation-tracking
  { student-id: uint }
  {
    expected-graduation-year: uint,
    credits-earned: uint,
    credits-required: uint,
    gpa: uint,
    on-track-to-graduate: bool,
    college-ready: bool
  }
)

(define-map school-performance
  { school-id: uint, academic-year: uint }
  {
    total-students-tested: uint,
    proficient-students: uint,
    proficiency-rate: uint,
    average-growth: uint,
    achievement-gap: uint,
    performance-rating: (string-ascii 20)
  }
)

(define-map achievement-gaps
  { school-id: uint, demographic-comparison: (string-ascii 50), academic-year: uint }
  {
    group-a-performance: uint,
    group-b-performance: uint,
    gap-size: uint,
    gap-trend: (string-ascii 20),
    intervention-needed: bool
  }
)

;; Public Functions

;; Register student for achievement tracking
(define-public (register-student
  (student-id uint)
  (school-id uint)
  (grade-level uint)
  (demographic-group (string-ascii 30))
  (special-programs (list 5 (string-ascii 20))))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= grade-level u1) (<= grade-level u12)) ERR-INVALID-GRADE)

    (map-set students
      { student-id: student-id }
      {
        school-id: school-id,
        grade-level: grade-level,
        enrollment-date: block-height,
        demographic-group: demographic-group,
        special-programs: special-programs
      }
    )
    (ok student-id)
  )
)

;; Record test scores
(define-public (record-test-score
  (student-id uint)
  (test-type (string-ascii 30))
  (subject (string-ascii 20))
  (raw-score uint)
  (scaled-score uint)
  (percentile-rank uint)
  (proficiency-level (string-ascii 20)))
  (let
    (
      (current-year (var-get current-academic-year))
      (min-score (var-get min-test-score))
      (max-score (var-get max-test-score))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (map-get? students { student-id: student-id })) ERR-STUDENT-NOT-FOUND)
    (asserts! (and (>= raw-score min-score) (<= raw-score max-score)) ERR-INVALID-SCORE)
    (asserts! (and (>= scaled-score min-score) (<= scaled-score max-score)) ERR-INVALID-SCORE)
    (asserts! (and (>= percentile-rank u1) (<= percentile-rank u99)) ERR-INVALID-SCORE)

    (map-set test-scores
      { student-id: student-id, test-type: test-type, academic-year: current-year }
      {
        subject: subject,
        raw-score: raw-score,
        scaled-score: scaled-score,
        percentile-rank: percentile-rank,
        proficiency-level: proficiency-level,
        test-date: block-height
      }
    )
    (ok scaled-score)
  )
)

;; Track academic progress
(define-public (record-academic-progress
  (student-id uint)
  (subject (string-ascii 20))
  (beginning-score uint)
  (mid-year-score uint)
  (end-year-score uint)
  (growth-target uint))
  (let
    (
      (current-year (var-get current-academic-year))
      (growth-achieved (if (> end-year-score beginning-score) (- end-year-score beginning-score) u0))
      (on-track (>= growth-achieved growth-target))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (map-get? students { student-id: student-id })) ERR-STUDENT-NOT-FOUND)
    (asserts! (>= mid-year-score beginning-score) ERR-INVALID-SCORE)
    (asserts! (>= end-year-score mid-year-score) ERR-INVALID-SCORE)

    (map-set academic-progress
      { student-id: student-id, subject: subject, academic-year: current-year }
      {
        beginning-score: beginning-score,
        mid-year-score: mid-year-score,
        end-year-score: end-year-score,
        growth-target: growth-target,
        growth-achieved: growth-achieved,
        on-track: on-track
      }
    )
    (ok growth-achieved)
  )
)

;; Update graduation tracking
(define-public (update-graduation-tracking
  (student-id uint)
  (expected-graduation-year uint)
  (credits-earned uint)
  (credits-required uint)
  (gpa uint))
  (let
    (
      (on-track (>= credits-earned (calculate-required-credits-by-year expected-graduation-year)))
      (college-ready (and (>= gpa u300) on-track)) ;; 3.0 GPA minimum
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (map-get? students { student-id: student-id })) ERR-STUDENT-NOT-FOUND)
    (asserts! (<= credits-earned credits-required) ERR-INVALID-SCORE)
    (asserts! (<= gpa u400) ERR-INVALID-SCORE) ;; Max 4.0 GPA

    (map-set graduation-tracking
      { student-id: student-id }
      {
        expected-graduation-year: expected-graduation-year,
        credits-earned: credits-earned,
        credits-required: credits-required,
        gpa: gpa,
        on-track-to-graduate: on-track,
        college-ready: college-ready
      }
    )
    (ok gpa)
  )
)

;; Calculate school performance metrics
(define-public (calculate-school-performance
  (school-id uint)
  (total-students-tested uint)
  (proficient-students uint)
  (average-growth uint))
  (let
    (
      (current-year (var-get current-academic-year))
      (proficiency-rate (if (> total-students-tested u0) (/ (* proficient-students u100) total-students-tested) u0))
      (performance-rating (determine-performance-rating proficiency-rate average-growth))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (>= proficient-students u0) ERR-INVALID-SCORE)
    (asserts! (<= proficient-students total-students-tested) ERR-INVALID-SCORE)

    (map-set school-performance
      { school-id: school-id, academic-year: current-year }
      {
        total-students-tested: total-students-tested,
        proficient-students: proficient-students,
        proficiency-rate: proficiency-rate,
        average-growth: average-growth,
        achievement-gap: u0, ;; To be calculated separately
        performance-rating: performance-rating
      }
    )
    (ok proficiency-rate)
  )
)

;; Track achievement gaps
(define-public (record-achievement-gap
  (school-id uint)
  (demographic-comparison (string-ascii 50))
  (group-a-performance uint)
  (group-b-performance uint))
  (let
    (
      (current-year (var-get current-academic-year))
      (gap-size (if (> group-a-performance group-b-performance)
                   (- group-a-performance group-b-performance)
                   (- group-b-performance group-a-performance)))
      (intervention-needed (> gap-size u15)) ;; Gap > 15 points needs intervention
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (<= group-a-performance u100) ERR-INVALID-SCORE)
    (asserts! (<= group-b-performance u100) ERR-INVALID-SCORE)

    (map-set achievement-gaps
      { school-id: school-id, demographic-comparison: demographic-comparison, academic-year: current-year }
      {
        group-a-performance: group-a-performance,
        group-b-performance: group-b-performance,
        gap-size: gap-size,
        gap-trend: "stable", ;; Would need historical data to determine trend
        intervention-needed: intervention-needed
      }
    )
    (ok gap-size)
  )
)

;; Update academic year
(define-public (update-academic-year (new-year uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> new-year (var-get current-academic-year)) ERR-INVALID-DATE)
    (var-set current-academic-year new-year)
    (ok new-year)
  )
)

;; Emergency pause
(define-public (toggle-pause)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set contract-paused (not (var-get contract-paused)))
    (ok (var-get contract-paused))
  )
)

;; Read-only Functions

;; Get student information
(define-read-only (get-student (student-id uint))
  (map-get? students { student-id: student-id })
)

;; Get test scores
(define-read-only (get-test-scores (student-id uint) (test-type (string-ascii 30)) (academic-year uint))
  (map-get? test-scores { student-id: student-id, test-type: test-type, academic-year: academic-year })
)

;; Get academic progress
(define-read-only (get-academic-progress (student-id uint) (subject (string-ascii 20)) (academic-year uint))
  (map-get? academic-progress { student-id: student-id, subject: subject, academic-year: academic-year })
)

;; Get graduation tracking
(define-read-only (get-graduation-tracking (student-id uint))
  (map-get? graduation-tracking { student-id: student-id })
)

;; Get school performance
(define-read-only (get-school-performance (school-id uint) (academic-year uint))
  (map-get? school-performance { school-id: school-id, academic-year: academic-year })
)

;; Get achievement gap data
(define-read-only (get-achievement-gap (school-id uint) (demographic-comparison (string-ascii 50)) (academic-year uint))
  (map-get? achievement-gaps { school-id: school-id, demographic-comparison: demographic-comparison, academic-year: academic-year })
)

;; Get current academic year
(define-read-only (get-current-academic-year)
  (var-get current-academic-year)
)

;; Private Functions

;; Calculate required credits by year
(define-private (calculate-required-credits-by-year (graduation-year uint))
  (let
    (
      (current-year (var-get current-academic-year))
      (years-remaining (if (> graduation-year current-year) (- graduation-year current-year) u1))
    )
    ;; Assuming 24 total credits needed, distributed over 4 years
    (- u24 (* years-remaining u6))
  )
)

;; Determine performance rating
(define-private (determine-performance-rating (proficiency-rate uint) (growth uint))
  (if (and (>= proficiency-rate u80) (>= growth u75))
    "excellent"
    (if (and (>= proficiency-rate u60) (>= growth u50))
      "good"
      (if (and (>= proficiency-rate u40) (>= growth u25))
        "needs-improvement"
        "critical"
      )
    )
  )
)
