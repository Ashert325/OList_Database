create schema if not exists marts;

create or replace view marts.dim_sellers as
    select
                seller_id,
                seller_zip_code_prefix as Zip_Code_Prefix,
                upper(seller_state) as State
            from raw.sellers;

create or replace view marts.dim_date as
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