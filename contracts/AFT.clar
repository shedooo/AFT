(define-constant ERR-NOT-AUTHORIZED u100)
(define-constant ERR-INVALID-INPUT u400)
(define-constant ERR-TOKEN-NOT-FOUND u404)
(define-constant ERR-ALREADY-MINTED u409)

(define-data-var contract-owner principal tx-sender)

(define-data-var age-threshold-young uint u52500)
(define-data-var age-threshold-adult uint u105000)

(define-data-var default-base-uri (string-ascii 200) "https://api.game.com/metadata/")
(define-data-var suffix-young (string-ascii 56) "young.json")
(define-data-var suffix-adult (string-ascii 56) "adult.json")
(define-data-var suffix-elder (string-ascii 56) "elderly.json")

(define-map token-mint-block {token-id: uint} {minted-at: uint})
(define-map token-base-uri {token-id: uint} {base-uri: (string-ascii 200)})

(define-private (is-owner (sender principal))
  (is-eq sender (var-get contract-owner))
)

(define-read-only (get-token-base-uri (token-id uint))
  (match (map-get? token-base-uri {token-id: token-id})
    entry (get base-uri entry)
    (var-get default-base-uri)
  )
)

(define-read-only (get-tier-suffix (age uint))
  (let (
    (young-max (var-get age-threshold-young))
    (adult-max (var-get age-threshold-adult))
  )
    (if (<= age young-max)
      (var-get suffix-young)
      (if (<= age adult-max)
        (var-get suffix-adult)
        (var-get suffix-elder)
      )
    )
  )
)

(define-private (resolve-token-uri (token-id uint))
  (match (map-get? token-mint-block {token-id: token-id})
    record
    (let (
      (minted-at (get minted-at record))
    )
      (if (> minted-at burn-block-height)
        (err ERR-INVALID-INPUT)
        (let (
          (age (- burn-block-height minted-at))
          (base (get-token-base-uri token-id))
          (suffix (get-tier-suffix age))
        )
          (ok (some (concat base suffix)))
        )
      )
    )
    (err ERR-TOKEN-NOT-FOUND)
  )
)

(define-read-only (get-token-uri (token-id uint))
  (match (resolve-token-uri token-id)
    uri uri
    err-value none
  )
)

(define-read-only (get-token-uri-response (token-id uint))
  (resolve-token-uri token-id)
)

(define-public (record-mint (token-id uint))
  (begin
    (asserts! (is-owner tx-sender) (err ERR-NOT-AUTHORIZED))
    (asserts! (is-none (map-get? token-mint-block {token-id: token-id})) (err ERR-ALREADY-MINTED))
    (map-set token-mint-block {token-id: token-id} {minted-at: burn-block-height})
    (ok true)
  )
)

(define-public (set-token-base-uri (token-id uint) (base-uri (string-ascii 200)))
  (begin
    (asserts! (is-owner tx-sender) (err ERR-NOT-AUTHORIZED))
    (map-set token-base-uri {token-id: token-id} {base-uri: base-uri})
    (ok true)
  )
)

(define-public (set-default-base-uri (base-uri (string-ascii 200)))
  (begin
    (asserts! (is-owner tx-sender) (err ERR-NOT-AUTHORIZED))
    (var-set default-base-uri base-uri)
    (ok true)
  )
)

(define-public (set-tier-suffixes (young (string-ascii 56)) (adult (string-ascii 56)) (elder (string-ascii 56)))
  (begin
    (asserts! (is-owner tx-sender) (err ERR-NOT-AUTHORIZED))
    (var-set suffix-young young)
    (var-set suffix-adult adult)
    (var-set suffix-elder elder)
    (ok true)
  )
)

(define-public (set-age-thresholds (young-max uint) (adult-max uint))
  (begin
    (asserts! (is-owner tx-sender) (err ERR-NOT-AUTHORIZED))
    (asserts! (< young-max adult-max) (err ERR-INVALID-INPUT))
    (var-set age-threshold-young young-max)
    (var-set age-threshold-adult adult-max)
    (ok true)
  )
)

(define-public (transfer-ownership (new-owner principal))
  (begin
    (asserts! (is-owner tx-sender) (err ERR-NOT-AUTHORIZED))
    (var-set contract-owner new-owner)
    (ok true)
  )
)
