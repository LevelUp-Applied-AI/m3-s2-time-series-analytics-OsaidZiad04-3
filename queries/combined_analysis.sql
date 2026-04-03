WITH daily_category_revenue AS (
    SELECT o.order_date,
           p.category,
           SUM(oi.quantity * oi.unit_price) AS daily_revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.status != 'cancelled'
    GROUP BY 1, 2
),
category_trends AS (
    SELECT order_date,
           category,
           daily_revenue,
           AVG(daily_revenue) OVER (PARTITION BY category ORDER BY order_date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) AS category_7d_moving_avg,
           SUM(daily_revenue) OVER (PARTITION BY order_date) AS total_daily_revenue
    FROM daily_category_revenue
)
SELECT order_date,
       category,
       daily_revenue,
       category_7d_moving_avg,
       ROUND((daily_revenue / NULLIF(total_daily_revenue, 0)) * 100, 2) AS daily_revenue_share_pct
FROM category_trends
ORDER BY order_date, category;