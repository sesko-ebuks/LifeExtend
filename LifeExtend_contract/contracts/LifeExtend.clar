
;; title: LifeExtend
;; version: 1.0.0
;; summary: Longevity science tracker for anti-aging research and life extension therapies
;; description: A decentralized platform to track and verify breakthroughs in longevity science,
;;              anti-aging research, life extension therapies, and biotech innovations

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-input (err u104))

;; Research category constants
(define-constant CATEGORY-ANTI-AGING u1)
(define-constant CATEGORY-LIFE-EXTENSION u2)
(define-constant CATEGORY-BIOTECH u3)
(define-constant CATEGORY-THERAPY u4)
(define-constant CATEGORY-CLINICAL-TRIAL u5)

;; Research status constants
(define-constant STATUS-PROPOSED u1)
(define-constant STATUS-ACTIVE u2)
(define-constant STATUS-COMPLETED u3)
(define-constant STATUS-VERIFIED u4)

;; data vars
;;
(define-data-var research-nonce uint u0)
(define-data-var breakthrough-nonce uint u0)
(define-data-var therapy-nonce uint u0)

;; data maps
;;

;; Research projects mapping
(define-map research-projects
    uint
    {
        researcher: principal,
        title: (string-ascii 256),
        description: (string-ascii 1024),
        category: uint,
        status: uint,
        funding-goal: uint,
        funding-raised: uint,
        start-block: uint,
        verified: bool
    }
)

;; Breakthrough records mapping
(define-map breakthroughs
    uint
    {
        research-id: uint,
        submitter: principal,
        title: (string-ascii 256),
        description: (string-ascii 1024),
        impact-score: uint,
        verification-count: uint,
        block-height: uint,
        verified: bool
    }
)

;; Life extension therapies mapping
(define-map therapies
    uint
    {
        researcher: principal,
        name: (string-ascii 256),
        description: (string-ascii 1024),
        trial-phase: uint,
        participants: uint,
        efficacy-rate: uint,
        approval-status: bool,
        registered-block: uint
    }
)

;; Research supporters/funders mapping
(define-map research-supporters
    { research-id: uint, supporter: principal }
    { amount: uint, block-height: uint }
)

;; Breakthrough verifiers mapping
(define-map breakthrough-verifiers
    { breakthrough-id: uint, verifier: principal }
    { verified: bool, block-height: uint }
)

;; Researcher reputation mapping
(define-map researcher-reputation
    principal
    {
        total-projects: uint,
        completed-projects: uint,
        total-breakthroughs: uint,
        reputation-score: uint
    }
)

;; public functions
;;

;; Register a new research project
(define-public (register-research (title (string-ascii 256))
                                  (description (string-ascii 1024))
                                  (category uint)
                                  (funding-goal uint))
    (let
        (
            (research-id (+ (var-get research-nonce) u1))
        )
        ;; Validate category
        (asserts! (and (>= category u1) (<= category u5)) err-invalid-input)

        ;; Store research project
        (map-set research-projects research-id
            {
                researcher: tx-sender,
                title: title,
                description: description,
                category: category,
                status: STATUS-PROPOSED,
                funding-goal: funding-goal,
                funding-raised: u0,
                start-block: block-height,
                verified: false
            }
        )

        ;; Update researcher reputation
        (unwrap! (update-researcher-stats tx-sender u1 u0 u0) err-invalid-input)

        ;; Increment nonce
        (var-set research-nonce research-id)

        (ok research-id)
    )
)

;; Submit a breakthrough discovery
(define-public (submit-breakthrough (research-id uint)
                                   (title (string-ascii 256))
                                   (description (string-ascii 1024))
                                   (impact-score uint))
    (let
        (
            (breakthrough-id (+ (var-get breakthrough-nonce) u1))
            (research (unwrap! (map-get? research-projects research-id) err-not-found))
        )
        ;; Validate impact score (1-100)
        (asserts! (and (>= impact-score u1) (<= impact-score u100)) err-invalid-input)

        ;; Store breakthrough
        (map-set breakthroughs breakthrough-id
            {
                research-id: research-id,
                submitter: tx-sender,
                title: title,
                description: description,
                impact-score: impact-score,
                verification-count: u0,
                block-height: block-height,
                verified: false
            }
        )

        ;; Update researcher reputation
        (unwrap! (update-researcher-stats tx-sender u0 u0 u1) err-invalid-input)

        ;; Increment nonce
        (var-set breakthrough-nonce breakthrough-id)

        (ok breakthrough-id)
    )
)

;; Register a life extension therapy
(define-public (register-therapy (name (string-ascii 256))
                                 (description (string-ascii 1024))
                                 (trial-phase uint)
                                 (participants uint)
                                 (efficacy-rate uint))
    (let
        (
            (therapy-id (+ (var-get therapy-nonce) u1))
        )
        ;; Validate trial phase (1-4)
        (asserts! (and (>= trial-phase u1) (<= trial-phase u4)) err-invalid-input)

        ;; Validate efficacy rate (0-100)
        (asserts! (<= efficacy-rate u100) err-invalid-input)

        ;; Store therapy
        (map-set therapies therapy-id
            {
                researcher: tx-sender,
                name: name,
                description: description,
                trial-phase: trial-phase,
                participants: participants,
                efficacy-rate: efficacy-rate,
                approval-status: false,
                registered-block: block-height
            }
        )

        ;; Increment nonce
        (var-set therapy-nonce therapy-id)

        (ok therapy-id)
    )
)

