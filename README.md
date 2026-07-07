# EcoMarket Riwi S.A.S. - Database Project

## Project Description

EcoMarket Riwi S.A.S. is a company dedicated to the commercialization and distribution of fresh food for supermarkets, restaurants, and specialty stores across multiple cities in Colombia. 

Due to rapid growth, the company experienced significant data management issues with their Excel-based system: duplicate clients, inconsistent product names, redundant distribution centers, unreliable inventory records, and incomplete order information.

This project transforms the existing spreadsheet into a **normalized relational database** in **Third Normal Form (3FN)**, ensuring data consistency, referential integrity, and reliable business reporting.

## Technologies

- **Database Engine:** PostgreSQL 16
- **Containerization:** Docker & Docker Compose
- **Modeling:** DBML (Database Markup Language)
- **OS:** Linux

## Database Engine

**PostgreSQL 16** was chosen for:
- Robust ACID compliance
- Advanced constraint support (CHECK, UNIQUE, FOREIGN KEY)
- Powerful SQL features (window functions, CTEs, views, stored procedures)
- `GENERATED ALWAYS AS IDENTITY` for surrogate keys
- Excellent Docker support

## Database Name

``` text
bd_emanuel_sandoval_centurion
```

Naming convention: `bd_{first_name}_{last_name}_{clan}`
All tables and columns use the `eco_` prefix.

## Normalization Process

### Initial State (0FN)

The original Excel file contained a single denormalized table with **20 rows** and **10 columns**: ClientName, City, Product, Category, DistributionCenter, OrderID, OrderDate, Quantity, UnitPrice, Stock.

### Problems Identified

| Problem | Examples |
|---------|----------|
| **Client duplication** | "SuperMax", "super max", "SuperMax  " (3 variations for 1 client) |
| **City inconsistencies** | "Bogotá"/"Bogota", "Cali"/"CALI", "B/manga"/"Bucaramanga" |
| **Product duplication** | "Apple Gala"/"Gala Apple", "Rice 1kg"/"Rice", "Spaghetti"/"Pasta" |
| **Category inconsistencies** | "Fruits"/"Fruit", "Meat"/"Meats", "Grains"/"Grain" |
| **Center duplication** | "Center North"/"North Center", "Coast DC"/"Coastal DC" |
| **Data redundancy** | Client, product, and category info repeated across rows |
| **No referential integrity** | No way to guarantee data consistency |

### First Normal Form (1NF)

**Requirement:** Atomic values, no repeating groups.

The original table already had atomic columns (each cell contained a single value). No multi-valued attributes were present.

### Second Normal Form (2NF)

**Requirement:** Must be in 1NF and all non-key attributes must depend on the **whole primary key**.

**Transformation:** Split the single table into separate entities:

- `eco_client` — client name depends only on client
- `eco_city` — city name depends only on city
- `eco_category` — category name depends only on category
- `eco_product` — product name, price, and category depend only on product
- `eco_distribution_center` — center name and city depend only on center
- `eco_order` — client, city, and date depend only on order
- `eco_order_detail` — quantity and price depend on the combination of order + product
- `eco_inventory` — stock depends on the combination of product + distribution center

### Third Normal Form (3NF)

**Requirement:** Must be in 2NF and no transitive dependencies.

**Transformation:**
- `eco_product.category_id` references `eco_category` (category name moved to its own table)
- `eco_distribution_center.city_id` references `eco_city` (city name moved to its own table)
- `eco_order.client_id` references `eco_client`, `eco_order.city_id` references `eco_city`

This eliminates all transitive dependencies, achieving 3NF.

### Final Normalized Schema

| Table | Attributes | FK References |
|-------|-----------|---------------|
| `eco_city` | city_id (PK), city_name | — |
| `eco_client` | client_id (PK), client_name | — |
| `eco_category` | category_id (PK), category_name | — |
| `eco_product` | product_id (PK), product_name, category_id, unit_price | eco_category |
| `eco_distribution_center` | dc_id (PK), dc_name, city_id | eco_city |
| `eco_order` | order_id (PK), client_id, city_id, order_date | eco_client, eco_city |
| `eco_order_detail` | order_detail_id (PK), order_id, product_id, quantity, unit_price | eco_order, eco_product |
| `eco_inventory` | inventory_id (PK), product_id, dc_id, stock | eco_product, eco_distribution_center |

## Entity Relationship Diagram

The ER diagram is available in `er_diagram.dbml` (DBML format).

To visualize it:
1. Go to https://dbdiagram.io/
2. Import the `er_diagram.dbml` file
3. Export as PDF or PNG

Alternatively, use any DBML-compatible tool (dbdocs.io, Visual Paradigm, etc.).

### Entity Relationships

- A **City** has many **Distribution Centers** (1:N)
- A **Category** has many **Products** (1:N)
- A **Client** places many **Orders** (1:N)
- A **City** receives many **Orders** (1:N)
- An **Order** contains many **Order Details** (1:N)
- A **Product** appears in many **Order Details** (1:N)
- A **Product** is stored in many **Distribution Centers** via **Inventory** (M:N resolved with Inventory table)
- A **Distribution Center** stores many **Products** via **Inventory** (M:N resolved with Inventory table)

