# Olist Dimensional Model

This is a dataset of E-commerce data in Brazil from 2016 to 2018, using this data I built a star schema using DuckDB and SQL through VS Code.

# Model

```mermaid
erDiagram
    dim_customers ||--o{ fct_order_items : "customer_unique_id"
    dim_products  ||--o{ fct_order_items : "product_id"
    dim_sellers   ||--o{ fct_order_items : "seller_id"
    dim_date      ||--o{ fct_order_items : "purchase_date"
    dim_customers ||--o{ fct_order_delivery : "customer_unique_id"
    dim_date      ||--o{ fct_order_delivery : "purchase_date"
```

# How it was built

## Raw Layer
File Name: 00_load_raw.sql
Description: Here is where the raw data is loaded, essentially where the nine CSVs are called. Also as an additional note most data/columns when called first is set as text by myself, I gave this reason in the decision file. In the next layer is where we spend some time reviewing and making changes to that.

## Staging Layer
File Name: 01_staging.sql
Description: Here lies a cleaned up view of all the tables, casting the correct data type and more accurate column names.

## Marts Layer
File Name: 02_marts.sql
Description: Now from the staging layer, we join the tables together and build the model like a star schema with fact and dimension tables.

## Test Layer
File Name: 03_tests.sql
Description: The goal here is to test our tables for any empty keys, make sure that some of them truly are unique and that every fact table/row is joined to its corresponding dimension


# What was found:

1) Joining payments table to order items increases total: This is because each payment row from the payment table is repeated once per item therefore the fact table was designed so this doesn't happen. The payment total which should be 16 million gave an inflated value of 20.3 million due to the join.

2) 610 products were not assigned a category in dim_products and 13 products were in non-English categories. Therefore the blanks were labelled as 'unknown' and the non-English categories were labelled as their Portuguese name in the marts layer, more information about why this was done is again mentioned in docs/decisions.md.

3) Around 6,500 of the 96,000 orders arrived late or 6.8% of the delivered orders arrived after the assumed delivery date.

4) Just under 3000 customers ordered more than once which can be told through the joining of the customer and order table, I found that around 250 of these customers had changed addresses therefore the decision I made was to only keep in mind the most recent address in dim_customers.
  
# Design Decisions
If you would also like to see any of the decisions I made when making a choice on what to change about the data set, these will be included within docs/decisions.md. Grain statements(which are more so for my sake to understand the grain of each table)are in docs/grain.md and the model design(which is just the blueprint for the star schema I built in the marts file) in docs/model.md.

# How to run it

1. Install DuckDB.

2. Download the Olist dataset from Kaggle and unzip the CSVs into data/raw/.

3. From the project folder, run:

```
duckdb -f sql/00_load_raw.sql data/olist.duckdb
duckdb -f sql/01_staging.sql data/olist.duckdb
duckdb -f sql/02_marts.sql data/olist.duckdb
duckdb -f sql/03_tests.sql data/olist.duckdb
```

# Data Licence
[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), CC BY-NC-SA 4.0. Raw data is not committed to this repository.
