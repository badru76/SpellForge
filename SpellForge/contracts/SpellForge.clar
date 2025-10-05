;; SpellForge - Enchanted Artifact Distribution Network
;; Coordinate magical crafting and apprentice enchantments

;; Error codes
(define-constant ERR-NOT-ENCHANTER (err u400))
(define-constant ERR-FORGE-EXISTS (err u401))
(define-constant ERR-FORGE-NOT-FOUND (err u402))
(define-constant ERR-INVALID-APPRENTICE (err u403))
(define-constant ERR-FORGE-SEALED (err u404))
(define-constant ERR-INVALID-GUARDIAN (err u405))
(define-constant ERR-INVALID-ELEMENT (err u406))
(define-constant ERR-INVALID-POWER (err u407))

;; Constants
(define-constant MAGIC-ELEMENTS (list "ARCANE" "FLAME" "FROST" "NATURE" "VOID"))
(define-constant MAX-POWER-LEVEL u100)
(define-constant MIN-POWER-LEVEL u1)

;; Data structures
(define-map forges
    principal
    {
        burning: bool,
        guardian: principal,
        last-craft: uint,
        sealed: bool,
        total-power: uint
    }
)

(define-map enchantments
    { enchanter: principal, apprentice: principal }
    {
        power-level: uint,
        element: (string-ascii 6),
        spell-notes: (optional (string-utf8 256))
    }
)

(define-map enchanter-records
    principal
    {
        last-ritual: uint,
        ritual-duration: uint
    }
)

;; Data variables
(define-data-var archmage principal tx-sender)
(define-data-var min-ritual-time uint u2592000)

;; Validation
(define-private (valid-element (elem (string-ascii 6)))
    (is-some (index-of MAGIC-ELEMENTS elem))
)

(define-private (valid-power (power uint))
    (and (>= power MIN-POWER-LEVEL) (<= power MAX-POWER-LEVEL))
)

(define-private (sanitize-power (power uint))
    (if (valid-power power) power MIN-POWER-LEVEL)
)

;; Public functions
(define-public (ignite-forge (guardian principal))
    (let ((enchanter tx-sender))
        (asserts! (not (is-eq guardian enchanter)) ERR-INVALID-GUARDIAN)
        (asserts! (is-none (map-get? forges enchanter)) ERR-FORGE-EXISTS)
        (ok (map-set forges enchanter
            {
                burning: true,
                guardian: guardian,
                last-craft: block-height,
                sealed: false,
                total-power: u0
            }
        ))
    )
)

(define-public (craft-enchantment (apprentice principal) (power uint) (element (string-ascii 6)) (notes (optional (string-utf8 256))))
    (let
        (
            (enchanter tx-sender)
            (forge (unwrap! (map-get? forges enchanter) ERR-FORGE-NOT-FOUND))
            (current-ench (map-get? enchantments { enchanter: enchanter, apprentice: apprentice }))
            (current-power (default-to u0 (get power-level current-ench)))
            (clean-power (sanitize-power power))
        )
        (asserts! (not (is-eq apprentice enchanter)) ERR-INVALID-APPRENTICE)
        (asserts! (not (get sealed forge)) ERR-FORGE-SEALED)
        (asserts! (valid-element element) ERR-INVALID-ELEMENT)
        (asserts! (<= (- (+ (get total-power forge) clean-power) current-power) MAX-POWER-LEVEL) ERR-INVALID-POWER)
        
        (map-set forges enchanter
            (merge forge { 
                total-power: (- (+ (get total-power forge) clean-power) current-power),
                last-craft: block-height
            })
        )
        
        (ok (map-set enchantments { enchanter: enchanter, apprentice: apprentice }
            { power-level: clean-power, element: element, spell-notes: notes }
        ))
    )
)

(define-public (perform-ritual (duration (optional uint)))
    (let
        (
            (enchanter tx-sender)
            (ritual-time (default-to (var-get min-ritual-time) duration))
        )
        (ok (map-set enchanter-records enchanter
            { last-ritual: block-height, ritual-duration: ritual-time }
        ))
    )
)

(define-public (extinguish-forge (enchanter principal))
    (let
        (
            (guardian tx-sender)
            (forge (unwrap! (map-get? forges enchanter) ERR-FORGE-NOT-FOUND))
        )
        (asserts! (is-eq guardian (get guardian forge)) ERR-NOT-ENCHANTER)
        (asserts! (not (get sealed forge)) ERR-FORGE-SEALED)
        
        (ok (map-set forges enchanter
            (merge forge { sealed: true, burning: false, last-craft: block-height })
        ))
    )
)

;; Read-only functions
(define-read-only (get-forge (enchanter principal))
    (map-get? forges enchanter)
)

(define-read-only (get-enchantment (enchanter principal) (apprentice principal))
    (map-get? enchantments { enchanter: enchanter, apprentice: apprentice })
)

(define-read-only (is-forge-active (enchanter principal))
    (match (map-get? forges enchanter)
        forge (and (get burning forge) (not (get sealed forge)))
        false
    )
)