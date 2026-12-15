
WITH user_days AS (
    SELECT DISTINCT
        user_pseudo_id,
        event_date
    FROM events
    WHERE user_pseudo_id IS NOT NULL
),

user_sources AS (
    SELECT DISTINCT ON (user_pseudo_id)
        user_pseudo_id,

        event_date AS cohort_date,

        COALESCE(
            NULLIF(first_source, ''),
            'unknown'
        ) AS source,

        COALESCE(
            NULLIF(first_medium, ''),
            'unknown'
        ) AS medium

    FROM events
    WHERE user_pseudo_id IS NOT NULL

    ORDER BY
        user_pseudo_id,
        event_date,
        event_timestamp,
        event_key
),

bounds AS (
    SELECT MAX(event_date) AS end_date
    FROM user_days
),

periods AS (
    SELECT UNNEST(
        ARRAY[1, 7, 14, 30]
    ) AS day_number
),

retention AS (
    SELECT
        s.source,
        s.medium,
        p.day_number,

        COUNT(*) AS eligible_users,

        COUNT(u.user_pseudo_id)
            AS retained_users

    FROM user_sources s

    CROSS JOIN periods p
    CROSS JOIN bounds b

    LEFT JOIN user_days u
        ON s.user_pseudo_id = u.user_pseudo_id
        AND u.event_date =
            s.cohort_date + p.day_number

    WHERE s.cohort_date + p.day_number
          <= b.end_date

    GROUP BY
        s.source,
        s.medium,
        p.day_number
)

SELECT
    source,
    medium,
    day_number,
    eligible_users,
    retained_users,

    ROUND(
        100.0 * retained_users
        / NULLIF(eligible_users, 0), 2
    ) AS retention_pct

FROM retention

ORDER BY
    source,
    medium,
    day_number;

