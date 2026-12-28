--checking Data types
select table_name,COLUMN_name,data_type
FROM information_schema.columns
WHERE table_schema='public';

select 'customers',COUNT(*) FROM olist_customers_dataset
UNION ALL
select 'geolocation',COUNT(*) FROM olist_geolocation_dataset
UNION ALL
select 'order_items',COUNT(*) FROM olist_order_items_dataset
UNION ALL
select 'order_payments',COUNT(*) FROM olist_order_payments_dataset
UNION ALL
select 'order_reviews',COUNT(*) FROM olist_order_reviews_dataset
UNION ALL
select 'orders',COUNT(*) FROM olist_orders_dataset
UNION ALL
select 'products',COUNT(*) FROM olist_products_dataset
UNION ALL
select 'sellers',COUNT(*) FROM olist_sellers_dataset
UNION ALL
select 'category_translation',COUNT(*) FROM product_category_name_translation;

select COUNT(DISTINCT(customer_unique_id)) FROM olist_customers_dataset;

--check missing VALUE

SELECT COUNT(*) AS TOTAL_ROWS,
COUNT(*) FILTER (WHERE ORDER_ID IS NULL) AS MISSING_ORDER_ID,
COUNT(*) FILTER (WHERE CUSTOMER_ID IS NULL) AS MISSING_CUSTOMER_ID, 
COUNT(*) FILTER (WHERE Order_status IS NULL) AS MISSING_Order_status,
COUNT(*) FILTER (WHERE order_purchase_timestamp IS NULL) AS MISSING_purchase_date,
COUNT(*) FILTER (WHERE ORDER_approved_at IS NULL) AS MISSING_approved_date, 
COUNT(*) FILTER (WHERE order_delivered_carrier_date IS NULL) AS MISSING_carrier_date, 
COUNT(*) FILTER (WHERE order_delivered_customer_date IS NULL) AS MISSING_CUSTOMER_date,
COUNT(*) FILTER (WHERE order_estimated_delivery_date IS NULL) AS MISSING_estimated_delivery_date 
FROM OLIST_ORDERS_DATASET;

SELECT COUNT(*) AS TOTAL_ROWS,
COUNT(*) FILTER (WHERE PRODUCT_ID IS NULL) AS MISSING_PRODUCT_ID,
COUNT(*) FILTER (WHERE SELLER_ID IS NULL) AS MISSING_SELLER_ID, 
COUNT(*) FILTER (WHERE PRICE IS NULL) AS MISSING_PRICE,
COUNT(*) FILTER (WHERE FREIGHT_VALUE IS NULL) AS MISSING_FREIGHT_VALUE
FROM OLIST_ORDER_ITEMS_DATASET;

--CHECK ORDER STATUS DISTRIBUTION

SELECT ORDER_STATUS,COUNT(*) FROM OLIST_ORDERS_DATASET GROUP BY ORDER_STATUS;

--VALIDATE DELIVERY TIMESTAMP

SELECT COUNT(*) AS INVALID_DELIVERY_RECORDS
FROM olist_orders_dataset
WHERE order_delivered_customer_date<ORDER_DELIVERED_CARRIER_DATE
OR ORDER_DELIVERED_CARRIER_DATE<order_purchase_timestamp;

--CHECK DUPLICATE PK

SELECT ORDER_ID,COUNT(*) AS RECORD_COUNT
FROM olist_orders_dataset
GROUP BY ORDER_ID
HAVING COUNT(*)>1;

--ORDER SUMMARY VIEW

DROP VIEW IF EXISTS VW_ORDER_SUMMARY;

CREATE OR REPLACE VIEW VW_ORDER_SUMMARY AS
WITH ITEM_SUMMARY AS (
    SELECT
        ORDER_ID,
        COUNT(*) AS TOTAL_ITEMS,
        COUNT(DISTINCT PRODUCT_ID) AS UNIQUE_PRODUCTS,
        COUNT(DISTINCT SELLER_ID) AS UNIQUE_SELLERS,
        SUM(PRICE) AS ITEM_REVENUE,
        SUM(FREIGHT_VALUE) AS TOTAL_FREIGHT
    FROM OLIST_ORDER_ITEMS_DATASET
    GROUP BY ORDER_ID
),

PAYMENT_SUMMARY AS (
    SELECT
        ORDER_ID,
        SUM(PAYMENT_VALUE) AS TOTAL_PAYMENT,
        COUNT(*) AS PAYMENT_RECORDS,
        STRING_AGG(
            DISTINCT PAYMENT_TYPE,
            ',' ORDER BY PAYMENT_TYPE
        ) AS PAYMENT_METHODS
    FROM OLIST_ORDER_PAYMENTS_DATASET
    GROUP BY ORDER_ID
),

