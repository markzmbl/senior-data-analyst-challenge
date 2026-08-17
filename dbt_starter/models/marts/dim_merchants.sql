-- Dimension: one row per merchant. Thin today, but it fixes the contract the
-- fact table joins against, and the mcc/segment consistency assertion lives
-- on it (see _marts_models.yml).

with merchants as (

    select * from {{ ref('stg_merchants') }}

)

select
    merchant_id,
    merchant_name,
    mcc,
    segment,
    country,
    onboarded_at
from merchants
