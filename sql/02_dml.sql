BEGIN;
SET LOCAL search_path = snowflake, public;

TRUNCATE fact_sales, dim_customer, dim_seller, dim_store, dim_supplier,
         dim_product, dim_date, dim_country, dim_product_category,
         dim_pet_category, dim_brand RESTART IDENTITY;

INSERT INTO dim_country (name)
SELECT customer_country FROM mock_data
UNION
SELECT seller_country FROM mock_data
UNION
SELECT store_country FROM mock_data
UNION
SELECT supplier_country FROM mock_data;

INSERT INTO dim_product_category (name)
SELECT DISTINCT product_category FROM mock_data;

INSERT INTO dim_pet_category (name)
SELECT DISTINCT pet_category FROM mock_data;

INSERT INTO dim_brand (name)
SELECT DISTINCT product_brand FROM mock_data;

INSERT INTO dim_customer
SELECT m.row_id, m.customer_first_name, m.customer_last_name, m.customer_age,
       m.customer_email, c.country_id, m.customer_postal_code,
       m.customer_pet_type, m.customer_pet_name, m.customer_pet_breed
FROM mock_data m
JOIN dim_country c ON c.name = m.customer_country;

INSERT INTO dim_seller
SELECT m.row_id, m.seller_first_name, m.seller_last_name, m.seller_email,
       c.country_id, m.seller_postal_code
FROM mock_data m
JOIN dim_country c ON c.name = m.seller_country;

INSERT INTO dim_store
SELECT m.row_id, m.store_name, m.store_location, m.store_city, m.store_state,
       c.country_id, m.store_phone, m.store_email
FROM mock_data m
JOIN dim_country c ON c.name = m.store_country;

INSERT INTO dim_supplier
SELECT m.row_id, m.supplier_name, m.supplier_contact, m.supplier_email,
       m.supplier_phone, m.supplier_address, m.supplier_city, c.country_id
FROM mock_data m
JOIN dim_country c ON c.name = m.supplier_country;

INSERT INTO dim_product
SELECT m.row_id, m.product_name, pc.category_id, pet.pet_category_id, b.brand_id,
       m.product_weight, m.product_color, m.product_size, m.product_material,
       m.product_description, m.product_rating, m.product_reviews,
       m.product_release_date, m.product_expiry_date
FROM mock_data m
JOIN dim_product_category pc ON pc.name = m.product_category
JOIN dim_pet_category pet ON pet.name = m.pet_category
JOIN dim_brand b ON b.name = m.product_brand;

INSERT INTO dim_date
SELECT DISTINCT sale_date, EXTRACT(YEAR FROM sale_date),
       EXTRACT(MONTH FROM sale_date), EXTRACT(DAY FROM sale_date)
FROM mock_data;

INSERT INTO fact_sales
SELECT row_id, sale_date, row_id, row_id, row_id, row_id, row_id,
       sale_quantity, sale_total_price, product_price, product_quantity
FROM mock_data;

COMMIT;
