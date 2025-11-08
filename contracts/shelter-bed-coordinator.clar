;; Emergency Shelter Bed Tracking System - Shelter Bed Coordinator Contract
;; Manages shelter capacity, bed availability, intake coordination, and support services

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-no-capacity (err u105))
(define-constant err-bed-occupied (err u106))
(define-constant err-bed-available (err u107))
(define-constant err-inactive (err u108))

;; Data Variables
(define-data-var shelter-id-nonce uint u0)
(define-data-var bed-id-nonce uint u0)
(define-data-var client-id-nonce uint u0)
(define-data-var service-id-nonce uint u0)
(define-data-var waitlist-id-nonce uint u0)

;; Data Maps

;; Shelter Management
(define-map shelters
  uint
  {
    name: (string-ascii 100),
    location: (string-ascii 200),
    total-capacity: uint,
    current-occupancy: uint,
    admin: principal,
    active: bool,
    shelter-type: (string-ascii 50),
    created-at: uint
  }
)

;; Bed Tracking
(define-map beds
  uint
  {
    shelter-id: uint,
    bed-number: uint,
    bed-type: (string-ascii 50),
    occupied: bool,
    client-id: (optional uint),
    reserved: bool,
    reserved-until: (optional uint),
    last-updated: uint
  }
)

;; Client Information
(define-map clients
  uint
  {
    client-code: (string-ascii 50),
    shelter-id: (optional uint),
    bed-id: (optional uint),
    check-in-time: (optional uint),
    priority-level: uint,
    needs-accessible: bool,
    family-size: uint,
    status: (string-ascii 20),
    assigned-case-manager: (optional principal)
  }
)

;; Waitlist Management
(define-map waitlist
  uint
  {
    client-id: uint,
    shelter-id: uint,
    priority: uint,
    requested-at: uint,
    bed-type-needed: (string-ascii 50),
    status: (string-ascii 20)
  }
)

;; Support Services
(define-map support-services
  uint
  {
    client-id: uint,
    service-type: (string-ascii 100),
    provider: principal,
    referral-date: uint,
    status: (string-ascii 20),
    completion-date: (optional uint),
    notes: (string-ascii 500)
  }
)

;; Shelter authorization
(define-map shelter-staff
  { shelter-id: uint, staff: principal }
  { authorized: bool, role: (string-ascii 50) }
)

;; Helper Functions

(define-private (is-shelter-admin (shelter-id uint) (caller principal))
  (match (map-get? shelters shelter-id)
    shelter (is-eq (get admin shelter) caller)
    false
  )
)

(define-private (is-authorized-staff (shelter-id uint) (caller principal))
  (default-to false
    (get authorized (map-get? shelter-staff { shelter-id: shelter-id, staff: caller }))
  )
)

(define-private (has-shelter-access (shelter-id uint) (caller principal))
  (or
    (is-eq caller contract-owner)
    (is-shelter-admin shelter-id caller)
    (is-authorized-staff shelter-id caller)
  )
)

;; Public Functions

;; Register new shelter
(define-public (register-shelter (name (string-ascii 100)) (location (string-ascii 200)) (capacity uint) (shelter-type (string-ascii 50)))
  (let
    (
      (new-id (+ (var-get shelter-id-nonce) u1))
    )
    (asserts! (> capacity u0) err-invalid-input)
    (asserts! (> (len name) u0) err-invalid-input)
    (var-set shelter-id-nonce new-id)
    (map-set shelters new-id {
      name: name,
      location: location,
      total-capacity: capacity,
      current-occupancy: u0,
      admin: tx-sender,
      active: true,
      shelter-type: shelter-type,
      created-at: block-height
    })
    (ok new-id)
  )
)

;; Update shelter capacity
(define-public (update-shelter-capacity (shelter-id uint) (new-capacity uint))
  (let
    (
      (shelter (unwrap! (map-get? shelters shelter-id) err-not-found))
    )
    (asserts! (has-shelter-access shelter-id tx-sender) err-unauthorized)
    (asserts! (>= new-capacity (get current-occupancy shelter)) err-invalid-input)
    (map-set shelters shelter-id
      (merge shelter { total-capacity: new-capacity })
    )
    (ok true)
  )
)

