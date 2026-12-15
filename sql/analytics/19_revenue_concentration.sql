
WITH customers AS (
    SELECT
        user_pseudo_id,
        COUNT(*) AS frequency,
        SUM(purchase_revenue_usd) AS revenue
    FROM orders
    WHERE user_pseudo_id IS NOT NULL
    GROUP BY user_pseudo_id
),

ranked AS (
    SELECT
        *,

        ROW_NUMBER() OVER (
            ORDER BY revenue DESC, user_pseudo_id
        ) AS customer_rank,

        COUNT(*) OVER () AS total_customers,

        SUM(revenue) OVER () AS total_revenue,

        SUM(revenue) OVER (
            ORDER BY revenue DESC, user_pseudo_id
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_revenue

    FROM customers
),

metrics AS (
    SELECT
        *,

        100.0 * customer_rank
            / total_customers AS cumulative_customers_pct,

        100.0 * cumulative_revenue
            / NULLIF(total_revenue, 0)
            AS cumulative_revenue_pct

    FROM ranked
)

SELECT
    *,

    CASE
        WHEN (cumulative_revenue - revenue)
             / NULLIF(total_revenue, 0) < 0.80
            THEN 'A'

        WHEN (cumulative_revenue - revenue)
             / NULLIF(total_revenue, 0) < 0.95
            THEN 'B'

        ELSE 'C'
    END AS abc_class

FROM metrics
ORDER BY customer_rank;

