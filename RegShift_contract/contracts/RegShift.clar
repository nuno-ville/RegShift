;; title: RegShift
;; version: 1.0.0
;; summary: Regulatory impact synthetic tracking for policy shifts, legislative changes, and compliance framework evolution
;; description: A smart contract to track, record, and manage regulatory changes, policy shifts,
;;              and compliance framework updates with synthetic impact scoring

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-impact-score (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-status (err u105))

;; Impact score range: 0-100
(define-constant min-impact-score u0)
(define-constant max-impact-score u100)

;; data vars
;;
(define-data-var policy-shift-counter uint u0)
(define-data-var legislative-change-counter uint u0)
(define-data-var compliance-framework-counter uint u0)
(define-data-var authorized-reporters (list 100 principal) (list))

;; data maps
;;

;; Policy Shifts: Track regulatory policy changes
(define-map policy-shifts
    { policy-id: uint }
    {
        title: (string-ascii 256),
        description: (string-utf8 1024),
        jurisdiction: (string-ascii 128),
        impact-score: uint,
        effective-date: uint,
        reporter: principal,
        timestamp: uint,
        status: (string-ascii 20)
    }
)

;; Legislative Changes: Track new laws and amendments
(define-map legislative-changes
    { legislative-id: uint }
    {
        title: (string-ascii 256),
        description: (string-utf8 1024),
        jurisdiction: (string-ascii 128),
        law-reference: (string-ascii 128),
        impact-score: uint,
        enactment-date: uint,
        reporter: principal,
        timestamp: uint,
        status: (string-ascii 20)
    }
)

;; Compliance Frameworks: Track compliance framework updates
(define-map compliance-frameworks
    { framework-id: uint }
    {
        title: (string-ascii 256),
        description: (string-utf8 1024),
        framework-type: (string-ascii 64),
        version: (string-ascii 32),
        impact-score: uint,
        implementation-date: uint,
        reporter: principal,
        timestamp: uint,
        status: (string-ascii 20)
    }
)

;; Synthetic Impact Tracking: Aggregate impact by jurisdiction
(define-map jurisdiction-impact
    { jurisdiction: (string-ascii 128) }
    {
        total-impact-score: uint,
        policy-count: uint,
        legislative-count: uint,
        compliance-count: uint,
        last-updated: uint
    }
)

;; Authorization map for reporters
(define-map authorized-reporter-map
    { reporter: principal }
    { authorized: bool }
)

;; public functions
;;

;; Add a new policy shift
(define-public (add-policy-shift
    (title (string-ascii 256))
    (description (string-utf8 1024))
    (jurisdiction (string-ascii 128))
    (impact-score uint)
    (effective-date uint)
    (status (string-ascii 20)))
    (let
        (
            (policy-id (+ (var-get policy-shift-counter) u1))
        )
        (asserts! (is-authorized-reporter tx-sender) err-unauthorized)
        (asserts! (and (>= impact-score min-impact-score) (<= impact-score max-impact-score)) err-invalid-impact-score)

        (map-set policy-shifts
            { policy-id: policy-id }
            {
                title: title,
                description: description,
                jurisdiction: jurisdiction,
                impact-score: impact-score,
                effective-date: effective-date,
                reporter: tx-sender,
                timestamp: stacks-block-height,
                status: status
            }
        )

        (var-set policy-shift-counter policy-id)
        (update-jurisdiction-impact jurisdiction impact-score u1 u0 u0)
        (ok policy-id)
    )
)

;; Add a new legislative change
(define-public (add-legislative-change
    (title (string-ascii 256))
    (description (string-utf8 1024))
    (jurisdiction (string-ascii 128))
    (law-reference (string-ascii 128))
    (impact-score uint)
    (enactment-date uint)
    (status (string-ascii 20)))
    (let
        (
            (legislative-id (+ (var-get legislative-change-counter) u1))
        )
        (asserts! (is-authorized-reporter tx-sender) err-unauthorized)
        (asserts! (and (>= impact-score min-impact-score) (<= impact-score max-impact-score)) err-invalid-impact-score)

        (map-set legislative-changes
            { legislative-id: legislative-id }
            {
                title: title,
                description: description,
                jurisdiction: jurisdiction,
                law-reference: law-reference,
                impact-score: impact-score,
                enactment-date: enactment-date,
                reporter: tx-sender,
                timestamp: stacks-block-height,
                status: status
            }
        )

        (var-set legislative-change-counter legislative-id)
        (update-jurisdiction-impact jurisdiction impact-score u0 u1 u0)
        (ok legislative-id)
    )
)

