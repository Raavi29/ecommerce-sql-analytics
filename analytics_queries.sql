-- Data Engineering Assignment 1 — analytics queries
-- Representative answers covering the advanced SQL the brief lists: aggregation,
-- joins, subqueries, CTEs, window functions. SQLite dialect.
-- Revenue of a line item = products.price * order_items.quantity.

-- Q1. Monthly revenue with month-over-month growth % (window LAG).
WITH monthly AS (
    SELECT strftime('%Y-%m', o.order_date) AS month,
           SUM(p.price * oi.quantity)      AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    JOIN products p     ON p.product_id = oi.product_id
    GROUP BY month
)
SELECT month, revenue,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
             / LAG(revenue) OVER (ORDER BY month), 1) AS mom_growth_pct
FROM monthly
ORDER BY month;

-- Q2. Top product by revenue in each category (window RANK).
WITH product_rev AS (
    SELECT p.category_id, p.name,
           SUM(p.price * oi.quantity) AS revenue,
           RANK() OVER (PARTITION BY p.category_id
                        ORDER BY SUM(p.price * oi.quantity) DESC) AS rnk
    FROM products p
    JOIN order_items oi ON oi.product_id = p.product_id
    GROUP BY p.product_id
)
SELECT category_id, name, revenue FROM product_rev WHERE rnk = 1;

-- Q3. Customer Lifetime Value (CLV) with a simple tier.
SELECT c.name,
       SUM(p.price * oi.quantity) AS clv,
       CASE WHEN SUM(p.price * oi.quantity) >= 60000 THEN 'High'
            WHEN SUM(p.price * oi.quantity) >= 20000 THEN 'Medium'
            ELSE 'Low' END AS tier
FROM customers c
JOIN orders o       ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p     ON p.product_id = oi.product_id
GROUP BY c.customer_id
ORDER BY clv DESC;

-- Q4. Customers who spend above their own state's average (correlated subquery).
WITH spend AS (
    SELECT c.customer_id, c.name, c.state,
           SUM(p.price * oi.quantity) AS total
    FROM customers c
    JOIN orders o       ON o.customer_id = c.customer_id
    JOIN order_items oi ON oi.order_id = o.order_id
    JOIN products p     ON p.product_id = oi.product_id
    GROUP BY c.customer_id
)
SELECT name, state, total
FROM spend s
WHERE total > (SELECT AVG(total) FROM spend s2 WHERE s2.state = s.state);

-- Q5. Category hierarchy via recursive CTE (path from root to leaf).
WITH RECURSIVE tree(category_id, name, path, depth) AS (
    SELECT category_id, name, name, 0
    FROM categories WHERE parent_id IS NULL
    UNION ALL
    SELECT c.category_id, c.name, t.path || ' > ' || c.name, t.depth + 1
    FROM categories c JOIN tree t ON c.parent_id = t.category_id
)
SELECT path, depth FROM tree ORDER BY path;

-- Q6. 7-day moving average of daily order count (window frame).
WITH daily AS (
    SELECT order_date, COUNT(*) AS orders_count
    FROM orders GROUP BY order_date
)
SELECT order_date, orders_count,
       ROUND(AVG(orders_count) OVER (ORDER BY order_date
             ROWS BETWEEN 6 PRECEDING AND CURRENT ROW), 2) AS moving_avg_7d
FROM daily ORDER BY order_date;

-- Q7. Gap in days between a customer's consecutive orders (LAG).
SELECT c.name, o.order_date,
       julianday(o.order_date)
       - julianday(LAG(o.order_date) OVER (PARTITION BY c.customer_id
                                           ORDER BY o.order_date)) AS days_since_prev
FROM orders o JOIN customers c ON c.customer_id = o.customer_id
ORDER BY c.name, o.order_date;

-- Q8. Running revenue total and each month's % contribution (window SUM).
WITH monthly AS (
    SELECT strftime('%Y-%m', o.order_date) AS month,
           SUM(p.price * oi.quantity) AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    JOIN products p     ON p.product_id = oi.product_id
    GROUP BY month
)
SELECT month, revenue,
       SUM(revenue) OVER (ORDER BY month) AS running_total,
       ROUND(100.0 * revenue / SUM(revenue) OVER (), 1) AS pct_of_total
FROM monthly ORDER BY month;
