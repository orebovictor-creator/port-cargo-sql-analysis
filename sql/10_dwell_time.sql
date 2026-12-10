-- Question: where does cargo sit longest before release?
-- The free periods (4 days for imports, 9 for transit) are assumptions for this sample.
-- Shows: CASE rules, conditional percentages.
WITH dwell AS (
    SELECT country,
           direction,
           julianday(release_date) - julianday(handled_date) AS days,
           CASE direction WHEN 'Import' THEN 4 ELSE 9 END     AS free_days
    FROM v_manifest_clean
    WHERE direction IN ('Import', 'Transit')
      AND release_date IS NOT NULL
)
SELECT country,
       direction,
       COUNT(*)                                                  AS consignments,
       ROUND(AVG(days), 1)                                       AS avg_days,
       ROUND(100.0 * SUM(days > free_days) / COUNT(*), 1)        AS over_free_period_pct,
       ROUND(100.0 * SUM(days > 14) / COUNT(*), 1)               AS over_14_days_pct
FROM dwell
GROUP BY country, direction
ORDER BY avg_days DESC;
