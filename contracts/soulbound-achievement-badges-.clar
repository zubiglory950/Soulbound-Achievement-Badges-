;; (impl-trait SP2PABAF9FTAJYNFZH93XENAJ8FVY99RRM50D2JG9.nft-trait)

(define-non-fungible-token achievement-badge uint)

(define-data-var last-token-id uint u0)
(define-data-var contract-owner principal tx-sender)
(define-data-var paused bool false)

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

(define-map achievement-progress principal {
    login-streak: uint,
    transactions-made: uint,
    contracts-deployed: uint,
    tokens-minted: uint,
    total-activity: uint
})

(define-map milestone-thresholds (string-ascii 32) {
    bronze-threshold: uint,
    silver-threshold: uint,
    gold-threshold: uint,
    legendary-threshold: uint
})

(define-map achievement-prerequisites (string-ascii 32) (list 10 (string-ascii 32)))

(define-map achievement-chains (string-ascii 32) {
    unlocks: (list 5 (string-ascii 32)),
    unlocked-by: (optional (string-ascii 32))
})

(define-map achievement-stats (string-ascii 32) {
    total-awarded: uint,
    first-awarded-at: uint,
    last-awarded-at: uint,
    unique-holders: uint
})

(define-map global-stats {key: (string-ascii 16)} {
    total-users: uint,
    total-achievements-awarded: uint,
    most-popular-achievement: (string-ascii 32),
    rarest-achievement: (string-ascii 32)
})

(define-map authorized-awarders {awarder: principal, achievement-type: (string-ascii 32)} {
    authorized: bool,
    awarded-count: uint,
    authorized-at: uint
})

(define-map awarder-permissions principal {
    can-award-all: bool,
    total-authorized: uint,
    revoked: bool
})

(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-token-not-found (err u102))
(define-constant err-achievement-not-found (err u103))
(define-constant err-achievement-inactive (err u104))
(define-constant err-already-earned (err u105))
(define-constant err-transfer-not-allowed (err u106))
(define-constant err-prerequisites-not-met (err u107))
(define-constant err-invalid-prerequisite (err u108))
(define-constant err-not-authorized (err u109))
(define-constant err-awarder-revoked (err u110))
(define-constant err-contract-paused (err u111))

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

(define-read-only (get-user-progress (user principal))
    (default-to {login-streak: u0, transactions-made: u0, contracts-deployed: u0, tokens-minted: u0, total-activity: u0}
        (map-get? achievement-progress user))
)

(define-read-only (get-milestone-thresholds (milestone-type (string-ascii 32)))
    (map-get? milestone-thresholds milestone-type)
)

(define-read-only (check-milestone-eligibility (user principal) (milestone-type (string-ascii 32)))
    (let (
        (progress (get-user-progress user))
        (thresholds (unwrap! (map-get? milestone-thresholds milestone-type) (err u404)))
        (activity-count (get total-activity progress))
    )
        (if (>= activity-count (get legendary-threshold thresholds))
            (ok "legendary")
            (if (>= activity-count (get gold-threshold thresholds))
                (ok "gold")
                (if (>= activity-count (get silver-threshold thresholds))
                    (ok "silver")
                    (if (>= activity-count (get bronze-threshold thresholds))
                        (ok "bronze")
                        (ok "none")))))
    )
)

(define-read-only (get-achievement-prerequisites (achievement-type (string-ascii 32)))
    (default-to (list) (map-get? achievement-prerequisites achievement-type))
)

(define-read-only (get-achievement-chains (achievement-type (string-ascii 32)))
    (map-get? achievement-chains achievement-type)
)

(define-read-only (check-prerequisites-met (user principal) (achievement-type (string-ascii 32)))
    (let ((required-achievements (get-achievement-prerequisites achievement-type)))
        (fold check-single-prerequisite required-achievements true))
)

(define-read-only (get-unlockable-achievements (user principal))
    (let ((user-badges (get-user-achievements user)))
        (fold collect-unlockable-achievements user-badges (list)))
)

(define-read-only (get-achievement-stats (achievement-type (string-ascii 32)))
    (default-to {total-awarded: u0, first-awarded-at: u0, last-awarded-at: u0, unique-holders: u0}
        (map-get? achievement-stats achievement-type))
)

(define-read-only (get-global-stats)
    (default-to {total-users: u0, total-achievements-awarded: u0, most-popular-achievement: "", rarest-achievement: ""}
        (map-get? global-stats {key: "main"}))
)

(define-read-only (calculate-achievement-rarity (achievement-type (string-ascii 32)))
    (let (
        (stats (get-achievement-stats achievement-type))
        (global (get-global-stats))
        (holders (get unique-holders stats))
        (total-users (get total-users global))
    )
        (if (> total-users u0)
            (ok (* (/ (* holders u10000) total-users) u1))
            (ok u0)))
)

