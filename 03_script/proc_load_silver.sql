
/*

Stored Procedure: Load Silver Layer (Bronze -> Silver)

Script Purpose:
    This stored procedure performs the ETL (Extract, Transform, Load) process to
    populate the 'silver' schema tables from the 'bronze' schema.
    Actions Performed:
        - Truncates Silver tables.
        - Inserts transformed and cleansed data from Bronze into Silver tables.

Parameters:
    None.
      This stored procedure does not accept any parameters or return any values.

Usage Example:
    EXEC Silver.load_silver;

*/

CREATE TABLE IF NOT EXISTS silver_prd_info (
  prd_id       INT,
  cat_id       VARCHAR(50),
  prd_key      VARCHAR(50),
  prd_nm       VARCHAR(150),
  prd_cost     DECIMAL(12,2) NOT NULL DEFAULT 0,
  prd_line     VARCHAR(50 )   NOT NULL,
  prd_start_dt DATE,
  prd_end_dt   DATE
);

TRUNCATE TABLE silver_prd_info;

INSERT INTO silver_prd_info (
  prd_id, cat_id, prd_key, prd_nm, prd_cost, prd_line, prd_start_dt, prd_end_dt)
SELECT 
prd_id,
REPLACE(SUBSTRING(prd_key,1,5),'-','_') AS cat_id,  -- Extract category ID
REPLACE(SUBSTRING(prd_key,7),'-','_') AS prd_key,   -- Extract Product key 
prd_nm,
IFNULL(prd_cost,0) AS prd_cost,
CASE UPPER(TRIM(prd_line))
    WHEN 'R' THEN 'Road'
    WHEN 'S' THEN 'Other Sales'
    WHEN 'M' THEN 'Mountain'    
    WHEN 'T' THEN 'Touring'   
    ELSE 'n/a'
END prd_line,
prd_start_dt,
LEAD(prd_start_dt) OVER (PARTITION BY prd_key ORDER BY prd_start_dt) AS prd_end_dt
FROM crm_prd_info;
