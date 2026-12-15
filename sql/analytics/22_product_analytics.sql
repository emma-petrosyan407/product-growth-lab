
WITH products AS (
    SELECT
        item_id,

        MAX(item_name) AS product_name,

        MAX(item_category) AS category,

        COUNT(DISTINCT event_key)
            AS orders,

        SUM(quantity)
            AS units_sold,

        SUM(item_revenue_usd)
            AS revenue

    FROM order_items

    GROUP BY item_id
),

ranked AS (
    SELECT
        *,

        ROW_NUMBER() OVER (
            ORDER BY revenue DESC, item_id
        ) AS revenue_rank,

        SUM(revenue) OVER ()
            AS total_revenue,

        SUM(revenue) OVER (
            ORDER BY revenue DESC, item_id
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_revenue

    FROM products
)

SELECT
    item_id,
    product_name,
    category,
    orders,
    units_sold,
    revenue,
    revenue_rank,

    ROUND(
        revenue / NULLIF(units_sold, 0),
        2
    ) AS avg_selling_price,

    ROUND(
        100.0 * revenue
        / NULLIF(total_revenue, 0),
        2
    ) AS revenue_share_pct,

    ROUND(
        100.0 * cumulative_revenue
        / NULLIF(total_revenue, 0),
        2
    ) AS cumulative_revenue_pct,

    CASE
        WHEN (cumulative_revenue - revenue)
             / NULLIF(total_revenue, 0) < 0.80
            THEN 'A'

        WHEN (cumulative_revenue - revenue)
             / NULLIF(total_revenue, 0) < 0.95
            THEN 'B'

        ELSE 'C'
    END AS abc_class

FROM ranked

ORDER BY revenue_rank;

