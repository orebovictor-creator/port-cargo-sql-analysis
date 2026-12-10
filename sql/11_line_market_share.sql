-- Question: which shipping lines are gaining or losing share, quarter by quarter?
-- Shows: PARTITION BY for share within a quarter, LAG across the same line.
WITH quarterly AS (
    SELECT substr(m.handled_date, 1, 4) || '-Q' ||
           ((CAST(substr(m.handled_date, 6, 2) AS INTEGER) + 2) / 3) AS quarter,
           v.line_id,
           SUM(m.tonnes)                                             AS tonnes
    FROM v_manifest_clean AS m
    JOIN vessel_call AS v USING (call_id)
    GROUP BY quarter, v.line_id
),
shares AS (
    SELECT quarter,
           line_id,
           100.0 * tonnes / SUM(tonnes) OVER (PARTITION BY quarter) AS share_pct,
           RANK() OVER (PARTITION BY quarter ORDER BY tonnes DESC)  AS position
    FROM quarterly
)
SELECT s.quarter,
       l.line_name,
       ROUND(s.share_pct, 1) AS share_pct,
       s.position,
       ROUND(s.share_pct - LAG(s.share_pct, 4) OVER (PARTITION BY s.line_id ORDER BY s.quarter), 1)
           AS change_on_year_points
FROM shares AS s
JOIN dim_shipping_line AS l USING (line_id)
ORDER BY s.quarter, s.position;
