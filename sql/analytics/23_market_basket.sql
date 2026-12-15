
WITH baskets AS (
    SELECT DISTINCT
        event_key,
        item_id
    FROM order_items
    WHERE item_id IS NOT NULL
),

total_baskets AS (
    SELECT COUNT(DISTINCT event_key) AS n
    FROM baskets
),

product_counts AS (
    SELECT
        item_id,
        COUNT(*) AS product_orders
    FROM baskets
    GROUP BY item_id
),

product_names AS (
    SELECT
        item_id,
        MAX(item_name) AS product_name
    FROM order_items
    GROUP BY item_id
),

pairs AS (
    SELECT
        a.item_id AS item_a,
        b.item_id AS item_b,
        COUNT(*) AS pair_orders

    FROM baskets a

    JOIN baskets b
        ON a.event_key = b.event_key
        AND a.item_id < b.item_id

    GROUP BY
        a.item_id,
        b.item_id

    HAVING COUNT(*) >= 5
)

SELECT
    p.item_a,
    na.product_name AS product_a,

    p.item_b,
    nb.product_name AS product_b,

    p.pair_orders,

    ca.product_orders AS orders_a,
    cb.product_orders AS orders_b,

    t.n AS total_orders,

    ROUND(
        100.0 * p.pair_orders / t.n, 4
    ) AS support_pct,

    ROUND(
        100.0 * p.pair_orders
        / ca.product_orders, 2
    ) AS confidence_a_to_b_pct,

    ROUND(
        100.0 * p.pair_orders
        / cb.product_orders, 2
    ) AS confidence_b_to_a_pct,

    ROUND(
        p.pair_orders::numeric * t.n
        / (
            ca.product_orders::numeric
            * cb.product_orders
        ), 4
    ) AS lift

FROM pairs p

JOIN product_counts ca
    ON p.item_a = ca.item_id

JOIN product_counts cb
    ON p.item_b = cb.item_id

JOIN product_names na
    ON p.item_a = na.item_id

JOIN product_names nb
    ON p.item_b = nb.item_id

CROSS JOIN total_baskets t

ORDER BY
    pair_orders DESC,
    lift DESC,
    p.item_a,
    p.item_b;

