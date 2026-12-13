USE olist_mis;

/* 5A. Headline KPIs */
SELECT ROUND(SUM(price), 2)                                   AS product_revenue,
       ROUND(SUM(freight_value), 2)                           AS freight_revenue,
       ROUND(SUM(item_total), 2)                              AS total_order_value,
       COUNT(DISTINCT order_id)                               AS total_orders,
       COUNT(*)                                               AS items_sold,
       COUNT(DISTINCT customer_unique_id)                     AS unique_customers,
       COUNT(DISTINCT seller_id)                              AS active_sellers,
       COUNT(DISTINCT product_id)                             AS products_sold,
       ROUND(SUM(price) / COUNT(DISTINCT order_id), 2)        AS avg_order_value,
       ROUND(COUNT(*) * 1.0 / COUNT(DISTINCT order_id), 2)    AS items_per_order,
       ROUND(100 * SUM(freight_value) / SUM(price), 1)        AS freight_pct_of_revenue
FROM vw_sales_items;

/* 5B. Cross-check: average order value calculated a second way */
SELECT ROUND(AVG(product_revenue), 2) AS aov_check FROM vw_order_sales;

/* 5C. What did we exclude? Orders and product value by status */
SELECT o.order_status,
       COUNT(DISTINCT o.order_id)          AS orders,
       ROUND(COALESCE(SUM(i.price), 0), 2) AS product_value
FROM orders o
LEFT JOIN order_items i ON i.order_id = o.order_id
GROUP BY o.order_status
ORDER BY product_value DESC;