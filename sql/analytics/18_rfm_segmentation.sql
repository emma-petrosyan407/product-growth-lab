
WITH reference_date AS (
    SELECT MAX(event_date) + 1 AS analysis_date
    FROM events
),

rfm AS (
    SELECT
        o.user_pseudo_id,

        r.analysis_date - MAX(o.event_date)
            AS recency,

        COUNT(*) AS frequency,

        SUM(o.purchase_revenue_usd)
            AS monetary

    FROM orders o
    CROSS JOIN reference_date r

    WHERE o.user_pseudo_id IS NOT NULL

    GROUP BY
        o.user_pseudo_id,
        r.analysis_date
),

scoring AS (
    SELECT
        *,

        CASE
            WHEN recency <= 30 THEN 5
            WHEN recency <= 45 THEN 4
            WHEN recency <= 52 THEN 3
            WHEN recency <= 63 THEN 2
            ELSE 1
        END AS r_score,

        CASE
            WHEN frequency >= 5 THEN 5
            WHEN frequency = 4 THEN 4
            WHEN frequency = 3 THEN 3
            WHEN frequency = 2 THEN 2
            ELSE 1
        END AS f_score,

        CASE
            WHEN monetary > 237 THEN 5
            WHEN monetary > 173 THEN 4
            WHEN monetary > 97 THEN 3
            WHEN monetary > 55 THEN 2
            ELSE 1
        END AS m_score

    FROM rfm
),

segments AS (
    SELECT
        *,

        CONCAT(
            r_score,
            f_score,
            m_score
        ) AS rfm_code,

        CASE
            WHEN r_score >= 4
             AND f_score >= 3
             AND m_score >= 4
                THEN 'Champions'

            WHEN f_score >= 2
             AND r_score <= 2
             AND m_score >= 4
                THEN 'High-value at risk'

            WHEN f_score >= 2
             AND r_score <= 2
                THEN 'At risk'

            WHEN f_score >= 2
             AND r_score >= 3
                THEN 'Loyal customers'

            WHEN f_score = 1
             AND r_score >= 4
                THEN 'Recent one-time buyers'

            WHEN f_score = 1
             AND m_score >= 4
                THEN 'High-value one-time buyers'

            WHEN r_score = 1
                THEN 'Inactive one-time buyers'

            ELSE 'Other customers'

        END AS segment

    FROM scoring
)

SELECT *
FROM segments
ORDER BY monetary DESC, user_pseudo_id;

