;; Token Forge - Custom Token Creation Factory
;; A smart contract factory for creating and managing custom fungible tokens

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-token-exists (err u101))
(define-constant err-invalid-params (err u102))
(define-constant err-not-found (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-insufficient-balance (err u105))

;; Data Variables
(define-data-var token-counter uint u0)
(define-data-var creation-fee uint u1000000) ;; 1 STX in microSTX
(define-data-var factory-paused bool false)

;; Data Maps
(define-map tokens 
    uint 
    {
        creator: principal,
        name: (string-ascii 32),
        symbol: (string-ascii 10),
        decimals: uint,
        total-supply: uint,
        created-at: uint,
        is-active: bool
    }
)

(define-map token-balances 
    {token-id: uint, owner: principal} 
    uint
)

(define-map token-metadata
    uint
    {
        description: (string-utf8 256),
        image-uri: (optional (string-ascii 256)),
        website: (optional (string-ascii 256))
    }
)

(define-map creator-tokens principal (list 50 uint))

;; Read-Only Functions
(define-read-only (get-token-info (token-id uint))
    (map-get? tokens token-id)
)

(define-read-only (get-token-metadata (token-id uint))
    (map-get? token-metadata token-id)
)

(define-read-only (get-balance (token-id uint) (account principal))
    (default-to u0 (map-get? token-balances {token-id: token-id, owner: account}))
)

(define-read-only (get-total-tokens)
    (var-get token-counter)
)

(define-read-only (get-creation-fee)
    (var-get creation-fee)
)

(define-read-only (get-creator-tokens (creator principal))
    (default-to (list) (map-get? creator-tokens creator))
)

(define-read-only (is-factory-paused)
    (var-get factory-paused)
)

;; Private Functions
(define-private (add-to-creator-list (creator principal) (token-id uint))
    (let ((current-list (default-to (list) (map-get? creator-tokens creator))))
        (map-set creator-tokens creator (unwrap-panic (as-max-len? (append current-list token-id) u50)))
    )
)

;; Public Functions
(define-public (create-token 
    (name (string-ascii 32))
    (symbol (string-ascii 10))
    (decimals uint)
    (total-supply uint)
    (description (string-utf8 256))
    (image-uri (optional (string-ascii 256)))
    (website (optional (string-ascii 256)))
)
    (let 
        (
            (token-id (+ (var-get token-counter) u1))
        )
        ;; Validations
        (asserts! (not (var-get factory-paused)) err-unauthorized)
        (asserts! (> (len name) u0) err-invalid-params)
        (asserts! (> (len symbol) u0) err-invalid-params)
        (asserts! (<= decimals u8) err-invalid-params)
        (asserts! (> total-supply u0) err-invalid-params)
        
        ;; Store token information
        (map-set tokens token-id {
            creator: tx-sender,
            name: name,
            symbol: symbol,
            decimals: decimals,
            total-supply: total-supply,
            created-at: stacks-block-height,
            is-active: true
        })
        
        ;; Store metadata
        (map-set token-metadata token-id {
            description: description,
            image-uri: image-uri,
            website: website
        })
        
        ;; Mint initial supply to creator
        (map-set token-balances 
            {token-id: token-id, owner: tx-sender} 
            total-supply
        )
        
        ;; Update creator's token list
        (add-to-creator-list tx-sender token-id)
        
        ;; Increment counter
        (var-set token-counter token-id)
        
        (ok token-id)
    )
)

(define-public (transfer (token-id uint) (amount uint) (sender principal) (recipient principal))
    (let 
        (
            (sender-balance (get-balance token-id sender))
            (recipient-balance (get-balance token-id recipient))
        )
        ;; Validations
        (asserts! (is-eq tx-sender sender) err-unauthorized)
        (asserts! (>= sender-balance amount) err-insufficient-balance)
        (asserts! (is-some (get-token-info token-id)) err-not-found)
        
        ;; Update balances
        (map-set token-balances 
            {token-id: token-id, owner: sender} 
            (- sender-balance amount)
        )
        (map-set token-balances 
            {token-id: token-id, owner: recipient} 
            (+ recipient-balance amount)
        )
        
        (ok true)
    )
)

(define-public (update-token-metadata 
    (token-id uint)
    (description (string-utf8 256))
    (image-uri (optional (string-ascii 256)))
    (website (optional (string-ascii 256)))
)
    (let ((token-info (unwrap! (get-token-info token-id) err-not-found)))
        (asserts! (is-eq tx-sender (get creator token-info)) err-unauthorized)
        
        (map-set token-metadata token-id {
            description: description,
            image-uri: image-uri,
            website: website
        })
        
        (ok true)
    )
)

(define-public (toggle-token-status (token-id uint))
    (let ((token-info (unwrap! (get-token-info token-id) err-not-found)))
        (asserts! (is-eq tx-sender (get creator token-info)) err-unauthorized)
        
        (map-set tokens token-id 
            (merge token-info {is-active: (not (get is-active token-info))})
        )
        
        (ok true)
    )
)

;; Admin Functions
(define-public (set-creation-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set creation-fee new-fee)
        (ok true)
    )
)

(define-public (toggle-factory-pause)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set factory-paused (not (var-get factory-paused)))
        (ok true)
    )
)
