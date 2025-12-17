-- Faktová tabulka objednávek
-- Finální analytická vrstva pro reporting

{{ config(
    materialized='table',
    tags=['marts', 'facts']
) }}

with order_items as (
    select * from {{ ref('int_order_items_joined') }}
),

final as (
    select
        -- Primary key
        order_id,
        
        -- Foreign keys
        customer_id,
        product_id,
        
        -- Dimensions
        customer_name,
        city,
        product_name,
        category,
        supplier,
        
        -- Dates
        order_date,
        registration_date, 
        
        -- Measures
        quantity,
        unit_price,
        order_amount,
        days_since_registration,
        
        -- Derived metrics
        case 
            when order_amount >= 1000 then 'High Value'
            when order_amount >= 500 then 'Medium Value'
            else 'Low Value'
        end as order_value_segment,
        
        case 
            when days_since_registration <= 30 then 'New Customer'
            when days_since_registration <= 90 then 'Regular Customer'
            else 'Loyal Customer'
        end as customer_segment,
        
        -- Time dimensions
        extract(year from order_date) as order_year,
        extract(month from order_date) as order_month,
        extract(quarter from order_date) as order_quarter,
        dayname(order_date) as order_day_name
        
    from order_items
)

select * from final
