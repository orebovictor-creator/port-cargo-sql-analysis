-- Question: in which months was waiting time well above its recent normal?
-- Shows: a window frame that excludes the current row, used as a baseline.
WITH monthly AS (
    SELECT strftime('%Y-%m', arrived_at)                           AS month,
           COUNT(*)                                                AS calls,
           AVG((julianday(berthed_at) - julianday(arrived_at)) * 24) AS wait_hours
    FROM vessel_call
    GROUP BY month
),
with_baseline AS (
    SELECT *,
           AVG(wait_hours) OVER (ORDER BY month ROWS BETWEEN 12 PRECEDING AND 1 PRECEDING) AS baseline
    FROM monthly
)
SELECT month,
       calls,
       ROUND(wait_hours, 1) AS avg_wait_hours,
       ROUND(baseline, 1)   AS prior_12_month_avg,
       CASE WHEN wait_hours > 1.3 * baseline THEN 'Congested' ELSE '' END AS flag
FROM with_baseline
ORDER BY month;
