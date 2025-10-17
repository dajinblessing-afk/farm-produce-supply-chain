(define-constant status-created u0)
(define-constant status-in-transit u1)
(define-constant status-delivered u2)
(define-constant status-sold u3)
(define-constant status-rejected u4)

(define-constant err-exists u100)
(define-constant err-not-found u101)
(define-constant err-unauthorized u102)
(define-constant err-invalid u103)
(define-constant err-insufficient u104)

(define-map batches
  { id: uint }
  {
    owner: principal,
    product: (string-utf8 64),
    origin: (string-utf8 64),
    quantity: uint,
    status: uint,
    holder: principal
  }
)

(define-read-only (get-batch (id uint))
  (map-get? batches {id: id})
)

(define-read-only (has-batch (id uint))
  (is-some (map-get? batches {id: id}))
)

(define-read-only (get-status (id uint))
  (match (map-get? batches {id: id})
    batch (ok (get status batch))
    (err err-not-found)
  )
)

(define-read-only (get-status-name (code uint))
  (if (is-eq code status-created)
      (ok u"created")
      (if (is-eq code status-in-transit)
          (ok u"in-transit")
          (if (is-eq code status-delivered)
              (ok u"delivered")
              (if (is-eq code status-sold)
                  (ok u"sold")
                  (if (is-eq code status-rejected)
                      (ok u"rejected")
                      (err err-invalid)
                  )
              )
          )
      )
  )
)

(define-public (create-batch (id uint) (product (string-utf8 64)) (origin (string-utf8 64)) (quantity uint))
  (begin
    (if (is-some (map-get? batches {id: id}))
        (err err-exists)
        (if (is-eq quantity u0)
            (err err-invalid)
            (begin
              (map-insert batches
                {id: id}
                {
                  owner: tx-sender,
                  product: product,
                  origin: origin,
                  quantity: quantity,
                  status: status-created,
                  holder: tx-sender
                }
              )
              (ok true)
            )
        )
    )
  )
)

(define-public (transfer-batch (id uint) (to principal))
  (let
    (
      (entry (map-get? batches {id: id}))
    )
    (if (is-none entry)
        (err err-not-found)
        (let
          (
            (b (unwrap-panic entry))
          )
          (if (not (is-eq (get holder b) tx-sender))
              (err err-unauthorized)
              (begin
                (map-set batches
                  {id: id}
                  {
                    owner: (get owner b),
                    product: (get product b),
                    origin: (get origin b),
                    quantity: (get quantity b),
                    status: status-in-transit,
                    holder: to
                  }
                )
                (ok true)
              )
          )
        )
    )
  )
)

(define-public (receive-batch (id uint))
  (let
    (
      (entry (map-get? batches {id: id}))
    )
    (if (is-none entry)
        (err err-not-found)
        (let
          (
            (b (unwrap-panic entry))
          )
          (if (not (is-eq (get holder b) tx-sender))
              (err err-unauthorized)
              (begin
                (map-set batches
                  {id: id}
                  {
                    owner: (get owner b),
                    product: (get product b),
                    origin: (get origin b),
                    quantity: (get quantity b),
                    status: status-delivered,
                    holder: tx-sender
                  }
                )
                (ok true)
              )
          )
        )
    )
  )
)

(define-public (sell-batch (id uint) (units uint))
  (let
    (
      (entry (map-get? batches {id: id}))
    )
    (if (is-none entry)
        (err err-not-found)
        (let
          (
            (b (unwrap-panic entry))
            (q (get quantity (unwrap-panic entry)))
          )
          (if (not (is-eq (get holder b) tx-sender))
              (err err-unauthorized)
              (if (or (is-eq units u0) (not (<= units q)))
                  (err err-insufficient)
                  (let
                    (
                      (new-q (- q units))
                      (new-status (if (is-eq (- q units) u0) status-sold (get status b)))
                    )
                    (begin
                      (map-set batches
                        {id: id}
                        {
                          owner: (get owner b),
                          product: (get product b),
                          origin: (get origin b),
                          quantity: new-q,
                          status: new-status,
                          holder: tx-sender
                        }
                      )
                      (ok new-q)
                    )
                  )
              )
          )
        )
    )
  )
)

(define-public (reject-batch (id uint))
  (let
    (
      (entry (map-get? batches {id: id}))
    )
    (if (is-none entry)
        (err err-not-found)
        (let
          (
            (b (unwrap-panic entry))
          )
          (if (not (is-eq (get holder b) tx-sender))
              (err err-unauthorized)
              (begin
                (map-set batches
                  {id: id}
                  {
                    owner: (get owner b),
                    product: (get product b),
                    origin: (get origin b),
                    quantity: (get quantity b),
                    status: status-rejected,
                    holder: tx-sender
                  }
                )
                (ok true)
              )
          )
        )
    )
  )
)

(define-public (set-holder (id uint) (new-holder principal))
  (let
    (
      (entry (map-get? batches {id: id}))
    )
    (if (is-none entry)
        (err err-not-found)
        (let
          (
            (b (unwrap-panic entry))
          )
          (if (not (is-eq (get owner b) tx-sender))
              (err err-unauthorized)
              (begin
                (map-set batches
                  {id: id}
                  {
                    owner: (get owner b),
                    product: (get product b),
                    origin: (get origin b),
                    quantity: (get quantity b),
                    status: (get status b),
                    holder: new-holder
                  }
                )
                (ok true)
              )
          )
        )
    )
  )
)

(define-read-only (list-owned (who principal) (id uint))
  (match (map-get? batches {id: id})
    b (ok (is-eq (get owner b) who))
    (err err-not-found)
  )
)

(define-read-only (list-held (who principal) (id uint))
  (match (map-get? batches {id: id})
    b (ok (is-eq (get holder b) who))
    (err err-not-found)
  )
)
