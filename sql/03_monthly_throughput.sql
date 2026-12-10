-- Question: is throughput growing once seasonal swings are allowed for?
-- Shows: LAG for month-on-month and year-on-year change, moving window frame.
WITH monthly AS (
    SELECT strftime('%Y-%m', handled_date) AS month,
           SUM(tonnes)                     AS tonnes
    FROM v_manifest_clean
    GROUP BY month
)
SELECT month,
       ROUND(tonnes)                                                          AS tonnes,
       ROUND(100.0 * (tonnes / LAG(tonnes, 1)  OVER (ORDER BY month) - 1), 1) AS vs_previous_month_pct,
       ROUND(100.0 * (tonnes / LAG(tonnes, 12) OVER (ORDER BY month) - 1), 1) AS vs_year_earlier_pct,
       ROUND(AVG(tonnes) OVER (ORDER BY month
                               ROWS BETWEEN 2 PRECEDING AND CURRENT ROW))     AS rolling_3_month_avg
FROM monthly
ORDER BY month;