;; Add a new compliance framework
(define-public (add-compliance-framework
    (title (string-ascii 256))
    (description (string-utf8 1024))
    (framework-type (string-ascii 64))
    (version (string-ascii 32))
    (impact-score uint)
    (implementation-date uint)
    (status (string-ascii 20)))
    (let
        (
            (framework-id (+ (var-get compliance-framework-counter) u1))
        )
        (asserts! (is-authorized-reporter tx-sender) err-unauthorized)
        (asserts! (and (>= impact-score min-impact-score) (<= impact-score max-impact-score)) err-invalid-impact-score)

        (map-set compliance-frameworks
            { framework-id: framework-id }
            {
                title: title,
                description: description,
                framework-type: framework-type,
                version: version,
                impact-score: impact-score,
                implementation-date: implementation-date,
                reporter: tx-sender,
                timestamp: stacks-block-height,
                status: status
            }
        )

        (var-set compliance-framework-counter framework-id)
        (update-jurisdiction-impact "GLOBAL" impact-score u0 u0 u1)
        (ok framework-id)
    )
)

;; Update policy shift status
(define-public (update-policy-status (policy-id uint) (new-status (string-ascii 20)))
    (let
        (
            (policy (unwrap! (map-get? policy-shifts { policy-id: policy-id }) err-not-found))
        )
        (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get reporter policy))) err-unauthorized)

        (map-set policy-shifts
            { policy-id: policy-id }
            (merge policy { status: new-status })
        )
        (ok true)
    )
)

;; Update legislative change status
(define-public (update-legislative-status (legislative-id uint) (new-status (string-ascii 20)))
    (let
        (
            (legislative (unwrap! (map-get? legislative-changes { legislative-id: legislative-id }) err-not-found))
        )
        (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get reporter legislative))) err-unauthorized)

        (map-set legislative-changes
            { legislative-id: legislative-id }
            (merge legislative { status: new-status })
        )
        (ok true)
    )
)

;; Update compliance framework status
(define-public (update-framework-status (framework-id uint) (new-status (string-ascii 20)))
    (let
        (
            (framework (unwrap! (map-get? compliance-frameworks { framework-id: framework-id }) err-not-found))
        )
        (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get reporter framework))) err-unauthorized)

        (map-set compliance-frameworks
            { framework-id: framework-id }
            (merge framework { status: new-status })
        )
        (ok true)
    )
)

;; Authorize a reporter
(define-public (authorize-reporter (reporter principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set authorized-reporter-map { reporter: reporter } { authorized: true })
        (ok true)
    )
)

;; Revoke reporter authorization
(define-public (revoke-reporter (reporter principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set authorized-reporter-map { reporter: reporter } { authorized: false })
        (ok true)
    )
)

;; read only functions
;;

;; Get policy shift details
(define-read-only (get-policy-shift (policy-id uint))
    (map-get? policy-shifts { policy-id: policy-id })
)

;; Get legislative change details
(define-read-only (get-legislative-change (legislative-id uint))
    (map-get? legislative-changes { legislative-id: legislative-id })
)

;; Get compliance framework details
(define-read-only (get-compliance-framework (framework-id uint))
    (map-get? compliance-frameworks { framework-id: framework-id })
)

;; Get jurisdiction impact summary
(define-read-only (get-jurisdiction-impact (jurisdiction (string-ascii 128)))
    (map-get? jurisdiction-impact { jurisdiction: jurisdiction })
)

;; Get total policy shifts count
(define-read-only (get-policy-shift-count)
    (ok (var-get policy-shift-counter))
)

;; Get total legislative changes count
(define-read-only (get-legislative-change-count)
    (ok (var-get legislative-change-counter))
)

;; Get total compliance frameworks count
(define-read-only (get-compliance-framework-count)
    (ok (var-get compliance-framework-counter))
)

;; Check if reporter is authorized
(define-read-only (is-authorized-reporter (reporter principal))
    (default-to false (get authorized (map-get? authorized-reporter-map { reporter: reporter })))
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)

;; private functions
;;

;; Update jurisdiction impact aggregates
(define-private (update-jurisdiction-impact
    (jurisdiction (string-ascii 128))
    (impact-score uint)
    (policy-increment uint)
    (legislative-increment uint)
    (compliance-increment uint))
    (let
        (
            (current-impact (default-to
                { total-impact-score: u0, policy-count: u0, legislative-count: u0, compliance-count: u0, last-updated: u0 }
                (map-get? jurisdiction-impact { jurisdiction: jurisdiction })
            ))
        )
        (map-set jurisdiction-impact
            { jurisdiction: jurisdiction }
            {
                total-impact-score: (+ (get total-impact-score current-impact) impact-score),
                policy-count: (+ (get policy-count current-impact) policy-increment),
                legislative-count: (+ (get legislative-count current-impact) legislative-increment),
                compliance-count: (+ (get compliance-count current-impact) compliance-increment),
                last-updated: stacks-block-height
            }
        )
    )
)
