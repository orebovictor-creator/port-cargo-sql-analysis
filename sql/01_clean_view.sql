-- Question: what does one trustworthy row per consignment look like?
-- Shows: CTE, ROW_NUMBER for de-duplication, joins to a lookup table, CASE, view.
CREATE VIEW v_manifest_clean AS
WITH ranked AS (
    SELECT s.*,
           ROW_NUMBER() OVER (PARTITION BY bill_no ORDER BY rowid) AS copy_no
    FROM stg_manifest AS s
)
SELECT r.bill_no,
       r.call_id,
       c.customer_id,
       r.cargo_type_id,
       r.direction,
       a.country,
       CAST(r.tonnes AS REAL)                  AS tonnes,
       CAST(NULLIF(r.teu, '') AS INTEGER)      AS teu,
       r.handled_date,
       CASE WHEN r.release_date >= r.handled_date
            THEN r.release_date END            AS release_date   -- impossible dates become NULL
FROM ranked AS r
JOIN ref_country_alias AS a ON a.alias = LOWER(TRIM(r.country_raw))
JOIN dim_customer      AS c ON c.customer_code = UPPER(TRIM(r.customer_code))
WHERE r.copy_no = 1
  AND CAST(r.tonnes AS REAL) > 0;              -- drops blank, zero and negative weights