(define-read-only (get-achievement-leaderboard)
    (let ((global (get-global-stats)))
        (ok {
            most-popular: (get most-popular-achievement global),
            rarest: (get rarest-achievement global),
            total-awarded: (get total-achievements-awarded global)
        }))
)

(define-read-only (is-authorized-awarder (awarder principal) (achievement-type (string-ascii 32)))
    (let (
        (specific-auth (default-to {authorized: false, awarded-count: u0, authorized-at: u0}
            (map-get? authorized-awarders {awarder: awarder, achievement-type: achievement-type})))
        (general-perms (default-to {can-award-all: false, total-authorized: u0, revoked: false}
            (map-get? awarder-permissions awarder)))
    )
        (and 
            (not (get revoked general-perms))
            (or (get authorized specific-auth) (get can-award-all general-perms))))
)

(define-read-only (get-awarder-info (awarder principal) (achievement-type (string-ascii 32)))
    (ok {
        specific: (map-get? authorized-awarders {awarder: awarder, achievement-type: achievement-type}),
        general: (map-get? awarder-permissions awarder)
    })
)

(define-read-only (get-awarder-stats (awarder principal))
    (default-to {can-award-all: false, total-authorized: u0, revoked: false}
        (map-get? awarder-permissions awarder))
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

(define-private (check-single-prerequisite (required-achievement (string-ascii 32)) (current-result bool))
    (if (not current-result)
        false
        (is-some (has-achievement tx-sender required-achievement)))
)

(define-private (collect-unlockable-achievements (token-id uint) (current-list (list 20 (string-ascii 32))))
    (let (
        (metadata (get-token-metadata token-id))
        (achievement-type (get achievement-type (default-to 
            {name: "", description: "", image: "", achievement-type: "", earned-at: u0, difficulty: ""}
            metadata)))
        (chain-info (get-achievement-chains achievement-type))
    )
        (if (is-some chain-info)
            (let ((unlocks (get unlocks (unwrap-panic chain-info))))
                (fold append-if-unique unlocks current-list))
            current-list))
)

(define-private (append-if-unique (achievement (string-ascii 32)) (current-list (list 20 (string-ascii 32))))
    (if (is-none (index-of current-list achievement))
        (unwrap-panic (as-max-len? (append current-list achievement) u20))
        current-list)
)

(define-private (update-achievement-stats (achievement-type (string-ascii 32)) (recipient principal))
    (let (
        (current-stats (get-achievement-stats achievement-type))
        (current-block stacks-block-height)
        (first-time (is-eq (get total-awarded current-stats) u0))
    )
        (map-set achievement-stats achievement-type {
            total-awarded: (+ (get total-awarded current-stats) u1),
            first-awarded-at: (if first-time current-block (get first-awarded-at current-stats)),
            last-awarded-at: current-block,
            unique-holders: (+ (get unique-holders current-stats) u1)
        }))
)

(define-private (update-global-stats)
    (let (
        (current-global (get-global-stats))
    )
        (map-set global-stats {key: "main"} 
            (merge current-global {
                total-achievements-awarded: (+ (get total-achievements-awarded current-global) u1)
            })))
)

(define-private (update-awarder-count (awarder principal) (achievement-type (string-ascii 32)))
    (let (
        (current-auth (default-to {authorized: false, awarded-count: u0, authorized-at: u0}
            (map-get? authorized-awarders {awarder: awarder, achievement-type: achievement-type})))
    )
        (if (get authorized current-auth)
            (map-set authorized-awarders {awarder: awarder, achievement-type: achievement-type}
                (merge current-auth {awarded-count: (+ (get awarded-count current-auth) u1)}))
            false))
)

(define-private (check-award-permission (awarder principal) (achievement-type (string-ascii 32)))
    (or 
        (is-eq awarder (var-get contract-owner))
        (is-authorized-awarder awarder achievement-type))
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
        (asserts! (not (var-get paused)) err-contract-paused)
        (asserts! (check-award-permission tx-sender achievement-type) err-not-authorized)
        (asserts! (get active template) err-achievement-inactive)
        (asserts! (not (is-some (has-achievement recipient achievement-type))) err-already-earned)
        (asserts! (check-prerequisites-met recipient achievement-type) err-prerequisites-not-met)
        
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
        
        (update-achievement-stats achievement-type recipient)
        (update-global-stats)
        (update-awarder-count tx-sender achievement-type)
        (var-set last-token-id new-token-id)
        (ok new-token-id)
    )
)

