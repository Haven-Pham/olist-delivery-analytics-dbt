# Data

`python scripts/download_data.py` downloads nine CSV files into `data/raw/` from a fixed commit of [Olist's public repository](https://github.com/olist/work-at-olist-data). `dbt build` then creates `data/warehouse.duckdb`. Neither is committed.

| File | Rows | Grain |
|---|---:|---|
| `olist_orders_dataset.csv` | 99,441 | Order |
| `olist_order_items_dataset.csv` | 112,650 | Item in an order |
| `olist_order_payments_dataset.csv` | 103,886 | Payment on an order |
| `olist_order_reviews_dataset.csv` | 99,224 | Review answer, and `review_id` is not unique |
| `olist_customers_dataset.csv` | 99,441 | `customer_id`, created per order |
| `olist_products_dataset.csv` | 32,951 | Product |
| `olist_sellers_dataset.csv` | 3,095 | Seller |
| `olist_geolocation_dataset.csv` | 1,000,163 | Many rows per zip prefix |
| `product_category_name_translation.csv` | 71 | Portuguese to English category names |

## Why the data are not in this repository

Olist's repository carries an MIT license. A copy of the same data on Kaggle may have separate terms, which I could not confirm, so this repository holds code and aggregated results, and downloads the rows when needed. The published tables contain no customer, seller or order identifiers, and the review comment text is not modelled.

## Reference

Olist. *Brazilian E-Commerce Public Dataset*. Orders are real and anonymised, from September 2016 to October 2018.