;; Deactivate shelter
(define-public (deactivate-shelter (shelter-id uint))
  (let
    (
      (shelter (unwrap! (map-get? shelters shelter-id) err-not-found))
    )
    (asserts! (has-shelter-access shelter-id tx-sender) err-unauthorized)
    (map-set shelters shelter-id
      (merge shelter { active: false })
    )
    (ok true)
  )
)

;; Add bed to shelter
(define-public (add-bed (shelter-id uint) (bed-number uint) (bed-type (string-ascii 50)))
  (let
    (
      (new-bed-id (+ (var-get bed-id-nonce) u1))
      (shelter (unwrap! (map-get? shelters shelter-id) err-not-found))
    )
    (asserts! (has-shelter-access shelter-id tx-sender) err-unauthorized)
    (asserts! (get active shelter) err-inactive)
    (var-set bed-id-nonce new-bed-id)
    (map-set beds new-bed-id {
      shelter-id: shelter-id,
      bed-number: bed-number,
      bed-type: bed-type,
      occupied: false,
      client-id: none,
      reserved: false,
      reserved-until: none,
      last-updated: block-height
    })
    (ok new-bed-id)
  )
)

;; Reserve bed
(define-public (reserve-bed (bed-id uint) (duration uint))
  (let
    (
      (bed (unwrap! (map-get? beds bed-id) err-not-found))
      (shelter-id (get shelter-id bed))
    )
    (asserts! (has-shelter-access shelter-id tx-sender) err-unauthorized)
    (asserts! (not (get occupied bed)) err-bed-occupied)
    (asserts! (not (get reserved bed)) err-bed-occupied)
    (map-set beds bed-id
      (merge bed {
        reserved: true,
        reserved-until: (some (+ block-height duration)),
        last-updated: block-height
      })
    )
    (ok true)
  )
)

;; Process client intake
(define-public (process-intake (client-code (string-ascii 50)) (priority uint) (needs-accessible bool) (family-size uint))
  (let
    (
      (new-client-id (+ (var-get client-id-nonce) u1))
    )
    (asserts! (> (len client-code) u0) err-invalid-input)
    (asserts! (<= priority u5) err-invalid-input)
    (var-set client-id-nonce new-client-id)
    (map-set clients new-client-id {
      client-code: client-code,
      shelter-id: none,
      bed-id: none,
      check-in-time: none,
      priority-level: priority,
      needs-accessible: needs-accessible,
      family-size: family-size,
      status: "intake",
      assigned-case-manager: none
    })
    (ok new-client-id)
  )
)

;; Assign bed to client
(define-public (assign-bed (client-id uint) (bed-id uint))
  (let
    (
      (client (unwrap! (map-get? clients client-id) err-not-found))
      (bed (unwrap! (map-get? beds bed-id) err-not-found))
      (shelter-id (get shelter-id bed))
      (shelter (unwrap! (map-get? shelters shelter-id) err-not-found))
    )
    (asserts! (has-shelter-access shelter-id tx-sender) err-unauthorized)
    (asserts! (get active shelter) err-inactive)
    (asserts! (not (get occupied bed)) err-bed-occupied)
    (asserts! (< (get current-occupancy shelter) (get total-capacity shelter)) err-no-capacity)
    ;; Update bed
    (map-set beds bed-id
      (merge bed {
        occupied: true,
        client-id: (some client-id),
        reserved: false,
        reserved-until: none,
        last-updated: block-height
      })
    )
    ;; Update client
    (map-set clients client-id
      (merge client {
        shelter-id: (some shelter-id),
        bed-id: (some bed-id),
        check-in-time: (some block-height),
        status: "assigned"
      })
    )
    ;; Update shelter occupancy
    (map-set shelters shelter-id
      (merge shelter { current-occupancy: (+ (get current-occupancy shelter) u1) })
    )
    (ok true)
  )
)

;; Check out client
(define-public (check-out-client (client-id uint))
  (let
    (
      (client (unwrap! (map-get? clients client-id) err-not-found))
      (bed-id (unwrap! (get bed-id client) err-not-found))
      (shelter-id (unwrap! (get shelter-id client) err-not-found))
      (bed (unwrap! (map-get? beds bed-id) err-not-found))
      (shelter (unwrap! (map-get? shelters shelter-id) err-not-found))
    )
    (asserts! (has-shelter-access shelter-id tx-sender) err-unauthorized)
    ;; Update bed
    (map-set beds bed-id
      (merge bed {
        occupied: false,
        client-id: none,
        last-updated: block-height
      })
    )
    ;; Update client
    (map-set clients client-id
      (merge client {
        shelter-id: none,
        bed-id: none,
        status: "checked-out"
      })
    )
    ;; Update shelter occupancy
    (map-set shelters shelter-id
      (merge shelter {
        current-occupancy: (if (> (get current-occupancy shelter) u0)
          (- (get current-occupancy shelter) u1)
          u0
        )
      })
    )
    (ok true)
  )
)

