;; title: GamerDAO
;; version: 1.0.0
;; summary: Gaming community governance contract for server rule voting and tournament organization
;; description: Features stakes escrow, permission-based voting, and automated reward distribution

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-voted (err u103))
(define-constant err-voting-closed (err u104))
(define-constant err-insufficient-stake (err u105))
(define-constant err-tournament-active (err u106))
(define-constant err-tournament-ended (err u107))
(define-constant err-already-registered (err u108))
(define-constant err-invalid-amount (err u109))
(define-constant err-transfer-failed (err u110))

;; data vars
(define-data-var proposal-counter uint u0)
(define-data-var tournament-counter uint u0)
(define-data-var minimum-stake uint u1000000) ;; 1 STX in micro-STX

;; data maps

;; Community member permissions
(define-map members
    principal
    {
        stake: uint,
        voting-power: uint,
        is-admin: bool,
        joined-at: uint
    }
)

;; Governance proposals for server rules
(define-map proposals
    uint
    {
        proposer: principal,
        title: (string-ascii 100),
        description: (string-ascii 500),
        votes-for: uint,
        votes-against: uint,
        end-block: uint,
        executed: bool,
        proposal-type: (string-ascii 20)
    }
)

;; Track who voted on each proposal
(define-map votes
    { proposal-id: uint, voter: principal }
    { vote: bool, power: uint }
)

;; Tournament management
(define-map tournaments
    uint
    {
        organizer: principal,
        name: (string-ascii 100),
        entry-fee: uint,
        prize-pool: uint,
        max-participants: uint,
        participant-count: uint,
        start-block: uint,
        end-block: uint,
        status: (string-ascii 20),
        winner: (optional principal)
    }
)

;; Tournament participants
(define-map tournament-participants
    { tournament-id: uint, participant: principal }
    {
        registered-at: uint,
        stake-amount: uint
    }
)

;; Escrow for stakes and tournament fees
(define-map escrow-balances
    principal
    uint
)

;; public functions

;; Member management
(define-public (join-dao (stake-amount uint))
    (let
        (
            (caller tx-sender)
        )
        (asserts! (>= stake-amount (var-get minimum-stake)) err-insufficient-stake)
        (asserts! (is-none (map-get? members caller)) err-already-registered)

        ;; Transfer stake to contract
        (try! (stx-transfer? stake-amount caller (as-contract tx-sender)))

        ;; Register member
        (map-set members caller {
            stake: stake-amount,
            voting-power: (calculate-voting-power stake-amount),
            is-admin: false,
            joined-at: stacks-block-height
        })

        (ok true)
    )
)

(define-public (add-stake (amount uint))
    (let
        (
            (caller tx-sender)
            (member-data (unwrap! (map-get? members caller) err-not-found))
        )
        (asserts! (> amount u0) err-invalid-amount)

        ;; Transfer additional stake
        (try! (stx-transfer? amount caller (as-contract tx-sender)))

        ;; Update member data
        (map-set members caller (merge member-data {
            stake: (+ (get stake member-data) amount),
            voting-power: (calculate-voting-power (+ (get stake member-data) amount))
        }))

        (ok true)
    )
)

;; Governance functions
(define-public (create-proposal (title (string-ascii 100)) (description (string-ascii 500)) (duration uint) (proposal-type (string-ascii 20)))
    (let
        (
            (caller tx-sender)
            (proposal-id (+ (var-get proposal-counter) u1))
            (member-data (unwrap! (map-get? members caller) err-unauthorized))
        )
        ;; Only members can create proposals
        (asserts! (>= (get stake member-data) (var-get minimum-stake)) err-unauthorized)

        (map-set proposals proposal-id {
            proposer: caller,
            title: title,
            description: description,
            votes-for: u0,
            votes-against: u0,
            end-block: (+ stacks-block-height duration),
            executed: false,
            proposal-type: proposal-type
        })

        (var-set proposal-counter proposal-id)
        (ok proposal-id)
    )
)

