;; Chain of Custody Contract
;; Tracks product movement through distribution

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u400))
(define-constant ERR-INVALID-INPUT (err u401))
(define-constant ERR-SHIPMENT-NOT-FOUND (err u402))
(define-constant ERR-INVALID-STATUS (err u403))
(define-constant ERR-CUSTODY-VIOLATION (err u404))

;; Data Variables
(define-data-var next-shipment-id uint u1)
(define-data-var next-transfer-id uint u1)

;; Data Maps
(define-map shipments
  { shipment-id: uint }
  {
    processing-id: uint,
    current-custodian: principal,
    origin-location: (string-ascii 200),
    destination: (string-ascii 200),
    quantity: uint,
    packaging-details: (string-ascii 300),
    transport-method: (string-ascii 100),
    temperature-requirements: (string-ascii 100),
    expected-delivery: uint,
    status: (string-ascii 20),
    created-at: uint,
    updated-at: uint
  }
)

(define-map custody-transfers
  { transfer-id: uint }
  {
    shipment-id: uint,
    from-custodian: principal,
    to-custodian: principal,
    transfer-date: uint,
    location: (string-ascii 200),
    condition-notes: (string-ascii 500),
    temperature-log: (string-ascii 300),
    signature-hash: (string-ascii 64),
    is-verified: bool,
    created-at: uint
  }
)

(define-map authorized-distributors
  { distributor: principal }
  {
    company-name: (string-ascii 200),
    license-number: (string-ascii 50),
    certification-status: (string-ascii 20),
    specialization: (string-ascii 100),
    is-active: bool
  }
)

(define-map transport-conditions
  { shipment-id: uint, checkpoint: uint }
  {
    timestamp: uint,
    location: (string-ascii 200),
    temperature: uint,
    humidity: uint,
    condition-status: (string-ascii 20),
    recorded-by: principal
  }
)

;; Public Functions

;; Register authorized distributor
(define-public (register-distributor
  (distributor principal)
  (company-name (string-ascii 200))
  (license-number (string-ascii 50))
  (specialization (string-ascii 100))
)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> (len company-name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len license-number) u0) ERR-INVALID-INPUT)
    (ok (map-set authorized-distributors
      { distributor: distributor }
      {
        company-name: company-name,
        license-number: license-number,
        certification-status: "active",
        specialization: specialization,
        is-active: true
      }
    ))
  )
)

;; Create new shipment
(define-public (create-shipment
  (processing-id uint)
  (destination (string-ascii 200))
  (quantity uint)
  (packaging-details (string-ascii 300))
  (transport-method (string-ascii 100))
  (temp-requirements (string-ascii 100))
  (expected-delivery uint)
)
  (let
    (
      (shipment-id (var-get next-shipment-id))
      (distributor-data (map-get? authorized-distributors { distributor: tx-sender }))
    )
    (asserts! (is-some distributor-data) ERR-NOT-AUTHORIZED)
    (asserts! (get is-active (unwrap-panic distributor-data)) ERR-NOT-AUTHORIZED)
    (asserts! (> quantity u0) ERR-INVALID-INPUT)
    (asserts! (> expected-delivery block-height) ERR-INVALID-INPUT)

    (map-set shipments
      { shipment-id: shipment-id }
      {
        processing-id: processing-id,
        current-custodian: tx-sender,
        origin-location: "processing-facility",
        destination: destination,
        quantity: quantity,
        packaging-details: packaging-details,
        transport-method: transport-method,
        temperature-requirements: temp-requirements,
        expected-delivery: expected-delivery,
        status: "in-transit",
        created-at: block-height,
        updated-at: block-height
      }
    )

    (var-set next-shipment-id (+ shipment-id u1))
    (ok shipment-id)
  )
)

