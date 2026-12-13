
DROP DATABASE IF EXISTS olist_mis;
CREATE DATABASE olist_mis CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE olist_mis;

CREATE TABLE product_category_translation (
    product_category_name          VARCHAR(100) NOT NULL,
    product_category_name_english  VARCHAR(100) NOT NULL,
    PRIMARY KEY (product_category_name)
);

CREATE TABLE customers (
    customer_id               VARCHAR(32)  NOT NULL,   
    customer_unique_id        VARCHAR(32)  NOT NULL,   
    customer_zip_code_prefix  CHAR(5)      NOT NULL,
    customer_city             VARCHAR(100) NOT NULL,
    customer_state            CHAR(2)      NOT NULL,
    PRIMARY KEY (customer_id),
    INDEX idx_customer_unique (customer_unique_id),
    INDEX idx_customer_state (customer_state)
);

CREATE TABLE sellers (
    seller_id               VARCHAR(32)  NOT NULL,
    seller_zip_code_prefix  CHAR(5)      NOT NULL,
    seller_city             VARCHAR(100) NOT NULL,
    seller_state            CHAR(2)      NOT NULL,
    PRIMARY KEY (seller_id),
    INDEX idx_seller_state (seller_state)
);

CREATE TABLE products (
    product_id                  VARCHAR(32)  NOT NULL,
    product_category_name       VARCHAR(100) NULL,
    product_name_length         INT NULL,
    product_description_length  INT NULL,
    product_photos_qty          INT NULL,
    product_weight_g            INT NULL,
    product_length_cm           INT NULL,
    product_height_cm           INT NULL,
    product_width_cm            INT NULL,
    PRIMARY KEY (product_id),
    INDEX idx_product_category (product_category_name)
);


CREATE TABLE orders (
    order_id                       VARCHAR(32) NOT NULL,
    customer_id                    VARCHAR(32) NOT NULL,
    order_status                   VARCHAR(20) NOT NULL,
    order_purchase_timestamp       DATETIME NOT NULL,
    order_approved_at              DATETIME NULL,
    order_delivered_carrier_date   DATETIME NULL,
    order_delivered_customer_date  DATETIME NULL,
    order_estimated_delivery_date  DATETIME NULL,
    PRIMARY KEY (order_id),
    INDEX idx_orders_customer (customer_id),
    INDEX idx_orders_status (order_status),
    INDEX idx_orders_purchase (order_purchase_timestamp),
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id) REFERENCES customers (customer_id)
);

CREATE TABLE order_items (
    order_id             VARCHAR(32) NOT NULL,
    order_item_id        INT         NOT NULL,
    product_id           VARCHAR(32) NOT NULL,
    seller_id            VARCHAR(32) NOT NULL,
    shipping_limit_date  DATETIME    NULL,
    price                DECIMAL(10,2) NOT NULL,
    freight_value        DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, order_item_id),
    INDEX idx_items_product (product_id),
    INDEX idx_items_seller (seller_id),
    CONSTRAINT fk_items_order   FOREIGN KEY (order_id)   REFERENCES orders (order_id),
    CONSTRAINT fk_items_product FOREIGN KEY (product_id) REFERENCES products (product_id),
    CONSTRAINT fk_items_seller  FOREIGN KEY (seller_id)  REFERENCES sellers (seller_id)
);

CREATE TABLE order_payments (
    order_id              VARCHAR(32) NOT NULL,
    payment_sequential    INT         NOT NULL,
    payment_type          VARCHAR(20) NOT NULL,
    payment_installments  INT         NOT NULL,
    payment_value         DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, payment_sequential),
    INDEX idx_payments_type (payment_type),
    CONSTRAINT fk_payments_order FOREIGN KEY (order_id) REFERENCES orders (order_id)
);

SHOW TABLES;