-- ============================================================
-- DDL - Data Definition Language
-- Database: bd_emanuel_sandoval_centurion
-- Engine: PostgreSQL 16
-- Description: Creates the EcoMarket Riwi relational database
-- with all tables, constraints, PKs, FKs, UNIQUE, and NOT NULL.
-- ============================================================

-- Create database
DROP DATABASE IF EXISTS bd_emanuel_sandoval_centurion;
CREATE DATABASE bd_emanuel_sandoval_centurion;

\c bd_emanuel_sandoval_centurion

CREATE TABLE eco_city (
    city_id SMALLINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    city_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE eco_client (
    client_id SMALLINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    client_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE eco_category (
    category_id SMALLINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE eco_distribution_center (
    dc_id SMALLINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    dc_name VARCHAR(100) NOT NULL UNIQUE,
    city_id SMALLINT NOT NULL,
    CONSTRAINT fk_dc_city FOREIGN KEY (city_id) REFERENCES eco_city(city_id)
);

CREATE TABLE eco_product (
    product_id SMALLINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL UNIQUE,
    category_id SMALLINT NOT NULL,
    unit_price NUMERIC(10, 2) NOT NULL CHECK (unit_price > 0),
    CONSTRAINT fk_product_category FOREIGN KEY (category_id) REFERENCES eco_category(category_id)
);

CREATE TABLE eco_order (
    order_id VARCHAR(10) PRIMARY KEY,
    client_id SMALLINT NOT NULL,
    city_id SMALLINT NOT NULL,
    order_date DATE NOT NULL,
    CONSTRAINT fk_order_client FOREIGN KEY (client_id) REFERENCES eco_client(client_id),
    CONSTRAINT fk_order_city FOREIGN KEY (city_id) REFERENCES eco_city(city_id)
);

CREATE TABLE eco_order_detail (
    order_detail_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id VARCHAR(10) NOT NULL,
    product_id SMALLINT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10, 2) NOT NULL CHECK (unit_price > 0),
    CONSTRAINT fk_detail_order FOREIGN KEY (order_id) REFERENCES eco_order(order_id),
    CONSTRAINT fk_detail_product FOREIGN KEY (product_id) REFERENCES eco_product(product_id)
);

CREATE TABLE eco_inventory (
    inventory_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id SMALLINT NOT NULL,
    dc_id SMALLINT NOT NULL,
    stock INT NOT NULL CHECK (stock >= 0),
    CONSTRAINT fk_inventory_product FOREIGN KEY (product_id) REFERENCES eco_product(product_id),
    CONSTRAINT fk_inventory_dc FOREIGN KEY (dc_id) REFERENCES eco_distribution_center(dc_id),
    CONSTRAINT uq_product_dc UNIQUE (product_id, dc_id)
);