;; Transfer custody
(define-public (transfer-custody
  (shipment-id uint)
  (to-custodian principal)
  (location (string-ascii 200))
  (condition-notes (string-ascii 500))
  (temperature-log (string-ascii 300))
  (signature-hash (string-ascii 64))
)
  (let
    (
      (transfer-id (var-get next-transfer-id))
      (shipment-data (map-get? shipments { shipment-id: shipment-id }))
      (to-distributor-data (map-get? authorized-distributors { distributor: to-custodian }))
    )
    (asserts! (is-some shipment-data) ERR-SHIPMENT-NOT-FOUND)
    (asserts! (is-eq tx-sender (get current-custodian (unwrap-panic shipment-data))) ERR-NOT-AUTHORIZED)
    (asserts! (is-some to-distributor-data) ERR-NOT-AUTHORIZED)
    (asserts! (get is-active (unwrap-panic to-distributor-data)) ERR-NOT-AUTHORIZED)
    (asserts! (> (len signature-hash) u0) ERR-INVALID-INPUT)

    ;; Record the transfer
    (map-set custody-transfers
      { transfer-id: transfer-id }
      {
        shipment-id: shipment-id,
        from-custodian: tx-sender,
        to-custodian: to-custodian,
        transfer-date: block-height,
        location: location,
        condition-notes: condition-notes,
        temperature-log: temperature-log,
        signature-hash: signature-hash,
        is-verified: true,
        created-at: block-height
      }
    )

    ;; Update shipment custody
    (map-set shipments
      { shipment-id: shipment-id }
      (merge (unwrap-panic shipment-data)
        {
          current-custodian: to-custodian,
          updated-at: block-height
        }
      )
    )

    (var-set next-transfer-id (+ transfer-id u1))
    (ok transfer-id)
  )
)

;; Record transport conditions
(define-public (record-conditions
  (shipment-id uint)
  (checkpoint uint)
  (location (string-ascii 200))
  (temperature uint)
  (humidity uint)
  (condition-status (string-ascii 20))
)
  (let
    (
      (shipment-data (map-get? shipments { shipment-id: shipment-id }))
    )
    (asserts! (is-some shipment-data) ERR-SHIPMENT-NOT-FOUND)
    (asserts! (is-eq tx-sender (get current-custodian (unwrap-panic shipment-data))) ERR-NOT-AUTHORIZED)
    (asserts! (> (len location) u0) ERR-INVALID-INPUT)

    (ok (map-set transport-conditions
      { shipment-id: shipment-id, checkpoint: checkpoint }
      {
        timestamp: block-height,
        location: location,
        temperature: temperature,
        humidity: humidity,
        condition-status: condition-status,
        recorded-by: tx-sender
      }
    ))
  )
)

;; Update shipment status
(define-public (update-shipment-status (shipment-id uint) (new-status (string-ascii 20)))
  (let
    (
      (shipment-data (map-get? shipments { shipment-id: shipment-id }))
    )
    (asserts! (is-some shipment-data) ERR-SHIPMENT-NOT-FOUND)
    (asserts! (is-eq tx-sender (get current-custodian (unwrap-panic shipment-data))) ERR-NOT-AUTHORIZED)
    (asserts! (> (len new-status) u0) ERR-INVALID-INPUT)

    (ok (map-set shipments
      { shipment-id: shipment-id }
      (merge (unwrap-panic shipment-data)
        {
          status: new-status,
          updated-at: block-height
        }
      )
    ))
  )
)

;; Read-only Functions

;; Get shipment info
(define-read-only (get-shipment (shipment-id uint))
  (map-get? shipments { shipment-id: shipment-id })
)

;; Get custody transfer
(define-read-only (get-transfer (transfer-id uint))
  (map-get? custody-transfers { transfer-id: transfer-id })
)

;; Get distributor info
(define-read-only (get-distributor (distributor principal))
  (map-get? authorized-distributors { distributor: distributor })
)

;; Get transport conditions
(define-read-only (get-conditions (shipment-id uint) (checkpoint uint))
  (map-get? transport-conditions { shipment-id: shipment-id, checkpoint: checkpoint })
)

;; Check if distributor is authorized
(define-read-only (is-distributor-authorized (distributor principal))
  (match (map-get? authorized-distributors { distributor: distributor })
    distributor-data (and
      (get is-active distributor-data)
      (is-eq (get certification-status distributor-data) "active")
    )
    false
  )
)

;; Get current custodian
(define-read-only (get-current-custodian (shipment-id uint))
  (match (map-get? shipments { shipment-id: shipment-id })
    shipment-data (some (get current-custodian shipment-data))
    none
  )
)

;; Check shipment status
(define-read-only (get-shipment-status (shipment-id uint))
  (match (map-get? shipments { shipment-id: shipment-id })
    shipment-data (some (get status shipment-data))
    none
  )
)
