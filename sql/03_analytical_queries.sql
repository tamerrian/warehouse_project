SELECT
    i.item_id,
    i.sku,
    i.item_name,
    COALESCE(SUM(CASE WHEN t.operation_type = 'Кіріс' THEN t.quantity ELSE 0 END), 0)
        - COALESCE(SUM(CASE WHEN t.operation_type IN ('Шығыс', 'Есептен шығару') THEN t.quantity ELSE 0 END), 0)
        AS current_balance
FROM Items i
LEFT JOIN Transactions t ON t.item_id = i.item_id
GROUP BY i.item_id, i.sku, i.item_name
ORDER BY i.item_id;

WITH current_stock AS (
    SELECT
        i.item_id,
        i.sku,
        i.item_name,
        i.min_critical_stock,
        COALESCE(SUM(CASE WHEN t.operation_type = 'Кіріс' THEN t.quantity ELSE 0 END), 0)
            - COALESCE(SUM(CASE WHEN t.operation_type IN ('Шығыс', 'Есептен шығару') THEN t.quantity ELSE 0 END), 0)
            AS current_balance
    FROM Items i
    LEFT JOIN Transactions t ON t.item_id = i.item_id
    GROUP BY i.item_id, i.sku, i.item_name, i.min_critical_stock
)
SELECT *
FROM current_stock
WHERE current_balance < min_critical_stock
ORDER BY (current_balance - min_critical_stock) ASC;

SELECT
    c.category_name,
    DATE_TRUNC('quarter', t.transaction_date) AS quarter_start,
    SUM(t.quantity) AS total_written_off
FROM Transactions t
JOIN Items i ON i.item_id = t.item_id
JOIN Categories c ON c.category_id = i.category_id
WHERE t.operation_type = 'Есептен шығару'
GROUP BY c.category_name, DATE_TRUNC('quarter', t.transaction_date)
ORDER BY quarter_start, total_written_off DESC;

WITH outgoing AS (
    SELECT item_id, SUM(quantity) AS total_outgoing
    FROM Transactions
    WHERE operation_type = 'Шығыс'
    GROUP BY item_id
),
incoming AS (
    SELECT item_id, SUM(quantity) AS total_incoming
    FROM Transactions
    WHERE operation_type = 'Кіріс'
    GROUP BY item_id
)
SELECT
    i.item_id,
    i.sku,
    i.item_name,
    COALESCE(o.total_outgoing, 0) AS total_outgoing,
    COALESCE(inc.total_incoming, 0) AS total_incoming,
    ROUND(
        COALESCE(o.total_outgoing, 0) / NULLIF(COALESCE(inc.total_incoming, 0), 0),
        3
    ) AS turnover_ratio
FROM Items i
LEFT JOIN outgoing o ON o.item_id = i.item_id
LEFT JOIN incoming inc ON inc.item_id = i.item_id
ORDER BY turnover_ratio DESC NULLS LAST;

SELECT
    supplier_name,
    COUNT(*) AS deliveries_count,
    SUM(quantity) AS total_units_supplied
FROM Transactions
WHERE operation_type = 'Кіріс'
  AND supplier_name IS NOT NULL
GROUP BY supplier_name
ORDER BY total_units_supplied DESC;
