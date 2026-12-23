
select * from product_category_name_translation;


select table_name, column_name, data_type
from information_schema.columns
where table_schema ='public';

select 'order' as Table_Name, count(*) as Total_Rows from olist_orders_dataset
union all
select 'order_items', count(*) from olist_order_items_dataset
UNION ALL
SELECT 'order_items', COUNT(*) FROM olist_order_items_dataset
UNION ALL
SELECT 'payments', COUNT(*) FROM olist_order_payments_dataset
UNION ALL
SELECT 'reviews', COUNT(*) FROM olist_order_reviews_dataset
UNION ALL
SELECT 'products', COUNT(*) FROM olist_products_dataset
UNION ALL
SELECT 'sellers', COUNT(*) FROM olist_sellers_dataset
UNION ALL
SELECT 'geolocation', COUNT(*) FROM olist_geolocation_dataset
UNION ALL
SELECT 'category_translation', COUNT(*) FROM product_category_name_translation;




select count(distinct(customer_unique_id)) from olist_customers_dataset limit 10;


select * from olist_orders_dataset limit 2;
select count(*) as total_rows,
count(*) filter (where order_id is null) as missing_order_id,
count(*) filter (where customer_id is null) as missing_customer_id,
count(*) filter (where order_status is null) as missing_order_status,
count(*) filter (where order_purchase_timestamp is null) as missing_order_purchase_timestamp,
count(*) filter (where order_approved_at is null) as missing_order_approved_at,
count(*) filter (where order_delivered_carrier_date is null) as missing_odcarrier_d,
count(*) filter (where order_delivered_customer_date is null) as missing_odcustomer_d,
count(*) filter (where order_estimated_delivery_date is null) as missing_oedeliverydate
from olist_orders_dataset;


SELECT
COUNT(*) AS total_rows,
COUNT(*) FILTER (WHERE product_id IS NULL) AS missing_product_id,
COUNT(*) FILTER (WHERE seller_id IS NULL) AS missing_seller_id,
COUNT(*) FILTER (WHERE price IS NULL) AS missing_price,
COUNT(*) FILTER (WHERE freight_value IS NULL) AS missing_freight
FROM olist_order_items_dataset;

-- checking order status distribution
select order_status, count(*) from olist_orders_dataset group by order_status;

-- validate delivery timestamps

select count(*)
 as invalid_delevery_records
 from olist_orders_dataset
 where order_delivered_customer_date < order_delivered_carrier_date 
 or order_delivered_carrier_date < order_purchase_timestamp;


 -- check duplicate pk
 
 
 select order_id, count(*) as record_count
 from olist_orders_dataset
 group by order_id
 having count(*)>1;


-- order summary view 

create or replace view vw_order_summary as 
with item_summary as (

		select 
			order_id,
			count(*) as total_items,
			count(distinct product_id) as unique_products,
			count(distinct seller_id) as unique_seller,
			sum(price) as item_revenue,
			sum(freight_value) as total_freight

		FROM olist_order_items_dataset
		GROUP by order_id
),

payment_summary AS (

-- Aggregate payment records at order level
	SELECT
		order_id,
		SUM(payment_value) AS total_payment,
		COUNT(*) AS payment_records,

	STRING_AGG(
	DISTINCT payment_type,
	', ' ORDER BY payment_type
	) AS payment_methods

FROM olist_order_payments_dataset
GROUP BY order_id

),


review_summary AS (

-- Aggregate reviews at order level
SELECT
order_id,
ROUND( AVG(review_score),2) AS avg_review_score,
COUNT(*) AS total_reviews

FROM olist_order_reviews_dataset
GROUP BY order_id ),



orders_cleaned AS (

-- Convert TEXT date columns into TIMESTAMP
SELECT
order_id,
customer_id,
order_status,

NULLIF(order_purchase_timestamp, '') :: TIMESTAMP
AS order_purchase_timestamp,

NULLIF(order_approved_at, '') :: TIMESTAMP
AS order_approved_at,

NULLIF(order_delivered_carrier_date, '') :: TIMESTAMP
AS order_delivered_carrier_date,

NULLIF(order_delivered_customer_date, '') :: TIMESTAMP
AS order_delivered_customer_date,

NULLIF(order_estimated_delivery_date, '') :: TIMESTAMP
AS order_estimated_delivery_date

FROM olist_orders_dataset

)


SELECT
-- Order information
o.order_id,
o.customer_id,

-- customer information
c.customer_unique_id,
c.customer_city,
c.customer_state,

-- order status and date 
o.order_status,
o.order_purchase_timestamp,
o.order_approved_at,
o.order_delivered_carrier_date,
o.order_delivered_customer_date,
o.order_estimated_delivery_date,

-- Item information
COALESCE(i.total_items, 0) AS total_items,
COALESCE(i.unique_products, 0) AS unique_products,
COALESCE(i.unique_seller, 0) AS unique_sellers,

-- Revenue and freight
COALESCE(i.item_revenue, 0) AS item_revenue,
COALESCE(i.total_freight, 0) AS total_freight,

COALESCE (i.item_revenue,0) +
COALESCE(i.total_freight,0) AS order_value,

-- Payment information
p. total_payment,
p.payment_records,
p.payment_methods,

-- Review information
r .avg_review_score,
COALESCE(r. total_reviews, 0) AS total_reviews,

-- Delivery performance classification
CASE
WHEN o. order_status <> 'delivered'
THEN 'Not Delivered'

WHEN o.order_delivered_customer_date IS NULL
OR o.order_estimated_delivery_date IS NULL
THEN 'Delivery Date Missing'

WHEN o.order_delivered_customer_date
<= o.order_estimated_delivery_date
THEN 'On Time'

ELSE 'Late'
END AS delivery_status,


-- Calculate delivery time in days


CASE
WHEN o. order_status = 'delivered'
AND o.order_delivered_customer_date IS NOT NULL
AND o.order_purchase_timestamp IS NOT NULL
AND o.order_delivered_customer_date >= o.order_purchase_timestamp
AND (
o.order_delivered_carrier_date IS NULL
OR o.order_delivered_carrier_date >= o.order_purchase_timestamp )

AND (
o.order_delivered_carrier_date IS NULL
OR o.order_delivered_customer_date >= o.order_delivered_carrier_date

)

THEN ROUND (
(

EXTRACT (
EPOCH FROM (
o.order_delivered_customer_date
- o.order_purchase_timestamp )

) / 86400.0
) :: NUMERIC, 2

)

ELSE NULL
END AS delivery_days



FROM orders_cleaned o

LEFT JOIN olist_customers_dataset c
ON o.customer_id = c.customer_id

LEFT JOIN item_summary i
ON o.order_id = i.order_id

LEFT JOIN payment_summary p
ON o.order_id = p.order_id

LEFT JOIN review_summary r
ON o.order_id = r.order_id;


select count(*) AS total_rows,
COUNT(DISTINCT order_id) as unique_orders
FROM vw_order_summary;

select * from vw_order_summary limit 10;