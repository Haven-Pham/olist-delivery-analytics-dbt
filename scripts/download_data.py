"""Downloads the Olist files into data/raw, from a fixed commit of Olist's public repository.

    python scripts/download_data.py
"""
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
COMMIT = "d9e49802f3e92d09ee94ab9ccc5e457f207a8959"
BASE = f"https://raw.githubusercontent.com/olist/work-at-olist-data/{COMMIT}/datasets/"
FILES = [f"olist_{name}_dataset.csv" for name in ("customers", "geolocation", "order_items", "order_payments", "order_reviews", "orders", "products", "sellers")]
FILES.append("product_category_name_translation.csv")

target = ROOT / "data" / "raw"
target.mkdir(parents=True, exist_ok=True)
for name in FILES:
    path = target / name
    if path.exists():
        continue
    request = urllib.request.Request(BASE + name, headers={"User-Agent": "olist-delivery-analytics-dbt"})
    with urllib.request.urlopen(request, timeout=300) as response:
        path.write_bytes(response.read())
    print(f"{name}: {path.stat().st_size / 1e6:.1f} MB")
print(f"Files ready in {target}")
