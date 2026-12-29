
/*
===============================================================================
DDL Script: Create Gold Views
===============================================================================
Script Purpose:
    This script creates views for the Gold layer in the data warehouse.
    The Gold layer represents the final dimension and fact tables (Star Schema)

    Each view performs transformations and combines data from the Silver layer
    to produce a clean, enriched, and business-ready dataset.

Usage:
    - These views can be queried directly for analytics and reporting.
===============================================================================
*/

-- =============================================================================
-- Create Dimension: gold.dim_customers
-- =============================================================================


CREATE VIEW gold_dim_customer AS
SELECT 
ROW_NUMBER() OVER(ORDER BY cst_id) AS Customer_number,
cst_id AS customer_id,
cst_key AS customer_key,
cst_first_name  AS first_name,
cst_last_name AS last_name,
l.cntry AS country,
cst_marital_status AS marital_status,
CASE
    WHEN c.cst_gndr != 'n/a' THEN c.cst_gndr -- CRM is the master fir Gendr Info
    ELSE COALESCE(b.GEN,'n/a')
END gender,
cst_create_date AS create_date, 
b.bdate AS birth_date
FROM silver_cst_info AS c
LEFT JOIN silver_cust_bdate AS b
ON c.cst_key = b.CUST_AZ12
LEFT JOIN silver_cust_loc AS l
ON c.cst_key = l.cid;

SELECT * FROM gold_dim_customer;


-- =============================================================================
-- Create Dimension: gold.dim_products
-- =============================================================================

CREATE VIEW gold_dim_products AS
SELECT 
ROW_NUMBER() OVER( ORDER BY pi.prd_key , pi.prd_start_dt) AS product_number ,
pi.prd_id AS product_id,
pi.cat_id AS category_id,
pi.prd_key AS product_key,
pi.prd_nm AS product_name,
pi.prd_start_dt AS start_date,
c.CAT AS category,
c.SUBCAT AS subcategory,
c.MAINTENANCE AS maintenance,
pi.prd_cost AS product_cost,
pi.prd_line AS product_line
FROM silver_prd_info AS pi
LEFT JOIN  silver_cat_product AS c
ON pi.cat_id = c.ID
WHERE pi.prd_end_dt IS NULL;  -- Filter out of all historical data

SELECT * FROM gold_dim_products;


-- =============================================================================
-- Create Fact Table: gold.fact_sales
-- =============================================================================
CREATE VIEW gold_fact_sales AS
SELECT  
s.sls_ord_num AS order_number,
p.product_id ,
c.customer_id,
s.sls_order_dt AS order_date,
s.sls_ship_dt AS shipping_date,
s.sls_due_dt AS due_date,
s.sls_sales AS sales_amount,
s.sls_quantity AS qauntity,
s.sls_price AS price
FROM silver_sls_sales AS s
LEFT JOIN gold_dim_products AS p
ON s.sls_prd_key = p.product_key
LEFT JOIN gold_dim_customer AS c
ON s.sls_cust_id = c.customer_id ;

SELECT * FROM gold_fact_sales;
