## Fact Table
fct_order_items:
Grain: one row per item on an order
Key: order_id + order_item_id
Measures: price, freight_value
Dimension keys: product_id, seller_id, customer_unique_id, purchase_date
Source: stg_order_items plus customer_unique_id from stg_customers(via customer_id) and purchase date from stg_orders

fct_order_delivery: 
Grain: one row per order
Key: order_id 
Measures: Days_to_Deliver, Days_late, is_late
Dimension keys: customer_unique_id, purchase_date
Source: purchase_date, Days_to_Deliver = Delivered_To_Customer_At - Purchased_At, 
Days_Late = cast(delivered_to_customer_at as date) - Estimated_Delivery_At, 
is_late = 1 if days_late > 0, 0 if days_late <= 0, blank if not delivered
from stg_orders

## Dimension Tables
dim_customers:
Grain: one row per customer
Key: customer_unique_id
Attributes: Zip_Code_Prefix, State
Source: stg_customers

dim_sellers:
Grain: one row per seller
Key: seller_id
Attributes: Zip_Code_Prefix, State
Source: stg_sellers

dim_products:
Grain: one row per product
Key: product_id
Attributes: Category_Name_Portuguese, category_name_english, name_length, description_length, photos_qty, weight_g, length_cm, height_cm, width_cm
Source: stg_products, with English category names comming from stg_category_translation


dim_date: 
Grain: one row per date
Key: date
Attribute: year, quarter, month_number, month_name, week_of_year, day_of_week, day_name, is_weekend
Range: 2016-09-01 to 2018-12-31
Source: generated data


## Which fact uses which dimension
1: dim_customers
2: dim_products
3: dim_sellers
4: dim_date

fct_order_items: 1, 2, 3, 4
fct_order_delivery: 1, 4

Seller not included as order can have multiple sellers