(define-public (vote-on-proposal (proposal-id uint) (vote-for bool))
    (let
        (
            (caller tx-sender)
            (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
            (member-data (unwrap! (map-get? members caller) err-unauthorized))
            (voting-power (get voting-power member-data))
        )
        ;; Check if voting is still open
        (asserts! (< stacks-block-height (get end-block proposal)) err-voting-closed)

        ;; Check if already voted
        (asserts! (is-none (map-get? votes { proposal-id: proposal-id, voter: caller })) err-already-voted)

        ;; Record vote
        (map-set votes { proposal-id: proposal-id, voter: caller } {
            vote: vote-for,
            power: voting-power
        })

        ;; Update proposal vote counts
        (if vote-for
            (map-set proposals proposal-id (merge proposal {
                votes-for: (+ (get votes-for proposal) voting-power)
            }))
            (map-set proposals proposal-id (merge proposal {
                votes-against: (+ (get votes-against proposal) voting-power)
            }))
        )

        (ok true)
    )
)

;; Tournament functions
(define-public (create-tournament (name (string-ascii 100)) (entry-fee uint) (max-participants uint) (duration uint))
    (let
        (
            (caller tx-sender)
            (tournament-id (+ (var-get tournament-counter) u1))
            (member-data (unwrap! (map-get? members caller) err-unauthorized))
        )
        ;; Only admins can create tournaments
        (asserts! (get is-admin member-data) err-unauthorized)

        (map-set tournaments tournament-id {
            organizer: caller,
            name: name,
            entry-fee: entry-fee,
            prize-pool: u0,
            max-participants: max-participants,
            participant-count: u0,
            start-block: stacks-block-height,
            end-block: (+ stacks-block-height duration),
            status: "open",
            winner: none
        })

        (var-set tournament-counter tournament-id)
        (ok tournament-id)
    )
)

(define-public (register-for-tournament (tournament-id uint))
    (let
        (
            (caller tx-sender)
            (tournament (unwrap! (map-get? tournaments tournament-id) err-not-found))
            (entry-fee (get entry-fee tournament))
        )
        ;; Check tournament is open
        (asserts! (is-eq (get status tournament) "open") err-tournament-ended)

        ;; Check not already registered
        (asserts! (is-none (map-get? tournament-participants { tournament-id: tournament-id, participant: caller })) err-already-registered)

        ;; Check max participants
        (asserts! (< (get participant-count tournament) (get max-participants tournament)) err-tournament-active)

        ;; Transfer entry fee to contract (escrow)
        (try! (stx-transfer? entry-fee caller (as-contract tx-sender)))

        ;; Register participant
        (map-set tournament-participants { tournament-id: tournament-id, participant: caller } {
            registered-at: stacks-block-height,
            stake-amount: entry-fee
        })

        ;; Update tournament
        (map-set tournaments tournament-id (merge tournament {
            prize-pool: (+ (get prize-pool tournament) entry-fee),
            participant-count: (+ (get participant-count tournament) u1)
        }))

        (ok true)
    )
)

(define-public (declare-winner (tournament-id uint) (winner principal))
    (let
        (
            (caller tx-sender)
            (tournament (unwrap! (map-get? tournaments tournament-id) err-not-found))
            (prize-pool (get prize-pool tournament))
        )
        ;; Only organizer can declare winner
        (asserts! (is-eq caller (get organizer tournament)) err-unauthorized)

        ;; Check tournament is not already ended
        (asserts! (is-eq (get status tournament) "open") err-tournament-ended)

        ;; Verify winner is a participant
        (asserts! (is-some (map-get? tournament-participants { tournament-id: tournament-id, participant: winner })) err-not-found)

        ;; Update tournament status
        (map-set tournaments tournament-id (merge tournament {
            status: "completed",
            winner: (some winner)
        }))

        ;; Distribute prize pool to winner
        (try! (as-contract (stx-transfer? prize-pool tx-sender winner)))

        (ok true)
    )
)

;; Admin functions
(define-public (set-admin (member principal) (is-admin bool))
    (let
        (
            (member-data (unwrap! (map-get? members member) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        (map-set members member (merge member-data {
            is-admin: is-admin
        }))

        (ok true)
    )
)

(define-public (update-minimum-stake (new-minimum uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set minimum-stake new-minimum)
        (ok true)
    )
)

;; read only functions

(define-read-only (get-member (member principal))
    (map-get? members member)
)

(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals proposal-id)
)

(define-read-only (get-vote (proposal-id uint) (voter principal))
    (map-get? votes { proposal-id: proposal-id, voter: voter })
)

(define-read-only (get-tournament (tournament-id uint))
    (map-get? tournaments tournament-id)
)

(define-read-only (get-tournament-participant (tournament-id uint) (participant principal))
    (map-get? tournament-participants { tournament-id: tournament-id, participant: participant })
)

(define-read-only (get-proposal-count)
    (var-get proposal-counter)
)

(define-read-only (get-tournament-count)
    (var-get tournament-counter)
)

(define-read-only (get-minimum-stake)
    (var-get minimum-stake)
)

(define-read-only (is-member (address principal))
    (is-some (map-get? members address))
)

(define-read-only (has-voted (proposal-id uint) (voter principal))
    (is-some (map-get? votes { proposal-id: proposal-id, voter: voter }))
)

;; private functions

(define-private (calculate-voting-power (stake uint))
    ;; Simple formula: voting power = stake / 100000 (to get reasonable numbers)
    (/ stake u100000)
)
