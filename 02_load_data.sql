USE olist_mis;
SET FOREIGN_KEY_CHECKS = 0;

/* 1. Category translation */
LOAD DATA LOCAL INFILE 'C:/Users/Hewlett-Packard/Downloads/Colist_data/product_category_name_translation.csv'
INTO TABLE product_category_translation
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

/* 2. Customers */
LOAD DATA LOCAL INFILE 'C:/Users/Hewlett-Packard/Downloads/Colist_data/olist_customers_dataset.csv'
INTO TABLE customers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

/* 3. Sellers */
LOAD DATA LOCAL INFILE 'C:/Users/Hewlett-Packard/Downloads/Colist_data/olist_sellers_dataset.csv'
INTO TABLE sellers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

/* 4. Products (blank cells become NULL) */
LOAD DATA LOCAL INFILE 'C:/Users/Hewlett-Packard/Downloads/Colist_data/olist_products_dataset.csv'
INTO TABLE products
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(product_id, @cat, @name_len, @desc_len, @photos, @weight, @len, @height, @width)
SET product_category_name      = NULLIF(@cat, ''),
    product_name_length        = NULLIF(@name_len, ''),
    product_description_length = NULLIF(@desc_len, ''),
    product_photos_qty         = NULLIF(@photos, ''),
    product_weight_g           = NULLIF(@weight, ''),
    product_length_cm          = NULLIF(@len, ''),
    product_height_cm          = NULLIF(@height, ''),
    product_width_cm           = NULLIF(@width, '');

/* 5. Orders (blank dates become NULL) */
LOAD DATA LOCAL INFILE 'C:/Users/Hewlett-Packard/Downloads/Colist_data/olist_orders_dataset.csv'
INTO TABLE orders
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(order_id, customer_id, order_status, order_purchase_timestamp,
 @approved, @carrier, @delivered, @estimated)
SET order_approved_at             = NULLIF(@approved, ''),
    order_delivered_carrier_date  = NULLIF(@carrier, ''),
    order_delivered_customer_date = NULLIF(@delivered, ''),
    order_estimated_delivery_date = NULLIF(@estimated, '');

/* 6. Order items */
LOAD DATA LOCAL INFILE 'C:/Users/Hewlett-Packard/Downloads/Colist_data/olist_order_items_dataset.csv'
INTO TABLE order_items
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

/* 7. Order payments */
LOAD DATA LOCAL INFILE 'C:/Users/Hewlett-Packard/Downloads/Colist_data/olist_order_payments_dataset.csv'
INTO TABLE order_payments
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

SET FOREIGN_KEY_CHECKS = 1;

/* Row-count check */
SELECT 'product_category_translation' AS table_name, COUNT(*) AS loaded_rows, 71 AS expected_rows FROM product_category_translation
UNION ALL SELECT 'customers',      COUNT(*), 99441  FROM customers
UNION ALL SELECT 'sellers',        COUNT(*), 3095   FROM sellers
UNION ALL SELECT 'products',       COUNT(*), 32951  FROM products
UNION ALL SELECT 'orders',         COUNT(*), 99441  FROM orders
UNION ALL SELECT 'order_items',    COUNT(*), 112650 FROM order_items
UNION ALL SELECT 'order_payments', COUNT(*), 103886 FROM order_payments;