REVIEW_SUMMARY AS (
    SELECT
        ORDER_ID,
        ROUND(AVG(REVIEW_SCORE)::NUMERIC, 2) AS AVG_REVIEW_SCORE,
        COUNT(*) AS TOTAL_REVIEWS
    FROM OLIST_ORDER_REVIEWS_DATASET
    GROUP BY ORDER_ID
),

orders_cleaned AS (
    -- Convert TEXT date columns into TIMESTAMP
    SELECT
        order_id,
        customer_id,
        order_status,

        NULLIF(order_purchase_timestamp, '')::TIMESTAMP
            AS order_purchase_timestamp,

        NULLIF(order_approved_at, '')::TIMESTAMP
            AS order_approved_at,

        NULLIF(order_delivered_carrier_date, '')::TIMESTAMP
            AS order_delivered_carrier_date,

        NULLIF(order_delivered_customer_date, '')::TIMESTAMP
            AS order_delivered_customer_date,

        NULLIF(order_estimated_delivery_date, '')::TIMESTAMP
            AS order_estimated_delivery_date

    FROM olist_orders_dataset
)

SELECT
    -- Order information
    o.order_id,
    o.customer_id,

    -- Customer information
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,

    -- Order status and dates
    o.order_status,
    o.order_purchase_timestamp,
    o.order_approved_at,
    o.order_delivered_carrier_date,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,

    -- Item information
    COALESCE(i.total_items, 0) AS total_items,
    COALESCE(i.unique_products, 0) AS unique_products,
    COALESCE(i.unique_sellers, 0) AS unique_sellers,
    
    -- Revenue and freight
    COALESCE(i.item_revenue, 0) AS item_revenue,
    COALESCE(i.total_freight, 0) AS total_freight,

    COALESCE(i.item_revenue, 0)
        + COALESCE(i.total_freight, 0) AS order_value,

    -- Payment information
    p.total_payment,
    p.payment_records,
    p.payment_methods,

    -- Review information
    r.avg_review_score,
    COALESCE(r.total_reviews, 0) AS total_reviews,

    -- Delivery performance classification
    CASE
        WHEN o.order_status <> 'delivered'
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
        WHEN o.order_status = 'delivered'
            AND o.order_delivered_customer_date IS NOT NULL
            AND o.order_purchase_timestamp IS NOT NULL
            AND o.order_delivered_customer_date >= o.order_purchase_timestamp
            AND (
                o.order_delivered_carrier_date IS NULL
                OR o.order_delivered_carrier_date >= o.order_purchase_timestamp
            )
            AND (
                o.order_delivered_carrier_date IS NULL
                OR o.order_delivered_customer_date >= o.order_delivered_carrier_date
            )

        THEN ROUND(
            (
                EXTRACT(
                    EPOCH FROM (
                        o.order_delivered_customer_date
                        - o.order_purchase_timestamp
                    )
                ) / 86400.0
            )::NUMERIC,
            2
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

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS unique_orders
FROM vw_order_summary;

SELECT *
FROM vw_order_summary LIMIT 10;

--PRODUCT SUMMARY VIEW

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

    NULLIF(o.order_purchase_timestamp, '')::TIMESTAMP
        AS order_purchase_timestamp,

    NULLIF(o.order_delivered_customer_date, '')::TIMESTAMP
        AS order_delivered_customer_date,

    NULLIF(o.order_estimated_delivery_date, '')::TIMESTAMP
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


SELECT * FROM vw_product_summary;

SELECT
    category_name,
    COUNT(*) AS total_items
FROM vw_product_summary
WHERE category_name= 'Unknown'
GROUP BY category_name
ORDER BY total_items DESC;

-- Business KPI analysis
SELECT
    COUNT(*) AS delivered_orders,

    COUNT(DISTINCT customer_unique_id) AS unique_customers,

    ROUND((SUM(item_revenue))::NUMERIC, 2) AS total_revenue,

    ROUND((SUM(item_revenue)
        /
        NULLIF(COUNT(*), 0)
    )::NUMERIC, 2
    ) AS average_order_value,

    ROUND(
        (AVG(total_freight))::NUMERIC, 2
    ) AS average_freight_per_order,

    ROUND(
        (AVG(avg_review_score))::NUMERIC, 2
    ) AS average_review_score

FROM vw_order_summary
WHERE order_status = 'delivered';





