-- Question: how many customers make up 80% of 2025 tonnage?
-- Shows: running share, then counting rows up to a threshold.
WITH by_customer AS (
    SELECT customer_id, SUM(tonnes) AS tonnes
    FROM v_manifest_clean
    WHERE handled_date LIKE '2025%'
    GROUP BY customer_id
),
running AS (
    SELECT customer_id,
           tonnes,
           SUM(tonnes) OVER (ORDER BY tonnes DESC, customer_id ROWS UNBOUNDED PRECEDING)
               - tonnes                  AS tonnes_before,
           SUM(tonnes) OVER ()           AS all_tonnes
    FROM by_customer
)
SELECT SUM(tonnes_before < 0.8 * all_tonnes)                             AS customers_for_80_pct,
       COUNT(*)                                                          AS active_customers,
       ROUND(100.0 * SUM(tonnes_before < 0.8 * all_tonnes) / COUNT(*), 1) AS pct_of_customers
FROM running;
