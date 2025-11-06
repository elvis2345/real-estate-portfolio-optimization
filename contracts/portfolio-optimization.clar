(define-map portfolios
  { portfolio-id: uint }
  {
    consultant: principal,
    client-name: (string-ascii 100),
    total-value: uint,
    property-count: uint,
    status: (string-ascii 20)
  }
)

(define-map asset-analyses
  { portfolio-id: uint, asset-id: uint }
  {
    property-address: (string-ascii 200),
    asset-type: (string-ascii 50),
    current-value: uint,
    annual-income: uint,
    cap-rate: uint,
    performance-score: uint
  }
)

(define-map disposition-strategies
  { portfolio-id: uint, strategy-id: uint }
  {
    asset-id: uint,
    recommendation: (string-ascii 20),
    target-price: uint,
    rationale: (string-ascii 300),
    priority: uint
  }
)

(define-map acquisition-plans
  { portfolio-id: uint, plan-id: uint }
  {
    target-property-type: (string-ascii 50),
    target-location: (string-ascii 100),
    budget: uint,
    expected-return: uint,
    status: (string-ascii 20)
  }
)

(define-map performance-tracking
  { portfolio-id: uint, period-id: uint }
  {
    period: (string-ascii 20),
    total-revenue: uint,
    total-expenses: uint,
    net-operating-income: uint,
    portfolio-return: int,
    timestamp: uint
  }
)

(define-data-var portfolio-counter uint u0)
(define-data-var asset-counter uint u0)
(define-data-var strategy-counter uint u0)
(define-data-var plan-counter uint u0)
(define-data-var period-counter uint u0)

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-value (err u103))

(define-public (create-portfolio (client-name (string-ascii 100)))
  (let
    (
      (portfolio-id (+ (var-get portfolio-counter) u1))
    )
    (map-set portfolios
      { portfolio-id: portfolio-id }
      {
        consultant: tx-sender,
        client-name: client-name,
        total-value: u0,
        property-count: u0,
        status: "active"
      }
    )
    (var-set portfolio-counter portfolio-id)
    (ok portfolio-id)
  )
)

(define-public (analyze-asset
  (portfolio-id uint)
  (property-address (string-ascii 200))
  (asset-type (string-ascii 50))
  (current-value uint)
  (annual-income uint)
  (cap-rate uint)
  (performance-score uint))
  (let
    (
      (portfolio (unwrap! (map-get? portfolios { portfolio-id: portfolio-id }) err-not-found))
      (asset-id (+ (var-get asset-counter) u1))
    )
    (asserts! (is-eq tx-sender (get consultant portfolio)) err-unauthorized)
    (asserts! (<= performance-score u100) err-invalid-value)
    (map-set asset-analyses
      { portfolio-id: portfolio-id, asset-id: asset-id }
      {
        property-address: property-address,
        asset-type: asset-type,
        current-value: current-value,
        annual-income: annual-income,
        cap-rate: cap-rate,
        performance-score: performance-score
      }
    )
    (var-set asset-counter asset-id)
    (ok asset-id)
  )
)

(define-public (create-disposition-strategy
  (portfolio-id uint)
  (asset-id uint)
  (recommendation (string-ascii 20))
  (target-price uint)
  (rationale (string-ascii 300))
  (priority uint))
  (let
    (
      (portfolio (unwrap! (map-get? portfolios { portfolio-id: portfolio-id }) err-not-found))
      (strategy-id (+ (var-get strategy-counter) u1))
    )
    (asserts! (is-eq tx-sender (get consultant portfolio)) err-unauthorized)
    (asserts! (<= priority u10) err-invalid-value)
    (map-set disposition-strategies
      { portfolio-id: portfolio-id, strategy-id: strategy-id }
      {
        asset-id: asset-id,
        recommendation: recommendation,
        target-price: target-price,
        rationale: rationale,
        priority: priority
      }
    )
    (var-set strategy-counter strategy-id)
    (ok strategy-id)
  )
)

(define-public (plan-acquisition
  (portfolio-id uint)
  (target-property-type (string-ascii 50))
  (target-location (string-ascii 100))
  (budget uint)
  (expected-return uint))
  (let
    (
      (portfolio (unwrap! (map-get? portfolios { portfolio-id: portfolio-id }) err-not-found))
      (plan-id (+ (var-get plan-counter) u1))
    )
    (asserts! (is-eq tx-sender (get consultant portfolio)) err-unauthorized)
    (map-set acquisition-plans
      { portfolio-id: portfolio-id, plan-id: plan-id }
      {
        target-property-type: target-property-type,
        target-location: target-location,
        budget: budget,
        expected-return: expected-return,
        status: "planned"
      }
    )
    (var-set plan-counter plan-id)
    (ok plan-id)
  )
)

(define-public (track-performance
  (portfolio-id uint)
  (period (string-ascii 20))
  (total-revenue uint)
  (total-expenses uint)
  (net-operating-income uint)
  (portfolio-return int))
  (let
    (
      (portfolio (unwrap! (map-get? portfolios { portfolio-id: portfolio-id }) err-not-found))
      (period-id (+ (var-get period-counter) u1))
    )
    (asserts! (is-eq tx-sender (get consultant portfolio)) err-unauthorized)
    (map-set performance-tracking
      { portfolio-id: portfolio-id, period-id: period-id }
      {
        period: period,
        total-revenue: total-revenue,
        total-expenses: total-expenses,
        net-operating-income: net-operating-income,
        portfolio-return: portfolio-return,
        timestamp: stacks-block-height
      }
    )
    (var-set period-counter period-id)
    (ok period-id)
  )
)

(define-public (update-acquisition-status (portfolio-id uint) (plan-id uint) (new-status (string-ascii 20)))
  (let
    (
      (portfolio (unwrap! (map-get? portfolios { portfolio-id: portfolio-id }) err-not-found))
      (plan (unwrap! (map-get? acquisition-plans { portfolio-id: portfolio-id, plan-id: plan-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get consultant portfolio)) err-unauthorized)
    (map-set acquisition-plans
      { portfolio-id: portfolio-id, plan-id: plan-id }
      (merge plan { status: new-status })
    )
    (ok true)
  )
)

(define-read-only (get-portfolio (portfolio-id uint))
  (map-get? portfolios { portfolio-id: portfolio-id })
)

(define-read-only (get-asset-analysis (portfolio-id uint) (asset-id uint))
  (map-get? asset-analyses { portfolio-id: portfolio-id, asset-id: asset-id })
)

(define-read-only (get-disposition-strategy (portfolio-id uint) (strategy-id uint))
  (map-get? disposition-strategies { portfolio-id: portfolio-id, strategy-id: strategy-id })
)

(define-read-only (get-acquisition-plan (portfolio-id uint) (plan-id uint))
  (map-get? acquisition-plans { portfolio-id: portfolio-id, plan-id: plan-id })
)

(define-read-only (get-performance (portfolio-id uint) (period-id uint))
  (map-get? performance-tracking { portfolio-id: portfolio-id, period-id: period-id })
)

