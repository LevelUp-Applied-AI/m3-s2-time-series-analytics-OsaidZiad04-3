WITH daily_data AS (
    SELECT o.order_date,
           SUM(oi.quantity * oi.unit_price) AS daily_revenue,
           COUNT(DISTINCT o.order_id) AS daily_orders
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status != 'cancelled'
    GROUP BY 1
)
SELECT order_date,
       daily_revenue,
       AVG(daily_revenue) OVER (ORDER BY order_date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) AS revenue_7d_moving_avg,
       AVG(daily_revenue) OVER (ORDER BY order_date ROWS BETWEEN 29 PRECEDING AND CURRENT ROW) AS revenue_30d_moving_avg,
       daily_orders,
       AVG(daily_orders) OVER (ORDER BY order_date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) AS orders_7d_moving_avg
FROM daily_data
ORDER BY order_date;