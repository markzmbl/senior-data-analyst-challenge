-- Serves Part 2.3: per-wallet gift-card purchasing behaviour over time.
-- Grain: one row per wallet per calendar month, gift-card segment only.
--
-- Tickets are authorized purchases; net_revenue_eur additionally nets
-- refunds and reversals. Months without a single authorized purchase report
-- ticket stats as 0, never NULL. merchant_breadth_flag marks wallets whose
-- merchant fan-out exceeds the same month's population p99, so unusual
-- breadth is judged against peers in the same month, not a fixed threshold.

with giftcard as (

    select * from {{ ref('fct_transactions') }}
    where segment = 'giftcard'
      and not is_partial_period

),

per_wallet_month as (

    select
        wallet_id,
        month_start,
        count(*) filter (where status = 'authorized')             as ticket_count,
        count(distinct merchant_id)
            filter (where status = 'authorized')                  as distinct_merchants,
        sum(net_amount_eur)                                       as net_revenue_eur,
        coalesce(min(amount_eur)
            filter (where status = 'authorized'), 0)              as min_ticket_eur,
        coalesce(median(amount_eur)
            filter (where status = 'authorized'), 0)              as median_ticket_eur,
        coalesce(max(amount_eur)
            filter (where status = 'authorized'), 0)              as max_ticket_eur
    from giftcard
    group by wallet_id, month_start

),

with_breadth_flag as (

    select
        *,
        distinct_merchants
            > quantile_cont(distinct_merchants, 0.99)
                over (partition by month_start)                   as merchant_breadth_flag
    from per_wallet_month

)

select * from with_breadth_flag
order by month_start, net_revenue_eur desc
