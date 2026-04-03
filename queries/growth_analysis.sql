WITH monthly_data AS (
    SELECT DATE_TRUNC('month', o.order_date) AS order_month,
           SUM(oi.quantity * oi.unit_price) AS revenue,
           COUNT(DISTINCT o.order_id) AS order_volume
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status != 'cancelled'
    GROUP BY 1
)
SELECT order_month,
       revenue,
       LAG(revenue) OVER (ORDER BY order_month) AS prev_month_revenue,
       ROUND((revenue - LAG(revenue) OVER (ORDER BY order_month)) / NULLIF(LAG(revenue) OVER (ORDER BY order_month), 0) * 100, 2) AS mom_revenue_growth_pct,
       order_volume,
       LAG(order_volume) OVER (ORDER BY order_month) AS prev_month_volume,
       ROUND((order_volume - LAG(order_volume) OVER (ORDER BY order_month)) * 100.0 / NULLIF(LAG(order_volume) OVER (ORDER BY order_month), 0), 2) AS mom_volume_growth_pct
FROM monthly_data
ORDER BY order_month;