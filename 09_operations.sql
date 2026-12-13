USE olist_mis;

/* 9A. Delivery KPIs */
SELECT COUNT(*)                                              AS delivered_orders,
       ROUND(AVG(delivery_days), 1)                          AS avg_delivery_days,
       ROUND(AVG(estimated_days), 1)                         AS avg_estimated_days,
       ROUND(100.0 * (COUNT(*) - SUM(is_late)) / COUNT(*), 1) AS on_time_pct,
       ROUND(100.0 * SUM(is_late) / COUNT(*), 1)             AS late_pct,
       ROUND(AVG(CASE WHEN is_late = 1 THEN delay_days END), 1) AS avg_days_late_when_late
FROM vw_orders_clean
WHERE is_valid_sale = 1 AND is_delivered = 1;

/* 9B. Monthly delivery performance (by purchase month) */
SELECT order_month,
       COUNT(*)                                  AS delivered_orders,
       ROUND(AVG(delivery_days), 1)              AS avg_delivery_days,
       ROUND(100.0 * SUM(is_late) / COUNT(*), 1) AS late_pct
FROM vw_orders_clean
WHERE is_valid_sale = 1 AND is_delivered = 1
  AND order_month BETWEEN '2017-01' AND '2018-08'
GROUP BY order_month
ORDER BY order_month;

/* 9C. How late are the late orders? */
SELECT CASE WHEN delay_days <= 3  THEN '1-3 days late'
            WHEN delay_days <= 7  THEN '4-7 days late'
            WHEN delay_days <= 14 THEN '8-14 days late'
            ELSE '15+ days late' END                           AS lateness,
       COUNT(*)                                                AS orders,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)      AS pct_of_late_orders
FROM vw_orders_clean
WHERE is_valid_sale = 1 AND is_late = 1
GROUP BY CASE WHEN delay_days <= 3  THEN '1-3 days late'
              WHEN delay_days <= 7  THEN '4-7 days late'
              WHEN delay_days <= 14 THEN '8-14 days late'
              ELSE '15+ days late' END
ORDER BY MIN(delay_days);

/* 9D. Customer states with the highest late rate (states with 500+ delivered orders) */
SELECT customer_state,
       COUNT(*)                                  AS delivered_orders,
       ROUND(AVG(delivery_days), 1)              AS avg_delivery_days,
       ROUND(100.0 * SUM(is_late) / COUNT(*), 1) AS late_pct
FROM vw_orders_clean
WHERE is_valid_sale = 1 AND is_delivered = 1
GROUP BY customer_state
HAVING COUNT(*) >= 500
ORDER BY late_pct DESC
LIMIT 10;

/* 9E. Where does the time go? Late vs on-time orders, by stage */
SELECT CASE WHEN is_late = 1 THEN 'late' ELSE 'on time' END AS delivery_result,
       COUNT(*)                          AS orders,
       ROUND(AVG(approval_days), 1)      AS avg_days_to_approve,
       ROUND(AVG(handoff_days), 1)       AS avg_days_seller_to_carrier,
       ROUND(AVG(transit_days), 1)       AS avg_days_carrier_to_customer,
       ROUND(AVG(delivery_days), 1)      AS avg_total_days
FROM vw_orders_clean
WHERE is_valid_sale = 1 AND is_delivered = 1
GROUP BY CASE WHEN is_late = 1 THEN 'late' ELSE 'on time' END
ORDER BY delivery_result;

/* 9F. Orders not delivered even though their estimated date has passed
   (measured against the last purchase date in the data) */
SELECT oc.order_status,
       COUNT(*)                          AS orders,
       ROUND(SUM(os.product_revenue), 2) AS product_value
FROM vw_orders_clean oc
JOIN vw_order_sales os ON os.order_id = oc.order_id
WHERE oc.order_status IN ('shipped', 'processing', 'invoiced', 'approved')
  AND oc.order_estimated_delivery_date < (SELECT MAX(order_purchase_timestamp) FROM orders)
GROUP BY oc.order_status
ORDER BY orders DESC;

/* 9G. Sellers with the highest late rate (100+ delivered orders) */
SELECT seller_id, seller_state,
       COUNT(DISTINCT CASE WHEN is_delivered = 1 THEN order_id END) AS delivered_orders,
       ROUND(100.0 * COUNT(DISTINCT CASE WHEN is_late = 1 THEN order_id END)
             / COUNT(DISTINCT CASE WHEN is_delivered = 1 THEN order_id END), 1) AS late_pct,
       ROUND(AVG(handoff_days), 1)                                  AS avg_days_to_carrier
FROM vw_sales_items
GROUP BY seller_id, seller_state
HAVING COUNT(DISTINCT CASE WHEN is_delivered = 1 THEN order_id END) >= 100
ORDER BY late_pct DESC
LIMIT 10;