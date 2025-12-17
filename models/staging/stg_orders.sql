-- Staging vrstva pro objednávky
-- Čistí a standardizuje raw data z seed tabulky

{{ config(
    materialized='view',
    tags=['staging', 'orders']
) }}

with source as (
    select * from {{ ref('raw_orders') }}
),

renamed as (
    select
        order_id,
        customer_id,
        product_id,
        order_date::date as order_date,
        quantity,
        unit_price,
        quantity * unit_price as order_amount,
        
        -- Metadata
        current_timestamp as loaded_at
        
    from source
)

select * from renamed
