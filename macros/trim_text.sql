{% macro clean_text(coulm_name) %}

     LOWER(TRIM({{ coulm_name }}))

{% endmacro %}     