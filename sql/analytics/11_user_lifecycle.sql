
WITH user_activity AS (
    SELECT
        user_pseudo_id,
        MIN(event_date) AS first_seen_date,
        MAX(event_date) AS last_seen_date,
        COUNT(DISTINCT event_date) AS active_days,
        COUNT(DISTINCT session_key) AS sessions,
        COUNT(*) AS events
    FROM events
    WHERE user_pseudo_id IS NOT NULL
    GROUP BY user_pseudo_id
),

lifecycle AS (
    SELECT
        *,
        last_seen_date - first_seen_date
            AS observed_lifetime_days
    FROM user_activity
)

SELECT
    COUNT(*) AS total_users,

    COUNT(*) FILTER (
        WHERE sessions = 1
    ) AS single_session_users,

    COUNT(*) FILTER (
        WHERE sessions > 1
    ) AS multiple_session_users,

    COUNT(*) FILTER (
        WHERE active_days = 1
    ) AS single_day_users,

    COUNT(*) FILTER (
        WHERE active_days > 1
    ) AS returning_day_users,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE sessions > 1
        ) / NULLIF(COUNT(*), 0), 2
    ) AS multiple_session_rate_pct,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE active_days > 1
        ) / NULLIF(COUNT(*), 0), 2
    ) AS returning_day_rate_pct,

    ROUND(AVG(active_days), 2)
        AS avg_active_days,

    ROUND(AVG(sessions), 2)
        AS avg_sessions,

    ROUND(AVG(observed_lifetime_days), 2)
        AS avg_observed_lifetime_days,

    MAX(observed_lifetime_days)
        AS max_observed_lifetime_days

FROM lifecycle;

