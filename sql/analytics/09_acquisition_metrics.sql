
WITH session_sources AS (
    SELECT DISTINCT ON (session_key)
        session_key,

        COALESCE(
            NULLIF(first_source, ''),
            'unknown'
        ) AS source,

        COALESCE(
            NULLIF(first_medium, ''),
            'unknown'
        ) AS medium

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

channel_metrics AS (
    SELECT
        d.source,
        d.medium,
        COUNT(*) AS sessions,

        COUNT(s.session_key)
            AS purchasing_sessions,

        COALESCE(SUM(s.orders), 0)
            AS orders,

        COALESCE(SUM(s.revenue), 0)
            AS revenue

    FROM session_sources d

    LEFT JOIN session_sales s
        ON d.session_key = s.session_key

    GROUP BY
        d.source,
        d.medium
)

SELECT
    source,
    medium,
    sessions,
    purchasing_sessions,
    orders,
    revenue,

    ROUND(
        100.0 * sessions
        / NULLIF(SUM(sessions) OVER (), 0), 2
    ) AS traffic_share_pct,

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

FROM channel_metrics
ORDER BY sessions DESC;

