;; Chemical Usage Monitoring Contract
;; Tracks chemical usage and ensures safety compliance

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-CHEMICAL-NOT-FOUND (err u105))
(define-constant ERR-INVALID-PARAMETERS (err u104))
(define-constant ERR-LIMIT-EXCEEDED (err u107))
(define-constant ERR-FACILITY-NOT-FOUND (err u101))

;; Data Variables
(define-data-var next-chemical-id uint u1)
(define-data-var next-usage-id uint u1)

;; Data Maps
(define-map approved-chemicals
  { chemical-id: uint }
  {
    name: (string-ascii 100),
    category: (string-ascii 50),
    max-concentration: uint,
    safety-rating: uint,
    environmental-impact: uint,
    approved-by: principal,
    approval-date: uint
  }
)

(define-map chemical-usage-logs
  { usage-id: uint }
  {
    facility-id: uint,
    chemical-id: uint,
    quantity-used: uint,
    concentration: uint,
    usage-date: uint,
    purpose: (string-ascii 100),
    operator: principal,
    compliant: bool
  }
)

(define-map facility-chemical-inventory
  { facility-id: uint, chemical-id: uint }
  {
    current-stock: uint,
    monthly-usage: uint,
    last-restocked: uint,
    supplier: (string-ascii 100),
    storage-location: (string-ascii 100)
  }
)

(define-map chemical-limits
  { facility-id: uint, chemical-id: uint }
  {
    daily-limit: uint,
    monthly-limit: uint,
    current-daily-usage: uint,
    current-monthly-usage: uint,
    last-reset-day: uint,
    last-reset-month: uint
  }
)

;; Private Functions
(define-private (is-chemical-approved (chemical-id uint))
  (is-some (map-get? approved-chemicals { chemical-id: chemical-id }))
)

(define-private (check-concentration-limit (chemical-id uint) (concentration uint))
  (match (map-get? approved-chemicals { chemical-id: chemical-id })
    chemical (<= concentration (get max-concentration chemical))
    false
  )
)

(define-private (update-usage-limits (facility-id uint) (chemical-id uint) (quantity uint))
  (let
    (
      (current-limits (default-to
        { daily-limit: u1000, monthly-limit: u30000, current-daily-usage: u0,
          current-monthly-usage: u0, last-reset-day: u0, last-reset-month: u0 }
        (map-get? chemical-limits { facility-id: facility-id, chemical-id: chemical-id })
      ))
      (current-day (/ block-height u144)) ;; Approximate day
      (current-month (/ block-height u4320)) ;; Approximate month
      (need-daily-reset (not (is-eq (get last-reset-day current-limits) current-day)))
      (need-monthly-reset (not (is-eq (get last-reset-month current-limits) current-month)))
      (new-daily-usage (if need-daily-reset quantity (+ (get current-daily-usage current-limits) quantity)))
      (new-monthly-usage (if need-monthly-reset quantity (+ (get current-monthly-usage current-limits) quantity)))
    )
    (map-set chemical-limits
      { facility-id: facility-id, chemical-id: chemical-id }
      (merge current-limits {
        current-daily-usage: new-daily-usage,
        current-monthly-usage: new-monthly-usage,
        last-reset-day: current-day,
        last-reset-month: current-month
      })
    )
    (and
      (<= new-daily-usage (get daily-limit current-limits))
      (<= new-monthly-usage (get monthly-limit current-limits))
    )
  )
)

;; Public Functions

