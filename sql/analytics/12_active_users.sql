
WITH user_days AS (
    SELECT DISTINCT
        event_date,
        user_pseudo_id
    FROM events
    WHERE user_pseudo_id IS NOT NULL
),

bounds AS (
    SELECT
        MIN(event_date) AS start_date,
        MAX(event_date) AS end_date
    FROM user_days
),

calendar AS (
    SELECT
        GENERATE_SERIES(
            start_date,
            end_date,
            INTERVAL '1 day'
        )::date AS metric_date,
        start_date
    FROM bounds
),

activity AS (
    SELECT
        c.metric_date,
        c.start_date,

        COUNT(DISTINCT u.user_pseudo_id)
            FILTER (
                WHERE u.event_date = c.metric_date
            ) AS dau,

        COUNT(DISTINCT u.user_pseudo_id)
            FILTER (
                WHERE u.event_date >= c.metric_date - 6
            ) AS wau,

        COUNT(DISTINCT u.user_pseudo_id)
            AS mau

    FROM calendar c

    LEFT JOIN user_days u
        ON u.event_date BETWEEN
            c.metric_date - 29 AND c.metric_date

    GROUP BY
        c.metric_date,
        c.start_date
)

SELECT
    metric_date,
    dau,

    CASE
        WHEN metric_date - start_date >= 6
        THEN wau
    END AS wau,

    CASE
        WHEN metric_date - start_date >= 29
        THEN mau
    END AS mau,

    CASE
        WHEN metric_date - start_date >= 29
        THEN ROUND(
            100.0 * dau / NULLIF(mau, 0), 2
        )
    END AS dau_mau_pct,

    CASE
        WHEN metric_date - start_date >= 29
        THEN ROUND(
            100.0 * wau / NULLIF(mau, 0), 2
        )
    END AS wau_mau_pct

FROM activity

ORDER BY metric_date;

