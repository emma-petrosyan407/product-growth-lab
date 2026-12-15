
WITH modes AS (
    SELECT FALSE AS strict_order
    UNION ALL
    SELECT TRUE
),

checkout AS (
    SELECT
        session_key,
        MIN(event_timestamp) AS checkout_time
    FROM events
    WHERE event_name = 'begin_checkout'
      AND session_key IS NOT NULL
    GROUP BY session_key
),

shipping AS (
    SELECT
        m.strict_order,
        c.session_key,
        MIN(e.event_timestamp) AS shipping_time
    FROM checkout c
    CROSS JOIN modes m
    JOIN events e
        ON e.session_key = c.session_key
        AND (
            e.event_timestamp > c.checkout_time
            OR (
                NOT m.strict_order
                AND e.event_timestamp = c.checkout_time
            )
        )
    WHERE e.event_name = 'add_shipping_info'
    GROUP BY m.strict_order, c.session_key
),

payment AS (
    SELECT
        s.strict_order,
        s.session_key,
        MIN(e.event_timestamp) AS payment_time
    FROM shipping s
    JOIN events e
        ON e.session_key = s.session_key
        AND (
            e.event_timestamp > s.shipping_time
            OR (
                NOT s.strict_order
                AND e.event_timestamp = s.shipping_time
            )
        )
    WHERE e.event_name = 'add_payment_info'
    GROUP BY s.strict_order, s.session_key
),

raw_purchase AS (
    SELECT DISTINCT
        p.strict_order,
        p.session_key
    FROM payment p
    JOIN events e
        ON e.session_key = p.session_key
        AND (
            e.event_timestamp > p.payment_time
            OR (
                NOT p.strict_order
                AND e.event_timestamp = p.payment_time
            )
        )
    WHERE e.event_name = 'purchase'
),

adjusted_purchase AS (
    SELECT DISTINCT
        p.strict_order,
        p.session_key
    FROM payment p
    JOIN orders o
        ON o.session_key = p.session_key
        AND (
            o.event_timestamp > p.payment_time
            OR (
                NOT p.strict_order
                AND o.event_timestamp = p.payment_time
            )
        )
),

counts AS (
    SELECT
        m.strict_order,

        (SELECT COUNT(*) FROM checkout)
            AS checkout_sessions,

        (SELECT COUNT(*) FROM shipping s
         WHERE s.strict_order = m.strict_order)
            AS shipping_sessions,

        (SELECT COUNT(*) FROM payment p
         WHERE p.strict_order = m.strict_order)
            AS payment_sessions,

        (SELECT COUNT(*) FROM raw_purchase r
         WHERE r.strict_order = m.strict_order)
            AS raw_purchase_sessions,

        (SELECT COUNT(*) FROM adjusted_purchase a
         WHERE a.strict_order = m.strict_order)
            AS adjusted_purchase_sessions

    FROM modes m
)

SELECT
    CASE
        WHEN strict_order THEN 'strict'
        ELSE 'inclusive'
    END AS methodology,

    checkout_sessions,
    shipping_sessions,
    payment_sessions,
    raw_purchase_sessions,
    adjusted_purchase_sessions,

    ROUND(
        100.0 * raw_purchase_sessions
        / NULLIF(checkout_sessions, 0), 2
    ) AS raw_conversion_pct,

    ROUND(
        100.0 * adjusted_purchase_sessions
        / NULLIF(checkout_sessions, 0), 2
    ) AS adjusted_conversion_pct

FROM counts
ORDER BY strict_order;

