"""Make the sample data used by this project.

Every name and figure is invented. A fixed random seed means the same files
are produced each time. Standard library only.
"""
import csv
import math
import random
from datetime import date, datetime, timedelta
from pathlib import Path

OUT = Path(__file__).parent / "data"
rng = random.Random(2026)

MONTHS = [(y, m) for y in (2023, 2024, 2025) for m in range(1, 13)]
CARGO = [(1, "Containerised"), (2, "Dry bulk"), (3, "Liquid bulk"), (4, "Break bulk"), (5, "Motor vehicles")]
CARGO_WEIGHT = [62, 12, 8, 8, 10]
LINES = ["Line Alpha", "Line Bravo", "Line Charlie", "Line Delta", "Line Echo", "Line Foxtrot", "Line Golf", "Line Hotel"]
LINE_WEIGHT = [24, 19, 15, 13, 11, 8, 6, 4]
LINE_WAIT = [14, 17, 21, 16, 24, 19, 28, 36]          # typical hours at anchor
TRANSIT_MARKETS = ["Uganda", "South Sudan", "DR Congo", "Rwanda", "Burundi", "Tanzania"]
ALIASES = {
    "Kenya": ["Kenya", "KENYA", "kenya ", "KE"],
    "Uganda": ["Uganda", "UGANDA", " Uganda", "UG"],
    "South Sudan": ["South Sudan", "S. Sudan", "SOUTH SUDAN", "SS"],
    "DR Congo": ["DR Congo", "DRC", "D.R. Congo", "Congo DR"],
    "Rwanda": ["Rwanda", "RWANDA", "rwanda", "RW"],
    "Burundi": ["Burundi", "BURUNDI", "BI"],
    "Tanzania": ["Tanzania", "TANZANIA", "TZ"],
}


def write(name, header, rows):
    with open(OUT / name, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(header)
        w.writerows(rows)
    print(f"{name}: {len(rows):,} rows")


def transit_weights(year_index):
    # Uganda takes a slightly larger part of transit cargo each year.
    return [58 + 4 * year_index, 13, 12 - year_index, 10, 4, 3]


def main():
    OUT.mkdir(exist_ok=True)
    write("dim_cargo_type.csv", ["cargo_type_id", "cargo_type"], CARGO)
    write("dim_shipping_line.csv", ["line_id", "line_name"], list(enumerate(LINES, 1)))
    write("ref_country_alias.csv", ["alias", "country"],
          sorted({(a.strip().lower(), c) for c, al in ALIASES.items() for a in al}))

    customers = []
    for cid in range(1, 651):
        kind = rng.choices(["Importer", "Exporter", "Clearing agent"], [55, 15, 30])[0]
        first, last = 0, 35
        roll = rng.random()
        if cid > 15 and roll < 0.10:            # stops trading during the period
            last = rng.randint(10, 24)
        elif cid > 15 and roll < 0.24:          # starts trading during the period
            first = rng.randint(8, 30)
        customers.append((cid, f"CUST-{cid:04d}", kind, first, last))
    write("dim_customer.csv", ["customer_id", "customer_code", "customer_type"], [c[:3] for c in customers])
    cust_weight = [1 / (c[0] + 4) ** 0.85 for c in customers]

    calls, manifest = [], []
    call_id = bill = 0
    for i, (y, m) in enumerate(MONTHS):
        active = [k for k, c in enumerate(customers) if c[3] <= i <= c[4]]
        weights = [cust_weight[k] for k in active]
        season = 1 + 0.08 * math.sin((m - 7) / 12 * 2 * math.pi)
        level = (1.007 ** i) * season * rng.uniform(0.95, 1.05)
        n_calls = round(40 * level)
        congestion = 2.3 if (y == 2024 and 6 <= m <= 9) else 1.0
        month_calls = []
        for _ in range(n_calls):
            call_id += 1
            line = rng.choices(range(8), LINE_WEIGHT)[0]
            arrived = datetime(y, m, rng.randint(1, 26), rng.randint(0, 23), rng.choice([0, 15, 30, 45]))
            wait = rng.lognormvariate(math.log(LINE_WAIT[line] * congestion), 0.55)
            berthed = arrived + timedelta(minutes=round(wait * 60))
            stay = rng.lognormvariate(math.log(48), 0.3)
            departed = berthed + timedelta(minutes=round(stay * 60))
            calls.append((call_id, line + 1, f"MV Sample {call_id:04d}",
                          arrived.isoformat(sep=" "), berthed.isoformat(sep=" "), departed.isoformat(sep=" ")))
            month_calls.append((call_id, berthed.date()))

        for _ in range(round(800 * level)):
            bill += 1
            cid_call, berth_day = rng.choice(month_calls)
            handled = min(berth_day + timedelta(days=rng.randint(0, 1)), date(2025, 12, 31))
            cust = customers[rng.choices(active, weights)[0]]
            cargo = rng.choices([1, 2, 3, 4, 5], CARGO_WEIGHT)[0]
            transit_share = 0.31 + 0.002 * i
            r = rng.random()
            direction = "Transit" if r < transit_share else ("Export" if r < transit_share + 0.13 else "Import")
            country = "Kenya"
            if direction == "Transit":
                country = rng.choices(TRANSIT_MARKETS, transit_weights(y - 2023))[0]
            teu = ""
            if cargo == 1:
                teu = max(1, min(80, round(rng.lognormvariate(math.log(6), 0.9))))
                tonnes = teu * rng.uniform(9, 15)
            else:
                tonnes = rng.lognormvariate(math.log({2: 900, 3: 1100, 4: 250, 5: 45}[cargo]), 0.7)
            release = ""
            if direction != "Export":
                base = 3.2 if direction == "Import" else 7.0
                base *= {"South Sudan": 1.45, "DR Congo": 1.3, "Burundi": 1.15}.get(country, 1.0)
                days = max(1, round(rng.lognormvariate(math.log(base * (1.3 if congestion > 1 else 1)), 0.5)))
                release = (handled + timedelta(days=days)).isoformat()
            manifest.append([f"BL{bill:07d}", cid_call, cust[1], cargo, direction,
                             ALIASES[country][0], f"{tonnes:.1f}", teu, handled.isoformat(), release])

    # Deliberate mess, so the cleaning step has something to do.
    n = len(manifest)
    for row in rng.sample(manifest, round(n * 0.06)):
        country = next(c for c, al in ALIASES.items() if al[0] == row[5])
        row[5] = rng.choice(ALIASES[country][1:])
    for row in rng.sample(manifest, round(n * 0.03)):
        row[2] = rng.choice([row[2].lower(), f" {row[2]}", f"{row[2]} "])
    for row in rng.sample(manifest, round(n * 0.004)):
        row[6] = ""
    for row in rng.sample(manifest, round(n * 0.002)):
        row[6] = rng.choice(["0", "-1.0"])
    for row in rng.sample([r for r in manifest if r[9]], round(n * 0.003)):
        row[9] = (date.fromisoformat(row[8]) - timedelta(days=rng.randint(1, 5))).isoformat()
    duplicates = [list(r) for r in rng.sample(manifest, round(n * 0.012))]
    manifest += duplicates
    manifest.sort(key=lambda r: (r[8], r[0]))

    write("vessel_call.csv", ["call_id", "line_id", "vessel_name", "arrived_at", "berthed_at", "departed_at"], calls)
    write("stg_manifest.csv", ["bill_no", "call_id", "customer_code", "cargo_type_id", "direction",
                               "country_raw", "tonnes", "teu", "handled_date", "release_date"], manifest)


if __name__ == "__main__":
    main()
