
WITH user_days AS (
    SELECT DISTINCT
        user_pseudo_id,
        event_date
    FROM events
    WHERE user_pseudo_id IS NOT NULL
),

first_seen AS (
    SELECT
        user_pseudo_id,
        MIN(event_date) AS cohort_date
    FROM user_days
    GROUP BY user_pseudo_id
),

bounds AS (
    SELECT MAX(event_date) AS end_date
    FROM user_days
),

retention_periods AS (
    SELECT 1 AS day_number
    UNION ALL SELECT 7
    UNION ALL SELECT 14
    UNION ALL SELECT 30
),

eligible_users AS (
    SELECT
        f.user_pseudo_id,
        f.cohort_date,
        r.day_number
    FROM first_seen f
    CROSS JOIN retention_periods r
    CROSS JOIN bounds b
    WHERE f.cohort_date + r.day_number
          <= b.end_date
),

retention AS (
    SELECT
        e.day_number,

        COUNT(*) AS eligible_users,

        COUNT(u.user_pseudo_id)
            AS retained_users

    FROM eligible_users e

    LEFT JOIN user_days u
        ON e.user_pseudo_id = u.user_pseudo_id
        AND u.event_date =
            e.cohort_date + e.day_number

    GROUP BY e.day_number
)

SELECT
    day_number,
    eligible_users,
    retained_users,

    ROUND(
        100.0 * retained_users
        / NULLIF(eligible_users, 0), 2
    ) AS retention_pct

FROM retention
ORDER BY day_number;

