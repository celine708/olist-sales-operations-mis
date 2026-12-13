USE olist_mis;

/* 6A. Monthly sales trend with month-over-month growth.
   Only Jan 2017 - Aug 2018 are used: the months outside that range are nearly empty. */
WITH monthly AS (
    SELECT order_month,
           COUNT(DISTINCT order_id) AS orders,
           SUM(price)               AS revenue
    FROM vw_sales_items
    WHERE order_month BETWEEN '2017-01' AND '2018-08'
    GROUP BY order_month
)
SELECT order_month,
       orders,
       ROUND(revenue, 2)                AS revenue,
       ROUND(revenue / orders, 2)       AS avg_order_value,
       ROUND(100 * (revenue - LAG(revenue) OVER (ORDER BY order_month))
                 / LAG(revenue) OVER (ORDER BY order_month), 1) AS mom_growth_pct
FROM monthly
ORDER BY order_month;

/* 6B. Top 10 product categories by revenue, with share and cumulative share */
WITH cat AS (
    SELECT category_english,
           COUNT(DISTINCT order_id) AS orders,
           COUNT(*)                 AS items_sold,
           SUM(price)               AS revenue,
           AVG(price)               AS avg_item_price
    FROM vw_sales_items
    GROUP BY category_english
), ranked AS (
    SELECT category_english, orders, items_sold, revenue, avg_item_price,
           RANK() OVER (ORDER BY revenue DESC)                                   AS rnk,
           100 * revenue / SUM(revenue) OVER ()                                  AS share_pct,
           100 * SUM(revenue) OVER (ORDER BY revenue DESC) / SUM(revenue) OVER () AS cumulative_share_pct
    FROM cat
)
SELECT rnk AS `rank`, category_english, orders, items_sold,
       ROUND(revenue, 2)              AS revenue,
       ROUND(avg_item_price, 2)       AS avg_item_price,
       ROUND(share_pct, 1)            AS share_pct,
       ROUND(cumulative_share_pct, 1) AS cumulative_share_pct
FROM ranked
WHERE rnk <= 10
ORDER BY rnk;

/* 6C. Top 10 individual products by revenue */
SELECT product_id,
       category_english,
       COUNT(*)              AS units_sold,
       ROUND(SUM(price), 2)  AS revenue,
       ROUND(AVG(price), 2)  AS avg_price
FROM vw_sales_items
GROUP BY product_id, category_english
ORDER BY revenue DESC
LIMIT 10;