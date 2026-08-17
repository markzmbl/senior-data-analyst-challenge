-- Generic test: the value is shaped like an ISO 3166-1 alpha-2 country code
-- (two uppercase letters). Deliberately a shape check, not a membership list —
-- a new market must not fail the suite, while 'Austria', 'at' or '' must.
-- NULLs pass here by design; pair with not_null.

{% test alpha2_country_code(model, column_name) %}

    select {{ column_name }}
    from {{ model }}
    where not ({{ column_name }} similar to '[A-Z]{2}')

{% endtest %}
