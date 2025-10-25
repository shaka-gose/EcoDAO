;; title: EcoDAO
;; version: 1.0.0
;; summary: Conservation funding protocol with environmental impact tracking
;; description: A decentralized platform for funding conservation projects
;; and tracking their environmental impact through verified metrics.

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
(define-constant err-invalid-amount (err u103))
(define-constant err-project-not-active (err u104))
(define-constant err-project-already-exists (err u105))
(define-constant err-insufficient-funds (err u106))
(define-constant err-already-verified (err u107))
(define-constant err-invalid-status (err u108))

;; Project status constants
(define-constant status-active u1)
(define-constant status-funded u2)
(define-constant status-completed u3)
(define-constant status-cancelled u4)

;; data vars
;;
(define-data-var project-counter uint u0)
(define-data-var platform-fee-percentage uint u2) ;; 2% platform fee

;; data maps
;;

;; Projects mapping
(define-map projects
    uint
    {
        creator: principal,
        title: (string-ascii 100),
        description: (string-utf8 500),
        funding-goal: uint,
        current-funding: uint,
        status: uint,
        created-at: uint,
        completed-at: (optional uint)
    }
)

;; Environmental impact metrics for each project
(define-map impact-metrics
    uint
    {
        trees-planted: uint,
        carbon-offset-kg: uint,
        wildlife-protected: uint,
        land-restored-hectares: uint,
        verified: bool,
        verifier: (optional principal),
        verified-at: (optional uint)
    }
)

;; Track contributions per user per project
(define-map contributions
    {project-id: uint, contributor: principal}
    {amount: uint, contributed-at: uint}
)

;; Track total contributions per user
(define-map user-total-contributions
    principal
    uint
)

;; Project milestones
(define-map project-milestones
    {project-id: uint, milestone-id: uint}
    {
        description: (string-utf8 200),
        target-amount: uint,
        completed: bool,
        completed-at: (optional uint)
    }
)

;; Track milestone counter per project
(define-map project-milestone-counter
    uint
    uint
)

;; Authorized verifiers for impact metrics
(define-map authorized-verifiers
    principal
    bool
)

;; public functions
;;

;; Create a new conservation project
(define-public (create-project
    (title (string-ascii 100))
    (description (string-utf8 500))
    (funding-goal uint))
    (let
        (
            (project-id (+ (var-get project-counter) u1))
        )
        (asserts! (> funding-goal u0) err-invalid-amount)

        (map-set projects project-id
            {
                creator: tx-sender,
                title: title,
                description: description,
                funding-goal: funding-goal,
                current-funding: u0,
                status: status-active,
                created-at: stacks-block-height,
                completed-at: none
            }
        )

        ;; Initialize impact metrics
        (map-set impact-metrics project-id
            {
                trees-planted: u0,
                carbon-offset-kg: u0,
                wildlife-protected: u0,
                land-restored-hectares: u0,
                verified: false,
                verifier: none,
                verified-at: none
            }
        )

        ;; Initialize milestone counter
        (map-set project-milestone-counter project-id u0)

        (var-set project-counter project-id)
        (ok project-id)
    )
)

;; Fund a conservation project
(define-public (fund-project (project-id uint) (amount uint))
    (let
        (
            (project (unwrap! (map-get? projects project-id) err-not-found))
            (current-contribution (default-to u0 (get amount (map-get? contributions {project-id: project-id, contributor: tx-sender}))))
            (user-total (default-to u0 (map-get? user-total-contributions tx-sender)))
        )
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (is-eq (get status project) status-active) err-project-not-active)

        ;; Transfer funds to contract
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))

        ;; Update project funding
        (map-set projects project-id
            (merge project {current-funding: (+ (get current-funding project) amount)})
        )

        ;; Update contribution record
        (map-set contributions
            {project-id: project-id, contributor: tx-sender}
            {amount: (+ current-contribution amount), contributed-at: stacks-block-height}
        )

        ;; Update user total contributions
        (map-set user-total-contributions tx-sender (+ user-total amount))

        ;; Check if funding goal reached
        (if (>= (+ (get current-funding project) amount) (get funding-goal project))
            (map-set projects project-id (merge project {status: status-funded}))
            true
        )

        (ok true)
    )
)

;; Update environmental impact metrics (only project creator)
(define-public (update-impact-metrics
    (project-id uint)
    (trees-planted uint)
    (carbon-offset-kg uint)
    (wildlife-protected uint)
    (land-restored-hectares uint))
    (let
        (
            (project (unwrap! (map-get? projects project-id) err-not-found))
            (metrics (unwrap! (map-get? impact-metrics project-id) err-not-found))
        )
        (asserts! (is-eq tx-sender (get creator project)) err-unauthorized)
        (asserts! (not (get verified metrics)) err-already-verified)

        (map-set impact-metrics project-id
            (merge metrics {
                trees-planted: trees-planted,
                carbon-offset-kg: carbon-offset-kg,
                wildlife-protected: wildlife-protected,
                land-restored-hectares: land-restored-hectares
            })
        )

        (ok true)
    )
)

