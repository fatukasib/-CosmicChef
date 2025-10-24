;; Cosmic Chef Showdown - Interstellar Culinary Competition
;; A decentralized cooking competition on Stacks blockchain

;; Contract constants
(define-constant HEAD-JUDGE tx-sender)
(define-constant KITCHEN-ENTRY-DEPOSIT u1000000) ;; 1 STX in micro-STX
(define-constant MIN-CHEFS u2)
(define-constant MAX-CHEFS u100)
(define-constant JUDGES-CUT-PERCENTAGE u5) ;; 5% judges' cut

;; Error constants
(define-constant ERR-NOT-HEAD-JUDGE (err u100))
(define-constant ERR-ALREADY-COMPETING (err u101))
(define-constant ERR-KITCHEN-FULL (err u102))
(define-constant ERR-INSUFFICIENT-CREDITS (err u103))
(define-constant ERR-NOT-ENOUGH-CHEFS (err u104))
(define-constant ERR-SHOWDOWN-CLOSED (err u105))
(define-constant ERR-CREDIT-TRANSFER-FAILED (err u106))

;; Data variables
(define-data-var culinary-episode uint u0)
(define-data-var competition-live bool false)
(define-data-var reward-pot uint u0)
(define-data-var chef-count uint u0)
(define-data-var master-chef principal 'SP000000000000000000002Q6VF78)

;; Data maps
(define-map competing-chefs uint (list 100 principal))
(define-map chef-registration {episode: uint, cook: principal} bool)
(define-map culinary-legends uint {master-chef: principal, prize-amount: uint, total-chefs: uint, crowned-at: uint})

;; Read-only functions
(define-read-only (get-competition-info)
  {
    culinary-episode: (var-get culinary-episode),
    competition-live: (var-get competition-live),
    reward-pot: (var-get reward-pot),
    chef-count: (var-get chef-count),
    entry-deposit: KITCHEN-ENTRY-DEPOSIT,
    max-chefs: MAX-CHEFS
  }
)

(define-read-only (get-current-competitors)
  (default-to (list) (map-get? competing-chefs (var-get culinary-episode)))
)

(define-read-only (is-chef-competing (cook principal))
  (default-to false (map-get? chef-registration {episode: (var-get culinary-episode), cook: cook}))
)

(define-read-only (get-culinary-legend (episode uint))
  (map-get? culinary-legends episode)
)

(define-read-only (get-kitchen-fee)
  KITCHEN-ENTRY-DEPOSIT
)

;; Private functions
(define-private (add-chef-to-competition (cook principal))
  (let ((current-competitors (default-to (list) (map-get? competing-chefs (var-get culinary-episode)))))
    (begin
      (map-set competing-chefs (var-get culinary-episode) (unwrap! (as-max-len? (append current-competitors cook) u100) (err u999)))
      (ok true)
    )
  )
)

(define-private (select-master-chef)
  (let (
    (competitors (default-to (list) (map-get? competing-chefs (var-get culinary-episode))))
    (total-chefs (var-get chef-count))
    (tasting-moment (default-to u0 (get-block-info? time (- block-height u1))))
    (audience-applause block-height)
    (flavor-score (+ tasting-moment audience-applause (var-get reward-pot)))
    (winner-slot (mod flavor-score total-chefs))
  )
    (unwrap-panic (element-at competitors winner-slot))
  )
)

;; Public functions
(define-public (start-new-showdown)
  (begin
    (asserts! (is-eq tx-sender HEAD-JUDGE) ERR-NOT-HEAD-JUDGE)
    (asserts! (not (var-get competition-live)) ERR-SHOWDOWN-CLOSED)
    (var-set culinary-episode (+ (var-get culinary-episode) u1))
    (var-set competition-live true)
    (var-set reward-pot u0)
    (var-set chef-count u0)
    (map-set competing-chefs (var-get culinary-episode) (list))
    (ok true)
  )
)

(define-public (enter-kitchen)
  (let (
    (current-episode (var-get culinary-episode))
    (current-chef-count (var-get chef-count))
  )
    (asserts! (var-get competition-live) ERR-SHOWDOWN-CLOSED)
    (asserts! (< current-chef-count MAX-CHEFS) ERR-KITCHEN-FULL)
    (asserts! (not (is-chef-competing tx-sender)) ERR-ALREADY-COMPETING)
    
    ;; Transfer entry deposit from chef
    (try! (stx-transfer? KITCHEN-ENTRY-DEPOSIT tx-sender (as-contract tx-sender)))
    
    ;; Add chef to competition
    (try! (add-chef-to-competition tx-sender))
    (map-set chef-registration {episode: current-episode, cook: tx-sender} true)
    (var-set chef-count (+ current-chef-count u1))
    (var-set reward-pot (+ (var-get reward-pot) KITCHEN-ENTRY-DEPOSIT))
    
    ;; Check if showdown should conclude
    (if (is-eq (+ current-chef-count u1) MAX-CHEFS)
      (begin
        (try! (crown-master-chef))
        (ok true)
      )
      (ok true)
    )
  )
)

(define-public (crown-master-chef)
  (let (
    (current-chef-count (var-get chef-count))
    (total-rewards (var-get reward-pot))
    (judges-cut (/ (* total-rewards JUDGES-CUT-PERCENTAGE) u100))
    (champion-prize (- total-rewards judges-cut))
    (winning-chef (select-master-chef))
  )
    (asserts! (var-get competition-live) ERR-SHOWDOWN-CLOSED)
    (asserts! (>= current-chef-count MIN-CHEFS) ERR-NOT-ENOUGH-CHEFS)
    
    ;; Proclaim the master chef
    (var-set master-chef winning-chef)
    
    ;; Transfer prize to champion
    (try! (as-contract (stx-transfer? champion-prize tx-sender winning-chef)))
    
    ;; Transfer judges' cut to head judge
    (try! (as-contract (stx-transfer? judges-cut tx-sender HEAD-JUDGE)))
    
    ;; Record in culinary legends
    (map-set culinary-legends (var-get culinary-episode) {
      master-chef: winning-chef,
      prize-amount: champion-prize,
      total-chefs: current-chef-count,
      crowned-at: (unwrap-panic (get-block-info? time block-height))
    })
    
    ;; Reset competition state
    (var-set competition-live false)
    (var-set reward-pot u0)
    (var-set chef-count u0)
    
    (ok winning-chef)
  )
)

(define-public (judge-declare-winner)
  (begin
    (asserts! (is-eq tx-sender HEAD-JUDGE) ERR-NOT-HEAD-JUDGE)
    (crown-master-chef)
  )
)

;; Emergency functions
(define-public (close-kitchen)
  (begin
    (asserts! (is-eq tx-sender HEAD-JUDGE) ERR-NOT-HEAD-JUDGE)
    (var-set competition-live false)
    (ok true)
  )
)

(define-public (emergency-pot-withdrawal)
  (let ((kitchen-vault (stx-get-balance (as-contract tx-sender))))
    (asserts! (is-eq tx-sender HEAD-JUDGE) ERR-NOT-HEAD-JUDGE)
    (asserts! (not (var-get competition-live)) ERR-SHOWDOWN-CLOSED)
    (try! (as-contract (stx-transfer? kitchen-vault tx-sender HEAD-JUDGE)))
    (ok kitchen-vault)
  )
)

;; Initialize contract
(var-set competition-live false)