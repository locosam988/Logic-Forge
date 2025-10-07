(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-UNAUTHORIZED (err u102))
(define-constant ERR-INVALID-CONDITION (err u103))
(define-constant ERR-ALREADY-EXISTS (err u104))
(define-constant ERR-RULE-DISABLED (err u105))
(define-constant ERR-INVALID-OPERATOR (err u106))
(define-constant ERR-EXECUTION-FAILED (err u107))
(define-constant ERR-INSUFFICIENT-FEE (err u108))
(define-constant ERR-LOGIC-SYSTEM-INACTIVE (err u109))

(define-data-var next-logic-system-id uint u0)
(define-data-var next-rule-id uint u0)
(define-data-var next-execution-id uint u0)
(define-data-var evaluation-fee uint u1000)
(define-data-var system-creation-fee uint u50000)

(define-map logic-systems
    { system-id: uint }
    {
        creator: principal,
        name: (string-ascii 100),
        description: (string-ascii 500),
        is-active: bool,
        rule-count: uint,
        execution-count: uint,
        created-at: uint,
        last-updated: uint,
        access-type: (string-ascii 20)
    }
)

(define-map logic-rules
    { rule-id: uint }
    {
        system-id: uint,
        creator: principal,
        rule-name: (string-ascii 100),
        condition-expression: (string-ascii 500),
        action-type: (string-ascii 50),
        action-data: (string-ascii 300),
        priority: uint,
        is-enabled: bool,
        execution-count: uint,
        success-count: uint,
        created-at: uint
    }
)

(define-map condition-operators
    { operator: (string-ascii 20) }
    {
        symbol: (string-ascii 10),
        description: (string-ascii 100),
        operand-count: uint,
        is-active: bool
    }
)

(define-map rule-executions
    { execution-id: uint }
    {
        rule-id: uint,
        executor: principal,
        input-data: (string-ascii 500),
        evaluation-result: bool,
        action-executed: bool,
        execution-time: uint,
        gas-used: uint,
        executed-at: uint,
        error-message: (optional (string-ascii 200))
    }
)

(define-map system-permissions
    { system-id: uint, user: principal }
    {
        can-read: bool,
        can-execute: bool,
        can-modify: bool,
        can-admin: bool,
        granted-by: principal,
        granted-at: uint
    }
)

(define-map logic-variables
    { system-id: uint, variable-name: (string-ascii 50) }
    {
        data-type: (string-ascii 20),
        current-value: (string-ascii 100),
        default-value: (string-ascii 100),
        is-constant: bool,
        last-updated: uint,
        update-count: uint
    }
)

(define-map system-analytics
    { system-id: uint }
    {
        total-executions: uint,
        successful-executions: uint,
        failed-executions: uint,
        avg-execution-time: uint,
        last-execution: uint,
        most-used-rule: (optional uint)
    }
)

(define-private (get-logic-system-or-fail (system-id uint))
    (ok (unwrap! (map-get? logic-systems { system-id: system-id }) ERR-NOT-FOUND))
)

(define-private (get-rule-or-fail (rule-id uint))
    (ok (unwrap! (map-get? logic-rules { rule-id: rule-id }) ERR-NOT-FOUND))
)

(define-private (has-system-permission (system-id uint) (user principal) (permission (string-ascii 10)))
    (let ((perms (map-get? system-permissions { system-id: system-id, user: user })))
        (if (is-some perms)
            (let ((permissions (unwrap-panic perms)))
                (if (is-eq permission "read")
                    (get can-read permissions)
                    (if (is-eq permission "execute")
                        (get can-execute permissions)
                        (if (is-eq permission "modify")
                            (get can-modify permissions)
                            (if (is-eq permission "admin")
                                (get can-admin permissions)
                                false
                            )
                        )
                    )
                )
            )
            false
        )
    )
)

(define-private (evaluate-simple-condition (left-value (string-ascii 100)) (operator (string-ascii 20)) (right-value (string-ascii 100)))
    (let ((op-info (map-get? condition-operators { operator: operator })))
        (if (is-some op-info)
            (let ((op-data (unwrap-panic op-info)))
                (if (get is-active op-data)
                    (if (is-eq operator "equals")
                        (is-eq left-value right-value)
                        (if (is-eq operator "not-equals")
                            (not (is-eq left-value right-value))
                            (if (is-eq operator "contains")
                                (> (len left-value) u0)
                                false
                            )
                        )
                    )
                    false
                )
            )
            false
        )
    )
)

(define-private (execute-rule-action (action-type (string-ascii 50)) (action-data (string-ascii 300)))
    (if (is-eq action-type "log")
        (ok true)
        (if (is-eq action-type "transfer")
            (ok true)
            (if (is-eq action-type "update-variable")
                (ok true)
                (err ERR-INVALID-OPERATOR)
            )
        )
    )
)

