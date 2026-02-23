;; Mock sBTC Token Contract for local Clarinet development
;; Replace with the real sBTC contract when deploying to testnet/mainnet

(define-fungible-token sbtc)

(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INSUFFICIENT-BALANCE (err u101))

(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (is-eq tx-sender sender) ERR-NOT-AUTHORIZED)
    (ft-transfer? sbtc amount sender recipient)
  )
)

(define-public (mint (amount uint) (recipient principal))
  (ft-mint? sbtc amount recipient)
)

(define-read-only (get-balance (owner principal))
  (ok (ft-get-balance sbtc owner))
)

(define-read-only (get-total-supply)
  (ok (ft-get-supply sbtc))
)

(define-read-only (get-name)
  (ok "Stacked Bitcoin")
)

(define-read-only (get-symbol)
  (ok "sBTC")
)

(define-read-only (get-decimals)
  (ok u8)
)

(define-read-only (get-token-uri)
  (ok none)
)