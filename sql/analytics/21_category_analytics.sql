
WITH category_metrics AS (
    SELECT
        COALESCE(
            NULLIF(item_category, ''),
            'Unknown'
        ) AS category,

        COUNT(DISTINCT item_id)
            AS unique_products,

        COUNT(DISTINCT event_key)
            AS orders,

        SUM(quantity)
            AS units_sold,

        SUM(item_revenue_usd)
            AS revenue

    FROM order_items

    GROUP BY 1
)

SELECT
    *,

    ROUND(
        100.0 * revenue
        / NULLIF(SUM(revenue) OVER (), 0),
        2
    ) AS revenue_share_pct,

    ROUND(
        revenue / NULLIF(units_sold, 0),
        2
    ) AS avg_selling_price,

    ROUND(
        revenue / NULLIF(orders, 0),
        2
    ) AS revenue_per_category_order

FROM category_metrics

ORDER BY revenue DESC;