(define-private (update-system-analytics (system-id uint) (success bool) (execution-time uint))
    (let ((analytics (default-to
            { total-executions: u0, successful-executions: u0, failed-executions: u0, avg-execution-time: u0, last-execution: u0, most-used-rule: none }
            (map-get? system-analytics { system-id: system-id })
        )))
        (map-set system-analytics
            { system-id: system-id }
            (merge analytics {
                total-executions: (+ (get total-executions analytics) u1),
                successful-executions: (if success (+ (get successful-executions analytics) u1) (get successful-executions analytics)),
                failed-executions: (if success (get failed-executions analytics) (+ (get failed-executions analytics) u1)),
                avg-execution-time: (/ (+ (* (get avg-execution-time analytics) (get total-executions analytics)) execution-time) (+ (get total-executions analytics) u1)),
                last-execution: stacks-block-height
            })
        )
    )
)

(define-public (create-logic-system (name (string-ascii 100)) (description (string-ascii 500)) (access-type (string-ascii 20)))
    (let ((system-id (var-get next-logic-system-id)))
        (try! (stx-transfer? (var-get system-creation-fee) tx-sender CONTRACT-OWNER))
        (var-set next-logic-system-id (+ system-id u1))
        (map-set logic-systems
            { system-id: system-id }
            {
                creator: tx-sender,
                name: name,
                description: description,
                is-active: true,
                rule-count: u0,
                execution-count: u0,
                created-at: stacks-block-height,
                last-updated: stacks-block-height,
                access-type: access-type
            }
        )
        (map-set system-permissions
            { system-id: system-id, user: tx-sender }
            {
                can-read: true,
                can-execute: true,
                can-modify: true,
                can-admin: true,
                granted-by: tx-sender,
                granted-at: stacks-block-height
            }
        )
        (ok system-id)
    )
)

(define-public (create-rule (system-id uint) (rule-name (string-ascii 100)) (condition-expression (string-ascii 500)) (action-type (string-ascii 50)) (action-data (string-ascii 300)) (priority uint))
    (let (
        (system (try! (get-logic-system-or-fail system-id)))
        (rule-id (var-get next-rule-id))
    )
        (asserts! (get is-active system) ERR-LOGIC-SYSTEM-INACTIVE)
        (asserts! (or 
            (is-eq tx-sender (get creator system))
            (has-system-permission system-id tx-sender "modify")
        ) ERR-UNAUTHORIZED)
        (var-set next-rule-id (+ rule-id u1))
        (map-set logic-rules
            { rule-id: rule-id }
            {
                system-id: system-id,
                creator: tx-sender,
                rule-name: rule-name,
                condition-expression: condition-expression,
                action-type: action-type,
                action-data: action-data,
                priority: priority,
                is-enabled: true,
                execution-count: u0,
                success-count: u0,
                created-at: stacks-block-height
            }
        )
        (map-set logic-systems
            { system-id: system-id }
            (merge system { 
                rule-count: (+ (get rule-count system) u1),
                last-updated: stacks-block-height
            })
        )
        (ok rule-id)
    )
)

(define-public (execute-rule (rule-id uint) (input-data (string-ascii 500)))
    (let (
        (rule (try! (get-rule-or-fail rule-id)))
        (system (try! (get-logic-system-or-fail (get system-id rule))))
        (execution-id (var-get next-execution-id))
    )
        (asserts! (get is-active system) ERR-LOGIC-SYSTEM-INACTIVE)
        (asserts! (get is-enabled rule) ERR-RULE-DISABLED)
        (asserts! (or 
            (is-eq tx-sender (get creator system))
            (has-system-permission (get system-id rule) tx-sender "execute")
        ) ERR-UNAUTHORIZED)
        (try! (stx-transfer? (var-get evaluation-fee) tx-sender CONTRACT-OWNER))
        (var-set next-execution-id (+ execution-id u1))
        (let (
            (evaluation-result (evaluate-simple-condition "true" "equals" "true"))
            (action-result (if evaluation-result
                (execute-rule-action (get action-type rule) (get action-data rule))
                (ok false)
            ))
        )
            (map-set rule-executions
                { execution-id: execution-id }
                {
                    rule-id: rule-id,
                    executor: tx-sender,
                    input-data: input-data,
                    evaluation-result: evaluation-result,
                    action-executed: (is-ok action-result),
                    execution-time: u1,
                    gas-used: u1000,
                    executed-at: stacks-block-height,
                    error-message: (if (is-err action-result) (some "Action execution failed") none)
                }
            )
            (map-set logic-rules
                { rule-id: rule-id }
                (merge rule {
                    execution-count: (+ (get execution-count rule) u1),
                    success-count: (if (is-ok action-result) (+ (get success-count rule) u1) (get success-count rule))
                })
            )
            (map-set logic-systems
                { system-id: (get system-id rule) }
                (merge system { execution-count: (+ (get execution-count system) u1) })
            )
            (update-system-analytics (get system-id rule) (is-ok action-result) u1)
            (ok execution-id)
        )
    )
)

