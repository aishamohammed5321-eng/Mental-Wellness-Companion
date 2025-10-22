;; meditation-guide
;; Provide guided meditation sessions tailored to current emotional state

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-invalid-level (err u201))
(define-constant err-not-found (err u202))
(define-constant err-invalid-duration (err u203))

;; Levels correspond to user mood intensity or need
;; 1 - Calm maintenance, 2 - Light stress, 3 - Moderate stress, 4 - High stress, 5 - Acute support
(define-constant min-level u1)
(define-constant max-level u5)

;; Data Variables
(define-data-var total-sessions uint u0)

;; Data Maps
;; Session templates by level and duration
(define-map session-templates
  { level: uint, duration: uint }
  {
    title: (string-utf8 64),
    description: (string-utf8 500),
    technique: (string-utf8 64)
  }
)

;; User preferences
(define-map user-preferences
  { user: principal }
  {
    preferred-duration: uint,  ;; in minutes
    preferred-technique: (string-utf8 64),
    last-level: uint
  }
)

;; Completed sessions history
(define-map user-sessions
  { user: principal, session-id: uint }
  {
    level: uint,
    duration: uint,
    title: (string-utf8 64),
    started-at: uint,
    completed-at: (optional uint),
    notes: (string-utf8 256)
  }
)

;; Track number of sessions per user
(define-map user-session-count
  { user: principal }
  { count: uint }
)

;; Technique usage for analytics
(define-map technique-usage
  { user: principal, technique: (string-utf8 64) }
  { count: uint }
)

;; Private helpers

(define-private (is-valid-level (level uint))
  (and (>= level min-level) (<= level max-level))
)

(define-private (now)
  burn-block-height
)

(define-private (next-session-id (user principal))
  (+ (default-to u0 (get count (map-get? user-session-count { user: user }))) u0)
)

(define-private (record-technique (user principal) (technique (string-utf8 64)))
  (let ((n (default-to u0 (get count (map-get? technique-usage { user: user, technique: technique })))) )
    (map-set technique-usage { user: user, technique: technique } { count: (+ n u1) })
  )
)

;; Owner-only function to register default templates
(define-private (owner)
  contract-owner
)

;; Initialize a set of default templates (idempotent)
(define-public (init-default-templates)
  (begin
    (asserts! (is-eq tx-sender (owner)) err-owner-only)
    (map-set session-templates { level: u1, duration: u5 }
      { title: u"Calm Breath Flow", description: u"Gentle 5-minute breath awareness to maintain calm.", technique: u"breath" })
    (map-set session-templates { level: u2, duration: u10 }
      { title: u"Focus Reset", description: u"10-minute focus reset reducing light stress via box breathing.", technique: u"box-breath" })
    (map-set session-templates { level: u3, duration: u10 }
      { title: u"Body Scan", description: u"10-minute progressive muscle relaxation for moderate stress.", technique: u"body-scan" })
    (map-set session-templates { level: u4, duration: u15 }
      { title: u"Grounding", description: u"15-minute 5-4-3-2-1 grounding to anchor in the present.", technique: u"grounding" })
    (map-set session-templates { level: u5, duration: u15 }
      { title: u"Emergency Calm", description: u"15-minute paced breathing and counting for acute support.", technique: u"paced-breath" })
    (ok true)
  )
)

;; Public API

;; Set user preferences
(define-public (set-preferences (preferred-duration uint) (preferred-technique (string-utf8 64)))
  (begin
    (map-set user-preferences { user: tx-sender }
      { preferred-duration: preferred-duration,
        preferred-technique: preferred-technique,
        last-level: (default-to u3 (get last-level (map-get? user-preferences { user: tx-sender }))) })
    (ok true)
  )
)

;; Recommend a session title and technique based on level and optional duration
(define-read-only (get-session-recommendation (level uint))
  (let
    (
      (prefs (map-get? user-preferences { user: tx-sender }))
      (default-prefs { preferred-duration: u10, preferred-technique: u"", last-level: u3 })
      (active-prefs (default-to default-prefs prefs))
      (pref-dur (get preferred-duration active-prefs))
      (template (map-get? session-templates { level: level, duration: pref-dur }))
    )
    (if (and (is-valid-level level) (is-some template))
      (some {
        title: (get title (unwrap-panic template)),
        technique: (get technique (unwrap-panic template)),
        duration: pref-dur
      })
      none
    )
  )
)

;; Start a session: creates a session record in history
(define-public (start-session (level uint) (duration uint))
  (begin
    (asserts! (is-valid-level level) err-invalid-level)
    (asserts! (> duration u0) err-invalid-duration)
    (let
      (
        (user tx-sender)
        (sid (next-session-id tx-sender))
        (tpl (map-get? session-templates { level: level, duration: duration }))
        (t (now))
        (title (if (is-some tpl) (get title (unwrap-panic tpl)) u"Custom Session"))
        (technique (if (is-some tpl) (get technique (unwrap-panic tpl)) u"custom"))
      )
      (map-set user-sessions { user: user, session-id: sid }
        { level: level, duration: duration, title: title, started-at: t, completed-at: none, notes: u"" })
      (map-set user-session-count { user: user } { count: (+ sid u1) })
      (map-set user-preferences { user: user }
        { preferred-duration: (default-to duration (get preferred-duration (map-get? user-preferences { user: user }))),
          preferred-technique: (default-to technique (get preferred-technique (map-get? user-preferences { user: user }))),
          last-level: level })
      (ok sid)
    )
  )
)

;; Complete a session with optional notes
(define-public (complete-session (session-id uint) (notes (string-utf8 256)))
  (let
    (
      (user tx-sender)
      (record (map-get? user-sessions { user: user, session-id: session-id }))
    )
    (match record
      some-record
        (begin
          (map-set user-sessions { user: user, session-id: session-id }
            { level: (get level some-record),
              duration: (get duration some-record),
              title: (get title some-record),
              started-at: (get started-at some-record),
              completed-at: (some (now)),
              notes: notes })
          (record-technique user (get title some-record))
          (var-set total-sessions (+ (var-get total-sessions) u1))
          (ok true)
        )
      err-not-found
    )
  )
)

;; Read-only queries

(define-read-only (get-session (user principal) (session-id uint))
  (ok (map-get? user-sessions { user: user, session-id: session-id }))
)

(define-read-only (get-user-session-count (user principal))
  (ok (default-to u0 (get count (map-get? user-session-count { user: user }))))
)

(define-read-only (get-total-completed)
  (ok (var-get total-sessions))
)

(define-read-only (get-preferences (user principal))
  (ok (map-get? user-preferences { user: user }))
)

(define-read-only (get-technique-usage (user principal) (technique (string-utf8 64)))
  (ok (default-to u0 (get count (map-get? technique-usage { user: user, technique: technique }))))
)

;; Utility: suggest duration based on level
(define-read-only (suggest-duration (level uint))
  (ok (if (not (is-valid-level level))
    none
    (some (if (is-eq level u1) u5
      (if (is-eq level u2) u10
      (if (is-eq level u3) u10
      (if (is-eq level u4) u15
      (if (is-eq level u5) u15 u10))))))))
)

;; Utility: quick-start based on last known level
(define-public (quick-start)
  (let
    (
      (prefs (map-get? user-preferences { user: tx-sender }))
      (default-prefs { preferred-duration: u10, preferred-technique: u"", last-level: u3 })
      (active-prefs (default-to default-prefs prefs))
      (level (get last-level active-prefs))
      (dur (get preferred-duration active-prefs))
    )
    (start-session level dur)
  )
)

