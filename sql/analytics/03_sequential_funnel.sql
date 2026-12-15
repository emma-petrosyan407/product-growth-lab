
WITH page_views AS (
    SELECT
        session_key,
        MIN(event_timestamp) AS page_time
    FROM events
    WHERE event_name = 'page_view'
    GROUP BY session_key
),

item_views AS (
    SELECT
        p.session_key,
        MIN(e.event_timestamp) AS item_time
    FROM page_views p
    JOIN events e
        ON p.session_key = e.session_key
        AND e.event_timestamp >= p.page_time
    WHERE e.event_name = 'view_item'
    GROUP BY p.session_key
),

cart AS (
    SELECT
        v.session_key,
        MIN(e.event_timestamp) AS cart_time
    FROM item_views v
    JOIN events e
        ON v.session_key = e.session_key
        AND e.event_timestamp >= v.item_time
    WHERE e.event_name = 'add_to_cart'
    GROUP BY v.session_key
),

checkout AS (
    SELECT
        c.session_key,
        MIN(e.event_timestamp) AS checkout_time
    FROM cart c
    JOIN events e
        ON c.session_key = e.session_key
        AND e.event_timestamp >= c.cart_time
    WHERE e.event_name = 'begin_checkout'
    GROUP BY c.session_key
),

shipping AS (
    SELECT
        c.session_key,
        MIN(e.event_timestamp) AS shipping_time
    FROM checkout c
    JOIN events e
        ON c.session_key = e.session_key
        AND e.event_timestamp >= c.checkout_time
    WHERE e.event_name = 'add_shipping_info'
    GROUP BY c.session_key
),

payment AS (
    SELECT
        s.session_key,
        MIN(e.event_timestamp) AS payment_time
    FROM shipping s
    JOIN events e
        ON s.session_key = e.session_key
        AND e.event_timestamp >= s.shipping_time
    WHERE e.event_name = 'add_payment_info'
    GROUP BY s.session_key
),

purchases AS (
    SELECT
        p.session_key,
        MIN(e.event_timestamp) AS purchase_time
    FROM payment p
    JOIN events e
        ON p.session_key = e.session_key
        AND e.event_timestamp >= p.payment_time
    WHERE e.event_name = 'purchase'
    GROUP BY p.session_key
),

funnel AS (
    SELECT 1 AS stage_order,
           'page_view' AS stage,
           COUNT(*) AS sessions
    FROM page_views

    UNION ALL
    SELECT 2, 'view_item', COUNT(*)
    FROM item_views

    UNION ALL
    SELECT 3, 'add_to_cart', COUNT(*)
    FROM cart

    UNION ALL
    SELECT 4, 'begin_checkout', COUNT(*)
    FROM checkout

    UNION ALL
    SELECT 5, 'add_shipping_info', COUNT(*)
    FROM shipping

    UNION ALL
    SELECT 6, 'add_payment_info', COUNT(*)
    FROM payment

    UNION ALL
    SELECT 7, 'purchase', COUNT(*)
    FROM purchases
),

metrics AS (
    SELECT *,
        LAG(sessions) OVER (
            ORDER BY stage_order
        ) AS previous_sessions,

        FIRST_VALUE(sessions) OVER (
            ORDER BY stage_order
        ) AS initial_sessions

    FROM funnel
)

SELECT
    stage_order,
    stage,
    sessions,

    previous_sessions - sessions
        AS lost_sessions,

    ROUND(
        100.0 * sessions
        / NULLIF(previous_sessions, 0), 2
    ) AS step_cr_pct,

    ROUND(
        100.0 * sessions
        / NULLIF(initial_sessions, 0), 2
    ) AS total_cr_pct,

    ROUND(
        100.0 * (previous_sessions - sessions)
        / NULLIF(previous_sessions, 0), 2
    ) AS dropoff_pct

FROM metrics
ORDER BY stage_order;

