
;; title: ResearchFund
;; version: 1.0.0
;; summary: A decentralized voting system for research funding allocation decisions
;; description: This contract enables researchers to submit funding proposals and allows stakeholders to vote on funding allocation

;; traits
;;

;; token definitions
;;

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PROPOSAL-NOT-FOUND (err u101))
(define-constant ERR-VOTING-ENDED (err u102))
(define-constant ERR-ALREADY-VOTED (err u103))
(define-constant ERR-INVALID-AMOUNT (err u104))
(define-constant ERR-INSUFFICIENT-BALANCE (err u105))
(define-constant ERR-PROPOSAL-ALREADY-EXISTS (err u106))
(define-constant ERR-VOTING-NOT-ENDED (err u107))

;; Voting duration in blocks (approximately 7 days assuming 10 min blocks)
(define-constant VOTING-DURATION u1008)

;; data vars
(define-data-var proposal-counter uint u0)
(define-data-var total-fund-balance uint u0)

;; data maps
;; Proposal structure
(define-map proposals
  { proposal-id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    researcher: principal,
    funding-requested: uint,
    votes-for: uint,
    votes-against: uint,
    voting-end-block: uint,
    status: (string-ascii 20) ;; "active", "approved", "rejected", "executed"
  }
)

;; Track who voted on which proposal
(define-map votes
  { proposal-id: uint, voter: principal }
  { vote: bool } ;; true for yes, false for no
)

;; Voter eligibility and voting power
(define-map voters
  { voter: principal }
  { voting-power: uint }
)

;; public functions

;; Initialize voting power for a voter (only contract owner)
(define-public (set-voter-power (voter principal) (power uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set voters { voter: voter } { voting-power: power }))
  )
)

;; Add funds to the research fund (anyone can contribute)
(define-public (add-funds (amount uint))
  (begin
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (var-set total-fund-balance (+ (var-get total-fund-balance) amount))
    (ok amount)
  )
)

;; Submit a research proposal
(define-public (submit-proposal (title (string-ascii 100)) (description (string-ascii 500)) (funding-requested uint))
  (let
    (
      (proposal-id (+ (var-get proposal-counter) u1))
      (voting-end-block (+ block-height VOTING-DURATION))
    )
    (asserts! (> funding-requested u0) ERR-INVALID-AMOUNT)
    (asserts! (<= funding-requested (var-get total-fund-balance)) ERR-INSUFFICIENT-BALANCE)
    
    ;; Create the proposal
    (map-set proposals
      { proposal-id: proposal-id }
      {
        title: title,
        description: description,
        researcher: tx-sender,
        funding-requested: funding-requested,
        votes-for: u0,
        votes-against: u0,
        voting-end-block: voting-end-block,
        status: "active"
      }
    )
    
    ;; Increment proposal counter
    (var-set proposal-counter proposal-id)
    (ok proposal-id)
  )
)

;; Vote on a proposal
(define-public (vote-on-proposal (proposal-id uint) (vote-yes bool))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR-PROPOSAL-NOT-FOUND))
      (voter-info (unwrap! (map-get? voters { voter: tx-sender }) ERR-NOT-AUTHORIZED))
      (voting-power (get voting-power voter-info))
    )
    ;; Check if voting is still active
    (asserts! (< block-height (get voting-end-block proposal)) ERR-VOTING-ENDED)
    (asserts! (is-eq (get status proposal) "active") ERR-VOTING-ENDED)
    
    ;; Check if user hasn't voted yet
    (asserts! (is-none (map-get? votes { proposal-id: proposal-id, voter: tx-sender })) ERR-ALREADY-VOTED)
    
    ;; Record the vote
    (map-set votes
      { proposal-id: proposal-id, voter: tx-sender }
      { vote: vote-yes }
    )
    
    ;; Update vote counts
    (if vote-yes
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal { votes-for: (+ (get votes-for proposal) voting-power) })
      )
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal { votes-against: (+ (get votes-against proposal) voting-power) })
      )
    )
    
    (ok true)
  )
)

;; Finalize proposal voting and execute if approved
(define-public (finalize-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR-PROPOSAL-NOT-FOUND))
    )
    ;; Check if voting period has ended
    (asserts! (>= block-height (get voting-end-block proposal)) ERR-VOTING-NOT-ENDED)
    (asserts! (is-eq (get status proposal) "active") ERR-VOTING-ENDED)
    
    ;; Determine if proposal is approved (simple majority)
    (if (> (get votes-for proposal) (get votes-against proposal))
      ;; Proposal approved - transfer funds
      (begin
        (try! (as-contract (stx-transfer? (get funding-requested proposal) tx-sender (get researcher proposal))))
        (var-set total-fund-balance (- (var-get total-fund-balance) (get funding-requested proposal)))
        (map-set proposals
          { proposal-id: proposal-id }
          (merge proposal { status: "executed" })
        )
        (ok "approved")
      )
      ;; Proposal rejected
      (begin
        (map-set proposals
          { proposal-id: proposal-id }
          (merge proposal { status: "rejected" })
        )
        (ok "rejected")
      )
    )
  )
)

;; read only functions

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals { proposal-id: proposal-id })
)

;; Get voting power of a voter
(define-read-only (get-voter-power (voter principal))
  (default-to u0 (get voting-power (map-get? voters { voter: voter })))
)

;; Get vote of a specific voter on a proposal
(define-read-only (get-user-vote (proposal-id uint) (voter principal))
  (map-get? votes { proposal-id: proposal-id, voter: voter })
)

;; Get current proposal counter
(define-read-only (get-proposal-counter)
  (var-get proposal-counter)
)

;; Get total fund balance
(define-read-only (get-fund-balance)
  (var-get total-fund-balance)
)

;; Check if voting is active for a proposal
(define-read-only (is-voting-active (proposal-id uint))
  (match (map-get? proposals { proposal-id: proposal-id })
    proposal (and 
              (< block-height (get voting-end-block proposal))
              (is-eq (get status proposal) "active"))
    false
  )
)

;; private functions
;;

