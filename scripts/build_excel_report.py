"""Builds the Excel results workbook from the CSV tables in reports/tables.

    python scripts/build_excel_report.py
"""
from pathlib import Path

import pandas as pd
from openpyxl import Workbook
from openpyxl.drawing.image import Image
from openpyxl.styles import Alignment, Font, PatternFill
from openpyxl.utils import get_column_letter

ROOT = Path(__file__).resolve().parent.parent
TABLES = ROOT / "reports" / "tables"
FIGURES = ROOT / "reports" / "figures"

CONFIG = {
    "file": "Olist_Delivery_Results.xlsx",
    "title": "When Does a Late Delivery Hurt? Olist Orders, January 2017 to August 2018",
    "subtitle": "Results from a tested dbt and DuckDB warehouse built on Olist's public order data.",
    "findings": [
        "6.8% of 96,203 delivered orders arrived after the promised date, while the average order arrived about 11 days early.",
        "Beating the promise earns little: 14+ days early scores 4.33 and 0-6 days early scores 4.17. Missing it costs a lot: 3.29 at 1-3 days late and 1.70 at 8+ days late.",
        "Late orders are 7% of reviewed orders and 33% of low reviews.",
        "Lateness comes in shocks: November 2017, February 2018 and March 2018 hold 22% of orders and 48% of late orders.",
        "Sao Paulo to Rio de Janeiro has about 600 more late orders than an average lane of its size, over four times the next lane.",
        "72% of late orders had a seller who handed over on time. Seller delay alone explains 12%, and 3.4% of sellers hold 63% of that.",
        "Promises are not easily shortened: a rule at about the same length is late 9.2% of the time against 7.7% today, and a rule five days shorter is late 16.2%.",
    ],
    "sheets": {
        "Headline": ("headline.csv", "delivered orders, lateness and timing in the analysis window"),
        "Service by month": ("01_service_by_month.csv", "late rate, promised and actual days, and reviews"),
        "Review by arrival": ("02_review_by_lateness.csv", "reviews by arrival against the promised date"),
        "Late causes": ("03_late_causes.csv", "seller, carrier or promise, by counterfactual"),
        "Seller handoff": ("04_seller_handoff_effect.csv", "late rate when sellers meet or miss the shipping limit"),
        "Destinations": ("05_late_by_destination.csv", "lateness by customer state"),
        "Worst lanes": ("06_worst_lanes.csv", "lanes with the most late orders above the average rate"),
        "Seller concentration": ("seller_concentration_points.csv", "how concentrated seller-only lateness is"),
        "Promise backtest": ("08_promise_backtest.csv", "promise rules built from earlier months against today's promise"),
        "Backtest by month": ("09_promise_backtest_by_month.csv", "the 90th-percentile rule against today's promise, by month"),
        "Repeat purchase": ("10_repeat_purchase.csv", "return within 180 days, by first-order lateness"),
        "Data quality": ("11_data_quality.csv", "known issues in the source data"),
        "Project size": ("project_size.csv", "models and tests in the dbt project"),
    },
    "figure": "01_review_by_arrival.png",
    "source": "Olist public data (github.com/olist/work-at-olist-data). Orders are real and anonymised, and end in 2018.",
}

HEADER_FILL = PatternFill("solid", fgColor="1F4E79")
HEADER_FONT = Font(bold=True, color="FFFFFF")
TITLE_FONT = Font(bold=True, size=16, color="1F4E79")


def number_format(column, series):
    name = column.lower()
    if not pd.api.types.is_numeric_dtype(series) or pd.api.types.is_bool_dtype(series):
        return None
    if "pct" in name:
        return '0.0"%"'
    if "value" in name:
        return '"R$"#,##0'
    if "orders" in name or name in ("people", "came_back_within_180_days", "count", "seller_rank"):
        return "#,##0"
    if series.abs().max() >= 1000:
        return "#,##0"
    return "0.00"


def add_table_sheet(wb, title, frame):
    ws = wb.create_sheet(title[:31])
    ws.append(list(frame.columns))
    for row in frame.itertuples(index=False):
        ws.append([None if pd.isna(v) else (v.item() if hasattr(v, "item") else v) for v in row])
    for cell in ws[1]:
        cell.fill, cell.font = HEADER_FILL, HEADER_FONT
        cell.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
    ws.row_dimensions[1].height = 48
    for idx, column in enumerate(frame.columns, start=1):
        fmt = number_format(column, frame[column])
        letter = get_column_letter(idx)
        if fmt:
            for cell in ws[letter][1:]:
                cell.number_format = fmt
        longest = max((len(str(v)) for v in frame[column].head(200)), default=8)
        ws.column_dimensions[letter].width = min(max(longest + 2, 14), 48)
    ws.freeze_panes = "B2"
    ws.auto_filter.ref = ws.dimensions


def main():
    wb = Workbook()
    ws = wb.active
    ws.title = "Summary"
    ws["A1"] = CONFIG["title"]
    ws["A1"].font = TITLE_FONT
    ws["A2"] = CONFIG["subtitle"]
    ws["A2"].font = Font(italic=True, color="555555")
    row = 4
    ws.cell(row, 1, "Key findings").font = Font(bold=True, size=12)
    for finding in CONFIG["findings"]:
        row += 1
        ws.cell(row, 1, f"• {finding}").alignment = Alignment(wrap_text=True, vertical="top")
        ws.row_dimensions[row].height = 32
    row += 2
    ws.cell(row, 1, "Sheets in this workbook").font = Font(bold=True, size=12)
    for sheet, (_, description) in CONFIG["sheets"].items():
        row += 1
        ws.cell(row, 1, f"{sheet}: {description}")
    row += 2
    ws.cell(row, 1, "Source: " + CONFIG["source"]).font = Font(color="555555")
    ws.column_dimensions["A"].width = 120
    if (FIGURES / CONFIG["figure"]).exists():
        image = Image(str(FIGURES / CONFIG["figure"]))
        scale = 620 / image.width
        image.width, image.height = image.width * scale, image.height * scale
        ws.add_image(image, f"A{row + 2}")

    for sheet, (csv_name, _) in CONFIG["sheets"].items():
        add_table_sheet(wb, sheet, pd.read_csv(TABLES / csv_name))

    out = ROOT / "reports" / CONFIG["file"]
    wb.save(out)
    print(f"Wrote {out.relative_to(ROOT)} with {len(wb.sheetnames)} sheets")


if __name__ == "__main__":
    main()
