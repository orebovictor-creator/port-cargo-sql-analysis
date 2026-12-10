-- Question: who are the 20 largest customers in 2025 and how concentrated is the business?
-- Shows: RANK and a running total with window functions.
WITH by_customer AS (
    SELECT customer_id, SUM(tonnes) AS tonnes
    FROM v_manifest_clean
    WHERE handled_date LIKE '2025%'
    GROUP BY customer_id
),
ranked AS (
    SELECT customer_id,
           tonnes,
           RANK() OVER (ORDER BY tonnes DESC)                               AS position,
           SUM(tonnes) OVER (ORDER BY tonnes DESC, customer_id
                             ROWS UNBOUNDED PRECEDING) / SUM(tonnes) OVER () AS running_share
    FROM by_customer
)
SELECT r.position,
       c.customer_code,
       c.customer_type,
       ROUND(r.tonnes)                    AS tonnes,
       ROUND(100.0 * r.running_share, 1)  AS running_share_pct
FROM ranked AS r
JOIN dim_customer AS c USING (customer_id)
WHERE r.position <= 20
ORDER BY r.position;
