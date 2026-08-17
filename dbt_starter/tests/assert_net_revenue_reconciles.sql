-- The monthly aggregate and the fact table must tell the same revenue story:
-- summed over non-partial months, agg net revenue equals fact net revenue to
-- the cent. Fails with one row showing both totals if they ever diverge.

with agg as (

    select sum(net_revenue_eur) as agg_net
    from {{ ref('agg_monthly_segment_revenue') }}

),

fct as (

    select sum(net_amount_eur) as fct_net
    from {{ ref('fct_transactions') }}
    where not is_partial_period

)

select agg.agg_net, fct.fct_net
from agg
cross join fct
where abs(agg.agg_net - fct.fct_net) > 0.01
