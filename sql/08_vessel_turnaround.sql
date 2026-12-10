-- Question: which shipping lines wait longest for a berth, and how bad is a bad case?
-- Shows: date arithmetic, CUME_DIST for a 90th percentile.
WITH calls AS (
    SELECT line_id,
           (julianday(berthed_at)  - julianday(arrived_at)) * 24 AS wait_hours,
           (julianday(departed_at) - julianday(berthed_at)) * 24 AS berth_hours
    FROM vessel_call
),
ranked AS (
    SELECT *, CUME_DIST() OVER (PARTITION BY line_id ORDER BY wait_hours) AS cume
    FROM calls
)
SELECT l.line_name,
       COUNT(*)                                                    AS calls,
       ROUND(AVG(r.wait_hours), 1)                                 AS avg_wait_hours,
       ROUND(MIN(CASE WHEN r.cume >= 0.9 THEN r.wait_hours END), 1) AS p90_wait_hours,
       ROUND(AVG(r.berth_hours), 1)                                AS avg_berth_hours
FROM ranked AS r
JOIN dim_shipping_line AS l USING (line_id)
GROUP BY l.line_name
ORDER BY avg_wait_hours DESC;
