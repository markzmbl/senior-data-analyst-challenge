# 2025 in review: commercial performance, onboarding health, and a September anomaly

*Prepared for the COO · all figures reproducible from
[analysis.ipynb](analysis.ipynb)*

**The short version:** the platform scaled from a standing start in January
to €1.5M of monthly net revenue by December, and onboarding quality improved
all year. But September's revenue mix contains a **gift-card
anomaly** that traces to five wallets — ~€49,000 of gift cards, bought from
every gift-card merchant we have, in eleven days, in a pattern that does not
look like customer behaviour. All five wallets are still active today.

---

## 1. From launch to €1.5M a month — with one break: gift cards in September

Net revenue (authorized − refunds − reversals) rose from **€3k in a
near-dormant January to €1.53M in December** — **€5.29M** for the year. The
numbers count commercial activity only: transactions recorded before a
merchant's go-live are development traffic from onboarding and never enter
the books. Once the platform has real volume, the segment mix is remarkably
stable — gift cards hold **11–15%** of monthly net revenue from March on —
**except September, when their share jumps to 19.3%**. That spike is not
seasonal, and it is not broad-based: it traces to five wallets.

![Revenue and mix](figures/fig_revenue_mix.png)
*Top: monthly net revenue. Bottom: each segment's share — the red gift-card
band breaks its baseline range only in September.*

## 2. The gift-card spike pinpoints to five wallets

No other customer bought gift cards from more than **3** gift-card merchants in
September. Five wallets bought from **11–18 each**, and between them covered
**all 23 gift-card merchants on the platform**.

![Merchant fan-out](figures/fig_fanout.png)
*Every other September gift-card buyer (grey) stops at three gift-card
merchants; the five sit far right at 11–18.*

Those five wallets:

| Wallet | Gift-card purchases | Gift-card merchants | Gift-card net revenue | Status today |
|---|---:|---:|---:|---|
| w_001283 | 29 | 18 | €10,995 | **active** |
| w_005263 | 28 | 18 | €10,593 | **active** |
| w_004423 | 29 | 16 | €10,565 | **active** |
| w_004657 | 26 | 16 | €9,209 | **active** |
| w_000755 | 19 | 11 | €7,626 | **active** |

Together: **131 gift-card purchases, €48,987 net** — 39.9% of all gift-card net
revenue that month, and 7.7% of total September revenue, from five wallets
out of 6,000.

## 3. Their gift-card behaviour: synchronised timing, ruled amounts

**Timing.** All five gift-card bursts begin on 5 September and end by the 15th —
daily gift-card buying for eleven days, then silence. Yet the wallets were
opened months apart (February–May), in two countries, through four different
acquisition channels. Independent customers do not synchronise. And where the
typical September gift-card buyer made a single purchase, these five made
**19–29 each**.

![Timeline](figures/fig_timeline.png)
*Each lane is one wallet, March–December: sparse ordinary spending in grey,
then the synchronised September gift-card burst in red.*

**Amounts.** No other customer paid more than **€299.98** for a single gift card
all year. All 131 of the five's gift-card purchases fall between **€240 and
€500** — as if placed just under an internal limit that ordinary buying never
approaches. Every one ran on card, including w_005263, which had onboarded and
previously transacted on SEPA direct debit — the rail carrying an eight-week
no-questions refund right.

![Ticket sizes](figures/fig_tickets.png)
*The five's gift-card purchases (red) sit almost entirely above the highest
gift-card ticket any other customer paid all year.*

**Nothing in the system flagged them; all five wallets remain active.** From
the payment data alone we cannot say what these five are — but the pattern is
distinctive enough to watch for. Three traits together make the signature:
a **synchronised start date** across unrelated wallets, gift-card amounts
**banded just under €500**, and a single wallet **fanning out across many
gift-card merchants**. Flagging that combination is the practical next step.

## 4. The good news: onboarding improved on rate and speed

Of all 6,000 wallets, **59%** made an authorized purchase within 30 days of
signup — and the average hides the trend: the January cohort activated at
**10.8%**, November's at **88.9%**, while the median time to first purchase
fell from **16.5 days to 3**.
Whatever changed in acquisition and onboarding over the year, it is working;
it would be worth knowing which changes drove it.

![Activation](figures/fig_activation.png)
*Activation rate by signup month (top) and how quickly wallets activate
(bottom; faster is higher). December is excluded — its 30-day window extends
past the end of the data.*

---

*Data caveats & assumptions — what was cleaned, what was dropped, what was
merely flagged, and with what confidence — are documented in the
[README](README.md#data-caveats--assumptions).*
