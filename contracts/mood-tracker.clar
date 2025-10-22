;; mood-tracker
;; Log and analyze daily mood patterns and triggers

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-mood (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-limit (err u104))

;; Mood scale: 1 (very low) to 10 (very high)
(define-constant min-mood-value u1)
(define-constant max-mood-value u10)

;; Data Variables
(define-data-var total-mood-entries uint u0)
(define-data-var global-average-mood uint u0)

;; Data Maps
;; Store mood entries with detailed information
(define-map mood-entries
  { user: principal, entry-id: uint }
  {
    mood-value: uint,
    timestamp: uint,
    trigger: (string-utf8 256),
    notes: (string-utf8 500),
    block-height: uint
  }
)

;; Track user's total entries
(define-map user-entry-count
  { user: principal }
  { count: uint }
)

;; Track user's mood sum for average calculation
(define-map user-mood-sum
  { user: principal }
  { total: uint }
)

;; Store mood patterns and statistics
(define-map user-statistics
  { user: principal }
  {
    highest-mood: uint,
    lowest-mood: uint,
    average-mood: uint,
    total-entries: uint,
    last-entry-timestamp: uint
  }
)

;; Track frequent triggers
(define-map trigger-frequency
  { user: principal, trigger: (string-utf8 256) }
  { count: uint }
)

;; Private Functions

;; Validate mood value is within acceptable range
(define-private (is-valid-mood (mood uint))
  (and (>= mood min-mood-value) (<= mood max-mood-value))
)

;; Calculate new average mood for a user
(define-private (calculate-user-average (user principal) (new-mood uint))
  (let
    (
      (current-sum (default-to u0 (get total (map-get? user-mood-sum { user: user }))))
      (current-count (default-to u0 (get count (map-get? user-entry-count { user: user }))))
      (new-sum (+ current-sum new-mood))
      (new-count (+ current-count u1))
    )
    (/ new-sum new-count)
  )
)

;; Update user statistics after new entry
(define-private (update-user-stats (user principal) (mood uint) (timestamp uint))
  (let
    (
      (existing-stats (map-get? user-statistics { user: user }))
      (current-high (if (is-some existing-stats) (get highest-mood (unwrap-panic existing-stats)) mood))
      (current-low (if (is-some existing-stats) (get lowest-mood (unwrap-panic existing-stats)) mood))
      (new-average (calculate-user-average user mood))
      (entry-count (+ (default-to u0 (get count (map-get? user-entry-count { user: user }))) u1))
    )
    (map-set user-statistics
      { user: user }
      {
        highest-mood: (if (> mood current-high) mood current-high),
        lowest-mood: (if (< mood current-low) mood current-low),
        average-mood: new-average,
        total-entries: entry-count,
        last-entry-timestamp: timestamp
      }
    )
  )
)

;; Increment trigger frequency counter
(define-private (increment-trigger-count (user principal) (trigger (string-utf8 256)))
  (let
    (
      (current-count (default-to u0 (get count (map-get? trigger-frequency { user: user, trigger: trigger }))))
    )
    (map-set trigger-frequency
      { user: user, trigger: trigger }
      { count: (+ current-count u1) }
    )
  )
)

;; Public Functions

;; Log a new mood entry
(define-public (log-mood (mood uint) (trigger (string-utf8 256)) (notes (string-utf8 500)))
  (let
    (
      (user tx-sender)
      (entry-id (default-to u0 (get count (map-get? user-entry-count { user: user }))))
      (timestamp burn-block-height)
    )
    (asserts! (is-valid-mood mood) err-invalid-mood)
    
    ;; Store the mood entry
    (map-set mood-entries
      { user: user, entry-id: entry-id }
      {
        mood-value: mood,
        timestamp: timestamp,
        trigger: trigger,
        notes: notes,
        block-height: burn-block-height
      }
    )
    
    ;; Update user entry count
    (map-set user-entry-count
      { user: user }
      { count: (+ entry-id u1) }
    )
    
    ;; Update user mood sum
    (map-set user-mood-sum
      { user: user }
      { total: (+ (default-to u0 (get total (map-get? user-mood-sum { user: user }))) mood) }
    )
    
    ;; Update statistics
    (update-user-stats user mood timestamp)
    
    ;; Track trigger frequency
    (increment-trigger-count user trigger)
    
    ;; Update global counter
    (var-set total-mood-entries (+ (var-get total-mood-entries) u1))
    
    (ok entry-id)
  )
)

;; Read-only Functions

;; Get a specific mood entry
(define-read-only (get-mood-entry (user principal) (entry-id uint))
  (ok (map-get? mood-entries { user: user, entry-id: entry-id }))
)

;; Get user's total entry count
(define-read-only (get-user-entry-count (user principal))
  (ok (default-to u0 (get count (map-get? user-entry-count { user: user }))))
)

;; Get user statistics
(define-read-only (get-user-statistics (user principal))
  (ok (map-get? user-statistics { user: user }))
)

;; Get trigger frequency for a user
(define-read-only (get-trigger-frequency (user principal) (trigger (string-utf8 256)))
  (ok (default-to u0 (get count (map-get? trigger-frequency { user: user, trigger: trigger }))))
)

;; Get total mood entries across all users
(define-read-only (get-total-entries)
  (ok (var-get total-mood-entries))
)

;; Get user's average mood
(define-read-only (get-user-average-mood (user principal))
  (let
    (
      (stats (map-get? user-statistics { user: user }))
    )
    (ok (if (is-some stats)
      (some (get average-mood (unwrap-panic stats)))
      none
    ))
  )
)

;; Get user's mood range (highest and lowest)
(define-read-only (get-user-mood-range (user principal))
  (let
    (
      (stats (map-get? user-statistics { user: user }))
    )
    (ok (if (is-some stats)
      (some {
        highest: (get highest-mood (unwrap-panic stats)),
        lowest: (get lowest-mood (unwrap-panic stats))
      })
      none
    ))
  )
)

;; Check if user has entries
(define-read-only (has-mood-entries (user principal))
  (ok (> (default-to u0 (get count (map-get? user-entry-count { user: user }))) u0))
)

;; Get last entry timestamp
(define-read-only (get-last-entry-time (user principal))
  (let
    (
      (stats (map-get? user-statistics { user: user }))
    )
    (ok (if (is-some stats)
      (some (get last-entry-timestamp (unwrap-panic stats)))
      none
    ))
  )
)

