-- 01. How many distinct customers contributed a purchase?
SELECT COUNT(DISTINCT customer_id) AS customers FROM customer;

-- 02. What is the total value of observed purchases in USD?
SELECT SUM(purchase_amount) AS observed_revenue FROM customer;

-- 03. What is the mean value per observed purchase?
SELECT ROUND(AVG(purchase_amount), 2) AS average_purchase FROM customer;

-- 04. How much revenue comes from each gender?
SELECT gender, COUNT(*) AS purchases, SUM(purchase_amount) AS revenue,
       ROUND(AVG(purchase_amount), 2) AS average_purchase
FROM customer GROUP BY gender ORDER BY revenue DESC, gender;

-- 05. How much revenue comes from each age group?
SELECT age_group, COUNT(*) AS purchases, SUM(purchase_amount) AS revenue,
       ROUND(AVG(purchase_amount), 2) AS average_purchase
FROM customer GROUP BY age_group ORDER BY revenue DESC, age_group;

-- 06. How much revenue comes from each category?
SELECT category, COUNT(*) AS purchases, SUM(purchase_amount) AS revenue,
       ROUND(AVG(purchase_amount), 2) AS average_purchase
FROM customer GROUP BY category ORDER BY revenue DESC, category;

-- 07. How much revenue comes from each location?
SELECT location, COUNT(*) AS purchases, SUM(purchase_amount) AS revenue,
       ROUND(AVG(purchase_amount), 2) AS average_purchase
FROM customer GROUP BY location ORDER BY revenue DESC, location;

-- 08. What share of customers subscribe?
SELECT subscription_status, COUNT(*) AS customers,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM customer), 2) AS pct_customers
FROM customer GROUP BY subscription_status ORDER BY customers DESC;

-- 09. How do subscribers and non-subscribers compare on spending?
SELECT subscription_status, SUM(purchase_amount) AS revenue,
       ROUND(AVG(purchase_amount), 2) AS average_purchase
FROM customer GROUP BY subscription_status ORDER BY subscription_status;

-- 10. Compare the size and spending of discount cohorts.
SELECT discount_applied, COUNT(*) AS purchases, SUM(purchase_amount) AS revenue,
       ROUND(AVG(purchase_amount), 2) AS average_purchase
FROM customer GROUP BY discount_applied ORDER BY discount_applied;

-- 11. Which items appear in the most purchase records? Includes ties.
SELECT item_purchased, COUNT(*) AS purchases FROM customer
GROUP BY item_purchased ORDER BY purchases DESC, item_purchased;

-- 12. Which products have the highest mean cleaned rating? Include sample sizes.
SELECT item_purchased, COUNT(*) AS purchases, ROUND(AVG(review_rating), 3) AS mean_rating
FROM customer GROUP BY item_purchased ORDER BY AVG(review_rating) DESC, item_purchased;

-- 13. Rank items by purchase count within category, retaining ties in the top three ranks.
WITH item_counts AS (
    SELECT category, item_purchased, COUNT(*) AS purchases
    FROM customer GROUP BY category, item_purchased
), ranked AS (
    SELECT item_counts.*, DENSE_RANK() OVER (
        PARTITION BY category ORDER BY purchases DESC
    ) AS purchase_rank FROM item_counts
)
SELECT * FROM ranked WHERE purchase_rank <= 3 ORDER BY category, purchase_rank, item_purchased;

-- 14. Which shipping options are used and what do their customers spend?
SELECT shipping_type, COUNT(*) AS purchases, ROUND(AVG(purchase_amount), 2) AS average_purchase
FROM customer GROUP BY shipping_type ORDER BY purchases DESC, shipping_type;

-- 15. Which payment methods do customers choose?
SELECT payment_method, COUNT(*) AS customers FROM customer
GROUP BY payment_method ORDER BY customers DESC, payment_method;

-- 16. Compare reported purchase cadence, combining equivalent labels.
SELECT purchase_frequency_days, COUNT(*) AS customers FROM customer
GROUP BY purchase_frequency_days ORDER BY purchase_frequency_days;

-- 17. Has the customer made any purchase before the recorded one?
SELECT CASE WHEN previous_purchases > 0 THEN 'Returning' ELSE 'First observed purchase' END
       AS purchase_history, COUNT(*) AS customers FROM customer GROUP BY purchase_history;

-- 18. Compare history-based segments defined in the notebook.
SELECT customer_segment, COUNT(*) AS customers, SUM(purchase_amount) AS revenue,
       ROUND(AVG(purchase_amount), 2) AS average_purchase
FROM customer GROUP BY customer_segment ORDER BY revenue DESC;

-- 19. Compare seasons using both volume and mean spend.
SELECT season, COUNT(*) AS purchases, SUM(purchase_amount) AS revenue,
       ROUND(AVG(purchase_amount), 2) AS average_purchase
FROM customer GROUP BY season ORDER BY revenue DESC, season;

-- 20. Identify the ten largest purchase amounts by rank, preserving ties.
WITH ranked AS (
    SELECT customer_id, purchase_amount, DENSE_RANK() OVER (
        ORDER BY purchase_amount DESC
    ) AS amount_rank FROM customer
)
SELECT * FROM ranked WHERE amount_rank <= 10 ORDER BY amount_rank, customer_id;
