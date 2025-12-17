-- Vlastní test: všechny objednávky musí mít kladnou částku
-- Pokud tento test najde nějaké záznamy, test failne

select
    order_id,
    order_amount
from {{ ref('fct_orders') }}
where order_amount <= 0
