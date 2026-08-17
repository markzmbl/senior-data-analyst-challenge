-- mcc and segment encode the same classification twice; this asserts the full
-- correspondence, so drift in either column surfaces merchant by merchant.
-- The giftcard row doubles as an analytical anchor: 6540 is the stored-value /
-- prepaid-load MCC, corroborating that the segment label means what it says.

with expected (segment, mcc) as (

    values
        ('electronics', 5732),
        ('fuel',        5541),
        ('giftcard',    6540),
        ('grocery',     5411),
        ('pharmacy',    5912),
        ('restaurant',  5812),
        ('retail',      5311)

)

select
    m.merchant_id,
    m.segment,
    m.mcc
from {{ ref('dim_merchants') }} m
left join expected e
    on  m.segment = e.segment
    and m.mcc     = e.mcc
where e.segment is null
