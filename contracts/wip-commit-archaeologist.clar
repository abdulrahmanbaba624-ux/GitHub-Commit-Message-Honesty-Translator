;; WIP Commit Archaeologist
;; Reconstructs developer intent from consecutive 'wip' commit messages
;; Analyzes patterns in work-in-progress commits to determine actual progress

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_INVALID_SEQUENCE (err u101))
(define-constant ERR_EMPTY_MESSAGE (err u102))
(define-constant ERR_SEQUENCE_TOO_SHORT (err u103))
(define-constant ERR_ANALYSIS_FAILED (err u104))

;; Data variables
(define-data-var analysis-counter uint u0)
(define-data-var total-wip-sequences uint u0)

;; Data maps
(define-map commit-analyses
  uint
  {
    sequence-id: uint,
    commit-count: uint,
    analysis-score: uint,
    intent-level: (string-ascii 20),
    timestamp: uint,
    analyzer: principal
  }
)

(define-map wip-patterns
  (string-ascii 50)
  {
    occurrences: uint,
    confidence-score: uint,
    likely-intent: (string-ascii 100)
  }
)

(define-map user-statistics
  principal
  {
    total-analyses: uint,
    total-wip-detected: uint,
    average-score: uint,
    last-analysis: uint
  }
)

;; Private functions
(define-private (calculate-intent-score (commit-count uint) (time-gap uint))
  (let
    (
      (base-score (* commit-count u10))
      (time-penalty (/ time-gap u3600))
      (final-score (if (> base-score time-penalty)
                      (- base-score time-penalty)
                      u1))
    )
    final-score
  )
)

(define-private (determine-intent-level (score uint))
  (if (>= score u80)
    "critical-feature"
    (if (>= score u50)
      "major-bugfix"
      (if (>= score u30)
        "minor-update"
        (if (>= score u15)
          "refactoring"
          "experimentation"))))
)

(define-private (is-wip-message (message (string-ascii 100)))
  (or
    (is-eq message "wip")
    (is-eq message "WIP")
    (is-eq message "work in progress")
    (is-eq message "temp")
    (is-eq message "save")
    (is-eq message "checkpoint")
  )
)

(define-private (calculate-confidence (commit-count uint))
  (let
    (
      (base-confidence u50)
      (count-bonus (* commit-count u5))
      (total (+ base-confidence count-bonus))
    )
    (if (> total u100) u100 total)
  )
)

(define-private (update-user-stats (user principal) (wip-count uint) (score uint))
  (let
    (
      (current-stats (default-to
        {total-analyses: u0, total-wip-detected: u0, average-score: u0, last-analysis: u0}
        (map-get? user-statistics user)))
      (new-total-analyses (+ (get total-analyses current-stats) u1))
      (new-total-wip (+ (get total-wip-detected current-stats) wip-count))
      (new-avg-score (/ (+ (* (get average-score current-stats) (get total-analyses current-stats)) score)
                        new-total-analyses))
    )
    (map-set user-statistics user
      {
        total-analyses: new-total-analyses,
        total-wip-detected: new-total-wip,
        average-score: new-avg-score,
        last-analysis: stacks-block-height
      }
    )
  )
)

;; Public read-only functions
(define-read-only (get-analysis (analysis-id uint))
  (ok (map-get? commit-analyses analysis-id))
)

(define-read-only (get-pattern-data (pattern (string-ascii 50)))
  (ok (map-get? wip-patterns pattern))
)

(define-read-only (get-user-stats (user principal))
  (ok (map-get? user-statistics user))
)

(define-read-only (get-analysis-counter)
  (ok (var-get analysis-counter))
)

(define-read-only (get-total-sequences)
  (ok (var-get total-wip-sequences))
)

(define-read-only (estimate-intent (commit-count uint) (hours-elapsed uint))
  (let
    (
      (time-in-seconds (* hours-elapsed u3600))
      (score (calculate-intent-score commit-count time-in-seconds))
      (intent (determine-intent-level score))
      (confidence (calculate-confidence commit-count))
    )
    (ok {
      estimated-score: score,
      intent-level: intent,
      confidence: confidence
    })
  )
)

;; Public functions
(define-public (analyze-wip-sequence (commit-count uint) (time-gap uint) (final-message (string-ascii 100)))
  (let
    (
      (current-id (var-get analysis-counter))
      (score (calculate-intent-score commit-count time-gap))
      (intent (determine-intent-level score))
      (is-meaningful (> commit-count u2))
    )
    (asserts! (> commit-count u0) ERR_SEQUENCE_TOO_SHORT)
    (asserts! (> (len final-message) u0) ERR_EMPTY_MESSAGE)
    
    (map-set commit-analyses current-id
      {
        sequence-id: current-id,
        commit-count: commit-count,
        analysis-score: score,
        intent-level: intent,
        timestamp: stacks-block-height,
        analyzer: tx-sender
      }
    )
    
    (update-user-stats tx-sender commit-count score)
    (var-set analysis-counter (+ current-id u1))
    (var-set total-wip-sequences (+ (var-get total-wip-sequences) u1))
    
    (ok {
      analysis-id: current-id,
      score: score,
      intent: intent,
      meaningful: is-meaningful
    })
  )
)

(define-public (register-pattern (pattern (string-ascii 50)) (intent (string-ascii 100)))
  (let
    (
      (existing (map-get? wip-patterns pattern))
      (default-data {occurrences: u0, confidence-score: u0, likely-intent: ""})
      (current-data (default-to default-data existing))
      (current-count (get occurrences current-data))
      (new-count (+ current-count u1))
      (new-confidence (calculate-confidence new-count))
    )
    (map-set wip-patterns pattern
      {
        occurrences: new-count,
        confidence-score: new-confidence,
        likely-intent: intent
      }
    )
    (ok new-count)
  )
)

(define-public (batch-analyze (sequences (list 10 {count: uint, gap: uint})))
  (let
    (
      (results (map analyze-sequence-item sequences))
    )
    (ok results)
  )
)

(define-private (analyze-sequence-item (item {count: uint, gap: uint}))
  (let
    (
      (score (calculate-intent-score (get count item) (get gap item)))
      (intent (determine-intent-level score))
    )
    {score: score, intent: intent}
  )
)

;; Administrative functions
(define-public (reset-counter)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (var-set analysis-counter u0)
    (var-set total-wip-sequences u0)
    (ok true)
  )
)


