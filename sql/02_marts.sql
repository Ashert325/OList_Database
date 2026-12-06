create schema if not exists marts;

create or replace view marts.dim_sellers as
    select
                seller_id,
                seller_zip_code_prefix as Zip_Code_Prefix,
                upper(seller_state) as State
            from raw.sellers;
