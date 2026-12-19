----------------------------------------------------------------
-- Check to see if any of the key columns are duplicated in the dimension and fact tables
select customer_unique_id, count(*) as row_count
from marts.dim_customers
group by customer_unique_id
having count(*) > 1;

select seller_id, count(*) as row_count
from marts.dim_sellers
group by seller_id
having count(*) > 1;


select product_id, count(*) as row_count
from marts.dim_products
group by product_id
having count(*) > 1;


select date, count(*) as row_count
from marts.dim_date
group by date
having count(*) > 1;


select order_id, count(*) as row_count
from marts.fct_order_delivery
group by order_id
having count(*) > 1;


select order_id, order_item_id, count(*) as row_count
from marts.fct_order_items
group by order_id, order_item_id
having count(*) > 1;


---------------------------------------------------------------
-- Check to see if any of the key columns are null in the dimension and fact tables

select * from marts.dim_customers where customer_unique_id is null;


select * from marts.dim_sellers where seller_id is null;


select * from marts.dim_products where product_id is null;


select * from marts.dim_date where date is null;


select * from marts.fct_order_delivery where order_id is null;


select * from marts.fct_order_items where order_id is null or order_item_id is null;


-----------------------------------------------------------------
-- Check to see if any of the foreign key columns in the fact tables do not match the


select f.order_id, f.order_item_id, f.product_id
from marts.fct_order_items f
left join marts.dim_products d on f.product_id = d.product_id
where d.product_id is null;


select f.order_id, f.order_item_id, f.seller_id
from marts.fct_order_items f
left join marts.dim_sellers d on f.seller_id = d.seller_id
where d.seller_id is null;


select f.order_id, f.order_item_id, f.customer_unique_id
from marts.fct_order_items f
left join marts.dim_customers d on f.customer_unique_id = d.customer_unique_id
where d.customer_unique_id is null;


select f.order_id, f.order_item_id, f.purchase_date
from marts.fct_order_items f
left join marts.dim_date d on f.purchase_date = d.date
where d.date is null;


select f.order_id, f.customer_unique_id
from marts.fct_order_delivery f
left join marts.dim_customers d on f.customer_unique_id = d.customer_unique_id
where d.customer_unique_id is null;


select f.order_id, f.purchase_date
from marts.fct_order_delivery f
left join marts.dim_date d on f.purchase_date = d.date
where d.date is null;


----------------------------------------------------------------
-- Check to see if the fact tables have the same number of rows as the staging tables


select f.total as fact_rows, s.total as staging_rows
from (select count(*) as total from marts.fct_order_items) f,
     (select count(*) as total from staging.stg_order_items) s
where f.total <> s.total;


select f.total as fact_price, s.total as staging_price
from (select sum(item_price) as total from marts.fct_order_items) f,
     (select sum(Price) as total from staging.stg_order_items) s
where f.total <> s.total;