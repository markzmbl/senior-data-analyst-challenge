-- The activation flag must mean exactly what the brief defines: a first
-- authorized transaction within 0–30 days of wallet creation. Any activated
-- wallet without one, or whose first authorized purchase falls outside the
-- window, is a defect in the flag derivation.

select wallet_id, created_at, first_authorized_at
from {{ ref('dim_wallets') }}
where is_activated
  and (
        first_authorized_at is null
     or first_authorized_at < created_at
     or first_authorized_at > created_at + interval 30 day
  )
