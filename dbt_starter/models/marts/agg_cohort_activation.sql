-- Answers Part 2.2: activation by monthly signup cohort.
-- Grain: one row per cohort month.
--
-- Every wallet stays in its cohort's denominator, transacting or not —
-- dropping silent wallets would inflate the rate. Cohorts whose 30-day
-- activation window extends past the extract's observation boundary are
-- flagged right-censored: their lower rate is an artifact of when the data
-- ends, not of behaviour, and reporting must exclude or caveat them by flag.

with wallets as (

    select * from {{ ref('dim_wallets') }}

),

horizon as (

    -- the extract's observation boundary
    select max(created_at) as max_observed_at from {{ ref('fct_transactions') }}

),

cohorts as (

    select
        cohort_month,
        count(*)                                        as wallets_in_cohort,
        count(*) filter (where is_activated)            as activated_wallets,
        100.0 * count(*) filter (where is_activated)
            / count(*)                                  as activation_rate_pct,
        min(days_to_first_authorized)
            filter (where is_activated)                 as min_days_to_activation,
        quantile_cont(days_to_first_authorized, 0.25)
            filter (where is_activated)                 as p25_days_to_activation,
        median(days_to_first_authorized)
            filter (where is_activated)                 as median_days_to_activation,
        quantile_cont(days_to_first_authorized, 0.75)
            filter (where is_activated)                 as p75_days_to_activation,
        max(days_to_first_authorized)
            filter (where is_activated)                 as max_days_to_activation
    from wallets
    group by cohort_month

)

select
    c.*,
    last_day(c.cohort_month) + interval 30 day > h.max_observed_at
                                                    as is_right_censored
from cohorts c
cross join horizon h
order by c.cohort_month
