BEGIN;

CREATE SCHEMA snowflake;
SET LOCAL search_path = snowflake, public;

CREATE TABLE dim_country (
    country_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name text NOT NULL UNIQUE
);

CREATE TABLE dim_product_category (
    category_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name text NOT NULL UNIQUE
);

CREATE TABLE dim_pet_category (
    pet_category_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name text NOT NULL UNIQUE
);

CREATE TABLE dim_brand (
    brand_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name text NOT NULL UNIQUE
);

CREATE TABLE dim_customer (
    customer_id integer PRIMARY KEY,
    first_name text NOT NULL,
    last_name text NOT NULL,
    age integer NOT NULL,
    email text NOT NULL UNIQUE,
    country_id integer NOT NULL REFERENCES dim_country,
    postal_code text,
    pet_type text NOT NULL,
    pet_name text NOT NULL,
    pet_breed text NOT NULL
);

CREATE TABLE dim_seller (
    seller_id integer PRIMARY KEY,
    first_name text NOT NULL,
    last_name text NOT NULL,
    email text NOT NULL UNIQUE,
    country_id integer NOT NULL REFERENCES dim_country,
    postal_code text
);

CREATE TABLE dim_store (
    store_id integer PRIMARY KEY,
    name text NOT NULL,
    location text NOT NULL,
    city text NOT NULL,
    state text,
    country_id integer NOT NULL REFERENCES dim_country,
    phone text NOT NULL,
    email text NOT NULL UNIQUE
);

CREATE TABLE dim_supplier (
    supplier_id integer PRIMARY KEY,
    name text NOT NULL,
    contact text NOT NULL,
    email text NOT NULL UNIQUE,
    phone text NOT NULL,
    address text NOT NULL,
    city text NOT NULL,
    country_id integer NOT NULL REFERENCES dim_country
);

CREATE TABLE dim_product (
    product_id integer PRIMARY KEY,
    name text NOT NULL,
    category_id integer NOT NULL REFERENCES dim_product_category,
    pet_category_id integer NOT NULL REFERENCES dim_pet_category,
    brand_id integer NOT NULL REFERENCES dim_brand,
    weight numeric(5,1) NOT NULL,
    color text NOT NULL,
    size text NOT NULL,
    material text NOT NULL,
    description text NOT NULL,
    rating numeric(2,1) NOT NULL,
    review_count integer NOT NULL,
    release_date date NOT NULL,
    expiry_date date NOT NULL
);

CREATE TABLE dim_date (
    sale_date date PRIMARY KEY,
    year integer NOT NULL,
    month integer NOT NULL,
    day integer NOT NULL
);

CREATE TABLE fact_sales (
    sale_id integer PRIMARY KEY,
    sale_date date NOT NULL REFERENCES dim_date,
    customer_id integer NOT NULL REFERENCES dim_customer,
    seller_id integer NOT NULL REFERENCES dim_seller,
    product_id integer NOT NULL REFERENCES dim_product,
    store_id integer NOT NULL REFERENCES dim_store,
    supplier_id integer NOT NULL REFERENCES dim_supplier,
    quantity integer NOT NULL,
    total_price numeric(10,2) NOT NULL,
    listed_price numeric(10,2) NOT NULL,
    stock_quantity integer NOT NULL
);

COMMIT;
