
WITH periods AS (
    SELECT
        'full_period' AS scenario,
        DATE '2020-11-01' AS start_date,
        DATE '2021-01-31' AS end_date

    UNION ALL

    SELECT
        'core_period',
        DATE '2020-11-12',
        DATE '2021-01-25'
),

customer_metrics AS (
    SELECT
        p.scenario,
        p.start_date,
        p.end_date,
        o.user_pseudo_id,

        COUNT(*) AS frequency,

        SUM(o.purchase_revenue_usd)
            AS monetary,

        p.end_date + 1 - MAX(o.event_date)
            AS recency,

        MIN(o.event_date)
            AS first_purchase_date

    FROM periods p

    JOIN orders o
        ON o.event_date BETWEEN
            p.start_date AND p.end_date

    WHERE o.user_pseudo_id IS NOT NULL

    GROUP BY
        p.scenario,
        p.start_date,
        p.end_date,
        o.user_pseudo_id
)

SELECT *
FROM customer_metrics

ORDER BY
    scenario,
    monetary DESC,
    user_pseudo_id;