(define-public (set-variable (system-id uint) (variable-name (string-ascii 50)) (value (string-ascii 100)) (data-type (string-ascii 20)))
    (let ((system (try! (get-logic-system-or-fail system-id))))
        (asserts! (or 
            (is-eq tx-sender (get creator system))
            (has-system-permission system-id tx-sender "modify")
        ) ERR-UNAUTHORIZED)
        (let ((current-var (map-get? logic-variables { system-id: system-id, variable-name: variable-name })))
            (if (is-some current-var)
                (let ((var-data (unwrap-panic current-var)))
                    (asserts! (not (get is-constant var-data)) ERR-INVALID-CONDITION)
                    (map-set logic-variables
                        { system-id: system-id, variable-name: variable-name }
                        (merge var-data {
                            current-value: value,
                            last-updated: stacks-block-height,
                            update-count: (+ (get update-count var-data) u1)
                        })
                    )
                )
                (map-set logic-variables
                    { system-id: system-id, variable-name: variable-name }
                    {
                        data-type: data-type,
                        current-value: value,
                        default-value: value,
                        is-constant: false,
                        last-updated: stacks-block-height,
                        update-count: u1
                    }
                )
            )
        )
        (ok true)
    )
)

(define-public (toggle-rule-status (rule-id uint))
    (let ((rule (try! (get-rule-or-fail rule-id))))
        (asserts! (or 
            (is-eq tx-sender (get creator rule))
            (has-system-permission (get system-id rule) tx-sender "modify")
        ) ERR-UNAUTHORIZED)
        (map-set logic-rules
            { rule-id: rule-id }
            (merge rule { is-enabled: (not (get is-enabled rule)) })
        )
        (ok (not (get is-enabled rule)))
    )
)

(define-public (grant-system-permission (system-id uint) (user principal) (can-read bool) (can-execute bool) (can-modify bool) (can-admin bool))
    (let ((system (try! (get-logic-system-or-fail system-id))))
        (asserts! (or 
            (is-eq tx-sender (get creator system))
            (has-system-permission system-id tx-sender "admin")
        ) ERR-UNAUTHORIZED)
        (map-set system-permissions
            { system-id: system-id, user: user }
            {
                can-read: can-read,
                can-execute: can-execute,
                can-modify: can-modify,
                can-admin: can-admin,
                granted-by: tx-sender,
                granted-at: stacks-block-height
            }
        )
        (ok true)
    )
)

(define-public (add-condition-operator (operator (string-ascii 20)) (symbol (string-ascii 10)) (description (string-ascii 100)) (operand-count uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
        (map-set condition-operators
            { operator: operator }
            {
                symbol: symbol,
                description: description,
                operand-count: operand-count,
                is-active: true
            }
        )
        (ok true)
    )
)

(define-public (toggle-system-status (system-id uint))
    (let ((system (try! (get-logic-system-or-fail system-id))))
        (asserts! (is-eq tx-sender (get creator system)) ERR-UNAUTHORIZED)
        (map-set logic-systems
            { system-id: system-id }
            (merge system { 
                is-active: (not (get is-active system)),
                last-updated: stacks-block-height
            })
        )
        (ok (not (get is-active system)))
    )
)

(define-public (update-platform-fees (evaluation-fee-new uint) (system-creation-fee-new uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
        (var-set evaluation-fee evaluation-fee-new)
        (var-set system-creation-fee system-creation-fee-new)
        (ok true)
    )
)

(define-read-only (get-logic-system (system-id uint))
    (map-get? logic-systems { system-id: system-id })
)

(define-read-only (get-rule (rule-id uint))
    (map-get? logic-rules { rule-id: rule-id })
)

(define-read-only (get-rule-execution (execution-id uint))
    (map-get? rule-executions { execution-id: execution-id })
)

(define-read-only (get-system-permissions (system-id uint) (user principal))
    (map-get? system-permissions { system-id: system-id, user: user })
)

(define-read-only (get-variable (system-id uint) (variable-name (string-ascii 50)))
    (map-get? logic-variables { system-id: system-id, variable-name: variable-name })
)

(define-read-only (get-condition-operator (operator (string-ascii 20)))
    (map-get? condition-operators { operator: operator })
)

(define-read-only (get-system-analytics (system-id uint))
    (map-get? system-analytics { system-id: system-id })
)

(define-read-only (get-platform-stats)
    {
        total-systems: (var-get next-logic-system-id),
        total-rules: (var-get next-rule-id),
        total-executions: (var-get next-execution-id),
        evaluation-fee: (var-get evaluation-fee),
        system-creation-fee: (var-get system-creation-fee)
    }
)

(define-read-only (can-execute-system (system-id uint) (user principal))
    (has-system-permission system-id user "execute")
)