USE olist_mis;

/* 7A. Top 10 sellers by revenue */
WITH seller_perf AS (
    SELECT seller_id, seller_state,
           COUNT(DISTINCT order_id) AS orders,
           COUNT(*)                 AS items_sold,
           SUM(price)               AS revenue
    FROM vw_sales_items
    GROUP BY seller_id, seller_state
), ranked AS (
    SELECT seller_id, seller_state, orders, items_sold, revenue,
           RANK() OVER (ORDER BY revenue DESC)                                    AS rnk,
           100.0 * revenue / SUM(revenue) OVER ()                                 AS share_pct,
           100.0 * SUM(revenue) OVER (ORDER BY revenue DESC) / SUM(revenue) OVER () AS cumulative_share_pct
    FROM seller_perf
)
SELECT rnk AS `rank`, seller_id, seller_state, orders, items_sold,
       ROUND(revenue, 2)              AS revenue,
       ROUND(share_pct, 1)            AS share_pct,
       ROUND(cumulative_share_pct, 1) AS cumulative_share_pct
FROM ranked
WHERE rnk <= 10
ORDER BY rnk;

/* 7B. Seller concentration: revenue share by seller decile (1 = top 10% of sellers) */
WITH seller_rev AS (
    SELECT seller_id, SUM(price) AS revenue
    FROM vw_sales_items
    GROUP BY seller_id
), grouped AS (
    SELECT seller_id, revenue,
           NTILE(10) OVER (ORDER BY revenue DESC, seller_id) AS decile
    FROM seller_rev
)
SELECT decile,
       COUNT(*)                                                 AS sellers,
       ROUND(SUM(revenue), 2)                                   AS revenue,
       ROUND(100.0 * SUM(revenue) / SUM(SUM(revenue)) OVER (), 1) AS share_pct
FROM grouped
GROUP BY decile
ORDER BY decile;

/* 7C. How many sellers generate 80% of revenue? */
WITH seller_rev AS (
    SELECT seller_id, SUM(price) AS revenue
    FROM vw_sales_items
    GROUP BY seller_id
), running AS (
    SELECT seller_id,
           100.0 * SUM(revenue) OVER (ORDER BY revenue DESC, seller_id) / SUM(revenue) OVER () AS cum_pct
    FROM seller_rev
)
SELECT COUNT(*) + 1                          AS sellers_needed_for_80pct_revenue,
       (SELECT COUNT(*) FROM seller_rev)     AS total_active_sellers
FROM running
WHERE cum_pct < 80;

/* 7D. Top 5 seller states */
SELECT seller_state,
       COUNT(DISTINCT seller_id)  AS sellers,
       ROUND(SUM(price), 2)       AS revenue,
       ROUND(100.0 * SUM(price) / SUM(SUM(price)) OVER (), 1) AS share_pct
FROM vw_sales_items
GROUP BY seller_state
ORDER BY revenue DESC
LIMIT 5;

/* 7E. Customer purchasing pattern: one-time vs repeat customers */
WITH cust AS (
    SELECT customer_unique_id,
           COUNT(DISTINCT order_id) AS orders,
           SUM(price)               AS spend
    FROM vw_sales_items
    GROUP BY customer_unique_id
)
SELECT CASE WHEN orders = 1 THEN '1 order'
            WHEN orders = 2 THEN '2 orders'
            ELSE '3+ orders' END                                  AS segment,
       COUNT(*)                                                    AS customers,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)          AS pct_of_customers,
       ROUND(SUM(spend), 2)                                        AS revenue,
       ROUND(100.0 * SUM(spend) / SUM(SUM(spend)) OVER (), 1)      AS pct_of_revenue,
       ROUND(AVG(spend), 2)                                        AS avg_spend_per_customer
FROM cust
GROUP BY CASE WHEN orders = 1 THEN '1 order'
              WHEN orders = 2 THEN '2 orders'
              ELSE '3+ orders' END
ORDER BY MIN(orders);

/* 7F. Top 10 customer states */
SELECT customer_state,
       COUNT(DISTINCT customer_unique_id)                       AS customers,
       COUNT(DISTINCT order_id)                                 AS orders,
       ROUND(SUM(price), 2)                                     AS revenue,
       ROUND(100.0 * SUM(price) / SUM(SUM(price)) OVER (), 1)   AS share_pct,
       ROUND(SUM(price) / COUNT(DISTINCT order_id), 2)          AS avg_order_value
FROM vw_sales_items
GROUP BY customer_state
ORDER BY revenue DESC
LIMIT 10;