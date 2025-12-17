select
    customer_id,
    current_tier,
    lag(current_tier) over (
        partition by customer_id 
        order by updated_at
    ) as previous_tier,
    current_city,
    lag(current_city) over (
        partition by customer_id 
        order by updated_at
    ) as previous_city
from {{ ref('stg_customers') }}