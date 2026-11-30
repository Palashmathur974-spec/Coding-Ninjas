# Create database and tables

CREATE  DATABASE ecommerce_project;
use ecommerce_project;

CREATE TABLE customers(
customer_id INT PRIMARY KEY,
customer_name VARCHAR(100),
city VARCHAR(50),
country VARCHAR(50),
signup_date DATE
);

CREATE TABLE products(
product_id INT PRIMARY KEY,
product_name VARCHAR(100),
category VARCHAR(50),
price DECIMAL(10,2)
);

CREATE TABLE orders(
order_id INT PRIMARY KEY,
customer_id INT,
order_date DATE,
status VARCHAR(30),
FOREIGN KEY(Customer_id)
REFERENCES customers(customer_id)
);

CREATE TABLE order_items(
item_id INT PRIMARY KEY,
order_id INT,
product_id INT,
quantity INT,
unit_price DECIMAL(10,2),
FOREIGN KEY(order_id)
REFERENCES orders(order_id),
FOREIGN KEY (product_id)
REFERENCES products(product_id)
);

INSERT INTO customers VALUES
(1, 'Rahul Sharma', 'Jaipur', 'India', '2025-01-10'),
(2, 'Priya Verma', 'Delhi', 'India', '2025-02-15'),
(3, 'Amit Singh', 'Mumbai', 'India', '2025-03-20'),
(4, 'Neha Gupta', 'Jaipur', 'India', '2025-04-05'),
(5, 'Rohit Kumar', 'Pune', 'India', '2025-05-12'),
(6, 'Sneha Jain', 'Delhi', 'India', '2025-06-18'),
(7, 'Vikas Mehta', 'Mumbai', 'India', '2025-07-22'),
(8, 'Anjali Rao', 'Bangalore', 'India', '2025-08-10');

INSERT INTO products VALUES
(101, 'Laptop', 'Electronics', 55000),
(102, 'Mobile', 'Electronics', 25000),
(103, 'Headphones', 'Accessories', 2000),
(104, 'Keyboard', 'Accessories', 1500),
(105, 'Office Chair', 'Furniture', 8000),
(106, 'Desk', 'Furniture', 12000),
(107, 'Smart Watch', 'Electronics', 5000),
(108, 'Mouse', 'Accessories', 800);

INSERT INTO orders VALUES
(1001, 1, '2025-01-15', 'Delivered'),
(1002, 2, '2025-01-20', 'Delivered'),
(1003, 3, '2025-02-10', 'Delivered'),
(1004, 1, '2025-02-15', 'Delivered'),
(1005, 4, '2025-03-05', 'Cancelled'),
(1006, 5, '2025-03-12', 'Delivered'),
(1007, 6, '2025-04-18', 'Delivered'),
(1008, 7, '2025-04-25', 'Pending'),
(1009, 8, '2025-05-10', 'Delivered'),
(1010, 2, '2025-05-15', 'Delivered'),
(1011, 3, '2025-06-20', 'Delivered'),
(1012, 5, '2025-06-25', 'Delivered');

INSERT INTO order_items VALUES
(1, 1001, 101, 1, 55000),
(2, 1001, 103, 2, 2000),
(3, 1002, 102, 1, 25000),
(4, 1002, 104, 2, 1500),
(5, 1003, 105, 1, 8000),
(6, 1003, 108, 2, 800),
(7, 1004, 107, 2, 5000),
(8, 1005, 106, 1, 12000),
(9, 1006, 101, 1, 55000),
(10, 1006, 108, 3, 800),
(11, 1007, 103, 3, 2000),
(12, 1007, 104, 2, 1500),
(13, 1008, 102, 1, 25000),
(14, 1009, 106, 1, 12000),
(15, 1009, 107, 1, 5000),
(16, 1010, 102, 2, 25000),
(17, 1011, 105, 2, 8000),
(18, 1011, 103, 1, 2000),
(19, 1012, 101, 1, 55000),
(20, 1012, 104, 3, 1500);

# display all customers
SELECT * FROM customers;

# find customers from jaipur
SELECT *
FROM customers
WHERE city = 'Jaipur';

# find the total numbers of orders
SELECT COUNT(*) AS total_orders
FROM orders;

# find all delivered orders
SELECT *
FROM orders
WHERE status = 'Delivered';

# find total revenue
SELECT
    SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.status = 'Delivered';

# find category-wise revenue
SELECT
    p.category,
    SUM(oi.quantity * oi.unit_price) AS revenue
FROM products p
JOIN order_items oi
    ON p.product_id = oi.product_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.status = 'Delivered'
GROUP BY p.category
ORDER BY revenue DESC;

# find the top 5 customers by revenue
SELECT
    c.customer_name,
    SUM(oi.quantity * oi.unit_price) AS revenue
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.status = 'Delivered'
GROUP BY c.customer_id, c.customer_name
ORDER BY revenue DESC
LIMIT 5;

# find customers who placed more than one order.
SELECT
    c.customer_name,
    COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(o.order_id) > 1;

#find the highest-revenue product in each category
WITH product_sales AS (
    SELECT
        p.category,
        p.product_name,
        SUM(oi.quantity * oi.unit_price) AS revenue
    FROM products p
    JOIN order_items oi
        ON p.product_id = oi.product_id
    JOIN orders o
        ON oi.order_id = o.order_id
    WHERE o.status = 'Delivered'
    GROUP BY p.category, p.product_id, p.product_name
),
ranked_products AS (
    SELECT *,
        DENSE_RANK() OVER (
            PARTITION BY category
            ORDER BY revenue DESC
        ) AS product_rank
    FROM product_sales
)
SELECT *
FROM ranked_products
WHERE product_rank = 1;

# Calculate monthly revenue.
SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS month,
    SUM(oi.quantity * oi.unit_price) AS monthly_revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.status = 'Delivered'
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY month;

#Find each customer's total spending and rank them.
WITH customer_revenue AS (
    SELECT
        c.customer_name,
        SUM(oi.quantity * oi.unit_price) AS total_spending
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.status = 'Delivered'
    GROUP BY c.customer_id, c.customer_name
)
SELECT *,
    DENSE_RANK() OVER (
        ORDER BY total_spending DESC
    ) AS customer_rank
FROM customer_revenue;

#Find month-over-month revenue growth.
WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(o.order_date, '%Y-%m') AS month,
        SUM(oi.quantity * oi.unit_price) AS revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.status = 'Delivered'
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
),
sales_comparison AS (
    SELECT *,
        LAG(revenue) OVER (
            ORDER BY month
        ) AS previous_month_revenue
    FROM monthly_sales
)
SELECT
    month,
    revenue,
    previous_month_revenue,
    ROUND(
        (revenue - previous_month_revenue)
        / NULLIF(previous_month_revenue, 0) * 100,
        2
    ) AS growth_percentage
FROM sales_comparison;