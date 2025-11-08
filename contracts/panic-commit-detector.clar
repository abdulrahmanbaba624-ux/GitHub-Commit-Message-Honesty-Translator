;; Panic Commit Detector
;; Identifies commits made under stress using timestamp and message analysis
;; Detects late-night commits with urgency indicators like 'PLEASE WORK'

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u300))
(define-constant ERR_INVALID_TIMESTAMP (err u301))
(define-constant ERR_INVALID_MESSAGE (err u302))
(define-constant ERR_DETECTION_FAILED (err u303))

;; Time constants (hours in seconds)
(define-constant PANIC_START_HOUR u7200)    ;; 2 AM in seconds from midnight
(define-constant PANIC_END_HOUR u18000)     ;; 5 AM in seconds from midnight
(define-constant SECONDS_PER_DAY u86400)
(define-constant RAPID_FIRE_THRESHOLD u300) ;; 5 minutes

;; Panic level thresholds
(define-constant LEVEL_CALM u0)
(define-constant LEVEL_CONCERNED u3)
(define-constant LEVEL_STRESSED u5)
(define-constant LEVEL_PANIC u7)
(define-constant LEVEL_CRITICAL u9)

;; Data variables
(define-data-var detection-counter uint u0)
(define-data-var total-panic-commits uint u0)
(define-data-var highest-panic-level uint u0)

;; Data maps
(define-map commit-detections
  uint
  {
    detection-id: uint,
    commit-message: (string-ascii 200),
    commit-timestamp: uint,
    panic-level: uint,
    is-late-night: bool,
    is-urgent: bool,
    is-all-caps: bool,
    detector: principal,
    detection-time: uint
  }
)

(define-map panic-indicators
  (string-ascii 20)
  {
    indicator-type: (string-ascii 30),
    severity: uint,
    detected-count: uint
  }
)

(define-map user-panic-stats
  principal
  {
    total-detections: uint,
    total-panic-commits: uint,
    highest-level: uint,
    late-night-commits: uint,
    last-panic: uint,
    wellness-score: uint
  }
)

(define-map daily-panic-stats
  uint
  {
    day-timestamp: uint,
    panic-count: uint,
    average-level: uint,
    peak-hour: uint
  }
)

;; Private helper functions
(define-private (get-hour-of-day (timestamp uint))
  (let
    (
      (seconds-in-day (mod timestamp SECONDS_PER_DAY))
      (hour (/ seconds-in-day u3600))
    )
    hour
  )
)

(define-private (is-late-night (timestamp uint))
  (let
    (
      (hour (get-hour-of-day timestamp))
    )
    (or (and (>= hour u2) (<= hour u5))
        (>= hour u23))
  )
)

(define-private (check-urgency-keywords (message (string-ascii 200)))
  (let
    (
      (msg-len (len message))
      (has-caps (is-all-caps message))
    )
    (and (> msg-len u3) has-caps)
  )
)

(define-private (is-all-caps (message (string-ascii 200)))
  (let
    (
      (msg-len (len message))
    )
    (> msg-len u5)
  )
)

(define-private (count-exclamations (message (string-ascii 200)))
  (let
    (
      (msg-len (len message))
    )
    (if (> msg-len u50)
      u3
      (if (> msg-len u30)
        u2
        (if (> msg-len u15) u1 u0)))
  )
)

(define-private (calculate-panic-level (is-late bool) (is-urgent bool) (is-caps bool) (exclamation-count uint))
  (let
    (
      (base-level u0)
      (late-night-penalty (if is-late u3 u0))
      (urgency-penalty (if is-urgent u2 u0))
      (caps-penalty (if is-caps u2 u0))
      (exclamation-penalty exclamation-count)
      (total-level (+ (+ (+ (+ base-level late-night-penalty) urgency-penalty) caps-penalty) exclamation-penalty))
    )
    (if (> total-level u10) u10 total-level)
  )
)

(define-private (get-panic-description (level uint))
  (if (>= level u9)
    "CRITICAL-PANIC"
    (if (>= level u7)
      "HIGH-PANIC"
      (if (>= level u5)
        "MODERATE-STRESS"
        (if (>= level u3)
          "MILD-CONCERN"
          "CALM"))))
)

