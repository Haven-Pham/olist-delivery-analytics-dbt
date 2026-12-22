# When Does a Late Delivery Hurt? A dbt Warehouse for Olist Orders

![Animated illustration: dbt warehouse, late deliveries, customer reviews](https://raw.githubusercontent.com/Haven-Pham/Haven-Pham/main/assets/scenes/olist-delivery-analytics-dbt.svg)

[![dbt build and analysis](https://github.com/Haven-Pham/olist-delivery-analytics-dbt/actions/workflows/ci.yml/badge.svg)](https://github.com/Haven-Pham/olist-delivery-analytics-dbt/actions/workflows/ci.yml)
![dbt](https://img.shields.io/badge/dbt-1.12-FF694B)
![DuckDB](https://img.shields.io/badge/DuckDB-2.0-FFC107)
![License: MIT](https://img.shields.io/badge/license-MIT-lightgrey)

**[Browse the models and lineage graph](https://haven-pham.github.io/olist-delivery-analytics-dbt/)** (dbt docs)

## Overview

A marketplace wants fewer bad reviews, and delivery is the usual suspect. This project builds a tested warehouse from Olist's raw tables with dbt and DuckDB, covering about 100,000 real, anonymised Brazilian orders, then uses SQL to ask where delivery goes wrong and what would help.

**Summary of results.** 6.8% of delivered orders arrived after the promised date, yet the average order arrived 11 days early. Customers reward keeping a promise far more than beating it: arriving two weeks early scores little higher than arriving just in time, while eight days late scores 1.70 out of 5. Late orders are 7% of reviewed orders and 33% of low reviews. Lateness comes in shocks and is concentrated on one lane, and sellers are not its main cause. My hypothesis that promises could simply be shortened failed its backtest.

![Average review by arrival against the promised date](reports/figures/01_review_by_arrival.png)

## Business Questions

1. How does the timing of a delivery relate to the customer's review?
2. When and where does lateness happen?
3. Who causes it, the seller or the stage after handoff?
4. Could promised dates be shorter, given that orders usually arrive early?

## The Warehouse

```mermaid
flowchart LR
    raw[(9 raw CSV files)] --> stg[Staging<br/>9 typed, clean views]
    seed[(State regions seed)] --> marts
    stg --> int[Intermediate<br/>order value, timing and cause]
    stg --> marts
    int --> marts[Marts<br/>4 dimensions, 2 facts]
    marts --> rules[Promise rules<br/>from earlier months only]
    rules --> analysis[3 analysis marts]
    marts --> analysis
    analysis --> out[11 SQL analyses<br/>notebook, workbook]
```

- **21 models** in three layers: a star schema with `fct_orders` and `fct_order_items`, four dimensions, and marts for lanes, sellers and the promise backtest.
- **65 data tests and 2 unit tests** cover keys, relationships, accepted values and business rules. Custom tests check that facts keep every order and all the money, and that promise rules use only the past.
- **11 SQL analyses** in [analyses/](analyses), with CTEs, window functions and percentile logic, compile through dbt and produce every result here.

### What the raw data would get wrong

| Trap | What would go wrong | Handling |
|---|---|---|
| `review_id` repeats, and some orders have several reviews | Joining reviews duplicates orders and inflates revenue | One row per order, keeping the latest answer, with a unit test |
| `customer_id` is created per order | Every customer looks like a first-time buyer | `person_id` used for repeat purchases |
| Timestamps out of order on 1.4% of delivered orders | Negative stage durations | Flagged, excluded from stage medians, and watched by a test |
| Many location rows per zip prefix, some outside Brazil | Joins explode, and distances are wrong | One median point per prefix, inside Brazil |
| Thin and cut-off months at both ends | Trends mislead | Analysis window of January 2017 to August 2018 |
| The promise has a date and no time | Comparing with timestamps overstates lateness: about 8.1% against 6.8% | Lateness compared by calendar date |

## Key Findings

**Keeping the promise matters far more than beating it.**

| Arrival against the promise | Reviewed orders | Average review | One or two stars |
|---|---:|---:|---:|
| 14+ days early | 41,614 | 4.33 | 9.0% |
| 7–13 days early | 33,873 | 4.30 | 8.9% |
| 0–6 days early | 13,695 | 4.17 | 10.7% |
| 1–3 days late | 1,851 | 3.29 | 32.1% |
| 4–7 days late | 1,748 | 2.10 | 67.7% |
| 8+ days late | 2,779 | 1.70 | 79.3% |

Lateness is not the whole story, though: two-thirds of low reviews follow orders that arrived on time.

**Lateness comes in shocks.** November 2017, February 2018 and March 2018 hold 22% of orders and 48% of late orders. Delivery slowed in those months while promises did not lengthen to match. The data do not say why.

![Late deliveries and promised days by month](reports/figures/02_late_and_promise_by_month.png)

**One lane stands out.** Sao Paulo to Rio de Janeiro has 8,138 orders at a 14.2% late rate, about 600 more late orders than an average lane of that size, and over four times the next lane. Rio de Janeiro takes 13% of orders and 23% of late orders.

**Sellers are a risk factor, not the main cause.** Missing the shipping limit raises the late rate from 5.4% to 21.1%. But 72% of late orders had a seller who handed over on time, and only 12% would have been on time without the seller's delay. A programme can be well targeted, since 3.4% of sellers hold 63% of that 12%, but its reach has a ceiling.

![What lies behind late orders](reports/figures/04_late_causes.png)

**Promises cannot simply be shortened.** I expected the 11-day average early arrival to mean easy savings. So I built promise rules for each lane from earlier months only, and tested them on January to August 2018.

| Promise | Average days promised | Late rate |
|---|---:|---:|
| 95th percentile of the lane | 27.4 | 5.2% |
| **Current promise** | **23.4** | **7.7%** |
| 90th percentile of the lane | 22.5 | 9.2% |
| 80th percentile of the lane | 17.8 | 16.2% |

The average hides a wide spread, and rules built on history lag behind shocks. A better promise would need to see a shock coming, which this project does not test.

![Promise rules against the current promise](reports/figures/05_promise_backtest.png)

**Whether late orders lose customers cannot be shown here.** People returned within 180 days at 3.15% after an on-time first order and 2.71% after a late one, and the 95% interval on the difference includes zero.

## Recommendations

| Finding | Decision it informs |
|---|---|
| Beating the promise earns little, while missing it costs a lot | Measure and manage on-time delivery against the promise, not average speed |
| 22% of orders in three months hold 48% of late orders | Prepare for peaks and shocks, and test a promise that reacts to current conditions |
| Sao Paulo to Rio de Janeiro has about 600 excess late orders | Review this lane's carrier and routing first |
| 3.4% of sellers hold 63% of seller-only lateness | Run a targeted seller programme, and expect at most about 12% of late orders from it |
| Simple percentile rules do not beat the current promise | Do not shorten promises across the board based on the average early arrival |
| Two-thirds of low reviews follow on-time orders | Delivery alone will not fix reviews, so look at product and seller quality too |

## Deliverables

- [dbt docs](https://haven-pham.github.io/olist-delivery-analytics-dbt/): models, columns, tests and the lineage graph.
- [dbt models](models), [SQL analyses](analyses) and [tests](tests).
- [Analysis notebook](notebooks/olist_delivery_analysis.ipynb): the findings with their reasoning and limits.
- [Excel workbook](reports/Olist_Delivery_Results.xlsx): a summary sheet and 13 result tables.
- [Figures](reports/figures) and [CSV tables](reports/tables).

## Repository Structure

```
├── models/
│   ├── staging/        One clean, typed view per source table
│   ├── intermediate/   Order value, delivery timing and cause, promise rules, unit tests
│   └── marts/          Star schema and analysis marts
├── analyses/           11 SQL analyses behind every result
├── tests/              Custom data tests and generic tests
├── macros/, seeds/     Distance and duration macros, state regions
├── scripts/            Download, run analyses, run notebook, build workbook
├── notebooks/          Analysis notebook, with outputs
└── reports/            Excel workbook, figures and tables
```

## Reproducing

```bash
pip install -r requirements.txt
python scripts/download_data.py
dbt build --profiles-dir .                            # about 30 seconds
dbt compile --profiles-dir . --select "path:analyses"
python scripts/run_analyses.py
python scripts/run_notebook.py
python scripts/build_excel_report.py
dbt docs generate --profiles-dir . && dbt docs serve --profiles-dir .
```

## Data

Olist's public [order data](https://github.com/olist/work-at-olist-data). The raw rows are not committed, and published tables contain no customer, seller or order identifiers. See [data/README.md](data/README.md).

## Limitations

- **Association, not cause.** Late orders may differ from on-time orders in ways that also affect reviews.
- **Carrier and promise cannot be separated.** There are no carrier names or scan events, so a slow carrier and a tight promise look alike.
- **Source timestamps.** 1.4% of delivered orders have timestamps out of order. These are flagged, and could affect cause labels.
- **One seller per order.** Under 2% of orders have several sellers, and the most valuable item's seller stands for the order in lanes and scorecards.
- **The backtest holds delivery fixed.** It cannot show whether a shorter promise would win more sales.
- **Old data.** The orders end in 2018, so the findings describe this method and that period, not Olist today.

## Author

Pham Hong Hieu (Haven) · [Portfolio](https://haven-portfolio02.vercel.app) · [LinkedIn](https://www.linkedin.com/in/havenpham) · [GitHub](https://github.com/Haven-Pham)
