(define-constant contract-owner tx-sender)
(define-constant err-unauthorized (err u1))
(define-constant err-invalid-dimensions (err u2))
(define-constant err-project-not-found (err u3))
(define-constant err-invalid-compliance (err u4))
(define-constant err-sanitation-incomplete (err u5))

(define-data-var total-projects uint u0)
(define-data-var total-equipment-specs uint u0)
(define-data-var total-compliance-reviews uint u0)

(define-map facility-projects
  { project-id: uint }
  {
    name: (string-ascii 64),
    designer: principal,
    facility-type: (string-ascii 32),
    square-footage: uint,
    status: (string-ascii 16)
  }
)

(define-map layout-designs
  { project-id: uint }
  {
    production-area: uint,
    storage-area: uint,
    office-area: uint,
    utility-area: uint
  }
)

(define-map equipment-specifications
  { spec-id: uint }
  {
    project-id: uint,
    equipment-type: (string-ascii 32),
    capacity: uint,
    power-requirement: uint
  }
)

(define-map sanitation-design
  { project-id: uint }
  {
    drainage-system: (string-ascii 32),
    cleaning-zones: uint,
    monitoring-points: uint,
    pathogen-containment: uint
  }
)

(define-map regulatory-compliance
  { project-id: uint }
  {
    fda-compliant: bool,
    usda-certified: bool,
    environmental-approved: bool,
    local-approved: bool
  }
)

(define-public (create-facility-project (name (string-ascii 64)) (facility-type (string-ascii 32)) (square-feet uint))
  (begin
    (asserts! (> square-feet u0) err-invalid-dimensions)
    (let ((project-id (+ (var-get total-projects) u1)))
      (map-set facility-projects
        { project-id: project-id }
        {
          name: name,
          designer: tx-sender,
          facility-type: facility-type,
          square-footage: square-feet,
          status: "planning"
        }
      )
      (var-set total-projects project-id)
      (ok project-id)
    )
  )
)

(define-public (design-layout (project-id uint) (production uint) (storage uint) (office uint) (utility uint))
  (begin
    (asserts! (is-some (map-get? facility-projects { project-id: project-id })) err-project-not-found)
    (let ((project (unwrap! (map-get? facility-projects { project-id: project-id }) err-project-not-found))
          (total (+ (+ production storage) (+ office utility))))
      (asserts! (<= total (get square-footage project)) err-invalid-dimensions)
      (map-set layout-designs
        { project-id: project-id }
        {
          production-area: production,
          storage-area: storage,
          office-area: office,
          utility-area: utility
        }
      )
      (ok true)
    )
  )
)

(define-public (add-equipment-specification (project-id uint) (equipment-type (string-ascii 32)) (capacity uint) (power uint))
  (begin
    (asserts! (is-some (map-get? facility-projects { project-id: project-id })) err-project-not-found)
    (let ((spec-id (+ (var-get total-equipment-specs) u1)))
      (map-set equipment-specifications
        { spec-id: spec-id }
        {
          project-id: project-id,
          equipment-type: equipment-type,
          capacity: capacity,
          power-requirement: power
        }
      )
      (var-set total-equipment-specs spec-id)
      (ok spec-id)
    )
  )
)

(define-public (design-sanitation-system (project-id uint) (drainage (string-ascii 32)) (zones uint) (monitors uint) (containment uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-unauthorized)
    (asserts! (is-some (map-get? facility-projects { project-id: project-id })) err-project-not-found)
    (map-set sanitation-design
      { project-id: project-id }
      {
        drainage-system: drainage,
        cleaning-zones: zones,
        monitoring-points: monitors,
        pathogen-containment: containment
      }
    )
    (ok true)
  )
)

(define-public (submit-compliance-review (project-id uint) (fda bool) (usda bool) (env bool) (local bool))
  (begin
    (asserts! (is-some (map-get? facility-projects { project-id: project-id })) err-project-not-found)
    (map-set regulatory-compliance
      { project-id: project-id }
      {
        fda-compliant: fda,
        usda-certified: usda,
        environmental-approved: env,
        local-approved: local
      }
    )
    (ok true)
  )
)

(define-read-only (get-facility-project (project-id uint))
  (map-get? facility-projects { project-id: project-id })
)

(define-read-only (get-layout-design (project-id uint))
  (map-get? layout-designs { project-id: project-id })
)

(define-read-only (get-equipment-spec (spec-id uint))
  (map-get? equipment-specifications { spec-id: spec-id })
)

(define-read-only (get-sanitation-design (project-id uint))
  (map-get? sanitation-design { project-id: project-id })
)

(define-read-only (get-compliance-status (project-id uint))
  (map-get? regulatory-compliance { project-id: project-id })
)

