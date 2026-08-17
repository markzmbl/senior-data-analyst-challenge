-- Fact: one row per transaction, enriched with wallet and merchant attributes
-- and data-quality flags.
--
-- net_amount_eur is signed here, once: +authorized, −refunded, −reversed,
-- 0 declined. Every downstream model sums this column instead of
-- re-implementing the case, so "net revenue" cannot drift between analyses.
--
-- One exclusion: transactions recorded before their merchant's go-live are
-- development traffic from merchant onboarding, not commerce. They never
-- enter the fact layer; staging still carries every source row.
--
-- Flags, not filters, for everything else — known defects stay queryable,
-- and downstream models exclude by name instead of re-discovering them:
--   * is_orphan_wallet: the wallet_id resolves to no wallet. These ids are
--     well-formed and carry ordinary authorized amounts, so rather than
--     corruption they most likely belong to transactions with no registered
--     wallet behind them — a bearer instrument such as a printed coupon or
--     gift barcode redeemed at a merchant, say, or a capture from a separate
--     system. Either way they are real revenue: kept, and flagged so
--     wallet-level joins exclude them.
--   * is_partial_period: the transaction falls in the trailing month the
--     extract covers only partially (coverage stops before the month's last
--     day). Monthly series exclude on this flag, not on a date literal.

with transactions as (

    select * from {{ ref('stg_transactions') }}

),

wallets as (

    select * from {{ ref('stg_wallets') }}

),

merchants as (

    select * from {{ ref('stg_merchants') }}

),

bounds as (

    select max(created_at) as max_created_at from transactions

),

joined as (

    select
        t.transaction_id,
        t.wallet_id,
        t.merchant_id,
        t.amount_cents,
        t.amount_eur,
        case
            when t.status = 'authorized'              then t.amount_eur
            when t.status in ('refunded', 'reversed') then -t.amount_eur
            else 0.0                                  -- declined: no revenue
        end                                              as net_amount_eur,
        t.currency,
        t.status,
        t.decline_reason,
        t.payment_method,
        t.created_at,
        cast(date_trunc('month', t.created_at) as date)  as month_start,

        m.segment,
        m.country                                        as merchant_country,
        w.country                                        as wallet_country,

        w.wallet_id is null                              as is_orphan_wallet,
        date_trunc('month', t.created_at) = date_trunc('month', b.max_created_at)
            and cast(b.max_created_at as date) < last_day(cast(b.max_created_at as date))
                                                         as is_partial_period

    from transactions t
    left join wallets   w on t.wallet_id   = w.wallet_id
    left join merchants m on t.merchant_id = m.merchant_id
    cross join bounds   b
    -- development traffic never enters the fact layer
    where coalesce(t.created_at >= m.onboarded_at, true)

)

select * from joined
