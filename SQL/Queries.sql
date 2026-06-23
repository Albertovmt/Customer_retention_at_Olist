USE Brazilian_Ecommerce;

-- NUMBER OF CUSTOMERS IN OLIST DB
SELECT COUNT(DISTINCT customer_unique_id) AS total_customers
FROM customers;

-- CUSTOMERS WHO HAVE RECEIVED THEIR ORDERS
SELECT COUNT(DISTINCT customer_unique_id) AS Customer_with_delivery
FROM customers AS c
LEFT JOIN orders AS o ON c.customer_id = o.customer_id
WHERE order_status = 'delivered';

-- TOTAL NUMER OF ORDERS
SELECT COUNT(*)
FROM orders
WHERE order_status = 'delivered';

-- GMV
SELECT SUM(i.price)
FROM items AS i
JOIN orders AS o ON i.order_id = o.order_id
WHERE order_status = 'delivered';

-- CUSTOMER PURCHASE BEHAVIOR
WITH customer_orders AS (
    SELECT 
        c.customer_unique_id, 
        COUNT(o.order_id) AS total_orders
    FROM orders o
    INNER JOIN customers c ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered' AND customer_state = 'SP'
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


-- SORTED CATEGORIES BY NUMBER OF ORDERS TO EACH CATEGORY WITHIN AN ORDER
SELECT p.product_category_name, COUNT(DISTINCT o.order_id) AS orders_per_category
FROM orders AS o
JOIN items AS i ON o.order_id = i.order_id
JOIN products AS p ON p.product_id = i.product_id
GROUP BY p.product_category_name
ORDER BY orders_per_category DESC
LIMIT 10;

-- MEDIAN PRICE TICKET BY CATEGORY
WITH spend_by_category AS (
    -- Customer spend by category within an order
    SELECT 
        o.order_id, 
        p.product_category_name AS categoria,
        SUM(i.price) AS gasto_total_pedido
    FROM orders AS o
    JOIN items AS i ON i.order_id = o.order_id
    JOIN products AS p ON p.product_id = i.product_id
    GROUP BY o.order_id, p.product_category_name
),
sorted_orders AS (
    SELECT 
        categoria,
        gasto_total_pedido,
        ROW_NUMBER() OVER (PARTITION BY categoria ORDER BY gasto_total_pedido) AS numero_fila,
        COUNT(*) OVER (PARTITION BY categoria) AS total_pedidos_categoria
    FROM pedidos_consolidados
)

SELECT 
    categoria,
    ROUND(AVG(gasto_total_pedido), 2) AS mediana_sql_real,
    total_pedidos_categoria AS volumen_de_pedidos
FROM pedidos_ordenados
WHERE numero_fila IN (
    FLOOR((total_pedidos_categoria + 1) / 2), 
    CEIL((total_pedidos_categoria + 1) / 2)
)
GROUP BY categoria, total_pedidos_categoria
ORDER BY volumen_de_pedidos DESC;

-- DAYS BETWEEN FIRST AND SECOND PURCHASE

WITH ordered_purchases AS 
	(
	SELECT 
		c.customer_unique_id AS customer, 
		o.order_purchase_timestamp AS date,
		ROW_NUMBER() OVER(PARTITION BY c.customer_unique_id ORDER BY o.order_purchase_timestamp) AS ranked_rows
	FROM customers AS c
	JOIN orders AS o ON c.customer_id = o.customer_id
    )
    
SELECT 
	op1.customer AS client,
	op1.ranked_rows AS purchase_number,
	op1.date AS firts_purchase,
	op2.date AS next_purchase,
	DATEDIFF(op2.date,op1.date ) AS days_between_purchases
FROM ordered_purchases AS op1
JOIN ordered_purchases AS op2 ON op2.customer = op1.customer
AND op2.ranked_rows = op1.ranked_rows + 1
WHERE op1.ranked_rows = 1 AND DATEDIFF(op2.date,op1.date ) >= 1;
    
-- MEDIAN NUMBER OF DAYS BETWEEN FIRST AND SECOND PURCHASE 

WITH ordered_purchases AS 
	(
	SELECT 
		c.customer_unique_id AS customer, 
		o.order_purchase_timestamp AS date,
		ROW_NUMBER() OVER(PARTITION BY c.customer_unique_id ORDER BY o.order_purchase_timestamp) AS ranked_rows
	FROM customers AS c
	JOIN orders AS o ON c.customer_id = o.customer_id
    ),
    
    days_between_purchases AS
    (
    SELECT 
		DATEDIFF(op2.date,op1.date ) AS days,
        ROW_NUMBER() OVER(ORDER BY DATEDIFF(op2.date,op1.date )) AS shorted_days,
        COUNT(*) OVER() AS total_orders
	FROM ordered_purchases AS op1
	JOIN ordered_purchases AS op2 ON op2.customer = op1.customer
	AND op2.ranked_rows = op1.ranked_rows + 1
	WHERE op1.ranked_rows = 1 AND DATEDIFF(op2.date,op1.date ) >= 1
    )

SELECT ROUND(AVG(days), 0) AS median
FROM days_between_purchases
WHERE shorted_days IN (FLOOR((total_orders + 1) / 2), CEIL((total_orders + 1) / 2));


-- NUMBER OF REPEAT CUSTOMERS
WITH number_of_purchases AS 
	(
	SELECT 
		customer_unique_id AS customer,
        COUNT(customer_id) AS numer_of_orders
	FROM customers
	GROUP BY customer_unique_id
    )

SELECT 
	COUNT(
		CASE 
			WHEN numer_of_orders = 1 THEN 'one time customer'
            ELSE 'repeat customers'
            END
		 )
FROM number_of_purchases;

-- CUSTOMER BEHAVIOR
WITH historial_clientes AS
	(
    SELECT 
		customer_unique_id AS customer,
        COUNT(customer_id) AS number_purchases
    FROM customers
    GROUP BY customer_unique_id
    )
    
    SELECT 
		SUM(CASE WHEN number_purchases = 1 THEN 1 ELSE 0 END) AS one_time_customer,
        SUM(CASE WHEN number_purchases > 1 THEN 1 ELSE 0 END) AS total_customers
	FROM historial_clientes;

-- TABLE CUSTOMER RETENTION FIRST PURCHASE
WITH ordered_purchases AS (
	SELECT 
		c.customer_unique_id AS customer, 
		o.order_purchase_timestamp AS date,
		ROW_NUMBER() OVER(PARTITION BY c.customer_unique_id ORDER BY o.order_purchase_timestamp) AS ranked_rows,
		COUNT(*) OVER(PARTITION BY c.customer_unique_id) AS total_orders
	FROM customers AS c
	JOIN orders AS o ON c.customer_id = o.customer_id
)
SELECT 
	op1.customer AS client,
	op1.total_orders,
	-- Si el cliente tiene segunda compra, calcula los días. Si no, deja NULL.
	DATEDIFF(op2.date, op1.date) AS days_to_second_purchase
FROM ordered_purchases AS op1
LEFT JOIN ordered_purchases AS op2 ON op2.customer = op1.customer 
   AND op2.ranked_rows = 2
WHERE op1.ranked_rows = 1;
