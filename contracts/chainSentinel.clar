;; ------------------------------
;; New constants for rewards/slashing
(define-constant CONTRACT_OWNER tx-sender) ;; Set contract deployer as owner
(define-data-var min-oracle-count uint u3) ;; Minimum number of oracles required
(define-data-var price-staleness-threshold uint u100)
(define-data-var max-price-deviation uint u10)
(define-data-var current-round-id uint u0)
(define-constant REWARD_PER_SUBMISSION u100000) ;; 0.1 STX in micro-STX
(define-constant SLASH_PENALTY u200000) ;; 0.2 STX
(define-constant ERR_UNAUTHORIZED (err u401)) ;; Unauthorized access error

;; Oracle deposits
(define-map oracle-deposits { oracle: principal } { balance: uint })

;; Authorized oracles and their reputation
(define-map authorized-oracles { oracle: principal } { reputation-score: uint })

;; Historical price storage by round
(define-map historical-prices
  { chain_key: uint, dex_key: uint, round_id: uint }
  { price: uint, confidence: uint, timestamp: uint }
)

;; ------------------------------
;; Update contract parameters (owner-only)
(define-public (set-parameters 
  (new-min-oracles uint)
  (new-staleness-threshold uint)
  (new-max-deviation uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (var-set min-oracle-count new-min-oracles)
    (var-set price-staleness-threshold new-staleness-threshold)
    (var-set max-price-deviation new-max-deviation)
    (ok true)
  )
)

;; ------------------------------
;; Oracle deposit for participation
(define-public (deposit-collateral)
  (begin
    (map-set oracle-deposits { oracle: tx-sender }
      { balance: (+ (default-to u0 (get balance (map-get? oracle-deposits { oracle: tx-sender }))) (stx-get-balance tx-sender)) }
    )
    (ok true)
  )
)

;; ------------------------------
;; Reward or penalize oracle
(define-private (adjust-reputation (oracle principal) (accuracy uint))
  (let ((oracle-data (unwrap! (map-get? authorized-oracles { oracle: oracle }) ERR_UNAUTHORIZED)))
    (begin
      (map-set authorized-oracles { oracle: oracle }
        (merge oracle-data {
          reputation-score: (if (> accuracy u95)
            (+ (get reputation-score oracle-data) u5)
            (if (< accuracy u80)
             (if (< (- (get reputation-score oracle-data) u5) u0) u0 (- (get reputation-score oracle-data) u5))
              (get reputation-score oracle-data)
            )
          )
        })
      )
      (ok true)
    )
  )
)

(define-private (reward-oracle (oracle principal))
  (stx-transfer? REWARD_PER_SUBMISSION CONTRACT_OWNER oracle)
)

(define-private (slash-oracle (oracle principal))
  (let ((deposit (map-get? oracle-deposits { oracle: oracle })))
    (if (is-some deposit)
      (stx-transfer? SLASH_PENALTY CONTRACT_OWNER CONTRACT_OWNER)
      (ok false)
    )
  )
)

;; ------------------------------
;; Weighted median calculation
(define-private (calculate-weighted-median (prices (list 20 uint)) (weights (list 20 uint)))
  ;; Simplified weighted average
  (let ((total-weight (fold + weights u0))
        (weighted-sum (fold + (map * prices weights) u0)))
    (/ weighted-sum total-weight)
  )
)

;; ------------------------------
;; Store historical price data
(define-private (store-historical-price (chain-key uint) (dex-key uint) (round-id uint) (price uint) (confidence uint))
  (map-set historical-prices
    { chain_key: chain-key, dex_key: dex-key, round_id: round-id }
    { price: price, confidence: confidence, timestamp: stacks-block-height }
  )
)

;; ------------------------------
;; Read-only: get historical price by round
(define-read-only (get-historical-price (chain-key uint) (dex-key uint) (round-id uint))
  (map-get? historical-prices { chain_key: chain-key, dex_key: dex-key, round_id: round-id })
)

;; ------------------------------
;; Advance to next round (owner-only)
(define-public (advance-round)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (var-set current-round-id (+ (var-get current-round-id) u1))
    (ok (var-get current-round-id))
  )
)
