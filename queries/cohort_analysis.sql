WITH ranked_orders AS (
    SELECT customer_id, order_date,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date) as rn
    FROM orders
    WHERE status != 'cancelled'
),
cohorts AS (
    SELECT customer_id, DATE_TRUNC('month', order_date) AS cohort_month, order_date AS first_purchase_date
    FROM ranked_orders
    WHERE rn = 1
),
cohort_activity AS (
    SELECT c.cohort_month,
           c.customer_id,
           o.order_date,
           (o.order_date - c.first_purchase_date) AS days_since_first_purchase
    FROM cohorts c
    JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.status != 'cancelled'
)
SELECT cohort_month,
       COUNT(DISTINCT customer_id) AS total_customers,
       COUNT(DISTINCT CASE WHEN days_since_first_purchase BETWEEN 1 AND 30 THEN customer_id END) AS retained_30_days,
       COUNT(DISTINCT CASE WHEN days_since_first_purchase BETWEEN 1 AND 60 THEN customer_id END) AS retained_60_days,
       COUNT(DISTINCT CASE WHEN days_since_first_purchase BETWEEN 1 AND 90 THEN customer_id END) AS retained_90_days
FROM cohort_activity
GROUP BY cohort_month
ORDER BY cohort_month;