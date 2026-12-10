-- Question: which transit markets drive the growth from 2023 to 2025?
-- Shows: conditional aggregation (pivot), window totals across groups.
WITH by_country AS (
    SELECT country,
           SUM(CASE WHEN handled_date LIKE '2023%' THEN tonnes ELSE 0 END) AS t2023,
           SUM(CASE WHEN handled_date LIKE '2024%' THEN tonnes ELSE 0 END) AS t2024,
           SUM(CASE WHEN handled_date LIKE '2025%' THEN tonnes ELSE 0 END) AS t2025
    FROM v_manifest_clean
    WHERE direction = 'Transit'
    GROUP BY country
)
SELECT country,
       ROUND(t2023) AS tonnes_2023,
       ROUND(t2024) AS tonnes_2024,
       ROUND(t2025) AS tonnes_2025,
       ROUND(100.0 * (t2025 - t2023) / t2023, 1)                      AS growth_pct,
       ROUND(100.0 * t2025 / SUM(t2025) OVER (), 1)                   AS share_of_2025_pct,
       ROUND(100.0 * (t2025 - t2023) / SUM(t2025 - t2023) OVER (), 1) AS share_of_growth_pct
FROM by_country
ORDER BY t2025 DESC;
