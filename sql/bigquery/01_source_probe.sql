-- Read-only Day 1 probe. Inspect estimated bytes before running.
-- Start with one date; expand the range on Day 2 after checking quota.
SELECT
  event_date,
  event_name,
  COUNT(*) AS event_rows,
  COUNT(DISTINCT user_pseudo_id) AS observed_users,
  COUNTIF(user_pseudo_id IS NULL) AS missing_user_id_rows
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE _TABLE_SUFFIX = '20201101'
GROUP BY event_date, event_name
ORDER BY event_rows DESC, event_name;
