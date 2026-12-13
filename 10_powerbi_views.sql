USE olist_mis;

/* Customers (one row per customer_id, with region) */
CREATE OR REPLACE VIEW vw_pbi_customers AS
SELECT customer_id, customer_unique_id, customer_city, customer_state,
       CASE WHEN customer_state IN ('SP','RJ','MG','ES') THEN 'Southeast'
            WHEN customer_state IN ('PR','RS','SC') THEN 'South'
            WHEN customer_state IN ('BA','PE','CE','MA','PB','RN','AL','SE','PI') THEN 'Northeast'
            WHEN customer_state IN ('DF','GO','MT','MS') THEN 'Central-West'
            WHEN customer_state IN ('AM','PA','RO','AC','AP','RR','TO') THEN 'North'
            ELSE 'Unknown' END AS customer_region
FROM customers;

/* Sellers (with region) */
CREATE OR REPLACE VIEW vw_pbi_sellers AS
SELECT seller_id, seller_city, seller_state,
       CASE WHEN seller_state IN ('SP','RJ','MG','ES') THEN 'Southeast'
            WHEN seller_state IN ('PR','RS','SC') THEN 'South'
            WHEN seller_state IN ('BA','PE','CE','MA','PB','RN','AL','SE','PI') THEN 'Northeast'
            WHEN seller_state IN ('DF','GO','MT','MS') THEN 'Central-West'
            WHEN seller_state IN ('AM','PA','RO','AC','AP','RR','TO') THEN 'North'
            ELSE 'Unknown' END AS seller_region
FROM sellers;

/* Products */
CREATE OR REPLACE VIEW vw_pbi_products AS
SELECT product_id, category_english, category_pt, product_weight_g, product_photos_qty
FROM vw_dim_products;

/* Orders (ALL orders, so cancellations can be reported; use is_valid_sale to filter) */
CREATE OR REPLACE VIEW vw_pbi_orders AS
SELECT order_id, customer_id, order_status, purchase_date, order_month,
       purchase_hour, purchase_dow, is_valid_sale, is_delivered, is_late,
       delivery_days, estimated_days, delay_days,
       approval_days, handoff_days, transit_days
FROM vw_orders_clean;

/* Order items (valid sales only) */
CREATE OR REPLACE VIEW vw_pbi_order_items AS
SELECT order_id, order_item_id, product_id, seller_id,
       price, freight_value, item_total,
       is_delivered, is_late, delivery_days, delay_days
FROM vw_sales_items;

/* Payments (valid sales only) */
CREATE OR REPLACE VIEW vw_pbi_payments AS
SELECT order_id, payment_sequential, payment_type, payment_installments, payment_value
FROM vw_payments_clean;

/* Verification */
SELECT 'vw_pbi_customers' AS view_name, COUNT(*) AS row_count FROM vw_pbi_customers
UNION ALL SELECT 'vw_pbi_sellers',     COUNT(*) FROM vw_pbi_sellers
UNION ALL SELECT 'vw_pbi_products',    COUNT(*) FROM vw_pbi_products
UNION ALL SELECT 'vw_pbi_orders',      COUNT(*) FROM vw_pbi_orders
UNION ALL SELECT 'vw_pbi_order_items', COUNT(*) FROM vw_pbi_order_items
UNION ALL SELECT 'vw_pbi_payments',    COUNT(*) FROM vw_pbi_payments;

SELECT 'customers with Unknown region' AS check_name, COUNT(*) AS value FROM vw_pbi_customers WHERE customer_region = 'Unknown'
UNION ALL SELECT 'sellers with Unknown region', COUNT(*) FROM vw_pbi_sellers WHERE seller_region = 'Unknown';