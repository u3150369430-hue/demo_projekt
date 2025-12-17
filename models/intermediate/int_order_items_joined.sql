-- Intermediate vrstva - spojení objednávek s produkty a zákazníky
-- Business logika pro obohacení dat

{{ config(
    materialized='view',
    tags=['intermediate', 'orders']
) }}

with orders as (
    select * from {{ ref('stg_orders') }}
),

customers as (
    select * from {{ ref('stg_customers') }}
),

products as (
    select * from {{ ref('stg_products') }}
),

joined as (
    select
        -- Order identifikátory
        o.order_id,
        o.order_date,
        
        -- Customer info
        c.customer_id,
        c.customer_name,
        c.email,
        c.city,
        c.registration_date,
        
        -- Product info
        p.product_id,
        p.product_name,
        p.category,
        p.supplier,
        
        -- Order metrics
        o.quantity,
        o.unit_price,
        o.order_amount,
        
        -- Calculated fields
        datediff('day', c.registration_date, o.order_date) as days_since_registration
        
    from orders o
    left join customers c on o.customer_id = c.customer_id
    left join products p on o.product_id = p.product_id
)

select * from joined
