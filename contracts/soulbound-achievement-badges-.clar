;; (impl-trait SP2PABAF9FTAJYNFZH93XENAJ8FVY99RRM50D2JG9.nft-trait)

(define-non-fungible-token achievement-badge uint)

(define-data-var last-token-id uint u0)
(define-data-var contract-owner principal tx-sender)

(define-map token-metadata uint {
    name: (string-ascii 64),
    description: (string-ascii 256),
    image: (string-ascii 256),
    achievement-type: (string-ascii 32),
    earned-at: uint,
    difficulty: (string-ascii 16)
})

(define-map user-achievements principal (list 50 uint))
(define-map achievement-templates (string-ascii 32) {
    name: (string-ascii 64),
    description: (string-ascii 256),
    image: (string-ascii 256),
    difficulty: (string-ascii 16),
    active: bool
})

(define-map user-achievement-counts principal {
    total: uint,
    bronze: uint,
    silver: uint,
    gold: uint,
    legendary: uint
})

(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-token-not-found (err u102))
(define-constant err-achievement-not-found (err u103))
(define-constant err-achievement-inactive (err u104))
(define-constant err-already-earned (err u105))
(define-constant err-transfer-not-allowed (err u106))

(define-read-only (get-last-token-id)
    (var-get last-token-id)
)

(define-read-only (get-token-uri (token-id uint))
    (ok (some (get image (default-to 
        {name: "", description: "", image: "", achievement-type: "", earned-at: u0, difficulty: ""}
        (map-get? token-metadata token-id)))))
)

(define-read-only (get-owner (token-id uint))
    (ok (nft-get-owner? achievement-badge token-id))
)

(define-read-only (get-token-metadata (token-id uint))
    (map-get? token-metadata token-id)
)

(define-read-only (get-user-achievements (user principal))
    (default-to (list) (map-get? user-achievements user))
)

(define-read-only (get-user-achievement-counts (user principal))
    (default-to {total: u0, bronze: u0, silver: u0, gold: u0, legendary: u0}
        (map-get? user-achievement-counts user))
)

(define-read-only (get-achievement-template (achievement-type (string-ascii 32)))
    (map-get? achievement-templates achievement-type)
)

(define-read-only (has-achievement (user principal) (achievement-type (string-ascii 32)))
    (let ((user-badges (get-user-achievements user)))
        (fold check-achievement-match user-badges none))
)

(define-private (get-achievement-token-id (user principal) (achievement-type (string-ascii 32)))
    (let ((user-badges (get-user-achievements user)))
        (fold check-achievement-match user-badges none))
)

(define-private (check-achievement-match (token-id uint) (result (optional uint)))
    (if (is-some result)
        result
        (let ((metadata (get-token-metadata token-id)))
            (if (and (is-some metadata)
                     (is-eq (get achievement-type (unwrap-panic metadata)) "first-login"))
                (some token-id)
                none)))
)

(define-public (create-achievement-template 
    (achievement-type (string-ascii 32))
    (name (string-ascii 64))
    (description (string-ascii 256))
    (image (string-ascii 256))
    (difficulty (string-ascii 16)))
    (begin
        (asserts! (is-eq tx-sender (var-get contract-owner)) err-owner-only)
        (ok (map-set achievement-templates achievement-type {
            name: name,
            description: description,
            image: image,
            difficulty: difficulty,
            active: true
        }))
    )
)

(define-public (toggle-achievement-template (achievement-type (string-ascii 32)))
    (let ((template (unwrap! (map-get? achievement-templates achievement-type) err-achievement-not-found)))
        (asserts! (is-eq tx-sender (var-get contract-owner)) err-owner-only)
        (ok (map-set achievement-templates achievement-type 
            (merge template {active: (not (get active template))})))
    )
)

(define-public (award-achievement (recipient principal) (achievement-type (string-ascii 32)))
    (let (
        (template (unwrap! (map-get? achievement-templates achievement-type) err-achievement-not-found))
        (new-token-id (+ (var-get last-token-id) u1))
        (current-achievements (get-user-achievements recipient))
        (current-counts (get-user-achievement-counts recipient))
    )
        (asserts! (is-eq tx-sender (var-get contract-owner)) err-owner-only)
        (asserts! (get active template) err-achievement-inactive)
        (asserts! (not (is-some (has-achievement recipient achievement-type))) err-already-earned)
        
        (try! (nft-mint? achievement-badge new-token-id recipient))
        (map-set token-metadata new-token-id {
            name: (get name template),
            description: (get description template),
            image: (get image template),
            achievement-type: achievement-type,
            earned-at: stacks-block-height,
            difficulty: (get difficulty template)
        })
        
        (map-set user-achievements recipient 
            (unwrap! (as-max-len? (append current-achievements new-token-id) u50) err-already-earned))
        
        (map-set user-achievement-counts recipient 
            (update-achievement-counts current-counts (get difficulty template)))
        
        (var-set last-token-id new-token-id)
        (ok new-token-id)
    )
)

(define-private (update-achievement-counts (counts {total: uint, bronze: uint, silver: uint, gold: uint, legendary: uint}) (difficulty (string-ascii 16)))
    (let ((new-total (+ (get total counts) u1)))
        (if (is-eq difficulty "bronze")
            (merge counts {total: new-total, bronze: (+ (get bronze counts) u1)})
            (if (is-eq difficulty "silver")
                (merge counts {total: new-total, silver: (+ (get silver counts) u1)})
                (if (is-eq difficulty "gold")
                    (merge counts {total: new-total, gold: (+ (get gold counts) u1)})
                    (if (is-eq difficulty "legendary")
                        (merge counts {total: new-total, legendary: (+ (get legendary counts) u1)})
                        (merge counts {total: new-total}))))))
)

(define-public (transfer (token-id uint) (sender principal) (recipient principal))
    err-transfer-not-allowed
)

(define-public (set-contract-owner (new-owner principal))
    (begin
        (asserts! (is-eq tx-sender (var-get contract-owner)) err-owner-only)
        (ok (var-set contract-owner new-owner))
    )
)

(begin
    (try! (create-achievement-template "first-login" "First Steps" "Welcome to the platform! You've taken your first step." "https://example.com/first-login.png" "bronze"))
    (try! (create-achievement-template "early-adopter" "Early Adopter" "One of the first 100 users on the platform." "https://example.com/early-adopter.png" "silver"))
    (try! (create-achievement-template "power-user" "Power User" "Completed 50 actions on the platform." "https://example.com/power-user.png" "gold"))
    (try! (create-achievement-template "legend" "Platform Legend" "Achieved legendary status through exceptional contributions." "https://example.com/legend.png" "legendary"))
    (ok true)
)