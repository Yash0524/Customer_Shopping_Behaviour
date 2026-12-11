-- Snapshot reconciliation. Compare with notebook totals and README.
SELECT COUNT(*) AS records, COUNT(DISTINCT customer_id) AS customers,
       SUM(purchase_amount) AS observed_revenue, ROUND(AVG(purchase_amount), 2) AS average_purchase,
       ROUND(AVG(review_rating), 2) AS mean_cleaned_rating,
       ROUND(100 * AVG(subscription_status = 'Yes'), 2) AS subscriber_pct,
       ROUND(100 * AVG(discount_applied = 'Yes'), 2) AS discount_pct
FROM customer;

-- Expected empty. Boundaries correspond to this snapshot's quartiles.
SELECT customer_id FROM customer
WHERE review_rating NOT BETWEEN 1 AND 5 OR purchase_amount < 0 OR previous_purchases < 0
   OR subscription_status NOT IN ('Yes', 'No') OR discount_applied NOT IN ('Yes', 'No')
   OR age_group <> CASE WHEN age <= 31 THEN 'Young Adult' WHEN age <= 44 THEN 'Adult'
                        WHEN age <= 57 THEN 'Middle-aged' ELSE 'Senior' END
   OR customer_segment <> CASE WHEN previous_purchases <= 1 THEN 'New'
                               WHEN previous_purchases <= 10 THEN 'Returning' ELSE 'Loyal' END
   OR purchase_frequency_days <> CASE frequency_of_purchases
       WHEN 'Weekly' THEN 7 WHEN 'Bi-Weekly' THEN 14 WHEN 'Fortnightly' THEN 14
       WHEN 'Monthly' THEN 30 WHEN 'Quarterly' THEN 90 WHEN 'Every 3 Months' THEN 90
       WHEN 'Annually' THEN 365 ELSE -1 END;
