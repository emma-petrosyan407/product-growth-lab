
WITH reference_date AS (
    SELECT
        MAX(event_date) + 1 AS analysis_date
    FROM events
),

customer_metrics AS (
    SELECT
        user_pseudo_id,

        MIN(event_date)
            AS first_purchase_date,

        MAX(event_date)
            AS last_purchase_date,

        COUNT(*)
            AS frequency,

        SUM(purchase_revenue_usd)
            AS monetary,

        COUNT(DISTINCT event_date)
            AS purchase_days

    FROM orders
    WHERE user_pseudo_id IS NOT NULL

    GROUP BY user_pseudo_id
)

SELECT
    c.user_pseudo_id,
    r.analysis_date,
    c.first_purchase_date,
    c.last_purchase_date,

    r.analysis_date - c.last_purchase_date
        AS recency,

    c.frequency,
    c.monetary,
    c.purchase_days,

    ROUND(
        c.monetary / NULLIF(c.frequency, 0), 2
    ) AS customer_aov,

    c.last_purchase_date - c.first_purchase_date
        AS customer_lifetime_days,

    CASE
        WHEN c.frequency > 1 THEN TRUE
        ELSE FALSE
    END AS is_repeat_buyer

FROM customer_metrics c
CROSS JOIN reference_date r

ORDER BY
    monetary DESC,
    user_pseudo_id;

