-- Dimenze zákazníků
-- Agregované metriky na úrovni zákazníka

{{ config(
    materialized='incremental',
    unique_key='customer_id',
    on_schema_change='merge_new_columns'
) }}

with orders as (
    select * from {{ ref('fct_orders') }}
),

customers as (
    select * from {{ ref('stg_customers') }}
),

customer_metrics as (
    select
        customer_id,
        count(distinct order_id) as total_orders,
        sum(order_amount) as lifetime_value,
        avg(order_amount) as avg_order_value,
        min(order_date) as first_order_date,
        max(order_date) as last_order_date,
        
        -- Favorite product category
        mode(category) as favorite_category,
        
        -- Recency metrics
        datediff('day', max(order_date), current_date) as days_since_last_order
        
    from orders
    group by customer_id
),

final as (
    select
        -- Customer info
        c.customer_id,
        c.customer_name,
        c.email,
        c.city,
        c.registration_date,
        
        -- Metrics
        coalesce(cm.total_orders, 0) as total_orders,
        coalesce(cm.lifetime_value, 0) as lifetime_value,
        coalesce(cm.avg_order_value, 0) as avg_order_value,
        cm.first_order_date,
        cm.last_order_date,
        cm.favorite_category,
        cm.days_since_last_order,
        
        -- Customer segments
        case 
            when cm.lifetime_value >= 3000 then 'VIP'
            when cm.lifetime_value >= 1500 then 'Premium'
            when cm.lifetime_value >= 500 then 'Standard'
            when cm.lifetime_value > 0 then 'Basic'
            else 'No Orders'
        end as customer_tier,
        
        case 
            when cm.days_since_last_order is null then 'Never Ordered'
            when cm.days_since_last_order <= 30 then 'Active'
            when cm.days_since_last_order <= 90 then 'At Risk'
            else 'Churned'
        end as customer_status,
        
        -- Metadata
        current_timestamp as refreshed_at
        
    from customers c
    left join customer_metrics cm on c.customer_id = cm.customer_id
)

select * from final
