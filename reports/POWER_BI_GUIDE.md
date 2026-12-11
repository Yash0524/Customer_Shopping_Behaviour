# Power BI report audit and refresh guide

## What the existing report contains

The original PBIX is preserved. Its embedded model contains 3,900 customer rows. All 18 identically named columns match the cleaned CSV row by row after sorting by customer ID. The original Power Query reads MySQL on localhost:3306 from database `customer_behaviour`; moving the CSV or PBIX does not change this connection. The new notebook loads `customer_shopping.customer`.

| Page | Business purpose | Visuals to check |
|---|---|---|
| Executive Overview | Understand scale and revenue concentration | Six KPI cards, category and season columns, top locations, six slicers |
| Customer Segmentation | Separate group size from typical spend | Customer and revenue by segment, segment detail, gender share, subscriber comparison, age-group revenue |
| Product & Pricing | Explore product mix, rating, season and pricing | Item scatter, category/season matrix, discount comparison, shipping spend and payment mix |
| Insights | Communicate findings and actions | Three KPI cards and a static narrative |
| Item Detail (hidden) | Explore the selected item | Revenue, average rating, discount usage, KPI cards and Back |
| Tooltip - Category / Tooltip - Location (hidden) | Add context on hover | Category revenue/share/rating and location count/revenue/mean/rank |

The model includes `customer`, `_Measure`, `Age Group Sort`, `Segment Sort` and `Rating Band Sort`. The extracted relationships collection was empty. Verify relationships in Desktop before trusting visuals grouped by lookup fields. The recurring slicers use age, gender, category, season, shipping type and subscription status. Navigation buttons switch pages and a bookmark resets filters.

## Refresh a working copy

1. Populate the new project table using the [README](../README.md). In Power BI Desktop open the original PBIX and choose **File → Save As** to create a working copy.
2. Select **Transform data → customer → Advanced Editor**. In the `MySQL.Database` call replace `"customer_behaviour"` with `"customer_shopping"`. Keep `"localhost:3306"` for a local default server, or enter the actual server and port. Replace any occurrence of the old schema in the table navigation step with the same new schema. Keep the existing `customer` query name, type conversions, text trimming, rename and column selection steps.
3. The existing query renames `age_group` to `Age Quartile (SQL)` and selects specific columns. Keep that rename. The existing DAX column `Customer Segment` already derives the same 0–1, 2–10 and 11+ bands as the CSV; the query can keep its existing selected columns.
4. In **Data source settings → Edit Permissions** sign in to the new MySQL source with a read-only account. If Desktop reports a missing MySQL provider, install the MySQL Connector/NET provider required by that Desktop build and restart Desktop. Choose **Close & Apply**, then **Refresh**. Inspect the query preview if a navigation or type conversion fails.

## Correct the grouping fields and filter context

The original customer model has two age definitions. Its calculated `Age Group` uses six fixed bands (18–24 through 65+) while Python and SQL use four sample quartiles. For apples-to-apples portfolio reporting, bind every age slicer and the age chart directly to **customer[Age Quartile (SQL)]**. Create this calculated column in `customer` and set **Age Quartile (SQL) → Sort by column → Quartile Order**.

```dax
Quartile Order =
SWITCH(TRUE(), customer[age] <= 31, 1, customer[age] <= 44, 2, customer[age] <= 57, 3, 4)
```

On Customer Segmentation, replace **Segment Sort[Customer Segment]** with **customer[Customer Segment]** on both charts and the detail table. Add the following calculated column using the underlying history field, then sort Customer Segment by Segment Order. Using fact-table fields lets these visuals filter customers directly. If keeping the lookup fields instead, verify active one-to-many relationships from each unique lookup key to the matching customer key before using the visuals.

```dax
Segment Order =
SWITCH(TRUE(), customer[previous_purchases] <= 1, 1, customer[previous_purchases] <= 10, 2, 3)
```

The Insights card references **Age Group Sort.Loyal Revenue Share** in its visual definition, while the extracted measure is homed in **_Measure**. Remove the old field from the card and add **_Measure[Loyal Revenue Share]**. Verify the discount comparison and subscriber rate under slicers: the original CALCULATE filters can replace a direct filter on the same flag. For a share of the currently visible customers, update the numerator to intersect the selection.

## KPI definitions and DAX

Edit each measure individually under `_Measure`. Format revenue and mean purchase as USD, percentages as percentage measures and rating to two decimal places. The following definitions retain the base measures and give the shares explicit filter behaviour.

