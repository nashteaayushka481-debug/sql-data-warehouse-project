/*
**************************************************************************
Stored Procedure: Load Silver(Bronze -> Silver)
*************************************************************************
Script Purpose:
This stored procedure performs the etl(extract,Transform,load)process to
populate the 'silver' schema tables from the 'bronze' schema.
Actions Performed:
-Truncates Silver tables.
-Inserts transformed and cleaned data from bronze into silver tables

Parameters:None
This stored procedure does not accept any parameters or return any values

usage Example:
EXEC Silver.load_silver;
==================================================================================
*/


Create or alter procedure silver.load_silver as
begin
    Declare @start_time DATETIME, @end_time DATETIME;
Begin Try
   Print '=======================================';
   Print 'Loading Bronze Layer';
      Print '=======================================';


 Print '=======================================';
   Print 'Loading Bronze_CRM Layer';
      Print '=======================================';

SET @start_time= GETDATE();

Print'>>Truncation Table :silver.crm_cust_info';

TRUNCATE TABLE silver.crm_cust_info;
Print'>> Inserting data into:silver.crm_cust_info';
INSERT INTO silver.crm_cust_info (
    cst_id,
    cst_key,
    cst_firstname,
    cst_lastname,
    cst_marital_status,
    cst_gndr,
    cst_create_date
)
SELECT 
    cst_id,
    cst_key,
    TRIM(cst_firstname) AS cst_firstname,
    TRIM(cst_lastname) AS cst_lastname,
    CASE 
        WHEN UPPER(TRIM(cst_marital_status)) = 'M' THEN 'Married'
        WHEN UPPER(TRIM(cst_marital_status)) = 'S' THEN 'Single'
        ELSE 'n/a'
    END AS cst_marital_status,
    CASE 
        WHEN UPPER(TRIM(cst_gndr)) = 'F' THEN 'Female'
        WHEN UPPER(TRIM(cst_gndr)) = 'M' THEN 'Male'
        ELSE 'n/a'
    END AS cst_gndr,
    cst_create_date
FROM (
    SELECT 
        *,
        ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC) AS flag_last
    FROM bronze.crm_cust_info
    WHERE cst_id IS NOT NULL
) AS t
WHERE flag_last = 1;
SET @end_time= GETDATE();
PRINT'>> Load Duration:'+CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+' Seconds';

SET @start_time= GETDATE();

Print'>>Truncation Table :silver.erp_px_cat_g1v2';

TRUNCATE TABLE silver.erp_px_cat_g1v2;
Print'>> Inserting data into:silver.erp_px_cat_g1v2';

insert into silver.erp_px_cat_g1v2 
(id,cat,subcat,maintenance)
select
id,
cat,
subcat,
maintenance 
from bronze.erp_px_cat_g1v2
SET @end_time= GETDATE();
PRINT'>> Load Duration:'+CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+' Seconds';

SET @start_time= GETDATE();

Print'>>Truncation Table :silver.erp_loc_a101';

TRUNCATE TABLE silver.erp_loc_a101;
Print'>> Inserting data into:silver.erp_loc_a101';


insert into silver.erp_loc_a101
(cid,cntry)
select 
replace(cid,'-',''),
case when TRIM(cntry)='DE' then 'GERMANY'
     when TRIM(cntry) in ('US','USA') then 'United states'
     when TRIM(cntry)='' or cntry is null then 'n/a'
     else trim(cntry)
end as cntry
from bronze.erp_loc_a101;

SET @end_time= GETDATE();
PRINT'>> Load Duration:'+CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+' Seconds';

SET @start_time= GETDATE();

Print'>>Truncation Table :silver.crm_sales_details';

TRUNCATE TABLE silver.crm_sales_details;
Print'>> Inserting data into:silver.crm_sales_details';

INSERT INTO silver.crm_sales_details(
    sls_ord_num,
    sls_prd_key,
    sls_cust_id,
    sls_order_dt,
    sls_ship_dt,
    sls_due_dt,
    sls_sales,
    sls_quantity,
    sls_price
)

select 
sls_ord_num,
sls_prd_key,
sls_cust_id,
case when sls_order_dt =0 or len(sls_order_dt)!=8 then null
     else cast(cast(sls_order_dt as varchar(8)) as date) 
end as sls_order_dt,
case when sls_ship_dt =0 or len(sls_ship_dt)!=8 then null
     else cast(cast(sls_ship_dt as varchar(8)) as date) 
end as sls_ship_dt,
case when sls_due_dt =0 or len(sls_due_dt)!=8 then null
     else cast(cast(sls_due_dt as varchar(8)) as date) 
end as sls_due_dt,
case when sls_sales is null or sls_sales <=0 or sls_sales!=sls_quantity*ABS(sls_price)
     then sls_quantity*ABS(sls_price) 
     else sls_sales 
end as sls_sales,
sls_quantity,
case when sls_price is null or sls_price <=0 or sls_price!=sls_sales/NULLIF(sls_quantity,0)
     then sls_sales/NULLIF(sls_quantity, 0)
     else sls_price 
end as sls_price
from bronze.crm_sales_details

SET @end_time= GETDATE();
PRINT'>> Load Duration:'+CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+' Seconds';

SET @start_time= GETDATE();

Print'>>Truncation Table :silver.crm_prd_info';

TRUNCATE TABLE silver.crm_prd_info;
Print'>> Inserting data into:silver.crm_prd_info';

Insert into silver.crm_prd_info(
prd_id,
cat_id,
prd_key,
prd_nm,
prd_cost,
prd_line,
prd_start_dt,
prd_end_dt
)
select 
prd_id,
replace(substring(prd_key,1,5),'-','_') as cat_id,
Substring(prd_key,7,len(prd_key)) As prd_key,
prd_nm,
isnull(prd_cost,0) as prd_cost,
case when upper(trim(prd_line))='M' then 'Mountain'
     when upper(trim(prd_line))='R' then 'Road'
     when upper(trim(prd_line))='T' then 'Touring'
     when upper(trim(prd_line))='S' then 'other sales'
     else 'n/a'
     end as prd_line,
cast(prd_start_dt as date) as prd_start_dt,
cast(LEAD(prd_start_dt) over (partition by prd_key order by prd_start_dt) -1 as date)
as prd_end_dt_test
from bronze.crm_prd_info

SET @end_time= GETDATE();
PRINT'>> Load Duration:'+CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+' Seconds';

SET @start_time= GETDATE();

Print'>>Truncation Table :silver.erp_cust_az12';

TRUNCATE TABLE silver.erp_cust_az12;
Print'>> Inserting data into:silver.erp_cust_az12';


insert into silver.erp_cust_az12
(
cid,
bdate,
gen
)
select 
case when cid like 'NAS%' then substring(cid,4,len(cid)) 
else cid 
end as cid,
case when bdate > getdate() then null
     else bdate
end as bdate,
gen
from bronze.erp_cust_az12

END TRY
BEGIN CATCH 
    Print' ======================================'
    Print' Error Occured while loading Bronze Layer'
    Print 'Error message'+ error_message();
    Print 'Error Number'+ cast(error_number() As NVARCHAR);
    PRINT 'ERROR Message'+ CAST(ERROR_STATE() AS NVARCHAR);
    Print' ======================================'
END CATCH
end
