/*
-----------------------------------------------------------
DDl script: create silver tables
-------------------------------------------------------------
script purpose:
        This script creates tables in the 'silver' schema, dropping existing tables
        if they already exists.
        Run this script to re-define the ddl structure of ' bronze' tables
----------------------------------------------------------------------
*/

IF OBJECT_ID('silver.crm_cust_info', 'U') IS NOT NULL
    DROP TABLE silver.crm_cust_info;
GO

CREATE TABLE silver.crm_cust_info (
    cst_id             INT,
    cst_key            NVARCHAR(50),
    cst_firstname      NVARCHAR(50),
    cst_lastname       NVARCHAR(50),
    cst_marital_status NVARCHAR(50),
    cst_gndr           NVARCHAR(50),
    cst_create_date    DATE,
    dwh_create_date    DATETIME2 DEFAULT GETDATE()
);
GO

If object_ID('silver.crm_prd_info','U') is not null drop table silver.crm_prd_info;

  create table silver.crm_prd_info(
  prd_id int,
  cat_id NVARCHAR(50),
  prd_key NVARCHAR(50),
  prd_nm NVARCHAR(50),
  prd_cost NVARCHAR(50),
  prd_line NVARCHAR(50),
  prd_start_dt DATE,
  prd_end_dt DATE,
  dwh_create_date DATETIME2 Default GETDATE()
  );

  If object_ID('silver.crm_sales_details','U') is not null drop table silver.crm_sales_details;

  create table silver.crm_sales_details(
  sls_ord_num nvarchar(50),
  sls_prd_key NVARCHAR(50),
  sls_cust_id int,
  sls_order_dt DATE,
  sls_ship_dt DATE,
  sls_due_dt DATE,
  sls_sales int,
  sls_quantity int,
  sls_price int,
  dwh_create_date DATETIME2 Default GETDATE()
  );

   If object_ID('silver.erp_CUST_AZ12','U') is not null drop table silver.erp_CUST_AZ12;

create table silver.erp_CUST_AZ12(
  CID NVARCHAR(50),
  BDATE date,
  GEN NVARCHAR(50),
  dwh_create_date DATETIME2 Default GETDATE()
);

 If object_ID('silver.erp_LOC_A101','U') is not null drop table silver.erp_LOC_A101;

create table silver.erp_LOC_A101(
CID NVARCHAR(50),
CNTRY NVARCHAR(50),
dwh_create_date DATETIME2 Default GETDATE()
);

 If object_ID('silver.erp_PX_CAT_G1V2','U') is not null drop table silver.erp_PX_CAT_G1V2;

Create table silver.erp_PX_CAT_G1V2(
ID NVARCHAR(50),
CAT NVARCHAR(50),
SUBCAT NVARCHAR(50),
MAINTENANCE NVARCHAR(50),
dwh_create_date DATETIME2 Default GETDATE()
);


