-- product summary view 

-- product summary view

CREATE OR REPLACE VIEW vw_product_summary AS

SELECT
-- Order item information
oi.order_id,
oi.order_item_id,

-- Customer information
o.customer_id,
c.customer_unique_id,
c.customer_city,
c.customer_state,

-- Order information
o.order_status,

NULLIF(o.order_purchase_timestamp, '') :: TIMESTAMP
AS order_purchase_timestamp,

NULLIF(o.order_delivered_customer_date, '') :: TIMESTAMP
AS order_delivered_customer_date,

NULLIF(o.order_estimated_delivery_date, '') :: TIMESTAMP
AS order_estimated_delivery_date,

-- Product information
oi.product_id,
p.product_category_name,

COALESCE(
t.product_category_name_english,
p.product_category_name,
'Unknown'
) AS category_name,

p.product_weight_g,
p.product_length_cm,
p.product_height_cm,
p.product_width_cm,

-- Seller information
oi.seller_id,
s.seller_city,
s.seller_state,

-- Revenue and freight information
oi.price,
oi.freight_value

FROM olist_order_items_dataset oi

INNER JOIN olist_orders_dataset o
ON oi.order_id = o.order_id

LEFT JOIN olist_customers_dataset c
ON o.customer_id = c.customer_id

LEFT JOIN olist_products_dataset p
ON oi.product_id = p.product_id

LEFT JOIN product_category_name_translation t
ON p.product_category_name = t.product_category_name

LEFT JOIN olist_sellers_dataset s
ON oi.seller_id = s.seller_id;



select * from vw_product_summary;

select 
category_name,
COUNT(*) As total_items
from vw_product_summary
where category_name ='Unknown'
group by category_name
order by total_items DESC;





-- KPI

SELECT

COUNT(*) AS delivered_orders,

COUNT(DISTINCT customer_unique_id) AS unique_customers,

ROUND((SUM(item_revenue)) ::NUMERIC, 2) AS total_revenue,

ROUND((SUM(item_revenue)
/
NULLIF(COUNT(*), 0)
) :: NUMERIC, 2
) AS average_order_value,

ROUND(
(AVG(total_freight) ) :: NUMERIC, 2
) AS average_freight_per_order,

ROUND(
(AVG(avg_review_score)) :: NUMERIC, 2
) AS average_review_score

FROM vw_order_summary WHERE order_status = 'delivered';

