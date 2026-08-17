# Senior Data Analyst take-home — solution

The task is in [CANDIDATE_BRIEF.md](CANDIDATE_BRIEF.md). The deliverables:

| | |
|---|---|
| [WRITEUP.md](WRITEUP.md) | one-page findings for a non-technical stakeholder |
| [analysis.ipynb](analysis.ipynb) | Part 2 answers (SQL embedded) + the five figures |
| [dbt_starter/](dbt_starter/) | the dbt project: staging → facts/dimensions → question-shaped marts |
| [figures/](figures/) | chart exports embedded by the write-up |

## How to run

Requires **Python 3.12** (on 3.13 + Windows, dbt-core has no installable
wheel yet) and nothing else — everything runs locally on DuckDB.

```bash
python3.12 -m venv .venv && source .venv/bin/activate   # Windows: .venv\Scripts\activate
pip install -r requirements.txt
cd dbt_starter
cp profiles.yml.example profiles.yml
dbt deps
dbt build        # seeds, models, and all 87 tests in one go
cd ..
jupyter nbconvert --execute --to notebook --inplace analysis.ipynb
```

`dbt build` finishes green with **one deliberate warning**: a
relationships test at `severity: warn` documenting transactions whose wallet
ids don't resolve (see assumptions). The notebook's first cell verifies the
warehouse against two reconciliation targets and fails loudly if `dbt build`
hasn't run.

## Layering

- `staging` — typed, deduplicated, lightly cleaned views; one per source, no
  business logic
- `marts` — `fct_transactions` (net revenue signed once, data-quality flags),
  `dim_wallets` (30-day activation), `dim_merchants`, plus one aggregate per
  business question (`agg_monthly_segment_revenue`, `agg_cohort_activation`,
  `agg_giftcard_wallet_activity`)
- `tests` — schema tests throughout, four singular reconciliation assertions,
  and a custom generic test (`alpha2_country_code`)

## Key assumptions

- **Net revenue** = authorized − refunded − reversed; declines carry zero.
  Signed once, in the fact table; every downstream number sums that column.
- **Activation** = first authorized transaction within 30 days of wallet
  creation. Wallets that never transacted stay in every denominator.
- **The fact layer is commercial activity only** — transactions recorded
  before their merchant's go-live are development traffic and are excluded.
- **Wallet:member is modelled N:1** even though the extract happens to be 1:1 —
  one person can hold wallets through several partner-bank apps.

## Data caveats & assumptions

What was cleaned, what was dropped, what was merely flagged, and with what
confidence:

- **Removed — duplicates:** 373 exact duplicate transaction rows
  (byte-identical re-deliveries; no conflicting versions existed). High
  confidence, no information lost. Staging holds 74,776 distinct transactions.
- **Dropped from the fact layer — development traffic:** 4,487 transactions
  (6%) recorded before their merchant's go-live. These are integration and
  test transactions from merchant onboarding, not commerce, so counting them
  would overstate early revenue and let a wallet "activate" against a merchant
  that was not yet live. Staging keeps every source row, so the decision is
  reversible and auditable; the fact layer carries **70,289** commercial
  transactions. This is the one judgment call with real downstream effect —
  it reframes the year as a launch ramp (January ≈ €3k, not €25k) and lowers
  overall activation from 69% to 59%.
- **Kept and flagged — unmatched wallets:** ~1% of transactions (**€53,595**,
  ~1.0% of net revenue) carry a wallet id that matches no wallet in the
  extract. The ids are well-formed and every one is clean authorized revenue
  (never refunded or reversed), so this reads less like corruption than like
  transactions with no registered wallet behind them — a bearer instrument
  such as a printed coupon or gift barcode redeemed at a merchant, for
  example. Kept in revenue, flagged so wallet-level analyses exclude them;
  worth one question to data engineering to confirm. A `relationships` test at
  `severity: warn` documents them in every `dbt build`.
- **Filled:** declines arriving without a reason are bucketed `'unknown'`;
  234 wallets lack a marketing channel (bucketed `'unknown'` so cohort splits
  keep every wallet).
- **Kept — wallets with no member id:** 466 wallets (7.8%) have none, which
  the data dictionary explicitly permits — the field is optional by design,
  not broken. It is the only key that distinguishes people from wallets, so it
  stays, and wallet:member is modelled **N:1** even though this extract
  happens to be 1:1. (GDPR erasure would also explain nulls, but 405 of the
  466 wallets are still active, so that is not it.)
- **Excluded from monthly reporting:** January 2026 — the extract covers a
  single day of it, which would otherwise read as a second gift-card spike.
  Excluded by a computed flag, not a hardcoded date. The December cohort is
  excluded from activation trends because its 30-day window is cut off by the
  end of the data.
- **Checked and clean:** no negative or non-numeric amounts, no unparseable
  timestamps, no case-variant categories, no duplicate wallet or merchant ids,
  no transaction predating its wallet's creation.
- **Tested and discarded**, so they don't resurface: time-of-day patterns
  (uniform across the whole dataset), cross-border rates (the five match the
  baseline), and "no ordinary spending during the burst" (statistically
  meaningless at these volumes — and they did spend a little).
- **Confidence:** every number in the write-up is asserted by automated tests
  against the warehouse (87 checks; one deliberate warning documents the
  unmatched wallets). The September *pattern* is high-confidence. What it
  *is* — who is behind the five wallets and why — cannot be answered from
  payment data alone; that needs session logs and funding-instrument history.

## With more time

- **Auth/session logs** for the five flagged wallets around 4–5 September —
  device and IP overlap would settle orchestrated-vs-coincidental in one query.
- **Funding-instrument history**, especially instruments added shortly before
  the burst began.
- **Merchant-side redemption data** for the 131 gift cards — the payments
  extract ends at authorization, so what happened to the value is
  structurally unanswerable here.
- **Promote the burst signature into fraud detection.** The three traits are
  cheap to compute and already exist as columns, so they belong in monitoring
  rather than in a one-off analysis: (1) **merchant fan-out** — a wallet
  passing the gift-card merchant p99 for the period, which
  `agg_giftcard_wallet_activity.merchant_breadth_flag` already computes;
  (2) **amount banding** — gift-card tickets clustered just under a round
  limit, well above the ordinary ceiling; (3) **synchronised onset** — several
  unrelated wallets starting to buy on the same day. Any one alone is weak;
  together they are what made these five unmistakable. Run daily over a
  rolling window and alert on the combination, backfilled across the full year
  to establish a false-positive rate before it gates anything.
- **Incremental materialisation** on the transaction fact and **snapshots** on
  the wallet dimension — status history would have shown whether the five
  were ever reviewed.
