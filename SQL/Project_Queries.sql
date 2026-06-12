USE Brazilian_Ecommerce;

-- min and max date registred within our database
SELECT MIN(order_delivered_customer_date),MAX(order_delivered_customer_date)
FROM orders
WHERE order_status = 'delivered';

-- Revenue per month within the period of time between first and last order delivered
DROP VIEW IF EXISTS Revenue_month;
CREATE VIEW Revenue_month AS
SELECT
  DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
  ROUND(SUM(p.payment_value),0) AS revenue
FROM payments AS p
JOIN orders AS o ON p.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY month
ORDER BY month;

-- Total revenue within the period of time between first and last order delivered
DROP VIEW IF EXISTS total_revenue;
CREATE VIEW total_revenue AS
SELECT ROUND(SUM(payment_value),0)
FROM payments 
WHERE order_id IN(
				SELECT order_id
				FROM orders
				WHERE order_status = 'delivered' 
                AND order_delivered_customer_date >= '2017-01-01');				
   
-- total customers who have interacted with the platform in a specific period
DROP VIEW IF EXISTS total_customers;
CREATE VIEW total_customers AS
SELECT COUNT(DISTINCT c.customer_unique_id) AS total_customers
FROM customers AS c
JOIN orders AS o ON c.customer_id = o.customer_id
WHERE o.order_delivered_customer_date >= '2017-01-01';
   
-- Table of customer segments
DROP VIEW IF EXISTS customer_segments;
CREATE VIEW customer_segments AS
WITH customer_orders AS (
    SELECT 
        c.customer_unique_id, 
        COUNT(o.order_id) AS total_orders
    FROM orders o
    INNER JOIN customers c ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date >= '2017-01-01'
    GROUP BY c.customer_unique_id
)
SELECT 
    CASE 
        WHEN total_orders > 1 THEN 'Repeat Customers'
        ELSE 'One time customer'
    END AS Customer_type,
    COUNT(*) AS Customer_count
FROM customer_orders
GROUP BY 
    CASE 
        WHEN total_orders > 1 THEN 'Repeat Customers'
        ELSE 'One time customer'
    END;
        
-- Category segments

DROP VIEW IF EXISTS Category_segments;
CREATE VIEW Category_segments AS
WITH category_counts AS (
    SELECT 
        p.product_category_name AS category_name,
        COUNT(DISTINCT o.order_id) AS total_orders,
        ROW_NUMBER() OVER (ORDER BY COUNT(*) DESC) AS ranking
    FROM products AS p
    INNER JOIN items AS i ON p.product_id = i.product_id
    INNER JOIN orders AS o ON o.order_id = i.order_id
    WHERE p.product_category_name IS NOT NULL AND o.order_status = 'delivered' AND o.order_delivered_customer_date >= '2017-01-01'
    GROUP BY p.product_category_name
)
SELECT 
    CASE 
        WHEN ranking <= 5 THEN category_name
        ELSE 'others'
    END AS "Category name",
    SUM(total_orders) AS Orders
FROM category_counts 
GROUP BY 
    CASE 
        WHEN ranking <= 5 THEN category_name
        ELSE 'others'
    END
ORDER BY Orders DESC;

-- Customers who have bought more than one time

SELECT c.customer_unique_id, COUNT(*)
FROM customers AS c
INNER JOIN orders AS o ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date >= '2017-01-01'
GROUP BY c.customer_unique_id
HAVING COUNT(o.order_id) > 1
ORDER BY COUNT(*) DESC;

-- Frequency of customers who have bought more than one time
DROP VIEW IF EXISTS Frequency_of_customers;
CREATE VIEW Frequency_of_customers AS
WITH customer_boughts AS (
SELECT c.customer_unique_id, COUNT(*) AS total_orders
FROM customers AS c
RIGHT JOIN orders AS o ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date >= '2017-01-01'
GROUP BY c.customer_unique_id
HAVING COUNT(o.order_id) > 1
)
SELECT total_orders AS 'Quantity bought',
	   COUNT(*) AS 'Number of clients'
