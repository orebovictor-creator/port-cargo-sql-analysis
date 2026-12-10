-- Question: how much 2024 business was lost, and how much did new customers bring in 2025?
-- Shows: two CTEs compared with a join and with NOT EXISTS.
WITH y2024 AS (
    SELECT customer_id, SUM(tonnes) AS tonnes FROM v_manifest_clean
    WHERE handled_date LIKE '2024%' GROUP BY customer_id
),
y2025 AS (
    SELECT customer_id, SUM(tonnes) AS tonnes FROM v_manifest_clean
    WHERE handled_date LIKE '2025%' GROUP BY customer_id
)
SELECT 'Retained' AS status, COUNT(*) AS customers,
       ROUND(SUM(a.tonnes)) AS tonnes_2024, ROUND(SUM(b.tonnes)) AS tonnes_2025
FROM y2024 AS a JOIN y2025 AS b USING (customer_id)
UNION ALL
SELECT 'Lost', COUNT(*), ROUND(SUM(a.tonnes)), 0
FROM y2024 AS a
WHERE NOT EXISTS (SELECT 1 FROM y2025 AS b WHERE b.customer_id = a.customer_id)
UNION ALL
SELECT 'New', COUNT(*), 0, ROUND(SUM(b.tonnes))
FROM y2025 AS b
WHERE NOT EXISTS (SELECT 1 FROM y2024 AS a WHERE a.customer_id = b.customer_id);
