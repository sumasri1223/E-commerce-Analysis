USE ecommerce;

select * from olist_orders;
select * from olist_order_items;
select * from olist_products;
select * from olist_geolocation;
select * from olist_sellers;
select * from olist_customers;
select * from olist_order_reviews;
select * from olist_order_payments;
select * from product_category_name_translation;

-- Q1. Weekday vs Weekend (order_purchase_timestamp) Payment Statistics

DELIMITER //
CREATE PROCEDURE PAYMENT_STATS()
BEGIN
	SELECT CASE WHEN DAYOFWEEK(o.order_purchase_timestamp) IN (1, 7) THEN 'Weekend'
			ELSE 'Weekday'
		END AS Day_type,
		COUNT(DISTINCT o.order_id) as Total_orders,
		COUNT(p.payment_value) as Total_payments,
		SUM(p.payment_value) as Total_payment_value,
		AVG(p.payment_value) as Avg_payment_value,
        Max(p.payment_value) as Maximum_payment_value
	FROM 
		olist_orders o
	JOIN
		olist_order_payments p 
	ON 
		o.order_id = p.order_id
	GROUP BY
		Day_type;
END //
DELIMITER ;

CALL payment_stats();

-- Q2. Number of orders with review score 5 and payment type as credit card

select * from olist_order_reviews;
select * from olist_order_payments;

DELIMITER //
CREATE PROCEDURE COUNT_OF_ORDERS()
BEGIN
	SELECT COUNT(DISTINCT o.order_id) AS NoOfOrders
	FROM 
		olist_order_payments p
	JOIN
		olist_orders o
	ON
		p.order_id = o.order_id
	JOIN 
		olist_order_reviews r
	ON
		o.order_id = r.order_id
	WHERE
		p.payment_type = 'credit_card' AND r.review_score = 5;
END //
DELIMITER ;

CALL COUNT_OF_ORDERS();

-- Q3. Average number of days taken for order_delivered_customer_date for pet_shop

Delimiter //
CREATE PROCEDURE AVERAGE_DELIVERY()
BEGIN
	SELECT  ROUND(AVG(DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp)),0) AS Average_Delivery_In_Days
	FROM
		olist_products p
	JOIN 
		olist_order_items i
	ON
		p.product_id = i.product_id
	JOIN
		olist_orders o
	ON
		i.order_id = o.order_id
	WHERE 
		o.order_delivered_customer_date IS NOT NULL AND p.product_category_name = 'pet_shop';
END //
Delimiter ;

CALL AVERAGE_DELIVERY();

-- Q4. Average price and payment values from customers of sao paulo city

Delimiter //
CREATE PROCEDURE CITY_AVERAGE()
BEGIN
	SELECT  c.customer_id,
			c.customer_city, 
			ROUND(p.payment_value, 3) AS payment_price,
            ROUND(AVG(p.payment_value) OVER (PARTITION BY customer_city), 3) AS average_price
	FROM 
		olist_customers c
	JOIN
		olist_orders o
	ON 
		c.customer_id = o.customer_id
	JOIN 
		olist_order_payments p
	ON
		o.order_id = p.order_id
	WHERE
		customer_city = 'sao paulo';

END //
DELIMITER ;

CALL CITY_AVERAGE();

-- Q5. Relationship between shipping days (order_delivered_customer_date - order_purchase_timestamp) Vs review scores.

Delimiter //
CREATE PROCEDURE ShipReviewRelationship()
BEGIN
	SELECT 
		r.review_score,
		COUNT(o.order_id) AS total_orders,
		AVG(DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp)) AS avg_shipping_days,
		MIN(DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp)) AS min_shipping_days,
		MAX(DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp)) AS max_shipping_days
	FROM 
		olist_orders o
	JOIN 
		olist_order_reviews r 
	ON 
		o.order_id = r.order_id
	WHERE 
		o.order_status = 'delivered'
		AND 
        o.order_delivered_customer_date IS NOT NULL
	GROUP BY 
		r.review_score
	ORDER BY 
		r.review_score DESC;
        
END //
DELIMITER ;

CALL ShipReviewRelationship();