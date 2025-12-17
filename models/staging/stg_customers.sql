-- Staging vrstva pro zákazníky
-- Čistí a standardizuje raw data

{{ config(
    materialized='view',
    tags=['staging', 'customers']
) }}

with source as (
    select * from {{ source('raw','raw_customers') }}
),

renamed as (
    select
        customer_id,
        customer_name,
        lower(trim(email)) as email,
        city,
        registration_date::date as registration_date,
        
        -- Metadata
        current_timestamp as loaded_at
        
    from source
)

select * from renamed
