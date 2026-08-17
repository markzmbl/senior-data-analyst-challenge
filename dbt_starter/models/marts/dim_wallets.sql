-- Dimension: one row per wallet — every wallet, transacting or not, so cohort
-- denominators come straight off this table with no extra join.
--
-- Activation follows the brief: at least one authorized transaction within
-- 30 days of wallet creation. Wallets with no authorized transaction are
-- is_activated = false, never NULL, so the flag aggregates safely.

with wallets as (

    select * from {{ ref('stg_wallets') }}

),

first_auth as (

    -- from the fact layer, so development traffic never counts as activation
    select
        wallet_id,
        min(created_at) as first_authorized_at
    from {{ ref('fct_transactions') }}
    where status = 'authorized'
    group by wallet_id

),

enriched as (

    select
        w.wallet_id,
        w.member_id,
        w.member_id is not null       as has_member_id,
        w.country,
        w.onboarding_method,
        w.marketing_channel,
        w.status,
        w.created_at,
        cast(date_trunc('month', w.created_at) as date)
                                      as cohort_month,
        fa.first_authorized_at,
        date_diff('day', w.created_at, fa.first_authorized_at)
                                      as days_to_first_authorized,
        coalesce(
            fa.first_authorized_at <= w.created_at + interval 30 day,
            false
        )                             as is_activated

    from wallets w
    left join first_auth fa on w.wallet_id = fa.wallet_id

)

select * from enriched
