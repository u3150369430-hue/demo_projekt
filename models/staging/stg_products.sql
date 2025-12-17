-- Staging vrstva pro produkty
-- Čistí a standardizuje raw data

{{ config(
    materialized='view',
    tags=['staging', 'products']
) }}

with source as (
    select * from {{ ref('raw_products') }}
),

renamed as (
    select
        product_id,
        product_name,
        category,
        supplier,
        
        -- Metadata
        current_timestamp as loaded_at
        
    from source
)

select * from renamed
