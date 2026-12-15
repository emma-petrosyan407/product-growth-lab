
WITH traffic AS (
    SELECT
        COUNT(*) AS total_events,
        COUNT(DISTINCT user_pseudo_id) AS users,
        COUNT(DISTINCT session_key) AS sessions,
        COUNT(*) FILTER (
            WHERE event_name = 'page_view'
        ) AS page_views
    FROM events
),

sales AS (
    SELECT
        COUNT(*) AS orders,
        COUNT(DISTINCT user_pseudo_id) AS buyers,
        SUM(purchase_revenue_usd) AS revenue
    FROM orders
)

SELECT
    total_events,
    users,
    sessions,
    page_views,
    buyers,
    orders,
    revenue,

    ROUND(
        100.0 * buyers / NULLIF(users, 0), 2
    ) AS buyer_conversion_pct,

    ROUND(
        revenue / NULLIF(orders, 0), 2
    ) AS aov,

    ROUND(
        revenue / NULLIF(users, 0), 2
    ) AS arpu,

    ROUND(
        revenue / NULLIF(buyers, 0), 2
    ) AS arppu,

    ROUND(
        orders::numeric / NULLIF(buyers, 0), 3
    ) AS purchase_frequency,

    ROUND(
        revenue / NULLIF(sessions, 0), 2
    ) AS revenue_per_session,

    ROUND(
        sessions::numeric / NULLIF(users, 0), 2
    ) AS sessions_per_user

FROM traffic
CROSS JOIN sales;

