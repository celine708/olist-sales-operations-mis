USE olist_mis;

SELECT check_group, check_name, issues_found, expected_value,
       CASE WHEN issues_found = expected_value THEN 'OK' ELSE 'CHECK' END AS result
FROM (
    SELECT 'Integrity' AS check_group, 'orders: duplicate order_id' AS check_name,
           COUNT(*) - COUNT(DISTINCT order_id) AS issues_found, 0 AS expected_value FROM orders
    UNION ALL SELECT 'Integrity', 'orders with orphan customer_id', COUNT(*), 0
              FROM orders o LEFT JOIN customers c ON c.customer_id = o.customer_id WHERE c.customer_id IS NULL
    UNION ALL SELECT 'Integrity', 'order_items with orphan order_id', COUNT(*), 0
              FROM order_items i LEFT JOIN orders o ON o.order_id = i.order_id WHERE o.order_id IS NULL
    UNION ALL SELECT 'Integrity', 'order_items with orphan product_id', COUNT(*), 0
              FROM order_items i LEFT JOIN products p ON p.product_id = i.product_id WHERE p.product_id IS NULL
    UNION ALL SELECT 'Integrity', 'order_items with orphan seller_id', COUNT(*), 0
              FROM order_items i LEFT JOIN sellers s ON s.seller_id = i.seller_id WHERE s.seller_id IS NULL
    UNION ALL SELECT 'Integrity', 'order_payments with orphan order_id', COUNT(*), 0
              FROM order_payments p LEFT JOIN orders o ON o.order_id = p.order_id WHERE o.order_id IS NULL

    UNION ALL SELECT 'Completeness', 'orders with no order_items', COUNT(*), 775
              FROM orders o LEFT JOIN (SELECT DISTINCT order_id FROM order_items) i ON i.order_id = o.order_id
              WHERE i.order_id IS NULL
    UNION ALL SELECT 'Completeness', 'orders with no payments', COUNT(*), 1
              FROM orders o LEFT JOIN (SELECT DISTINCT order_id FROM order_payments) p ON p.order_id = o.order_id
              WHERE p.order_id IS NULL
    UNION ALL SELECT 'Completeness', 'order_approved_at is NULL', COUNT(*), 160
              FROM orders WHERE order_approved_at IS NULL
    UNION ALL SELECT 'Completeness', 'carrier date is NULL', COUNT(*), 1783
              FROM orders WHERE order_delivered_carrier_date IS NULL
    UNION ALL SELECT 'Completeness', 'customer delivery date is NULL', COUNT(*), 2965
              FROM orders WHERE order_delivered_customer_date IS NULL
    UNION ALL SELECT 'Completeness', 'products with NULL category', COUNT(*), 610
              FROM products WHERE product_category_name IS NULL
    UNION ALL SELECT 'Completeness', 'categories missing from translation', COUNT(DISTINCT p.product_category_name), 2
              FROM products p LEFT JOIN product_category_translation t ON t.product_category_name = p.product_category_name
              WHERE p.product_category_name IS NOT NULL AND t.product_category_name IS NULL

    UNION ALL SELECT 'Consistency', 'status delivered but no delivery date', COUNT(*), 8
              FROM orders WHERE order_status = 'delivered' AND order_delivered_customer_date IS NULL
    UNION ALL SELECT 'Consistency', 'status not delivered but has delivery date', COUNT(*), 6
              FROM orders WHERE order_status <> 'delivered' AND order_delivered_customer_date IS NOT NULL
    UNION ALL SELECT 'Consistency', 'carrier pickup before purchase date', COUNT(*), 166
              FROM orders WHERE order_delivered_carrier_date < order_purchase_timestamp
    UNION ALL SELECT 'Consistency', 'payment_type = not_defined', COUNT(*), 3
              FROM order_payments WHERE payment_type = 'not_defined'
    UNION ALL SELECT 'Consistency', 'payment_value = 0', COUNT(*), 9
              FROM order_payments WHERE payment_value = 0
    UNION ALL SELECT 'Consistency', 'payment_installments = 0', COUNT(*), 2
              FROM order_payments WHERE payment_installments = 0
    UNION ALL SELECT 'Consistency', 'order_items price <= 0', COUNT(*), 0
              FROM order_items WHERE price <= 0
    UNION ALL SELECT 'Consistency', 'order_items freight_value = 0', COUNT(*), 383
              FROM order_items WHERE freight_value = 0

    UNION ALL SELECT 'Identity', 'customer_id rows minus distinct customer_unique_id', COUNT(*) - COUNT(DISTINCT customer_unique_id), 3345
              FROM customers
) AS checks
ORDER BY check_group, check_name;