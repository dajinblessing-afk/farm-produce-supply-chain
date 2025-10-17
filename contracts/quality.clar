(define-constant err-exists u200)
(define-constant err-not-found u201)
(define-constant err-unauthorized u202)
(define-constant err-invalid u203)

(define-map quality-reports
  { id: uint }
  {
    inspector: principal,
    grade: (string-utf8 16),
    notes: (string-utf8 96)
  }
)

(define-read-only (get-quality (id uint))
  (map-get? quality-reports {id: id})
)

(define-read-only (has-quality (id uint))
  (is-some (map-get? quality-reports {id: id}))
)

(define-public (submit-quality (id uint) (grade (string-utf8 16)) (notes (string-utf8 96)))
  (begin
    (if (is-some (map-get? quality-reports {id: id}))
        (err err-exists)
        (if (is-eq (len grade) u0)
            (err err-invalid)
            (begin
              (map-insert quality-reports {id: id}
                {
                  inspector: tx-sender,
                  grade: grade,
                  notes: notes
                }
              )
              (ok true)
            )
        )
    )
  )
)

(define-public (update-quality (id uint) (grade (string-utf8 16)) (notes (string-utf8 96)))
  (let ((entry (map-get? quality-reports {id: id})))
    (if (is-none entry)
        (err err-not-found)
        (let ((r (unwrap-panic entry)))
          (if (not (is-eq (get inspector r) tx-sender))
              (err err-unauthorized)
              (begin
                (map-set quality-reports {id: id}
                  {
                    inspector: (get inspector r),
                    grade: grade,
                    notes: notes
                  }
                )
                (ok true)
              )
          )
        )
    )
  )
)

(define-public (clear-quality (id uint))
  (let ((entry (map-get? quality-reports {id: id})))
    (if (is-none entry)
        (err err-not-found)
        (let ((r (unwrap-panic entry)))
          (if (not (is-eq (get inspector r) tx-sender))
              (err err-unauthorized)
              (begin
                (map-delete quality-reports {id: id})
                (ok true)
              )
          )
        )
    )
  )
)

(define-read-only (is-inspector (id uint) (who principal))
  (match (map-get? quality-reports {id: id})
    r (ok (is-eq (get inspector r) who))
    (err err-not-found)
  )
)