(define-public (set-paused (value bool))
    (begin
        (asserts! (is-eq tx-sender (var-get contract-owner)) err-owner-only)
        (ok (var-set paused value))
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

(define-public (create-milestone-system 
    (milestone-type (string-ascii 32))
    (bronze-threshold uint)
    (silver-threshold uint)
    (gold-threshold uint)
    (legendary-threshold uint))
    (begin
        (asserts! (is-eq tx-sender (var-get contract-owner)) err-owner-only)
        (ok (map-set milestone-thresholds milestone-type {
            bronze-threshold: bronze-threshold,
            silver-threshold: silver-threshold,
            gold-threshold: gold-threshold,
            legendary-threshold: legendary-threshold
        }))
    )
)

(define-public (update-user-progress 
    (user principal)
    (activity-type (string-ascii 32))
    (increment uint))
    (let (
        (current-progress (get-user-progress user))
        (new-total (+ (get total-activity current-progress) increment))
    )
        (asserts! (is-eq tx-sender (var-get contract-owner)) err-owner-only)
        (if (is-eq activity-type "login")
            (ok (map-set achievement-progress user 
                (merge current-progress {
                    login-streak: (+ (get login-streak current-progress) increment),
                    total-activity: new-total
                })))
            (if (is-eq activity-type "transaction")
                (ok (map-set achievement-progress user 
                    (merge current-progress {
                        transactions-made: (+ (get transactions-made current-progress) increment),
                        total-activity: new-total
                    })))
                (if (is-eq activity-type "contract")
                    (ok (map-set achievement-progress user 
                        (merge current-progress {
                            contracts-deployed: (+ (get contracts-deployed current-progress) increment),
                            total-activity: new-total
                        })))
                    (if (is-eq activity-type "token")
                        (ok (map-set achievement-progress user 
                            (merge current-progress {
                                tokens-minted: (+ (get tokens-minted current-progress) increment),
                                total-activity: new-total
                            })))
                        (ok (map-set achievement-progress user 
                            (merge current-progress {total-activity: new-total})))))))
    )
)

(define-public (award-milestone-achievement 
    (recipient principal) 
    (milestone-type (string-ascii 32)))
    (let (
        (eligibility (unwrap! (check-milestone-eligibility recipient milestone-type) err-achievement-not-found))
        (achievement-id (unwrap-panic (as-max-len? (concat milestone-type "-") u32)))
        (full-achievement-type (unwrap-panic (as-max-len? (concat achievement-id eligibility) u32)))
    )
        (asserts! (is-eq tx-sender (var-get contract-owner)) err-owner-only)
        (asserts! (not (is-eq eligibility "none")) (err u107))
        (award-achievement recipient full-achievement-type)
    )
)

(define-public (set-achievement-prerequisites 
    (achievement-type (string-ascii 32))
    (prerequisites (list 10 (string-ascii 32))))
    (begin
        (asserts! (is-eq tx-sender (var-get contract-owner)) err-owner-only)
        (ok (map-set achievement-prerequisites achievement-type prerequisites))
    )
)

(define-public (create-achievement-chain 
    (achievement-type (string-ascii 32))
    (unlocks (list 5 (string-ascii 32)))
    (unlocked-by (optional (string-ascii 32))))
    (begin
        (asserts! (is-eq tx-sender (var-get contract-owner)) err-owner-only)
        (ok (map-set achievement-chains achievement-type {
            unlocks: unlocks,
            unlocked-by: unlocked-by
        }))
    )
)

(define-public (award-with-prerequisites 
    (recipient principal) 
    (achievement-type (string-ascii 32)))
    (begin
        (asserts! (is-eq tx-sender (var-get contract-owner)) err-owner-only)
        (asserts! (check-prerequisites-met recipient achievement-type) err-prerequisites-not-met)
        (award-achievement recipient achievement-type)
    )
)

(define-public (initialize-global-stats)
    (begin
        (asserts! (is-eq tx-sender (var-get contract-owner)) err-owner-only)
        (ok (map-set global-stats {key: "main"} {
            total-users: u0,
            total-achievements-awarded: u0,
            most-popular-achievement: "",
            rarest-achievement: ""
        }))
    )
)

(define-public (update-user-count (new-count uint))
    (let ((current-global (get-global-stats)))
        (asserts! (is-eq tx-sender (var-get contract-owner)) err-owner-only)
        (ok (map-set global-stats {key: "main"}
            (merge current-global {total-users: new-count})))
    )
)

(define-public (refresh-leaderboard)
    (let (
        (current-global (get-global-stats))
        (first-login-stats (get-achievement-stats "first-login"))
        (legend-stats (get-achievement-stats "legend"))
    )
        (asserts! (is-eq tx-sender (var-get contract-owner)) err-owner-only)
        (ok (map-set global-stats {key: "main"}
            (merge current-global {
                most-popular-achievement: (if (> (get total-awarded first-login-stats) u0) "first-login" ""),
                rarest-achievement: (if (and (> (get total-awarded legend-stats) u0) 
                                           (< (get total-awarded legend-stats) (get total-awarded first-login-stats))) 
                                      "legend" "")
            })))
    )
)

(define-public (authorize-awarder (awarder principal) (achievement-type (string-ascii 32)))
    (let (
        (current-perms (default-to {can-award-all: false, total-authorized: u0, revoked: false}
            (map-get? awarder-permissions awarder)))
    )
        (asserts! (is-eq tx-sender (var-get contract-owner)) err-owner-only)
        (map-set authorized-awarders {awarder: awarder, achievement-type: achievement-type} {
            authorized: true,
            awarded-count: u0,
            authorized-at: stacks-block-height
        })
        (ok (map-set awarder-permissions awarder
            (merge current-perms {total-authorized: (+ (get total-authorized current-perms) u1)})))
    )
)

(define-public (revoke-awarder (awarder principal) (achievement-type (string-ascii 32)))
    (let (
        (current-auth (unwrap! (map-get? authorized-awarders {awarder: awarder, achievement-type: achievement-type})
            err-not-authorized))
    )
        (asserts! (is-eq tx-sender (var-get contract-owner)) err-owner-only)
        (ok (map-set authorized-awarders {awarder: awarder, achievement-type: achievement-type}
            (merge current-auth {authorized: false})))
    )
)

(define-public (grant-global-award-permission (awarder principal))
    (let (
        (current-perms (default-to {can-award-all: false, total-authorized: u0, revoked: false}
            (map-get? awarder-permissions awarder)))
    )
        (asserts! (is-eq tx-sender (var-get contract-owner)) err-owner-only)
        (ok (map-set awarder-permissions awarder
            (merge current-perms {can-award-all: true})))
    )
)

(define-public (revoke-all-permissions (awarder principal))
    (let (
        (current-perms (default-to {can-award-all: false, total-authorized: u0, revoked: false}
            (map-get? awarder-permissions awarder)))
    )
        (asserts! (is-eq tx-sender (var-get contract-owner)) err-owner-only)
        (ok (map-set awarder-permissions awarder
            (merge current-perms {can-award-all: false, revoked: true})))
    )
)

(begin
    (try! (create-achievement-template "first-login" "First Steps" "Welcome to the platform! You've taken your first step." "https://example.com/first-login.png" "bronze"))
    (try! (create-achievement-template "early-adopter" "Early Adopter" "One of the first 100 users on the platform." "https://example.com/early-adopter.png" "silver"))
    (try! (create-achievement-template "power-user" "Power User" "Completed 50 actions on the platform." "https://example.com/power-user.png" "gold"))
    (try! (create-achievement-template "legend" "Platform Legend" "Achieved legendary status through exceptional contributions." "https://example.com/legend.png" "legendary"))
    (try! (create-achievement-template "activity-bronze" "Active Contributor" "Reached bronze activity milestone." "https://example.com/activity-bronze.png" "bronze"))
    (try! (create-achievement-template "activity-silver" "Dedicated User" "Reached silver activity milestone." "https://example.com/activity-silver.png" "silver"))
    (try! (create-achievement-template "activity-gold" "Platform Expert" "Reached gold activity milestone." "https://example.com/activity-gold.png" "gold"))
    (try! (create-achievement-template "activity-legendary" "Ultimate Champion" "Reached legendary activity milestone." "https://example.com/activity-legendary.png" "legendary"))
    (try! (create-achievement-template "veteran" "Platform Veteran" "Mastered the platform through dedication." "https://example.com/veteran.png" "legendary"))
    (try! (create-milestone-system "activity" u10 u50 u150 u500))
    (try! (set-achievement-prerequisites "early-adopter" (list "first-login")))
    (try! (set-achievement-prerequisites "power-user" (list "first-login" "early-adopter")))
    (try! (set-achievement-prerequisites "legend" (list "power-user" "activity-gold")))
    (try! (set-achievement-prerequisites "veteran" (list "legend" "activity-legendary")))
    (try! (create-achievement-chain "first-login" (list "early-adopter") none))
    (try! (create-achievement-chain "early-adopter" (list "power-user") (some "first-login")))
    (try! (create-achievement-chain "power-user" (list "legend") (some "early-adopter")))
    (try! (create-achievement-chain "legend" (list "veteran") (some "power-user")))
    (try! (initialize-global-stats))
    (ok true)
)
