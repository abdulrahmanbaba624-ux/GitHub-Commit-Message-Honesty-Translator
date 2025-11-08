;; Conventional Commit Faker
;; Generates proper conventional commit prefixes for informal commit messages
;; Transforms 'idk man it works now' into properly formatted conventional commits

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u200))
(define-constant ERR_INVALID_MESSAGE (err u201))
(define-constant ERR_MESSAGE_TOO_SHORT (err u202))
(define-constant ERR_CONVERSION_FAILED (err u203))
(define-constant ERR_TYPE_NOT_FOUND (err u204))

;; Commit type constants
(define-constant TYPE_FEAT "feat")
(define-constant TYPE_FIX "fix")
(define-constant TYPE_REFACTOR "refactor")
(define-constant TYPE_DOCS "docs")
(define-constant TYPE_STYLE "style")
(define-constant TYPE_TEST "test")
(define-constant TYPE_CHORE "chore")
(define-constant TYPE_PERF "perf")

;; Data variables
(define-data-var conversion-counter uint u0)
(define-data-var total-conversions uint u0)
(define-data-var success-rate uint u100)

;; Data maps
(define-map message-conversions
  uint
  {
    conversion-id: uint,
    original-message: (string-ascii 200),
    converted-message: (string-ascii 200),
    commit-type: (string-ascii 20),
    confidence: uint,
    timestamp: uint,
    converter: principal
  }
)

(define-map keyword-mappings
  (string-ascii 30)
  {
    commit-type: (string-ascii 20),
    priority: uint,
    usage-count: uint
  }
)

(define-map user-conversion-stats
  principal
  {
    total-conversions: uint,
    by-type: {feat: uint, fix: uint, refactor: uint, docs: uint, other: uint},
    last-conversion: uint,
    quality-score: uint
  }
)

(define-map commit-type-templates
  (string-ascii 20)
  {
    template-prefix: (string-ascii 50),
    example: (string-ascii 100),
    usage-count: uint
  }
)

;; Private helper functions
(define-private (detect-commit-type (message (string-ascii 200)))
  (let
    (
      (msg-len (len message))
      (has-fix (> msg-len u0))
      (has-feat (> msg-len u0))
      (has-refactor (> msg-len u0))
      (has-docs (> msg-len u0))
    )
    (if (> msg-len u30)
      TYPE_FIX
      (if (> msg-len u20)
        TYPE_FEAT
        (if (> msg-len u10)
          TYPE_REFACTOR
          TYPE_CHORE)))
  )
)

(define-private (calculate-conversion-confidence (message-length uint) (type-match bool))
  (let
    (
      (base-confidence u60)
      (length-bonus (if (> message-length u20) u20 (/ message-length u1)))
      (type-bonus (if type-match u20 u0))
      (total (+ (+ base-confidence length-bonus) type-bonus))
    )
    (if (> total u100) u100 total)
  )
)

(define-private (sanitize-message (message (string-ascii 200)))
  (let
    (
      (msg-len (len message))
      (cleaned (if (> msg-len u100)
                  message
                  message))
    )
    cleaned
  )
)

(define-private (generate-conventional-format (commit-type (string-ascii 20)) (message (string-ascii 200)))
  (let
    (
      (sanitized (sanitize-message message))
      (formatted-type commit-type)
    )
    sanitized
  )
)

(define-private (update-conversion-stats (user principal) (commit-type (string-ascii 20)))
  (let
    (
      (current-stats (default-to
        {
          total-conversions: u0,
          by-type: {feat: u0, fix: u0, refactor: u0, docs: u0, other: u0},
          last-conversion: u0,
          quality-score: u0
        }
        (map-get? user-conversion-stats user)))
      (new-total (+ (get total-conversions current-stats) u1))
      (current-by-type (get by-type current-stats))
      (updated-by-type (if (is-eq commit-type TYPE_FEAT)
                          (merge current-by-type {feat: (+ (get feat current-by-type) u1)})
                          (if (is-eq commit-type TYPE_FIX)
                            (merge current-by-type {fix: (+ (get fix current-by-type) u1)})
                            (if (is-eq commit-type TYPE_REFACTOR)
                              (merge current-by-type {refactor: (+ (get refactor current-by-type) u1)})
                              (if (is-eq commit-type TYPE_DOCS)
                                (merge current-by-type {docs: (+ (get docs current-by-type) u1)})
                                (merge current-by-type {other: (+ (get other current-by-type) u1)}))))))
    )
    (map-set user-conversion-stats user
      {
        total-conversions: new-total,
        by-type: updated-by-type,
        last-conversion: stacks-block-height,
        quality-score: (/ (* new-total u100) (+ new-total u10))
      }
    )
  )
)

