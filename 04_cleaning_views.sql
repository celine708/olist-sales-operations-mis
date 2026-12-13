USE olist_mis;

/* A. Fix: add the 2 categories that are missing from the translation table */
INSERT IGNORE INTO product_category_translation (product_category_name, product_category_name_english) VALUES
('pc_gamer', 'pc_gamer'),
('portateis_cozinha_e_preparadores_de_alimentos', 'portable_kitchen_food_preparers');

/* B. Clean product dimension: NULL category becomes 'unknown', English names added */
CREATE OR REPLACE VIEW vw_dim_products AS
SELECT p.product_id,
       COALESCE(p.product_category_name, 'unknown') AS category_pt,
       COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category_english,
       p.product_weight_g,
       p.product_photos_qty
FROM products p
LEFT JOIN product_category_translation t ON t.product_category_name = p.product_category_name;

/* C. Clean orders: one row per order, with business flags and delivery metrics */
CREATE OR REPLACE VIEW vw_orders_clean AS
WITH base AS (
    SELECT o.order_id, o.customer_id, c.customer_unique_id, c.customer_state, c.customer_city,
           o.order_status, o.order_purchase_timestamp, o.order_approved_at,
           o.order_delivered_carrier_date, o.order_delivered_customer_date,
           o.order_estimated_delivery_date,
           CASE WHEN i.order_id IS NULL THEN 0 ELSE 1 END AS has_items,
           CASE WHEN o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
                THEN 1 ELSE 0 END AS is_delivered
    FROM orders o
    JOIN customers c ON c.customer_id = o.customer_id
    LEFT JOIN (SELECT DISTINCT order_id FROM order_items) i ON i.order_id = o.order_id
)
SELECT order_id, customer_id, customer_unique_id, customer_state, customer_city, order_status,
       order_purchase_timestamp, order_approved_at, order_delivered_carrier_date,
       order_delivered_customer_date, order_estimated_delivery_date,
       DATE(order_purchase_timestamp)                    AS purchase_date,
       DATE_FORMAT(order_purchase_timestamp, '%Y-%m')    AS order_month,
       HOUR(order_purchase_timestamp)                    AS purchase_hour,
       DAYOFWEEK(order_purchase_timestamp)               AS purchase_dow,
       has_items,
       is_delivered,
       CASE WHEN order_status IN ('canceled', 'unavailable') OR has_items = 0
            THEN 0 ELSE 1 END                            AS is_valid_sale,
       CASE WHEN is_delivered = 1 THEN
            CASE WHEN DATE(order_delivered_customer_date) > DATE(order_estimated_delivery_date)
                 THEN 1 ELSE 0 END
       END                                               AS is_late,
       CASE WHEN is_delivered = 1 THEN
            DATEDIFF(DATE(order_delivered_customer_date), DATE(order_purchase_timestamp)) END AS delivery_days,
       CASE WHEN is_delivered = 1 THEN
            DATEDIFF(DATE(order_estimated_delivery_date), DATE(order_purchase_timestamp)) END AS estimated_days,
       CASE WHEN is_delivered = 1 THEN
            DATEDIFF(DATE(order_delivered_customer_date), DATE(order_estimated_delivery_date)) END AS delay_days,
       CASE WHEN is_delivered = 1 AND order_approved_at IS NOT NULL THEN
            TIMESTAMPDIFF(SECOND, order_purchase_timestamp, order_approved_at) / 86400.0 END AS approval_days,
       CASE WHEN is_delivered = 1 AND order_delivered_carrier_date >= order_purchase_timestamp THEN
            TIMESTAMPDIFF(SECOND, order_purchase_timestamp, order_delivered_carrier_date) / 86400.0 END AS handoff_days,
       CASE WHEN is_delivered = 1 AND order_delivered_carrier_date IS NOT NULL THEN
            TIMESTAMPDIFF(SECOND, order_delivered_carrier_date, order_delivered_customer_date) / 86400.0 END AS transit_days
FROM base;

/* D. Sales items: one row per item line, valid sales only, fully joined */
CREATE OR REPLACE VIEW vw_sales_items AS
SELECT oi.order_id, oi.order_item_id, oi.product_id, oi.seller_id,
       oc.customer_id, oc.customer_unique_id, oc.customer_state,
       oc.order_status, oc.purchase_date, oc.order_month,
       oi.price, oi.freight_value, oi.price + oi.freight_value AS item_total,
       p.category_english, s.seller_state,
       oc.is_delivered, oc.is_late, oc.delivery_days, oc.delay_days,
       oc.handoff_days, oc.transit_days
FROM order_items oi
JOIN vw_orders_clean oc ON oc.order_id = oi.order_id AND oc.is_valid_sale = 1
JOIN vw_dim_products p  ON p.product_id = oi.product_id
JOIN sellers s          ON s.seller_id = oi.seller_id;

/* E. Order sales: one row per valid order (use this for order counts and AOV) */
CREATE OR REPLACE VIEW vw_order_sales AS
SELECT order_id, customer_unique_id, customer_state, purchase_date, order_month,
       is_delivered, is_late, delivery_days,
       SUM(price)                  AS product_revenue,
       SUM(freight_value)          AS freight_revenue,
       COUNT(*)                    AS items,
       COUNT(DISTINCT seller_id)   AS sellers
FROM vw_sales_items
GROUP BY order_id, customer_unique_id, customer_state, purchase_date, order_month,
         is_delivered, is_late, delivery_days;

/* F. Clean payments: valid sales only, 'not_defined' removed */
CREATE OR REPLACE VIEW vw_payments_clean AS
SELECT p.order_id, p.payment_sequential, p.payment_type, p.payment_installments,
       p.payment_value, oc.order_month
FROM order_payments p
JOIN vw_orders_clean oc ON oc.order_id = p.order_id AND oc.is_valid_sale = 1
WHERE p.payment_type <> 'not_defined';

/* Verification */
SELECT 'valid sales orders' AS metric, COUNT(*) AS value FROM vw_order_sales
UNION ALL SELECT 'delivered orders (valid)', COUNT(*) FROM vw_order_sales WHERE is_delivered = 1
UNION ALL SELECT 'late orders', COUNT(*) FROM vw_order_sales WHERE is_late = 1
UNION ALL SELECT 'item rows', COUNT(*) FROM vw_sales_items
UNION ALL SELECT 'product revenue', ROUND(SUM(price), 2) FROM vw_sales_items
UNION ALL SELECT 'freight revenue', ROUND(SUM(freight_value), 2) FROM vw_sales_items
UNION ALL SELECT 'unknown-category products', COUNT(*) FROM vw_dim_products WHERE category_english = 'unknown'
UNION ALL SELECT 'payment rows', COUNT(*) FROM vw_payments_clean;