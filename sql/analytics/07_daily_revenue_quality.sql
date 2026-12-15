
WITH raw_sales AS (
    SELECT
        event_date,
        COUNT(*) AS raw_purchase_events,

        COUNT(*) FILTER (
            WHERE missing_transaction_id
        ) AS missing_id_events,

        SUM(
            COALESCE(purchase_revenue_usd, 0)
        ) AS raw_revenue

    FROM events
    WHERE is_purchase
    GROUP BY event_date
),

adjusted_sales AS (
    SELECT
        event_date,
        COUNT(*) AS adjusted_orders,
        SUM(purchase_revenue_usd) AS adjusted_revenue
    FROM orders
    GROUP BY event_date
)

SELECT
    r.event_date,
    r.raw_purchase_events,
    r.missing_id_events,

    ROUND(
        100.0 * r.missing_id_events
        / NULLIF(r.raw_purchase_events, 0), 2
    ) AS missing_id_pct,

    COALESCE(a.adjusted_orders, 0)
        AS adjusted_orders,

    r.raw_revenue,

    COALESCE(a.adjusted_revenue, 0)
        AS adjusted_revenue,

    r.raw_revenue
        - COALESCE(a.adjusted_revenue, 0)
        AS revenue_difference,

    ROUND(
        100.0 * (
            r.raw_revenue
            - COALESCE(a.adjusted_revenue, 0)
        ) / NULLIF(r.raw_revenue, 0), 2
    ) AS adjustment_pct

FROM raw_sales r

LEFT JOIN adjusted_sales a
    ON r.event_date = a.event_date

ORDER BY r.event_date;

