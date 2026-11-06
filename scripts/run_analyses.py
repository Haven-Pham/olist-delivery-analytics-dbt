"""Runs the compiled SQL in analyses/ against the warehouse and saves each result to reports/tables.

    dbt build --profiles-dir .
    dbt compile --profiles-dir .
    python scripts/run_analyses.py
"""
from pathlib import Path

import duckdb

ROOT = Path(__file__).resolve().parent.parent
compiled = ROOT / "target" / "compiled" / "olist_delivery" / "analyses"
tables = ROOT / "reports" / "tables"
tables.mkdir(parents=True, exist_ok=True)

connection = duckdb.connect(str(ROOT / "data" / "warehouse.duckdb"), read_only=True)
for path in sorted(compiled.glob("*.sql")):
    frame = connection.execute(path.read_text(encoding="utf-8")).df()
    numeric = frame.select_dtypes("number").columns
    frame[numeric] = frame[numeric].round(3)
    frame.to_csv(tables / f"{path.stem}.csv", index=False)
    print(f"{path.stem}: {len(frame)} rows")
