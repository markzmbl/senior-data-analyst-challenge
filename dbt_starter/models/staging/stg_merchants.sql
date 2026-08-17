-- Staging: one row per merchant_id. Types and renames the raw merchants source.
--
-- Both mcc and segment are kept: they are perfectly 1:1 in this extract
-- (7 codes correspond to 7 segments)

with source as (

    select * from {{ source('raw', 'raw_merchants') }}

),

renamed as (

    select
        merchant_id,
        merchant_name,
        cast(mcc as integer)             as mcc,
        segment,
        country,
        cast(onboarded_at as timestamp)  as onboarded_at
    from source

)

select * from renamed
