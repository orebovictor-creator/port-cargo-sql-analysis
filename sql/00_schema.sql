-- Tables. The manifest is loaded as raw text, the way an export from a
-- shipping system often arrives. Cleaning happens in 01_clean_view.sql.
CREATE TABLE dim_cargo_type    (cargo_type_id INTEGER PRIMARY KEY, cargo_type TEXT NOT NULL);
CREATE TABLE dim_shipping_line (line_id INTEGER PRIMARY KEY, line_name TEXT NOT NULL);
CREATE TABLE dim_customer      (customer_id INTEGER PRIMARY KEY, customer_code TEXT UNIQUE NOT NULL, customer_type TEXT);
CREATE TABLE ref_country_alias (alias TEXT PRIMARY KEY, country TEXT NOT NULL);
CREATE TABLE vessel_call (
    call_id     INTEGER PRIMARY KEY,
    line_id     INTEGER NOT NULL REFERENCES dim_shipping_line(line_id),
    vessel_name TEXT,
    arrived_at  TEXT NOT NULL,
    berthed_at  TEXT NOT NULL,
    departed_at TEXT NOT NULL
);
CREATE TABLE stg_manifest (
    bill_no       TEXT,
    call_id       INTEGER,
    customer_code TEXT,
    cargo_type_id INTEGER,
    direction     TEXT,
    country_raw   TEXT,
    tonnes        TEXT,
    teu           TEXT,
    handled_date  TEXT,
    release_date  TEXT
);