;; Support a research project with funding
(define-public (support-research (research-id uint) (amount uint))
    (let
        (
            (research (unwrap! (map-get? research-projects research-id) err-not-found))
            (current-raised (get funding-raised research))
        )
        ;; Validate amount
        (asserts! (> amount u0) err-invalid-input)

        ;; Record supporter
        (map-set research-supporters
            { research-id: research-id, supporter: tx-sender }
            { amount: amount, block-height: block-height }
        )

        ;; Update funding raised
        (map-set research-projects research-id
            (merge research { funding-raised: (+ current-raised amount) })
        )

        (ok true)
    )
)

;; Verify a breakthrough (requires verification from multiple parties)
(define-public (verify-breakthrough (breakthrough-id uint))
    (let
        (
            (breakthrough (unwrap! (map-get? breakthroughs breakthrough-id) err-not-found))
            (current-verifications (get verification-count breakthrough))
            (already-verified (default-to false
                (get verified (map-get? breakthrough-verifiers
                    { breakthrough-id: breakthrough-id, verifier: tx-sender }))))
        )
        ;; Ensure not already verified by this user
        (asserts! (not already-verified) err-already-exists)

        ;; Record verification
        (map-set breakthrough-verifiers
            { breakthrough-id: breakthrough-id, verifier: tx-sender }
            { verified: true, block-height: block-height }
        )

        ;; Update verification count
        (let
            (
                (new-count (+ current-verifications u1))
            )
            (map-set breakthroughs breakthrough-id
                (merge breakthrough
                    {
                        verification-count: new-count,
                        verified: (>= new-count u3) ;; Verified after 3 confirmations
                    }
                )
            )
        )

        (ok true)
    )
)

;; Update research status
(define-public (update-research-status (research-id uint) (new-status uint))
    (let
        (
            (research (unwrap! (map-get? research-projects research-id) err-not-found))
        )
        ;; Only researcher can update
        (asserts! (is-eq tx-sender (get researcher research)) err-unauthorized)

        ;; Validate status
        (asserts! (and (>= new-status u1) (<= new-status u4)) err-invalid-input)

        ;; Update status
        (map-set research-projects research-id
            (merge research { status: new-status })
        )

        ;; Update completed count if status is completed
        (if (is-eq new-status STATUS-COMPLETED)
            (begin
                (unwrap! (update-researcher-stats tx-sender u0 u1 u0) err-invalid-input)
                (ok true)
            )
            (ok true)
        )
    )
)

;; Approve a therapy (contract owner only)
(define-public (approve-therapy (therapy-id uint))
    (let
        (
            (therapy (unwrap! (map-get? therapies therapy-id) err-not-found))
        )
        ;; Only contract owner can approve
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        ;; Update approval status
        (map-set therapies therapy-id
            (merge therapy { approval-status: true })
        )

        (ok true)
    )
)

;; read only functions
;;

;; Get research project details
(define-read-only (get-research (research-id uint))
    (ok (map-get? research-projects research-id))
)

;; Get breakthrough details
(define-read-only (get-breakthrough (breakthrough-id uint))
    (ok (map-get? breakthroughs breakthrough-id))
)

;; Get therapy details
(define-read-only (get-therapy (therapy-id uint))
    (ok (map-get? therapies therapy-id))
)

;; Get researcher reputation
(define-read-only (get-researcher-reputation (researcher principal))
    (ok (map-get? researcher-reputation researcher))
)

;; Get research support amount
(define-read-only (get-support-amount (research-id uint) (supporter principal))
    (ok (map-get? research-supporters { research-id: research-id, supporter: supporter }))
)

;; Check if user verified a breakthrough
(define-read-only (has-verified-breakthrough (breakthrough-id uint) (verifier principal))
    (ok (map-get? breakthrough-verifiers { breakthrough-id: breakthrough-id, verifier: verifier }))
)

;; Get total research projects count
(define-read-only (get-research-count)
    (ok (var-get research-nonce))
)

;; Get total breakthroughs count
(define-read-only (get-breakthrough-count)
    (ok (var-get breakthrough-nonce))
)

;; Get total therapies count
(define-read-only (get-therapy-count)
    (ok (var-get therapy-nonce))
)

;; private functions
;;

;; Update researcher statistics
(define-private (update-researcher-stats (researcher principal)
                                        (new-projects uint)
                                        (completed-projects uint)
                                        (new-breakthroughs uint))
    (let
        (
            (current-stats (default-to
                { total-projects: u0, completed-projects: u0, total-breakthroughs: u0, reputation-score: u0 }
                (map-get? researcher-reputation researcher)
            ))
            (total-proj (+ (get total-projects current-stats) new-projects))
            (completed-proj (+ (get completed-projects current-stats) completed-projects))
            (total-break (+ (get total-breakthroughs current-stats) new-breakthroughs))
            (new-reputation (+ (+ (* completed-proj u10) (* total-break u5)) total-proj))
        )
        (map-set researcher-reputation researcher
            {
                total-projects: total-proj,
                completed-projects: completed-proj,
                total-breakthroughs: total-break,
                reputation-score: new-reputation
            }
        )
        (ok true)
    )
)
