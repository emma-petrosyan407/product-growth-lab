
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
        MIN(event_date) AS first_seen_date
    FROM user_days
    GROUP BY user_pseudo_id
),

cohorts AS (
    SELECT
        user_pseudo_id,
        first_seen_date,

        DATE_TRUNC(
            'week', first_seen_date
        )::date AS cohort_week

    FROM first_seen
),

cohort_sizes AS (
    SELECT
        cohort_week,
        COUNT(*) AS cohort_size,
        MAX(first_seen_date) AS last_cohort_entry
    FROM cohorts
    GROUP BY cohort_week
),

bounds AS (
    SELECT MAX(event_date) AS end_date
    FROM user_days
),

retention_days AS (
    SELECT GENERATE_SERIES(0, 30) AS day_number
),

activity AS (
    SELECT
        c.cohort_week,

        u.event_date - c.first_seen_date
            AS day_number,

        COUNT(*) AS retained_users

    FROM cohorts c
    JOIN user_days u
        ON c.user_pseudo_id = u.user_pseudo_id

    WHERE u.event_date - c.first_seen_date
          BETWEEN 0 AND 30

    GROUP BY
        c.cohort_week,
        u.event_date - c.first_seen_date
)

SELECT
    s.cohort_week,
    s.cohort_size,
    d.day_number,

    CASE
        WHEN s.last_cohort_entry + d.day_number
             <= b.end_date
        THEN COALESCE(a.retained_users, 0)
    END AS retained_users,

    CASE
        WHEN s.last_cohort_entry + d.day_number
             <= b.end_date
        THEN ROUND(
            100.0 * COALESCE(a.retained_users, 0)
            / NULLIF(s.cohort_size, 0), 2
        )
    END AS retention_pct

FROM cohort_sizes s

CROSS JOIN retention_days d
CROSS JOIN bounds b

LEFT JOIN activity a
    ON s.cohort_week = a.cohort_week
    AND d.day_number = a.day_number

ORDER BY
    s.cohort_week,
    d.day_number;

