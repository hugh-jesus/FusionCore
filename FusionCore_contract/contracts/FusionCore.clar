;; title: FusionCore
;; version: 1.0.0
;; summary: Revolutionary energy token tracking fusion reactor progress
;; description: A comprehensive smart contract for tracking fusion reactor progress,
;; breakthrough energy research, and next-gen power technology with a native energy token.

;; traits
;; SIP-010 Fungible Token Standard compatible
;; Note: External trait implementation can be added when deploying to mainnet/testnet

;; token definitions
(define-fungible-token fusion-energy)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-reactor-not-found (err u103))
(define-constant err-reactor-exists (err u104))
(define-constant err-invalid-status (err u105))
(define-constant err-insufficient-balance (err u106))

;; Token constants
(define-constant token-name "FusionCore Energy Token")
(define-constant token-symbol "FUSION")
(define-constant token-decimals u6)
(define-constant token-uri u"https://fusioncore.energy/token-metadata.json")

;; data vars
(define-data-var total-reactors uint u0)
(define-data-var total-energy-generated uint u0)
(define-data-var total-milestones uint u0)
(define-data-var token-supply uint u0)

;; data maps
;; Reactor tracking
(define-map reactors
    { reactor-id: uint }
    {
        name: (string-ascii 50),
        operator: principal,
        status: (string-ascii 20),
        power-output: uint,
        efficiency: uint,
        created-at: uint,
        last-updated: uint
    }
)

;; Research milestones
(define-map milestones
    { milestone-id: uint }
    {
        title: (string-ascii 100),
        description: (string-ascii 500),
        reactor-id: uint,
        energy-breakthrough: uint,
        researcher: principal,
        timestamp: uint
    }
)

;; Energy production records
(define-map energy-records
    { reactor-id: uint, period: uint }
    {
        energy-produced: uint,
        timestamp: uint,
        verified: bool
    }
)

;; Reactor operators authorization
(define-map authorized-operators
    { operator: principal }
    { authorized: bool }
)

;; SIP-010 Standard Functions

;; Get token name
(define-read-only (get-name)
    (ok token-name)
)

;; Get token symbol
(define-read-only (get-symbol)
    (ok token-symbol)
)

;; Get token decimals
(define-read-only (get-decimals)
    (ok token-decimals)
)

;; Get balance of an account
(define-read-only (get-balance (account principal))
    (ok (ft-get-balance fusion-energy account))
)

;; Get total supply
(define-read-only (get-total-supply)
    (ok (var-get token-supply))
)

;; Get token URI
(define-read-only (get-token-uri)
    (ok (some token-uri))
)

;; Transfer tokens
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
    (begin
        (asserts! (is-eq tx-sender sender) err-not-authorized)
        (asserts! (> amount u0) err-invalid-amount)
        (try! (ft-transfer? fusion-energy amount sender recipient))
        (match memo to-print (print to-print) 0x)
        (ok true)
    )
)

;; public functions

;; Mint energy tokens (only contract owner or authorized operators)
(define-public (mint (amount uint) (recipient principal))
    (begin
        (asserts! (or (is-eq tx-sender contract-owner) (is-authorized-operator tx-sender)) err-owner-only)
        (asserts! (> amount u0) err-invalid-amount)
        (try! (ft-mint? fusion-energy amount recipient))
        (var-set token-supply (+ (var-get token-supply) amount))
        (ok true)
    )
)

;; Register a new fusion reactor
(define-public (register-reactor (reactor-id uint) (name (string-ascii 50)) (operator principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-none (map-get? reactors { reactor-id: reactor-id })) err-reactor-exists)
        (map-set reactors
            { reactor-id: reactor-id }
            {
                name: name,
                operator: operator,
                status: "initialized",
                power-output: u0,
                efficiency: u0,
                created-at: stacks-block-height,
                last-updated: stacks-block-height
            }
        )
        (var-set total-reactors (+ (var-get total-reactors) u1))
        (ok reactor-id)
    )
)

