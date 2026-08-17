-- The brief is explicit: declined attempts carry no revenue. Every declined
-- row must have exactly zero net.

select transaction_id, status, net_amount_eur
from {{ ref('fct_transactions') }}
where status = 'declined'
  and net_amount_eur <> 0