;; Add client to waitlist
(define-public (add-to-waitlist (client-id uint) (shelter-id uint) (bed-type (string-ascii 50)))
  (let
    (
      (client (unwrap! (map-get? clients client-id) err-not-found))
      (shelter (unwrap! (map-get? shelters shelter-id) err-not-found))
      (new-waitlist-id (+ (var-get waitlist-id-nonce) u1))
    )
    (asserts! (get active shelter) err-inactive)
    (var-set waitlist-id-nonce new-waitlist-id)
    (map-set waitlist new-waitlist-id {
      client-id: client-id,
      shelter-id: shelter-id,
      priority: (get priority-level client),
      requested-at: block-height,
      bed-type-needed: bed-type,
      status: "waiting"
    })
    (ok new-waitlist-id)
  )
)

;; Link support service
(define-public (link-support-service (client-id uint) (service-type (string-ascii 100)) (notes (string-ascii 500)))
  (let
    (
      (client (unwrap! (map-get? clients client-id) err-not-found))
      (new-service-id (+ (var-get service-id-nonce) u1))
    )
    (var-set service-id-nonce new-service-id)
    (map-set support-services new-service-id {
      client-id: client-id,
      service-type: service-type,
      provider: tx-sender,
      referral-date: block-height,
      status: "referred",
      completion-date: none,
      notes: notes
    })
    (ok new-service-id)
  )
)

;; Update service status
(define-public (update-service-status (service-id uint) (new-status (string-ascii 20)))
  (let
    (
      (service (unwrap! (map-get? support-services service-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get provider service)) err-unauthorized)
    (map-set support-services service-id
      (merge service {
        status: new-status,
        completion-date: (if (is-eq new-status "completed")
          (some block-height)
          (get completion-date service)
        )
      })
    )
    (ok true)
  )
)

;; Authorize staff member
(define-public (authorize-staff (shelter-id uint) (staff principal) (role (string-ascii 50)))
  (let
    (
      (shelter (unwrap! (map-get? shelters shelter-id) err-not-found))
    )
    (asserts! (is-shelter-admin shelter-id tx-sender) err-unauthorized)
    (map-set shelter-staff
      { shelter-id: shelter-id, staff: staff }
      { authorized: true, role: role }
    )
    (ok true)
  )
)

;; Read-only functions

(define-read-only (get-shelter (shelter-id uint))
  (ok (unwrap! (map-get? shelters shelter-id) err-not-found))
)

(define-read-only (get-bed (bed-id uint))
  (ok (unwrap! (map-get? beds bed-id) err-not-found))
)

(define-read-only (get-client (client-id uint))
  (ok (unwrap! (map-get? clients client-id) err-not-found))
)

(define-read-only (get-shelter-occupancy (shelter-id uint))
  (match (map-get? shelters shelter-id)
    shelter (ok {
      current: (get current-occupancy shelter),
      total: (get total-capacity shelter),
      available: (- (get total-capacity shelter) (get current-occupancy shelter)),
      occupancy-rate: (if (> (get total-capacity shelter) u0)
        (/ (* (get current-occupancy shelter) u100) (get total-capacity shelter))
        u0
      )
    })
    err-not-found
  )
)

(define-read-only (get-waitlist-entry (waitlist-id uint))
  (ok (unwrap! (map-get? waitlist waitlist-id) err-not-found))
)

(define-read-only (get-service (service-id uint))
  (ok (unwrap! (map-get? support-services service-id) err-not-found))
)

(define-read-only (get-total-shelters)
  (ok (var-get shelter-id-nonce))
)

(define-read-only (get-total-beds)
  (ok (var-get bed-id-nonce))
)

(define-read-only (get-total-clients)
  (ok (var-get client-id-nonce))
)

(define-read-only (is-staff-authorized (shelter-id uint) (staff principal))
  (ok (has-shelter-access shelter-id staff))
)


;; title: shelter-bed-coordinator
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

