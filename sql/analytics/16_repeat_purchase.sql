
WITH ranked_orders AS (
    SELECT
        user_pseudo_id,
        event_date,
        purchase_revenue_usd,

        ROW_NUMBER() OVER (
            PARTITION BY user_pseudo_id
            ORDER BY event_timestamp, event_key
        ) AS purchase_number

    FROM orders
    WHERE user_pseudo_id IS NOT NULL
),

customers AS (
    SELECT
        user_pseudo_id,

        COUNT(*) AS order_count,

        SUM(purchase_revenue_usd)
            AS customer_revenue,

        MIN(event_date)
            AS first_purchase_date,

        MIN(event_date) FILTER (
            WHERE purchase_number = 2
        ) AS second_purchase_date

    FROM ranked_orders

    GROUP BY user_pseudo_id
),

bounds AS (
    SELECT MAX(event_date) AS end_date
    FROM events
)

SELECT
    COUNT(*) AS buyers,

    COUNT(*) FILTER (
        WHERE order_count = 1
    ) AS one_time_buyers,

    COUNT(*) FILTER (
        WHERE order_count > 1
    ) AS repeat_buyers,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE order_count > 1
        ) / NULLIF(COUNT(*), 0), 2
    ) AS repeat_purchase_rate_pct,

    SUM(order_count) AS total_orders,

    ROUND(AVG(order_count), 3)
        AS purchase_frequency,

    SUM(customer_revenue)
        AS total_revenue,

    SUM(customer_revenue) FILTER (
        WHERE order_count > 1
    ) AS repeat_buyers_revenue,

    ROUND(
        100.0 * SUM(customer_revenue) FILTER (
            WHERE order_count > 1
        ) / NULLIF(SUM(customer_revenue), 0), 2
    ) AS repeat_buyers_revenue_share_pct,

    ROUND(AVG(customer_revenue), 2)
        AS avg_revenue_per_buyer,

    ROUND(
        AVG(second_purchase_date - first_purchase_date),
        2
    ) AS avg_days_to_second_purchase,

    COUNT(*) FILTER (
        WHERE first_purchase_date + 30 <= end_date
    ) AS eligible_30d_buyers,

    COUNT(*) FILTER (
        WHERE first_purchase_date + 30 <= end_date
          AND second_purchase_date <=
              first_purchase_date + 30
    ) AS repeat_30d_buyers,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE first_purchase_date + 30 <= end_date
              AND second_purchase_date <=
                  first_purchase_date + 30
        ) / NULLIF(
            COUNT(*) FILTER (
                WHERE first_purchase_date + 30 <= end_date
            ), 0
        ), 2
    ) AS repeat_purchase_30d_pct

FROM customers
CROSS JOIN bounds;

