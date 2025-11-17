(define-constant COMPLIANCE_OFFICER tx-sender)

(define-data-var total-grants uint u0)
(define-data-var total-expenditure uint u0)

(define-map grants
    { grant-id: uint }
    { institution: principal, amount: uint, status: (string-ascii 20), created-at: uint }
)

(define-map expenditure-records
    { grant-id: uint, expense-id: uint }
    { amount: uint, category: (string-ascii 50), verified: bool, timestamp: uint }
)

(define-map compliance-reports
    { grant-id: uint }
    { total-spent: uint, verified-amount: uint, last-audit: uint, status: (string-ascii 20) }
)

(define-public (create-grant (grant-id uint) (institution principal) (amount uint))
    (begin
        (asserts! (is-eq tx-sender COMPLIANCE_OFFICER) (err u1))
        (map-set grants
            { grant-id: grant-id }
            { institution: institution, amount: amount, status: "active", created-at: u1 }
        )
        (map-set compliance-reports
            { grant-id: grant-id }
            { total-spent: u0, verified-amount: u0, last-audit: u1, status: "compliant" }
        )
        (var-set total-grants (+ (var-get total-grants) u1))
        (ok true)
    )
)

(define-public (record-expenditure (grant-id uint) (expense-id uint) (amount uint) (category (string-ascii 50)))
    (begin
        (map-set expenditure-records
            { grant-id: grant-id, expense-id: expense-id }
            { amount: amount, category: category, verified: false, timestamp: u1 }
        )
        (var-set total-expenditure (+ (var-get total-expenditure) amount))
        (ok true)
    )
)

(define-public (verify-expenditure (grant-id uint) (expense-id uint))
    (begin
        (asserts! (is-eq tx-sender COMPLIANCE_OFFICER) (err u1))
        (let ((expense (map-get? expenditure-records { grant-id: grant-id, expense-id: expense-id })))
            (match expense
                record (begin
                    (map-set expenditure-records
                        { grant-id: grant-id, expense-id: expense-id }
                        { amount: (get amount record), category: (get category record), verified: true, timestamp: (get timestamp record) }
                    )
                    (ok true)
                )
                (err u2)
            )
        )
    )
)

(define-read-only (get-grant (grant-id uint))
    (map-get? grants { grant-id: grant-id })
)

(define-read-only (get-compliance-report (grant-id uint))
    (map-get? compliance-reports { grant-id: grant-id })
)

