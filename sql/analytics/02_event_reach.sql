
WITH stages AS (
    SELECT *
    FROM (
        VALUES
            (1, 'page_view'),
            (2, 'view_item'),
            (3, 'add_to_cart'),
            (4, 'begin_checkout'),
            (5, 'add_shipping_info'),
            (6, 'add_payment_info'),
            (7, 'purchase')
    ) AS s(stage_order, event_name)
),

event_stats AS (
    SELECT
        event_name,
        COUNT(*) AS event_count,
        COUNT(DISTINCT user_pseudo_id) AS users,
        COUNT(DISTINCT session_key) AS sessions
    FROM events
    WHERE event_name IN (
        SELECT event_name
        FROM stages
    )
    GROUP BY event_name
),

traffic AS (
    SELECT
        COUNT(DISTINCT user_pseudo_id) AS total_users,
        COUNT(DISTINCT session_key) AS total_sessions
    FROM events
)

SELECT
    s.stage_order,
    s.event_name,
    COALESCE(e.event_count, 0) AS event_count,
    COALESCE(e.users, 0) AS users,
    COALESCE(e.sessions, 0) AS sessions,

    ROUND(
        100.0 * COALESCE(e.users, 0)
        / NULLIF(t.total_users, 0), 2
    ) AS user_reach_pct,

    ROUND(
        100.0 * COALESCE(e.sessions, 0)
        / NULLIF(t.total_sessions, 0), 2
    ) AS session_reach_pct

FROM stages s

LEFT JOIN event_stats e
    ON s.event_name = e.event_name

CROSS JOIN traffic t

ORDER BY s.stage_order;

