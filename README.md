# Port cargo analysis in SQL

An analysis of three years of port activity: cargo manifests, vessel calls and release dates. It starts with a messy raw file, cleans it in SQL and answers ten operating and commercial questions.

**The data is made up.** `generate_data.py` produces it with a fixed random seed. No real company, vessel, customer or port record is used, so the figures show the method and say nothing about any real port.

## The data

| Table | Rows | What it holds |
|---|---|---|
| `stg_manifest` | 32,964 | One line per consignment, as raw text, with duplicates and errors left in |
| `vessel_call` | 1,629 | Arrival, berthing and departure times |
| `dim_customer` | 650 | Customer code and type |
| `dim_shipping_line` | 8 | Shipping lines |
| `dim_cargo_type` | 5 | Cargo categories |
| `ref_country_alias` | 17 | Maps spellings such as "UG" and "DRC" to one country name |

## Questions and queries

| Question | Query | SQL used |
|---|---|---|
| What does one clean row per consignment look like? | [01_clean_view.sql](sql/01_clean_view.sql) | view, CTE, `ROW_NUMBER`, lookup joins |
| How much of the raw file can be trusted? | [02_data_quality.sql](sql/02_data_quality.sql) | `UNION ALL`, `NOT EXISTS`, anti-join |
| Is throughput growing? | [03_monthly_throughput.sql](sql/03_monthly_throughput.sql) | `LAG`, moving average |
| Which transit markets drive growth? | [04_transit_markets.sql](sql/04_transit_markets.sql) | conditional aggregation, window totals |
| Who are the largest customers? | [05_top_customers.sql](sql/05_top_customers.sql) | `RANK`, running total |
| How concentrated is the business? | [06_customer_concentration.sql](sql/06_customer_concentration.sql) | running share to a threshold |
| What was lost and won between years? | [07_customer_retention.sql](sql/07_customer_retention.sql) | CTEs, `NOT EXISTS` |
| Which lines wait longest for a berth? | [08_vessel_turnaround.sql](sql/08_vessel_turnaround.sql) | date arithmetic, `CUME_DIST` |
| When was the port congested? | [09_congestion_months.sql](sql/09_congestion_months.sql) | trailing baseline window |
| Where does cargo sit longest? | [10_dwell_time.sql](sql/10_dwell_time.sql) | `CASE` rules, conditional percentages |
| Which lines are gaining share? | [11_line_market_share.sql](sql/11_line_market_share.sql) | `PARTITION BY`, `LAG` over quarters |

## What the queries show on this sample

- Of 32,964 raw rows, 32,378 are kept. The cleaning removes 391 duplicate copies and rows with blank, zero or negative weight, and standardises 1,980 country spellings.
- Throughput rose from 3.46 million tonnes in 2023 to 4.16 million in 2025.
- Uganda is 58.8% of 2025 transit tonnage and supplied 57.2% of transit growth since 2023.
- 218 of 570 active customers (38%) make up 80% of 2025 tonnage.
- June to September 2024 are flagged as congested: average waiting time was well above the previous twelve months.
- 57% of South Sudan transit consignments leave after the assumed 9-day free period, against 30% for Uganda.

```mermaid
xychart-beta
    title "Cargo handled per quarter, thousand tonnes (made-up data)"
    x-axis [23Q1, 23Q2, 23Q3, 23Q4, 24Q1, 24Q2, 24Q3, 24Q4, 25Q1, 25Q2, 25Q3, 25Q4]
    y-axis "Thousand tonnes" 0 --> 1400
    bar [764, 813, 903, 980, 921, 863, 940, 1057, 927, 971, 1035, 1224]
```

```mermaid
xychart-beta
    title "Average hours waiting for a berth, by shipping line (made-up data)"
    x-axis [Hotel, Golf, Echo, Charlie, Foxtrot, Bravo, Delta, Alpha]
    y-axis "Hours" 0 --> 60
    bar [51.0, 37.7, 32.2, 29.1, 25.0, 22.7, 19.8, 18.8]
```

```mermaid
xychart-beta
    title "Transit consignments held past 9 days, percent (made-up data)"
    x-axis ["South Sudan", "DR Congo", Burundi, Rwanda, Uganda, Tanzania]
    y-axis "Percent" 0 --> 70
    bar [57.3, 48.6, 40.0, 30.5, 30.5, 29.7]
```

## Run it

Python 3.10 or later, standard library only (SQLite is included with Python).

```
python generate_data.py  # writes the sample data to data/
python run_all.py        # builds cargo.db and writes one CSV per query to results/
```

The SQL is written for SQLite. Date functions (`julianday`, `strftime`) would need changing for SQL Server or MySQL.

## Author

Victor Orebo, data analyst, Nairobi. [Portfolio](https://sites.google.com/view/victororebo) | [LinkedIn](https://www.linkedin.com/in/victor-orebo)
