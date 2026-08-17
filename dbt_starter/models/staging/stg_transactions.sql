-- Staging: one row per transaction_id. Types, renames, dedupes — no business
-- logic.
--
-- Cleaning decisions:
--   * Dedupe. The raw extract carries distinct ids, and
--     every duplicate is byte-identical; no id arrives with two differing
--     payloads. `select distinct *` is therefore a safe dedupe needing no
--     tie-break rule: these are re-delivery artifacts, not restatements. The
--     unique test on transaction_id guards this assumption; if a restatement
--     ever appears, that test is what should fail.
--   * decline_reason. Some declined transactions arrive without a decline reason; those become 'unknown'
--     so analyses keep every row. Non-declined rows stay NULL.

with source as (

    -- byte-identical duplicate rows collapse here
    select distinct * from {{ source('raw', 'raw_transactions') }}

),

renamed as (

    select
        transaction_id,
        wallet_id,
        merchant_id,
        cast(amount_cents as integer)      as amount_cents,
        amount_cents / 100.0               as amount_eur,
        currency,
        status,
        case
            when status = 'declined'
                then coalesce(nullif(decline_reason, ''), 'unknown')
            else nullif(decline_reason, '')
        end                                as decline_reason,
        payment_method,
        cast(created_at as timestamp)      as created_at
    from source

)

select * from renamed
