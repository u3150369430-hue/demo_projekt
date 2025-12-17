{% macro log_model_results() %}
    {% if execute and model.resource_type == 'model' %}
        {%- set query -%}
            INSERT INTO logs.model_log (run_id, node_name, started_at, finished_at, duration_seconds)
            VALUES (
                '{{ invocation_id }}',
                '{{ model.name }}',
                -- DuckDB umí pracovat s transakčním časem
                transaction_timestamp(), 
                CURRENT_TIMESTAMP,
                -- Výpočet rozdílu v sekundách
                date_diff('second', transaction_timestamp(), CURRENT_TIMESTAMP)
            );
        {%- endset -%}
        
        {% do run_query(query) %}
    {% endif %}
{% endmacro %}