;; Add approved chemical
(define-public (add-approved-chemical
  (name (string-ascii 100))
  (category (string-ascii 50))
  (max-concentration uint)
  (safety-rating uint)
  (environmental-impact uint))
  (let
    (
      (chemical-id (var-get next-chemical-id))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (asserts! (> (len name) u0) ERR-INVALID-PARAMETERS)
    (asserts! (and (>= safety-rating u1) (<= safety-rating u10)) ERR-INVALID-PARAMETERS)
    (asserts! (and (>= environmental-impact u1) (<= environmental-impact u10)) ERR-INVALID-PARAMETERS)

    (map-set approved-chemicals
      { chemical-id: chemical-id }
      {
        name: name,
        category: category,
        max-concentration: max-concentration,
        safety-rating: safety-rating,
        environmental-impact: environmental-impact,
        approved-by: tx-sender,
        approval-date: block-height
      }
    )

    (var-set next-chemical-id (+ chemical-id u1))
    (ok chemical-id)
  )
)

;; Log chemical usage
(define-public (log-chemical-usage
  (facility-id uint)
  (chemical-id uint)
  (quantity-used uint)
  (concentration uint)
  (purpose (string-ascii 100)))
  (let
    (
      (usage-id (var-get next-usage-id))
      (concentration-ok (check-concentration-limit chemical-id concentration))
      (usage-within-limits (update-usage-limits facility-id chemical-id quantity-used))
      (compliant (and concentration-ok usage-within-limits))
    )
    (asserts! (is-chemical-approved chemical-id) ERR-CHEMICAL-NOT-FOUND)
    (asserts! (> quantity-used u0) ERR-INVALID-PARAMETERS)
    (asserts! (> (len purpose) u0) ERR-INVALID-PARAMETERS)

    (map-set chemical-usage-logs
      { usage-id: usage-id }
      {
        facility-id: facility-id,
        chemical-id: chemical-id,
        quantity-used: quantity-used,
        concentration: concentration,
        usage-date: block-height,
        purpose: purpose,
        operator: tx-sender,
        compliant: compliant
      }
    )

    (var-set next-usage-id (+ usage-id u1))

    (if compliant
      (ok usage-id)
      ERR-LIMIT-EXCEEDED
    )
  )
)

;; Update chemical inventory
(define-public (update-chemical-inventory
  (facility-id uint)
  (chemical-id uint)
  (new-stock uint)
  (supplier (string-ascii 100))
  (storage-location (string-ascii 100)))
  (let
    (
      (current-inventory (map-get? facility-chemical-inventory { facility-id: facility-id, chemical-id: chemical-id }))
    )
    (asserts! (is-chemical-approved chemical-id) ERR-CHEMICAL-NOT-FOUND)
    (asserts! (> (len supplier) u0) ERR-INVALID-PARAMETERS)
    (asserts! (> (len storage-location) u0) ERR-INVALID-PARAMETERS)

    (map-set facility-chemical-inventory
      { facility-id: facility-id, chemical-id: chemical-id }
      {
        current-stock: new-stock,
        monthly-usage: (default-to u0 (get monthly-usage current-inventory)),
        last-restocked: block-height,
        supplier: supplier,
        storage-location: storage-location
      }
    )
    (ok true)
  )
)

;; Set chemical usage limits
(define-public (set-chemical-limits
  (facility-id uint)
  (chemical-id uint)
  (daily-limit uint)
  (monthly-limit uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (asserts! (is-chemical-approved chemical-id) ERR-CHEMICAL-NOT-FOUND)
    (asserts! (> daily-limit u0) ERR-INVALID-PARAMETERS)
    (asserts! (> monthly-limit u0) ERR-INVALID-PARAMETERS)
    (asserts! (<= daily-limit monthly-limit) ERR-INVALID-PARAMETERS)

    (map-set chemical-limits
      { facility-id: facility-id, chemical-id: chemical-id }
      {
        daily-limit: daily-limit,
        monthly-limit: monthly-limit,
        current-daily-usage: u0,
        current-monthly-usage: u0,
        last-reset-day: (/ block-height u144),
        last-reset-month: (/ block-height u4320)
      }
    )
    (ok true)
  )
)

;; Report chemical spill or incident
(define-public (report-chemical-incident
  (facility-id uint)
  (chemical-id uint)
  (incident-type (string-ascii 50))
  (description (string-ascii 200)))
  (begin
    (asserts! (is-chemical-approved chemical-id) ERR-CHEMICAL-NOT-FOUND)
    (asserts! (> (len incident-type) u0) ERR-INVALID-PARAMETERS)
    (asserts! (> (len description) u0) ERR-INVALID-PARAMETERS)

    ;; Log incident (in a real implementation, this would trigger alerts)
    ;; For now, we'll just return success
    (ok true)
  )
)

;; Read-only Functions

;; Get approved chemical details
(define-read-only (get-approved-chemical (chemical-id uint))
  (map-get? approved-chemicals { chemical-id: chemical-id })
)

;; Get chemical usage log
(define-read-only (get-chemical-usage-log (usage-id uint))
  (map-get? chemical-usage-logs { usage-id: usage-id })
)

;; Get facility chemical inventory
(define-read-only (get-facility-chemical-inventory (facility-id uint) (chemical-id uint))
  (map-get? facility-chemical-inventory { facility-id: facility-id, chemical-id: chemical-id })
)

;; Get chemical usage limits
(define-read-only (get-chemical-limits (facility-id uint) (chemical-id uint))
  (map-get? chemical-limits { facility-id: facility-id, chemical-id: chemical-id })
)

;; Check if chemical usage is compliant
(define-read-only (is-chemical-usage-compliant (facility-id uint) (chemical-id uint))
  (match (map-get? chemical-limits { facility-id: facility-id, chemical-id: chemical-id })
    limits (and
             (<= (get current-daily-usage limits) (get daily-limit limits))
             (<= (get current-monthly-usage limits) (get monthly-limit limits)))
    true ;; No limits set, assume compliant
  )
)

;; Get next chemical ID
(define-read-only (get-next-chemical-id)
  (var-get next-chemical-id)
)

;; Get next usage ID
(define-read-only (get-next-usage-id)
  (var-get next-usage-id)
)
