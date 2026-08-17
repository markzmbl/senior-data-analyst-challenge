-- Staging: one row per wallet_id. Types and renames the raw wallets source.
--
-- Cleaning decisions:
--   * marketing_channel: NULL -> 'unknown', so channel splits
--     keep every wallet instead of silently dropping rows.
--   * member_id stays nullable. No member holds two wallets
--     in this extract, but that 1:1 is treated as an accident of the sample.
--     wallet:member is modeled N:1 downstream.

with source as (

    select * from {{ source('raw', 'raw_wallets') }}

),

renamed as (

    select
        wallet_id,
        nullif(member_id, '')                               as member_id,
        country,
        onboarding_method,
        coalesce(nullif(marketing_channel, ''), 'unknown')  as marketing_channel,
        status,
        cast(created_at as timestamp)                       as created_at
    from source

)

select * from renamed