```dax
Total Customers = DISTINCTCOUNT(customer[customer_id])
Total Revenue = SUM(customer[purchase_amount])
Avg Purchase Amount = AVERAGE(customer[purchase_amount])
Avg Review Rating = AVERAGE(customer[review_rating])
Subscribers = CALCULATE([Total Customers], KEEPFILTERS(customer[subscription_status] = "Yes"))
Subscription Rate = DIVIDE(COALESCE([Subscribers], 0), [Total Customers])
Discount Usage Rate =
DIVIDE(COALESCE(CALCULATE(COUNTROWS(customer), KEEPFILTERS(customer[discount_applied] = "Yes")), 0), COUNTROWS(customer))
Loyal Revenue Share =
DIVIDE(COALESCE(CALCULATE([Total Revenue], KEEPFILTERS(customer[Customer Segment] = "Loyal")), 0), [Total Revenue])
```

For a side-by-side subscriber comparison that respects the subscription slicer, use the following measures. An excluded cohort has no visible observations. Use the analogous discount measures for the product page.

```dax
Avg Spend - Subscribers = CALCULATE([Avg Purchase Amount], KEEPFILTERS(customer[subscription_status] = "Yes"))
Avg Spend - Non-Subscribers = CALCULATE([Avg Purchase Amount], KEEPFILTERS(customer[subscription_status] = "No"))
Avg Spend - Discounted = CALCULATE([Avg Purchase Amount], KEEPFILTERS(customer[discount_applied] = "Yes"))
Avg Spend - Full Price = CALCULATE([Avg Purchase Amount], KEEPFILTERS(customer[discount_applied] = "No"))
Discount Spend Delta % =
IF(
    NOT ISBLANK([Avg Spend - Discounted]) && NOT ISBLANK([Avg Spend - Full Price]),
    DIVIDE([Avg Spend - Discounted] - [Avg Spend - Full Price], [Avg Spend - Full Price])
)
```

Apply the same two-cohort blank check to Subscriber Spend Delta % if displaying that measure. The category tooltip’s original Revenue % of Category removes the category filter from its denominator. Label it **Category share of revenue across all categories** if retaining that formula. The item-detail Revenue % of Total uses ALL(customer) and therefore uses the full snapshot as its denominator. Label that card **Share of all observed revenue**.

## Edit the Insights page

Rename the text box **Findings for the full 3,900-customer snapshot**. Its fixed numbers do not respond to slicers. Replace the statistical-significance and causal language with descriptive comparisons. Use the following copy for the affected statements.

- “Fall recorded $60,018 across 975 purchases. Spring had the most purchases (999). Check dated orders across multiple years before changing seasonal inventory.”
- “Discounted purchases averaged $59.28 versus $60.13 without a discount. Test incremental conversion and margin with a randomized offer.”
- “Subscribers averaged $59.49 versus $59.87 for non-subscribers. Dated order histories would show whether the groups differ in repeat frequency.”
- “Customers with more than ten prior purchases account for 79.6% of observed revenue. The 83 customers in the lowest history band each already had one purchase.”
- “The gender revenue split mainly reflects group sizes. Check sampling coverage before using it to allocate acquisition spend.”

Remove the closing claim about significance across shipping, gender, discount and subscription. No inferential test accompanies those statements. Describe average rating as **mean cleaned rating**, since 37 ratings were imputed. Treat common causes of low ratings as hypotheses until review comments or other evidence are available.

## Desktop acceptance checks

| Interaction | Expected result |
|---|---|
| Reset filters on Executive Overview | 3,900 customers; $233,081 revenue; $59.76 mean purchase; 3.75 mean rating; 27.0% subscribed; 43.0% discounted |
| Select Clothing | $104,264 revenue; 1,737 customers; mean purchase $60.03 |
| Select subscription No | 2,847 customers and 0% subscribed |
| Select each quartile in ascending order | Customer counts 1,028, 942, 986 and 944 |
| Read New / Returning / Loyal | Counts 83 / 701 / 3,116; revenues $4,853 / $42,711 / $185,517 |
| Hover category and location bars | Correct tooltip opens and responds to the hovered value |
| Drill through to Item Detail | Item filter is retained and Back returns to the originating page |
| Reset after changing several slicers | Defaults restored; navigation and slicer synchronization work on each intended page |

Run the validation SQL in the same database used by Desktop. Desktop rendering, live refresh, bookmark behaviour and screenshots require an interactive Desktop session. [Capture instructions](../screenshots/README.md)
