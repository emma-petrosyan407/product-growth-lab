
WITH traffic AS (
    SELECT
        event_date,
        COUNT(*) AS events,
        COUNT(DISTINCT user_pseudo_id) AS dau,
        COUNT(DISTINCT session_key) AS sessions,
        COUNT(*) FILTER (
            WHERE event_name = 'page_view'
        ) AS page_views
    FROM events
    GROUP BY event_date
),

sales AS (
    SELECT
        event_date,
        COUNT(*) AS orders,
        COUNT(DISTINCT user_pseudo_id) AS buyers,
        SUM(purchase_revenue_usd) AS revenue
    FROM orders
    GROUP BY event_date
),

daily AS (
    SELECT
        t.event_date,
        t.events,
        t.dau,
        t.sessions,
        t.page_views,
        COALESCE(s.orders, 0) AS orders,
        COALESCE(s.buyers, 0) AS buyers,
        COALESCE(s.revenue, 0) AS revenue
    FROM traffic t
    LEFT JOIN sales s
        ON t.event_date = s.event_date
)

SELECT
    *,

    ROUND(
        100.0 * buyers / NULLIF(dau, 0), 2
    ) AS conversion_pct,

    ROUND(
        revenue / NULLIF(orders, 0), 2
    ) AS aov,

    ROUND(
        revenue / NULLIF(dau, 0), 2
    ) AS arpu,

    ROUND(
        AVG(revenue) OVER (
            ORDER BY event_date
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ), 2
    ) AS revenue_ma7,

    ROUND(
        AVG(dau) OVER (
            ORDER BY event_date
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ), 2
    ) AS dau_ma7

FROM daily
ORDER BY event_date;

