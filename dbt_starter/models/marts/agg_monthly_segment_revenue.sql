-- Answers Part 2.1: how monthly net revenue develops by merchant segment.
-- Grain: one row per calendar month per segment.
--
-- Partial months are excluded by flag, so the series never mixes a few days
-- of coverage into a monthly comparison. Components are reported as positive
-- magnitudes; net_revenue_eur is the signed sum and reconciles to
-- authorized − refunded − reversed.

with revenue_rows as (

    select * from {{ ref('fct_transactions') }}
    where not is_partial_period

),

monthly as (

    select
        month_start,
        segment,
        count(*)                                                      as transaction_count,
        coalesce(sum(amount_eur) filter (where status = 'authorized'), 0)
                                                                      as authorized_eur,
        coalesce(sum(amount_eur) filter (where status = 'refunded'), 0)
                                                                      as refunded_eur,
        coalesce(sum(amount_eur) filter (where status = 'reversed'), 0)
                                                                      as reversed_eur,
        sum(net_amount_eur)                                           as net_revenue_eur
    from revenue_rows
    group by month_start, segment

),

with_share as (

    select
        *,
        100.0 * net_revenue_eur
            / sum(net_revenue_eur) over (partition by month_start)    as share_of_month_pct
    from monthly

)

select * from with_share
order by month_start, segment
