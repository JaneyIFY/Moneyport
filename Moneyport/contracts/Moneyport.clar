;; Moneyport - Cross-Chain Payment Hub
;; A decentralized gateway for seamless cryptocurrency transfers on Stacks

;; Constants
(define-constant manager tx-sender)
(define-constant err-manager-only (err u100))
(define-constant err-transfer-not-found (err u101))
(define-constant err-forbidden (err u102))
(define-constant err-transfer-finalized (err u103))
(define-constant err-bad-input (err u104))
(define-constant err-transfer-stale (err u105))

;; Data Variables
(define-data-var transfer-id-counter uint u0)

;; Transfer Status Types
(define-constant status-pending u0)
(define-constant status-complete u1)
(define-constant status-aborted u2)

;; Data Maps
(define-map transfers
  { transfer-id: uint }
  {
    destination: principal,
    source: (optional principal),
    volume: uint,
    reference: (string-ascii 256),
    status: uint,
    created: uint,
    deadline: uint,
    complete: (optional uint),
    completer: (optional principal)
  }
)

(define-map destination-transfers
  { destination: principal, transfer-id: uint }
  { valid: bool }
)

(define-map source-transfers
  { source: principal, transfer-id: uint }
  { valid: bool }
)

;; Read-only functions

(define-read-only (fetch-transfer (transfer-id uint))
  (map-get? transfers { transfer-id: transfer-id })
)

(define-read-only (fetch-transfer-id-counter)
  (var-get transfer-id-counter)
)

(define-read-only (is-complete (transfer-id uint))
  (match (map-get? transfers { transfer-id: transfer-id })
    transfer (is-eq (get status transfer) status-complete)
    false
  )
)

(define-read-only (is-stale (transfer-id uint))
  (match (map-get? transfers { transfer-id: transfer-id })
    transfer (> stacks-block-height (get deadline transfer))
    false
  )
)

;; Public functions

(define-public (create-transfer 
  (volume uint)
  (reference (string-ascii 256))
  (deadline uint)
  (source (optional principal))
)
  (let
    (
      (transfer-id (+ (var-get transfer-id-counter) u1))
    )
    (asserts! (> volume u0) err-bad-input)
    (asserts! (> deadline stacks-block-height) err-bad-input)
    
    (map-set transfers
      { transfer-id: transfer-id }
      {
        destination: tx-sender,
        source: source,
        volume: volume,
        reference: reference,
        status: status-pending,
        created: stacks-block-height,
        deadline: deadline,
        complete: none,
        completer: none
      }
    )
    
    (map-set destination-transfers
      { destination: tx-sender, transfer-id: transfer-id }
      { valid: true }
    )
    
    ;; If source is specified, add to their transfer list
    (match source
      designated-source (map-set source-transfers
        { source: designated-source, transfer-id: transfer-id }
        { valid: true }
      )
      true
    )
    
    (var-set transfer-id-counter transfer-id)
    (ok transfer-id)
  )
)

(define-public (complete-transfer (transfer-id uint))
  (let
    (
      (transfer (unwrap! (map-get? transfers { transfer-id: transfer-id }) err-transfer-not-found))
      (volume (get volume transfer))
    )
    ;; Check transfer is not already complete
    (asserts! (is-eq (get status transfer) status-pending) err-transfer-finalized)
    
    ;; Check transfer is not stale
    (asserts! (<= stacks-block-height (get deadline transfer)) err-transfer-stale)
    
    ;; If source is specified, ensure only they can complete
    (match (get source transfer)
      designated-source (asserts! (is-eq tx-sender designated-source) err-forbidden)
      true
    )
    
    ;; Transfer STX from completer to destination
    (try! (stx-transfer? volume tx-sender (get destination transfer)))
    
    ;; Update transfer status
    (map-set transfers
      { transfer-id: transfer-id }
      (merge transfer {
        status: status-complete,
        complete: (some stacks-block-height),
        completer: (some tx-sender)
      })
    )
    
    ;; Add to source's complete transfers if not already tracked
    (map-set source-transfers
      { source: tx-sender, transfer-id: transfer-id }
      { valid: true }
    )
    
    (ok true)
  )
)

(define-public (abort-transfer (transfer-id uint))
  (let
    (
      (transfer (unwrap! (map-get? transfers { transfer-id: transfer-id }) err-transfer-not-found))
    )
    ;; Only destination can abort
    (asserts! (is-eq tx-sender (get destination transfer)) err-forbidden)
    
    ;; Can only abort pending transfers
    (asserts! (is-eq (get status transfer) status-pending) err-transfer-finalized)
    
    ;; Update transfer status
    (map-set transfers
      { transfer-id: transfer-id }
      (merge transfer { status: status-aborted })
    )
    
    (ok true)
  )
)

(define-public (revise-deadline (transfer-id uint) (new-deadline uint))
  (let
    (
      (transfer (unwrap! (map-get? transfers { transfer-id: transfer-id }) err-transfer-not-found))
    )
    ;; Only destination can revise
    (asserts! (is-eq tx-sender (get destination transfer)) err-forbidden)
    
    ;; Can only revise pending transfers
    (asserts! (is-eq (get status transfer) status-pending) err-transfer-finalized)
    
    ;; New deadline must be in the future
    (asserts! (> new-deadline stacks-block-height) err-bad-input)
    
    ;; Update deadline
    (map-set transfers
      { transfer-id: transfer-id }
      (merge transfer { deadline: new-deadline })
    )
    
    (ok true)
  )
)