;; Update reactor status
(define-public (update-reactor-status (reactor-id uint) (new-status (string-ascii 20)) (power-output uint) (efficiency uint))
    (let
        (
            (reactor (unwrap! (map-get? reactors { reactor-id: reactor-id }) err-reactor-not-found))
        )
        (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get operator reactor))) err-not-authorized)
        (map-set reactors
            { reactor-id: reactor-id }
            (merge reactor {
                status: new-status,
                power-output: power-output,
                efficiency: efficiency,
                last-updated: stacks-block-height
            })
        )
        (ok true)
    )
)

;; Record energy production and mint tokens as reward
(define-public (record-energy-production (reactor-id uint) (period uint) (energy-produced uint))
    (let
        (
            (reactor (unwrap! (map-get? reactors { reactor-id: reactor-id }) err-reactor-not-found))
            (token-reward (/ energy-produced u1000)) ;; 1 token per 1000 units of energy
        )
        (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get operator reactor))) err-not-authorized)
        (map-set energy-records
            { reactor-id: reactor-id, period: period }
            {
                energy-produced: energy-produced,
                timestamp: stacks-block-height,
                verified: true
            }
        )
        (var-set total-energy-generated (+ (var-get total-energy-generated) energy-produced))

        ;; Mint tokens as reward for energy production
        (if (> token-reward u0)
            (try! (ft-mint? fusion-energy token-reward (get operator reactor)))
            true
        )
        (var-set token-supply (+ (var-get token-supply) token-reward))
        (ok energy-produced)
    )
)

;; Record a research milestone
(define-public (record-milestone
    (milestone-id uint)
    (title (string-ascii 100))
    (description (string-ascii 500))
    (reactor-id uint)
    (energy-breakthrough uint)
)
    (let
        (
            (reactor (unwrap! (map-get? reactors { reactor-id: reactor-id }) err-reactor-not-found))
            (milestone-reward u1000000) ;; 1 token (with 6 decimals) for milestone
        )
        (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get operator reactor))) err-not-authorized)
        (map-set milestones
            { milestone-id: milestone-id }
            {
                title: title,
                description: description,
                reactor-id: reactor-id,
                energy-breakthrough: energy-breakthrough,
                researcher: tx-sender,
                timestamp: stacks-block-height
            }
        )
        (var-set total-milestones (+ (var-get total-milestones) u1))

        ;; Mint tokens as reward for breakthrough
        (try! (ft-mint? fusion-energy milestone-reward tx-sender))
        (var-set token-supply (+ (var-get token-supply) milestone-reward))
        (ok milestone-id)
    )
)

;; Authorize an operator
(define-public (authorize-operator (operator principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set authorized-operators { operator: operator } { authorized: true })
        (ok true)
    )
)

;; Revoke operator authorization
(define-public (revoke-operator (operator principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set authorized-operators { operator: operator } { authorized: false })
        (ok true)
    )
)

;; read only functions

;; Get reactor details
(define-read-only (get-reactor (reactor-id uint))
    (ok (map-get? reactors { reactor-id: reactor-id }))
)

;; Get milestone details
(define-read-only (get-milestone (milestone-id uint))
    (ok (map-get? milestones { milestone-id: milestone-id }))
)

;; Get energy record
(define-read-only (get-energy-record (reactor-id uint) (period uint))
    (ok (map-get? energy-records { reactor-id: reactor-id, period: period }))
)

;; Get total reactors
(define-read-only (get-total-reactors)
    (ok (var-get total-reactors))
)

;; Get total energy generated
(define-read-only (get-total-energy-generated)
    (ok (var-get total-energy-generated))
)

;; Get total milestones
(define-read-only (get-total-milestones)
    (ok (var-get total-milestones))
)

;; Check if operator is authorized
(define-read-only (is-authorized-operator (operator principal))
    (default-to false (get authorized (map-get? authorized-operators { operator: operator })))
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)

;; private functions

;; Validate reactor status
(define-private (is-valid-status (status (string-ascii 20)))
    (or
        (is-eq status "initialized")
        (or (is-eq status "operational")
            (or (is-eq status "maintenance")
                (or (is-eq status "shutdown")
                    (is-eq status "breakthrough")
                )
            )
        )
    )
)
