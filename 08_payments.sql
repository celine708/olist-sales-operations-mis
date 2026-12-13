USE olist_mis;

/* 8A. Payment methods: orders, value and share */
SELECT payment_type,
       COUNT(DISTINCT order_id)                                   AS orders,
       COUNT(*)                                                   AS payment_rows,
       ROUND(SUM(payment_value), 2)                               AS payment_value,
       ROUND(100.0 * SUM(payment_value) / SUM(SUM(payment_value)) OVER (), 1) AS share_of_value_pct,
       ROUND(AVG(payment_value), 2)                               AS avg_payment
FROM vw_payments_clean
GROUP BY payment_type
ORDER BY payment_value DESC;

/* 8B. Credit card installments */
SELECT CASE WHEN payment_installments = 1  THEN '1 (pay in full)'
            WHEN payment_installments <= 3 THEN '2-3'
            WHEN payment_installments <= 6 THEN '4-6'
            WHEN payment_installments <= 10 THEN '7-10'
            ELSE '11+' END                                         AS installment_band,
       COUNT(*)                                                    AS payments,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)          AS pct_of_card_payments,
       ROUND(AVG(payment_value), 2)                                AS avg_payment_value
FROM vw_payments_clean
WHERE payment_type = 'credit_card' AND payment_installments >= 1
GROUP BY CASE WHEN payment_installments = 1  THEN '1 (pay in full)'
              WHEN payment_installments <= 3 THEN '2-3'
              WHEN payment_installments <= 6 THEN '4-6'
              WHEN payment_installments <= 10 THEN '7-10'
              ELSE '11+' END
ORDER BY MIN(payment_installments);

/* 8C. Do customers combine payment methods in one order? */
WITH per_order AS (
    SELECT order_id, COUNT(DISTINCT payment_type) AS methods
    FROM vw_payments_clean
    GROUP BY order_id
)
SELECT CASE WHEN methods = 1 THEN 'one payment method' ELSE 'two or more methods' END AS payment_pattern,
       COUNT(*)                                               AS orders,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)     AS pct_of_orders
FROM per_order
GROUP BY CASE WHEN methods = 1 THEN 'one payment method' ELSE 'two or more methods' END
ORDER BY orders DESC;

/* 8D. Reconciliation: payments received vs order value */
SELECT ROUND(SUM(payment_value), 2)                                  AS total_payments,
       (SELECT ROUND(SUM(item_total), 2) FROM vw_sales_items)        AS total_order_value,
       ROUND(SUM(payment_value) - (SELECT SUM(item_total) FROM vw_sales_items), 2) AS difference
FROM vw_payments_clean;