-- A transaction timestamped after the moment the suite runs is corrupt by
-- definition — ingestion clock drift or a parsing defect, never behaviour.

select transaction_id, created_at
from {{ ref('fct_transactions') }}
where created_at > current_timestamp