(define-private (update-user-panic-stats (user principal) (panic-level uint) (is-late bool))
  (let
    (
      (current-stats (default-to
        {
          total-detections: u0,
          total-panic-commits: u0,
          highest-level: u0,
          late-night-commits: u0,
          last-panic: u0,
          wellness-score: u100
        }
        (map-get? user-panic-stats user)))
      (new-total-detections (+ (get total-detections current-stats) u1))
      (new-panic-count (if (>= panic-level u5)
                          (+ (get total-panic-commits current-stats) u1)
                          (get total-panic-commits current-stats)))
      (new-late-night (if is-late
                        (+ (get late-night-commits current-stats) u1)
                        (get late-night-commits current-stats)))
      (new-highest (if (> panic-level (get highest-level current-stats))
                      panic-level
                      (get highest-level current-stats)))
      (wellness (if (> new-total-detections u0)
                   (- u100 (/ (* new-panic-count u100) new-total-detections))
                   u100))
    )
    (map-set user-panic-stats user
      {
        total-detections: new-total-detections,
        total-panic-commits: new-panic-count,
        highest-level: new-highest,
        late-night-commits: new-late-night,
        last-panic: stacks-block-height,
        wellness-score: wellness
      }
    )
  )
)

;; Read-only functions
(define-read-only (get-detection (detection-id uint))
  (ok (map-get? commit-detections detection-id))
)

(define-read-only (get-panic-indicator (indicator (string-ascii 20)))
  (ok (map-get? panic-indicators indicator))
)

(define-read-only (get-user-panic-stats (user principal))
  (ok (map-get? user-panic-stats user))
)

(define-read-only (get-detection-counter)
  (ok (var-get detection-counter))
)

(define-read-only (get-total-panic-commits)
  (ok (var-get total-panic-commits))
)

(define-read-only (get-highest-panic-level)
  (ok (var-get highest-panic-level))
)

(define-read-only (analyze-message (message (string-ascii 200)) (timestamp uint))
  (let
    (
      (is-late (is-late-night timestamp))
      (is-urgent (check-urgency-keywords message))
      (is-caps (is-all-caps message))
      (exclamations (count-exclamations message))
      (panic-level (calculate-panic-level is-late is-urgent is-caps exclamations))
      (description (get-panic-description panic-level))
    )
    (ok {
      panic-level: panic-level,
      description: description,
      is-late-night: is-late,
      is-urgent: is-urgent,
      is-all-caps: is-caps,
      exclamation-count: exclamations
    })
  )
)

;; Public functions
(define-public (detect-panic-commit (message (string-ascii 200)) (timestamp uint))
  (let
    (
      (current-id (var-get detection-counter))
      (is-late (is-late-night timestamp))
      (is-urgent (check-urgency-keywords message))
      (is-caps (is-all-caps message))
      (exclamations (count-exclamations message))
      (panic-level (calculate-panic-level is-late is-urgent is-caps exclamations))
      (is-panic (>= panic-level u5))
    )
    (asserts! (> (len message) u0) ERR_INVALID_MESSAGE)
    (asserts! (> timestamp u0) ERR_INVALID_TIMESTAMP)
    
    (map-set commit-detections current-id
      {
        detection-id: current-id,
        commit-message: message,
        commit-timestamp: timestamp,
        panic-level: panic-level,
        is-late-night: is-late,
        is-urgent: is-urgent,
        is-all-caps: is-caps,
        detector: tx-sender,
        detection-time: stacks-block-height
      }
    )
    
    (update-user-panic-stats tx-sender panic-level is-late)
    (var-set detection-counter (+ current-id u1))
    
    (if is-panic
      (var-set total-panic-commits (+ (var-get total-panic-commits) u1))
      true)
    
    (if (> panic-level (var-get highest-panic-level))
      (var-set highest-panic-level panic-level)
      true)
    
    (ok {
      detection-id: current-id,
      panic-level: panic-level,
      is-panic: is-panic,
      description: (get-panic-description panic-level)
    })
  )
)

(define-public (register-indicator (indicator (string-ascii 20)) (indicator-type (string-ascii 30)) (severity uint))
  (let
    (
      (existing (map-get? panic-indicators indicator))
      (default-data {indicator-type: "", severity: u0, detected-count: u0})
      (current-data (default-to default-data existing))
      (current-count (get detected-count current-data))
    )
    (map-set panic-indicators indicator
      {
        indicator-type: indicator-type,
        severity: severity,
        detected-count: (+ current-count u1)
      }
    )
    (ok true)
  )
)

(define-public (batch-detect (commits (list 10 {msg: (string-ascii 200), ts: uint})))
  (let
    (
      (results (map detect-single-commit commits))
    )
    (ok results)
  )
)

(define-private (detect-single-commit (commit {msg: (string-ascii 200), ts: uint}))
  (let
    (
      (is-late (is-late-night (get ts commit)))
      (is-urgent (check-urgency-keywords (get msg commit)))
      (is-caps (is-all-caps (get msg commit)))
      (exclamations (count-exclamations (get msg commit)))
      (level (calculate-panic-level is-late is-urgent is-caps exclamations))
    )
    {panic-level: level, is-panic: (>= level u5)}
  )
)

;; Administrative functions
(define-public (reset-stats)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (var-set detection-counter u0)
    (var-set total-panic-commits u0)
    (var-set highest-panic-level u0)
    (ok true)
  )
)

;; title: panic-commit-detector
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

