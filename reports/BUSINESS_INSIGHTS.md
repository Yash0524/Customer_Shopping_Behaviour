# Where shopping revenue comes from

## Executive summary

Clothing and Accessories account for $178,464 of the $233,081 in observed purchases (76.6%). The largest spending differences in absolute dollars arise from how many customers each group contains. Subscribers and non-subscribers, for example, differ by less than $0.40 in mean purchase value. Category availability is a practical merchandising question. Incremental spending from discounts or subscriptions requires a separate test.

## Business question and evidence

Which products and customer groups account for current purchase value, and where should merchandising and retention teams investigate next? The supplied snapshot pairs one purchase with each of 3,900 distinct customer IDs. Fields cover product, location, age, gender, season, subscription, discount, rating, delivery, payment and self-reported cadence. Previous purchases count earlier activity without recording those purchase amounts.

| Portfolio KPI | Snapshot |
|---|---:|
| Customers / observed purchases | 3,900 / 3,900 |
| Observed purchase revenue | $233,081 |
| Mean purchase | $59.76 |
| Mean cleaned review rating | 3.75 / 5 |
| Subscribers | 1,053 (27.0%) |
| Purchases with a discount | 1,677 (43.0%) |

## Demographics and shopping patterns

The 2,652 male customers account for $157,890 and average $59.54 per purchase. The 1,248 female customers account for $75,191 and average $60.25. Sample composition explains why total revenue and average spending tell different stories. Ages 18–31 contribute $62,143 across 1,028 customers, compared with $55,763 across 944 customers aged 58–70. Quartiles include everyone of the same age in the same band.

Every customer has at least one previous purchase. Reported cadence and delivery choices add context to the observed basket. Quarterly and Every 3 Months together cover 1,147 customers, while PayPal is the most common payment method at 677. Actual purchase intervals require transaction dates.

## Product and seasonal performance

| Category | Purchases | Observed revenue | Average purchase |
|---|---:|---:|---:|
| Clothing | 1,737 | $104,264 | $60.03 |
| Accessories | 1,240 | $74,200 | $59.84 |
| Footwear | 599 | $36,093 | $60.26 |
| Outerwear | 324 | $18,524 | $57.17 |

Blouse, Jewelry and Pants tie for the highest number of purchase records at 171 each. Their revenues differ ($10,410, $10,010 and $10,090 respectively). Purchase counts describe appearances in the snapshot. Unit quantities and product margins are unavailable.

| Season | Customers | Observed revenue | Mean purchase |
|---|---:|---:|---:|
| Fall | 975 | $60,018 | $61.56 |
| Spring | 999 | $58,679 | $58.74 |
| Winter | 971 | $58,607 | $60.36 |
| Summer | 955 | $55,777 | $58.41 |

Fall leads on spend despite Spring having more records. These season labels support a cross-sectional comparison. Year-over-year performance and campaign timing require dated transactions.

## Subscription and discount behaviour

Subscribers average $59.49 (1,053 customers), compared with $59.87 among non-subscribers (2,847). Discounted purchases average $59.28, compared with $60.13 for purchases without a discount. Differences in product mix, eligibility and customer selection can explain these associations. The data reveal neither the discount amount nor what the same shopper would have bought without an offer.

## Customer segmentation

| Previous purchases | Project label | Customers | Revenue | Mean purchase |
|---|---|---:|---:|---:|
| 0–1 | New | 83 | $4,853 | $58.47 |
| 2–10 | Returning | 701 | $42,711 | $60.93 |
| 11+ | Loyal | 3,116 | $185,517 | $59.54 |

The Loyal band accounts for 79.6% of observed revenue. Its average basket is below the Returning band's. Even the 83 customers labelled New have one previous purchase. The sample cannot estimate acquisition or retention rates.

## Business decisions and follow-up

1. Review stock availability for Clothing and Accessories first. Compare their high purchase counts with inventory exposure and stockouts before reallocating space from Outerwear.
2. Pilot a discount holdout among eligible customers for the same products. Compare conversion and net contribution per eligible customer, including people who buy nothing. Collect offer size and cost to support that decision.
3. Evaluate subscription benefits using dated orders, renewal dates and acquisition channels. Compare repeat frequency and retention over a common follow-up period.
4. Check several years of dated orders before using Fall's higher observed basket to guide seasonal buying.

## Limitations and reproducibility

The source supplied with the project has no verified publisher, sampling method or collection dates. Each row records one purchase, so lifetime revenue, causal lift, profitability and market-wide demand cannot be calculated. Category-median imputation fills 37 missing review ratings and can narrow rating differences. The discount and promo-code flags agree on every row.

The notebook reproduces cleaning and segmentation. Queries 1–20 reproduce the spending, category, item, season and cohort analyses. The SQL validation file reconciles the six dashboard KPIs. [Notebook](../notebooks/Customer_Shopping_Behaviour_Analysis.ipynb) · [Business queries](../sql/business_analysis.sql) · [Validation queries](../sql/data_validation.sql)
