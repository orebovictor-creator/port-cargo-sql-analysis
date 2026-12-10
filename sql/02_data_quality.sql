-- Question: how much of the raw file can be trusted, and what was fixed or dropped?
-- Shows: UNION ALL audit, anti-join, aggregate checks.
SELECT 'Rows in raw file' AS check_name, COUNT(*) AS rows_affected FROM stg_manifest
UNION ALL
SELECT 'Duplicate bill numbers (extra copies)', COUNT(*) - COUNT(DISTINCT bill_no) FROM stg_manifest
UNION ALL
SELECT 'Blank weight', COUNT(*) FROM stg_manifest WHERE TRIM(COALESCE(tonnes, '')) = ''
UNION ALL
SELECT 'Zero or negative weight', COUNT(*) FROM stg_manifest WHERE tonnes <> '' AND CAST(tonnes AS REAL) <= 0
UNION ALL
SELECT 'Country not written in its standard form', COUNT(*)
FROM stg_manifest AS s
WHERE NOT EXISTS (SELECT 1 FROM ref_country_alias AS a WHERE a.country = s.country_raw)
UNION ALL
SELECT 'Customer code with wrong case or stray spaces', COUNT(*)
FROM stg_manifest WHERE customer_code <> UPPER(TRIM(customer_code))
UNION ALL
SELECT 'Released before it was handled', COUNT(*)
FROM stg_manifest WHERE release_date <> '' AND release_date < handled_date
UNION ALL
SELECT 'Country with no match in the lookup', COUNT(*)
FROM stg_manifest AS s
LEFT JOIN ref_country_alias AS a ON a.alias = LOWER(TRIM(s.country_raw))
WHERE a.alias IS NULL
UNION ALL
SELECT 'Rows kept in the clean view', COUNT(*) FROM v_manifest_clean;
