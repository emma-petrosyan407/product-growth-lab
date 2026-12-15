
SELECT
    COUNT(*) AS total_events,
    COUNT(DISTINCT user_pseudo_id) AS unique_users,
    COUNT(DISTINCT session_key) AS unique_sessions,
    COUNT(DISTINCT event_date) AS total_days,
    COUNT(DISTINCT event_name) AS event_types
FROM events;

SELECT
    COUNT(*) FILTER (
        WHERE event_name = 'page_view'
    ) AS page_views,
    COUNT(*) FILTER (
        WHERE is_purchase
    ) AS purchase_events,
    COUNT(*) FILTER (
        WHERE missing_transaction_id
    ) AS missing_transaction_ids,
    SUM(purchase_revenue_usd) FILTER (
        WHERE is_purchase
    ) AS raw_revenue_usd
FROM events;

SELECT
    COUNT(*) AS estimated_orders,
    COUNT(DISTINCT user_pseudo_id) AS buyers,
    SUM(purchase_revenue_usd) AS adjusted_revenue,
    ROUND(AVG(purchase_revenue_usd), 2) AS aov
FROM orders;

SELECT
    COUNT(*) AS item_rows,
    COUNT(DISTINCT event_key) AS covered_orders,
    SUM(item_revenue_usd) AS item_revenue
FROM order_items;

SELECT
    segment,
    COUNT(*) AS customers
FROM hillstrom
GROUP BY segment
ORDER BY segment;