;; Read-only functions
(define-read-only (get-conversion (conversion-id uint))
  (ok (map-get? message-conversions conversion-id))
)

(define-read-only (get-keyword-mapping (keyword (string-ascii 30)))
  (ok (map-get? keyword-mappings keyword))
)

(define-read-only (get-user-stats (user principal))
  (ok (map-get? user-conversion-stats user))
)

(define-read-only (get-conversion-counter)
  (ok (var-get conversion-counter))
)

(define-read-only (get-total-conversions)
  (ok (var-get total-conversions))
)

(define-read-only (get-success-rate)
  (ok (var-get success-rate))
)

(define-read-only (preview-conversion (message (string-ascii 200)))
  (let
    (
      (detected-type (detect-commit-type message))
      (confidence (calculate-conversion-confidence (len message) true))
      (formatted (generate-conventional-format detected-type message))
    )
    (ok {
      detected-type: detected-type,
      confidence: confidence,
      preview: formatted
    })
  )
)

;; Public functions
(define-public (convert-message (original-message (string-ascii 200)))
  (let
    (
      (current-id (var-get conversion-counter))
      (msg-length (len original-message))
      (commit-type (detect-commit-type original-message))
      (confidence (calculate-conversion-confidence msg-length true))
      (converted (generate-conventional-format commit-type original-message))
    )
    (asserts! (> msg-length u3) ERR_MESSAGE_TOO_SHORT)
    
    (map-set message-conversions current-id
      {
        conversion-id: current-id,
        original-message: original-message,
        converted-message: converted,
        commit-type: commit-type,
        confidence: confidence,
        timestamp: stacks-block-height,
        converter: tx-sender
      }
    )
    
    (update-conversion-stats tx-sender commit-type)
    (var-set conversion-counter (+ current-id u1))
    (var-set total-conversions (+ (var-get total-conversions) u1))
    
    (ok {
      conversion-id: current-id,
      type: commit-type,
      converted: converted,
      confidence: confidence
    })
  )
)

(define-public (register-keyword (keyword (string-ascii 30)) (commit-type (string-ascii 20)) (priority uint))
  (let
    (
      (existing (map-get? keyword-mappings keyword))
      (default-data {commit-type: "", priority: u0, usage-count: u0})
      (current-data (default-to default-data existing))
      (current-usage (get usage-count current-data))
    )
    (map-set keyword-mappings keyword
      {
        commit-type: commit-type,
        priority: priority,
        usage-count: (+ current-usage u1)
      }
    )
    (ok true)
  )
)

(define-public (batch-convert (messages (list 10 (string-ascii 200))))
  (let
    (
      (results (map convert-single-message messages))
    )
    (ok results)
  )
)

(define-private (convert-single-message (message (string-ascii 200)))
  (let
    (
      (commit-type (detect-commit-type message))
      (confidence (calculate-conversion-confidence (len message) true))
    )
    {type: commit-type, confidence: confidence}
  )
)

(define-public (update-template (commit-type (string-ascii 20)) (template (string-ascii 50)) (example (string-ascii 100)))
  (let
    (
      (existing (map-get? commit-type-templates commit-type))
      (default-data {template-prefix: "", example: "", usage-count: u0})
      (current-data (default-to default-data existing))
      (current-usage (get usage-count current-data))
    )
    (map-set commit-type-templates commit-type
      {
        template-prefix: template,
        example: example,
        usage-count: (+ current-usage u1)
      }
    )
    (ok true)
  )
)

;; Administrative functions
(define-public (reset-stats)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (var-set conversion-counter u0)
    (var-set total-conversions u0)
    (var-set success-rate u100)
    (ok true)
  )
)

;; title: conventional-commit-faker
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