## Database Creation Instructions

### Prerequisites

- Docker and Docker Compose installed
- PostgreSQL client (`psql`) installed on host (optional)

### Step 1: Start PostgreSQL container

```bash
# From the project directory
docker compose up -d
```

This starts a PostgreSQL 16 container with:
- User: `postgres`
- Password: `postgres`
- Port (host): `5433` (maps to container port `5432`)
- Persistent volume for data

**Note:** Port `5433` is used on the host to avoid conflicts with any local PostgreSQL installations. All `psql` commands below use `-p 5433`.

### Step 2: Create database and tables

```bash
# Connect and execute DDL
psql -h localhost -p 5433 -U postgres -f ddl.sql
```

Or connect via any PostgreSQL client (pgAdmin, DBeaver, etc.) and run `ddl.sql`.

### Step 3: Insert data

```bash
psql -h localhost -p 5433 -U postgres -d bd_emanuel_sandoval_centurion -f dml_insert.sql
```

### Step 4: Run business queries

```bash
psql -h localhost -p 5433 -U postgres -d bd_emanuel_sandoval_centurion -f queries.sql
```

### Step 5: Run operations (INSERT/UPDATE/DELETE)

```bash
psql -h localhost -p 5433 -U postgres -d bd_emanuel_sandoval_centurion -f dml_operations.sql
```

### Step 6: Create views and stored procedure

```bash
psql -h localhost -p 5433 -U postgres -d bd_emanuel_sandoval_centurion -f extra.sql
```

## Data Loading Instructions

### Strategy

The original Excel data was analyzed to identify all inconsistencies. A **cleaning process** was applied to map inconsistent values to standardized forms:

1. All 20 records were reviewed to identify unique entities (clients, cities, products, categories, distribution centers)
2. Each group of inconsistent names was mapped to a single canonical name
3. The first occurrence of each unique transaction was kept (removing duplicate rows)
4. Data was manually transcribed into `INSERT` statements in `dml_insert.sql`

### Cleaned Data Summary

| Entity | Original Count | Cleaned Count | Reduction |
|--------|:--------------:|:-------------:|:---------:|
| Clients | 18 | 9 | 50% |
| Cities | 17 | 9 | 47% |
| Products | 20 | 10 | 50% |
| Categories | 11 | 6 | 45% |
| Centers | 12 | 6 | 50% |
| Orders | 20 | 10 | 50% |

### Integrity

- Foreign keys ensure referential integrity
- NOT NULL constraints prevent missing critical data
- UNIQUE constraints prevent duplicate entries
- CHECK constraints validate positive values for price, quantity, and stock

## SQL Query Explanation

### Query 1: Available inventory by product
```sql
-- Sums stock across all distribution centers for each product
-- Helps supply manager plan new purchases
```
**Business value:** Know current stock levels to replenish inventory.

### Query 2: Order history by city
```sql
-- Joins cities → orders → order details
-- Groups by city to show order volume and revenue
```
**Business value:** Identify top-performing cities for commercial strategy.

### Query 3: Total sold by category
```sql
-- Calculates total revenue by category (SUM of quantity × unit_price)
-- Orders by revenue descending
```
**Business value:** Determine which categories drive the most revenue.

### Query 4: Products with lowest inventory
```sql
-- Filters products with total stock below 60 units
-- Shows critically low inventory items
```
**Business value:** Proactively identify products needing restocking.

### Query 5: Clients with the most orders
```sql
-- Counts orders and total spending per client
-- Identifies most valuable clients
```
**Business value:** Target top clients for loyalty programs and retention.

### Query 6: Inventory value by distribution center
```sql
-- Calculates total economic value of inventory (SUM of stock × unit_price)
-- Grouped by distribution center
```
**Business value:** Understand asset distribution and optimize logistics.

### Extra: Views

1. **v_top_selling_categories** — Revenue ranking of product categories with window function (RANK)
2. **v_client_order_summary** — Per-client metrics including average order value

### Extra: Stored Procedure

**sp_get_clients(p_client_id INT DEFAULT NULL)** — If a client ID is provided, returns that specific client with their order stats. If NULL is provided, returns all clients.

## Developer Information

- **Name:** Emanuel Sandoval Jimenez
- **Clan:** Centurion
- **Project:** EcoMarket Riwi S.A.S. Database Modernization
- **Module:** Relational Databases - Module 4
- **Date:** July 2026

## Deliverables

The compressed project folder includes:
- ✅ `ddl.sql` — Database and table creation script
- ✅ `dml_insert.sql` — Clean data insertion script
- ✅ `dml_operations.sql` — INSERT/UPDATE/DELETE operations
- ✅ `queries.sql` — 6 business queries
- ✅ `extra.sql` — 2 views + 1 stored procedure (+20 pts)
- ✅ `er_diagram.dbml` — Entity Relationship Diagram (DBML format)
- ✅ `docker-compose.yml` — PostgreSQL container setup
- ✅ `README.md` — Complete documentation (this file)
- ✅ Original Excel file (Dataset_EcoMarketRiwi_Jornada_Tarde.xlsx)
- ✅ GitHub repository URL https://github.com/loboalfa2016/prueba-de-desmepeno-sql.git
