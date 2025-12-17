-- Inkrementální model objednávek
-- Demonstruje jak dbt dokáže zpracovávat pouze nová/změněná data

{{ config(
    materialized='incremental',
    unique_key='order_id',
    on_schema_change='fail',
    tags=['marts', 'incremental']
) }}

with order_items as (
    select * from {{ ref('int_order_items_joined') }}
    
    {% if is_incremental() %}
    -- Při inkrementálním běhu zpracuj jen nové objednávky
    where order_date > (select max(order_date) from {{ this }})
    {% endif %}
),

final as (
    select
        order_id,
        customer_id,
        product_id,
        customer_name,
        city,
        product_name,
        category,
        order_date,
        quantity,
        unit_price,
        {{format_currency('unit_price')}} as unit_price_formatted, 
        order_amount,
        
        -- Metadata pro tracking
        current_timestamp as processed_at
        
    from order_items
)

select * from final
