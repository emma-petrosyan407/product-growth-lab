
WITH purchase_sessions AS (
    SELECT DISTINCT session_key
    FROM events
    WHERE event_name = 'purchase'
),

session_paths AS (
    SELECT
        e.session_key,

        BOOL_OR(e.event_name = 'page_view')
            AS has_page_view,

        BOOL_OR(e.event_name = 'view_item')
            AS has_view_item,

        BOOL_OR(e.event_name = 'add_to_cart')
            AS has_cart,

        BOOL_OR(e.event_name = 'begin_checkout')
            AS has_checkout,

        BOOL_OR(e.event_name = 'add_shipping_info')
            AS has_shipping,

        BOOL_OR(e.event_name = 'add_payment_info')
            AS has_payment

    FROM events e
    JOIN purchase_sessions p
        ON e.session_key = p.session_key

    GROUP BY e.session_key
)

SELECT
    COUNT(*) AS purchase_sessions,

    COUNT(*) FILTER (
        WHERE NOT has_page_view
    ) AS missing_page_view,

    COUNT(*) FILTER (
        WHERE NOT has_view_item
    ) AS missing_view_item,

    COUNT(*) FILTER (
        WHERE NOT has_cart
    ) AS missing_cart,

    COUNT(*) FILTER (
        WHERE NOT has_checkout
    ) AS missing_checkout,

    COUNT(*) FILTER (
        WHERE NOT has_shipping
    ) AS missing_shipping,

    COUNT(*) FILTER (
        WHERE NOT has_payment
    ) AS missing_payment,

    COUNT(*) FILTER (
        WHERE has_page_view
          AND has_view_item
          AND has_cart
          AND has_checkout
          AND has_shipping
          AND has_payment
    ) AS all_stages_present

FROM session_paths;