;; Verify impact metrics (only authorized verifiers)
(define-public (verify-impact-metrics (project-id uint))
    (let
        (
            (metrics (unwrap! (map-get? impact-metrics project-id) err-not-found))
        )
        (asserts! (default-to false (map-get? authorized-verifiers tx-sender)) err-unauthorized)
        (asserts! (not (get verified metrics)) err-already-verified)

        (map-set impact-metrics project-id
            (merge metrics {
                verified: true,
                verifier: (some tx-sender),
                verified-at: (some stacks-block-height)
            })
        )

        (ok true)
    )
)

;; Add a milestone to a project
(define-public (add-milestone
    (project-id uint)
    (description (string-utf8 200))
    (target-amount uint))
    (let
        (
            (project (unwrap! (map-get? projects project-id) err-not-found))
            (milestone-counter (default-to u0 (map-get? project-milestone-counter project-id)))
            (milestone-id (+ milestone-counter u1))
        )
        (asserts! (is-eq tx-sender (get creator project)) err-unauthorized)
        (asserts! (> target-amount u0) err-invalid-amount)

        (map-set project-milestones
            {project-id: project-id, milestone-id: milestone-id}
            {
                description: description,
                target-amount: target-amount,
                completed: false,
                completed-at: none
            }
        )

        (map-set project-milestone-counter project-id milestone-id)

        (ok milestone-id)
    )
)

;; Mark milestone as completed
(define-public (complete-milestone (project-id uint) (milestone-id uint))
    (let
        (
            (project (unwrap! (map-get? projects project-id) err-not-found))
            (milestone (unwrap! (map-get? project-milestones {project-id: project-id, milestone-id: milestone-id}) err-not-found))
        )
        (asserts! (is-eq tx-sender (get creator project)) err-unauthorized)
        (asserts! (>= (get current-funding project) (get target-amount milestone)) err-insufficient-funds)

        (map-set project-milestones
            {project-id: project-id, milestone-id: milestone-id}
            (merge milestone {
                completed: true,
                completed-at: (some stacks-block-height)
            })
        )

        (ok true)
    )
)

;; Complete a project
(define-public (complete-project (project-id uint))
    (let
        (
            (project (unwrap! (map-get? projects project-id) err-not-found))
        )
        (asserts! (is-eq tx-sender (get creator project)) err-unauthorized)
        (asserts! (is-eq (get status project) status-funded) err-invalid-status)

        (map-set projects project-id
            (merge project {
                status: status-completed,
                completed-at: (some stacks-block-height)
            })
        )

        (ok true)
    )
)

;; Withdraw funds (only project creator, only if funded)
(define-public (withdraw-funds (project-id uint))
    (let
        (
            (project (unwrap! (map-get? projects project-id) err-not-found))
            (available-funds (get current-funding project))
            (platform-fee (/ (* available-funds (var-get platform-fee-percentage)) u100))
            (creator-amount (- available-funds platform-fee))
        )
        (asserts! (is-eq tx-sender (get creator project)) err-unauthorized)
        (asserts! (is-eq (get status project) status-funded) err-invalid-status)
        (asserts! (> available-funds u0) err-insufficient-funds)

        ;; Transfer funds to creator (minus platform fee)
        (try! (as-contract (stx-transfer? creator-amount tx-sender (get creator project))))

        ;; Transfer platform fee to contract owner
        (try! (as-contract (stx-transfer? platform-fee tx-sender contract-owner)))

        ;; Update project
        (map-set projects project-id
            (merge project {current-funding: u0})
        )

        (ok creator-amount)
    )
)

;; Add authorized verifier (only contract owner)
(define-public (add-verifier (verifier principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set authorized-verifiers verifier true)
        (ok true)
    )
)

;; Remove authorized verifier (only contract owner)
(define-public (remove-verifier (verifier principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set authorized-verifiers verifier false)
        (ok true)
    )
)

;; Update platform fee (only contract owner)
(define-public (update-platform-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= new-fee u10) err-invalid-amount) ;; Max 10% fee
        (var-set platform-fee-percentage new-fee)
        (ok true)
    )
)

;; read only functions
;;

;; Get project details
(define-read-only (get-project (project-id uint))
    (map-get? projects project-id)
)

;; Get impact metrics
(define-read-only (get-impact-metrics (project-id uint))
    (map-get? impact-metrics project-id)
)

;; Get contribution details
(define-read-only (get-contribution (project-id uint) (contributor principal))
    (map-get? contributions {project-id: project-id, contributor: contributor})
)

;; Get user total contributions
(define-read-only (get-user-total-contributions (user principal))
    (default-to u0 (map-get? user-total-contributions user))
)

;; Get milestone details
(define-read-only (get-milestone (project-id uint) (milestone-id uint))
    (map-get? project-milestones {project-id: project-id, milestone-id: milestone-id})
)

;; Get project milestone count
(define-read-only (get-milestone-count (project-id uint))
    (default-to u0 (map-get? project-milestone-counter project-id))
)

;; Check if user is authorized verifier
(define-read-only (is-authorized-verifier (verifier principal))
    (default-to false (map-get? authorized-verifiers verifier))
)

;; Get current project counter
(define-read-only (get-project-counter)
    (var-get project-counter)
)

;; Get platform fee percentage
(define-read-only (get-platform-fee)
    (var-get platform-fee-percentage)
)

;; Get contract owner
(define-read-only (get-contract-owner)
    contract-owner
)

;; private functions
;;
