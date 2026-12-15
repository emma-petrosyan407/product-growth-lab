
WITH session_devices AS (
    SELECT DISTINCT ON (session_key)
        session_key,
        COALESCE(device_category, 'unknown') AS device
    FROM events
    ORDER BY
        session_key,
        event_timestamp,
        event_key
),

session_sales AS (
    SELECT
        session_key,
        COUNT(*) AS orders,
        SUM(purchase_revenue_usd) AS revenue
    FROM orders
    GROUP BY session_key
),

device_metrics AS (
    SELECT
        d.device,
        COUNT(*) AS sessions,

        COUNT(s.session_key)
            AS purchasing_sessions,

        COALESCE(SUM(s.orders), 0)
            AS orders,

        COALESCE(SUM(s.revenue), 0)
            AS revenue

    FROM session_devices d

    LEFT JOIN session_sales s
        ON d.session_key = s.session_key

    GROUP BY d.device
)

SELECT
    device,
    sessions,

    ROUND(
        100.0 * sessions
        / NULLIF(SUM(sessions) OVER (), 0), 2
    ) AS traffic_share_pct,

    purchasing_sessions,
    orders,
    revenue,

    ROUND(
        100.0 * purchasing_sessions
        / NULLIF(sessions, 0), 2
    ) AS conversion_pct,

    ROUND(
        revenue / NULLIF(orders, 0), 2
    ) AS aov,

    ROUND(
        revenue / NULLIF(sessions, 0), 2
    ) AS revenue_per_session

FROM device_metrics
ORDER BY sessions DESC;