FROM customer_boughts
GROUP BY total_orders
ORDER BY total_orders;

-- Table clients with two orders

DROP VIEW IF EXISTS clients_with_two_orders;
CREATE VIEW clients_with_two_orders AS 
WITH clients_with_two_orders AS (
    SELECT c.customer_unique_id
    FROM customers AS c
    INNER JOIN orders AS o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date >= '2017-01-01'
    GROUP BY c.customer_unique_id
    HAVING COUNT(o.order_id) = 2
)
SELECT 
    c.customer_unique_id,
    o.order_id,
    o.order_purchase_timestamp
FROM customers AS c
INNER JOIN orders AS o ON c.customer_id = o.customer_id
INNER JOIN clients_with_two_orders AS cwto ON c.customer_unique_id = cwto.customer_unique_id
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date >= '2017-01-01'
ORDER BY c.customer_unique_id, o.order_purchase_timestamp;

-- Table day between first and second purchase (Time to second pusrchase)
DROP VIEW IF EXISTS Days_between_purchases;
CREATE VIEW Days_between_purchases AS 
SELECT 
    c1.customer_unique_id,
    c1.order_purchase_timestamp AS First_purchase,
    c2.order_purchase_timestamp AS Second_purchase,
    DATEDIFF(c2.order_purchase_timestamp, c1.order_purchase_timestamp) AS Days
FROM clients_with_two_orders AS c1
INNER JOIN clients_with_two_orders AS c2 ON c1.customer_unique_id = c2.customer_unique_id
WHERE c2.order_purchase_timestamp > c1.order_purchase_timestamp AND DATEDIFF(c2.order_purchase_timestamp, c1.order_purchase_timestamp) > 0;

DROP VIEW IF EXISTS Days_distribution;
CREATE VIEW Days_distribution AS
SELECT
    Days,
    COUNT(*) AS Num_Customers
FROM Days_between_purchases
GROUP BY Days;


-- precio ticket por top5 categoria y resto

DROP VIEW IF EXISTS gasto_por_categoria;
CREATE VIEW gasto_por_categoria AS
WITH top5_categories AS (
	SELECT p.product_category_name,
    ROW_NUMBER() OVER(ORDER BY COUNT(*) DESC ) AS ranking
		FROM products AS P
			INNER JOIN items AS i ON i.product_id = p.product_id
            INNER JOIN orders AS o ON o.order_id = i.order_id
	WHERE  p.product_category_name IS NOT NULL AND o.order_status = 'delivered'
		   AND o.order_delivered_customer_date >= '2017-01-01'
	GROUP BY p.product_category_name)
    
SELECT
	i.order_id,
	CASE
		WHEN top.ranking <= 5 THEN p.product_category_name
	ELSE 'Others'
	END AS 'category name',
	SUM(i.price) AS price_product
FROM items AS i
	INNER JOIN products AS p ON i.product_id = p.product_id
    INNER JOIN orders AS o ON o.order_id = i.order_id
    INNER JOIN top5_categories AS top ON top.product_category_name = p.product_category_name
    WHERE o.order_status = 'delivered'
		  AND o.order_delivered_customer_date >= '2017-01-01'
GROUP BY i.order_id,
		 CASE
			WHEN top.ranking <= 5 THEN p.product_category_name
		 ELSE 'Others'
		 END;        
         
-- numero de clientes que compraron hace menos de cuatro meses
SELECT COUNT(*) AS Clientes_purchased_four_month_ago
FROM (
    SELECT c.customer_unique_id
    FROM customers c
    INNER JOIN orders o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date BETWEEN '2018-07-17' AND '2018-10-17'
    GROUP BY c.customer_unique_id
    HAVING COUNT(o.order_id) = 1
) AS subquery;

SELECT COUNT(DISTINCT customer_unique_id) AS Clientes_purchase_four_month_ago 
FROM customers AS c 
INNER JOIN orders AS o ON c.customer_id = o.customer_id 
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date BETWEEN '2018-07-17' AND '2018-10-17';