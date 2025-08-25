;; Cargo Operations Coordination Contract

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-CARGO-NOT-FOUND (err u201))
(define-constant ERR-OPERATION-NOT-FOUND (err u202))
(define-constant ERR-INVALID-STATUS (err u203))
(define-constant ERR-OPERATION-ALREADY-EXISTS (err u204))

;; Data Variables
(define-data-var next-cargo-id uint u1)
(define-data-var next-operation-id uint u1)

;; Data Maps
(define-map cargo-records
  { cargo-id: uint }
  {
    description: (string-ascii 100),
    origin: (string-ascii 50),
    destination: (string-ascii 50),
    weight: uint,
    volume: uint,
    handling-requirements: (string-ascii 100),
    current-location: (string-ascii 50),
    status: (string-ascii 20),
    ship-id: uint,
    owner: principal
  }
)

(define-map operations
  { operation-id: uint }
  {
    operation-type: (string-ascii 20),
    cargo-id: uint,
    scheduled-time: uint,
    actual-start-time: (optional uint),
    completion-time: (optional uint),
    status: (string-ascii 20),
    priority: uint,
    assigned-crew: (string-ascii 100),
    notes: (string-ascii 200)
  }
)

(define-map cargo-operators principal bool)

;; Authorization Functions
(define-private (is-authorized (user principal))
  (or (is-eq user CONTRACT-OWNER)
      (default-to false (map-get? cargo-operators user))))

;; Cargo Management Functions
(define-public (register-cargo (description (string-ascii 100))
                              (origin (string-ascii 50))
                              (destination (string-ascii 50))
                              (weight uint)
                              (volume uint)
                              (handling-requirements (string-ascii 100))
                              (ship-id uint))
  (let ((cargo-id (var-get next-cargo-id)))
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (map-set cargo-records
      { cargo-id: cargo-id }
      {
        description: description,
        origin: origin,
        destination: destination,
        weight: weight,
        volume: volume,
        handling-requirements: handling-requirements,
        current-location: "ship",
        status: "registered",
        ship-id: ship-id,
        owner: tx-sender
      }
    )
    (var-set next-cargo-id (+ cargo-id u1))
    (ok cargo-id)))

(define-public (update-cargo-location (cargo-id uint) (new-location (string-ascii 50)))
  (let ((cargo (unwrap! (map-get? cargo-records { cargo-id: cargo-id }) ERR-CARGO-NOT-FOUND)))
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (map-set cargo-records
      { cargo-id: cargo-id }
      (merge cargo { current-location: new-location }))
    (ok true)))

(define-public (update-cargo-status (cargo-id uint) (new-status (string-ascii 20)))
  (let ((cargo (unwrap! (map-get? cargo-records { cargo-id: cargo-id }) ERR-CARGO-NOT-FOUND)))
    (asserts! (or (is-authorized tx-sender) (is-eq tx-sender (get owner cargo))) ERR-NOT-AUTHORIZED)
    (map-set cargo-records
      { cargo-id: cargo-id }
      (merge cargo { status: new-status }))
    (ok true)))

;; Operation Management Functions
(define-public (schedule-operation (operation-type (string-ascii 20))
                                  (cargo-id uint)
                                  (scheduled-time uint)
                                  (priority uint)
                                  (assigned-crew (string-ascii 100)))
  (let ((operation-id (var-get next-operation-id)))
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (map-get? cargo-records { cargo-id: cargo-id })) ERR-CARGO-NOT-FOUND)
    (asserts! (> scheduled-time block-height) ERR-INVALID-STATUS)
    (map-set operations
      { operation-id: operation-id }
      {
        operation-type: operation-type,
        cargo-id: cargo-id,
        scheduled-time: scheduled-time,
        actual-start-time: none,
        completion-time: none,
        status: "scheduled",
        priority: priority,
        assigned-crew: assigned-crew,
        notes: ""
      }
    )
    (var-set next-operation-id (+ operation-id u1))
    (ok operation-id)))

(define-public (start-operation (operation-id uint))
  (let ((operation (unwrap! (map-get? operations { operation-id: operation-id }) ERR-OPERATION-NOT-FOUND)))
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status operation) "scheduled") ERR-INVALID-STATUS)
    (map-set operations
      { operation-id: operation-id }
      (merge operation {
        status: "in-progress",
        actual-start-time: (some block-height)
      }))
    (ok true)))

(define-public (complete-operation (operation-id uint) (notes (string-ascii 200)))
  (let ((operation (unwrap! (map-get? operations { operation-id: operation-id }) ERR-OPERATION-NOT-FOUND)))
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status operation) "in-progress") ERR-INVALID-STATUS)
    (map-set operations
      { operation-id: operation-id }
      (merge operation {
        status: "completed",
        completion-time: (some block-height),
        notes: notes
      }))
    (ok true)))

(define-public (update-operation-priority (operation-id uint) (new-priority uint))
  (let ((operation (unwrap! (map-get? operations { operation-id: operation-id }) ERR-OPERATION-NOT-FOUND)))
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (<= new-priority u10) ERR-INVALID-STATUS)
    (map-set operations
      { operation-id: operation-id }
      (merge operation { priority: new-priority }))
    (ok true)))

;; Authorization Management
(define-public (add-cargo-operator (operator principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set cargo-operators operator true)
    (ok true)))

(define-public (remove-cargo-operator (operator principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-delete cargo-operators operator)
    (ok true)))

;; Read-only Functions
(define-read-only (get-cargo (cargo-id uint))
  (map-get? cargo-records { cargo-id: cargo-id }))

(define-read-only (get-operation (operation-id uint))
  (map-get? operations { operation-id: operation-id }))

(define-read-only (is-cargo-operator (user principal))
  (default-to false (map-get? cargo-operators user)))
