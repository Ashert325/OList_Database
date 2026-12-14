create schema if not exists marts;

create or replace table marts.dim_sellers as
    select
        seller_id,
        Zip_Code_Prefix,
        State
    from staging.stg_sellers;

create or replace table marts.dim_date as
select
    cast(d as date) as date,
    year(d) as year,
    quarter(d) as quarter,
    month(d) as month_number,
    monthname(d) as month_name,
    Week(d) as week_of_year,
    isodow(d) as day_of_week,
    dayname(d) as day_name,
    isodow(d) in (6,7) as is_weekend
from generate_series(date '2016-09-01', date '2018-12-31', interval 1 day) as t(d);

create or replace table marts.dim_products as
    select
        p.product_id,
        coalesce(p.Category_Name, 'unknown') as category_name,
        coalesce(t.Category_Name_English, p.Category_Name, 'unknown') as category_name_english,
        p.Name_Length as product_name_length,
        p.Description_Length as product_description_length,
        p.Photos_Qty as product_photos_qty,
        p.Weight_g as product_weight_g,
        p.Length_cm as product_length_cm,
        p.Height_cm as product_height_cm,
        p.Width_cm as product_width_cm
    from staging.stg_products p
    left join staging.stg_category_translation t
    on p.Category_Name = t.Category_Name;

create or replace table marts.fct_order_items as
    select
        o.order_id,
        i.order_item_id,
        i.product_id,
        i.seller_id,
        c.customer_unique_id,
        cast(o.Purchase_At as date) as purchase_date,
        i.freight_value as item_freight_value,
        i.price as item_price
    from staging.stg_order_items i
    join staging.stg_orders o on o.order_id = i.order_id
    join staging.stg_customers c on o.customer_id = c.customer_id;

create or replace table marts.fct_order_delivery as
    select
        o.order_id,
        c.customer_unique_id,
        cast(o.Purchase_At as date) as purchase_date,
        date_diff('day', o.Purchase_At, o.Delivered_To_Customer_At) as days_to_deliver,
        cast(o.Delivered_To_Customer_At as date) - o.Estimated_Delivery_At as days_late,
        case
            when days_late > 0 then 1
            when days_late <= 0 then 0
            else null
        end as is_late
    from staging.stg_orders o
    left join staging.stg_customers c
        on o.customer_id = c.customer_id;

create or replace table marts.dim_customers as
select
    c.customer_unique_id,
    c.Zip_Code_Prefix,
    c.State
from staging.stg_customers c
join staging.stg_orders o
    on c.customer_id = o.customer_id
qualify row_number() over (partition by c.customer_unique_id order by o.Purchase_At desc) = 1;