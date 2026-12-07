/*
===========================================================================
Stored Procedure: Load Bronze Layer( Source -> Bronze)
===========================================================================
Script Purpose:
This stored procedure loads data into the bronze schema from external csv files.
It performs the following actions
-Truncates the bronze tables before loading data.
-Uses the 'Bulk Insert' command to load data from csv files to bronze tables.
Parameters:
None.
This stored procedure does not accept any parameters or return any values.

Usage Example:
EXEC bronze.load_bronze;
==============================================================================
*/
Create or Alter Procedure bronze.load_bronze As
Begin
    Declare @start_time DATETIME, @end_time DATETIME;
Begin Try
   Print '=======================================';
   Print 'Loading Bronze Layer';
      Print '=======================================';


 Print '=======================================';
   Print 'Loading Bronze_CRM Layer';
      Print '=======================================';

SET @start_time= GETDATE();

Print'>> Truncating Table:bronze.crm_prd_info';

TRUNCATE TABLE bronze.crm_prd_info;

Print'>> Inserting Data into Table:bronze.crm_prd_info';

BULK insert bronze.crm_prd_info
from 'D:\SQL youtube course\sql-data-warehouse-project (1)\sql-data-warehouse-project\datasets\source_crm\prd_info.csv'
WITH(
   FIRSTROW = 2,
   FIELDTERMINATOR = ',',
   TABLOCK
   );

SET @end_time= GETDATE();
PRINT'>> Load Duration:'+CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+' Seconds';

SET @start_time= GETDATE();

Print'>> Truncating Table:bronze.crm_cust_info';

Truncate table bronze.crm_cust_info;

Print'>> Inserting Data into Table:bronze.crm_cust_info';


BULK insert bronze.crm_cust_info
from 'D:\SQL youtube course\sql-data-warehouse-project (1)\sql-data-warehouse-project\datasets\source_crm\cust_info.csv'
WITH(
   FIRSTROW = 2,
   FIELDTERMINATOR = ',',
   TABLOCK
   );

SET @end_time= GETDATE();
PRINT'>> Load Duration:'+CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+' Seconds';

SET @start_time= GETDATE();

Print'>> Truncating Table:bronze.crm_sales_details';

Truncate table bronze.crm_sales_details;

Print'>> Inserting Data into Table:bronze.crm_sales_details';

BULK insert bronze.crm_sales_details
from 'D:\SQL youtube course\sql-data-warehouse-project (1)\sql-data-warehouse-project\datasets\source_crm\sales_details.csv'
WITH(
   FIRSTROW = 2,
   FIELDTERMINATOR = ',',
   TABLOCK
   );

SET @end_time= GETDATE();
PRINT'>> Load Duration:'+CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+' Seconds';

 Print '=======================================';
   Print 'Loading Bronze_ERP Layer';
      Print '=======================================';

SET @end_time= GETDATE();
PRINT'>> Load Duration:'+CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+' Seconds';

SET @start_time= GETDATE();

Print'>> Truncating Table:bronze.erp_CUST_AZ12';

Truncate table bronze.erp_CUST_AZ12;

Print'>> Inserting Data into Table:bronze.erp_CUST_AZ12';

BULK insert bronze.erp_CUST_AZ12
from 'D:\SQL youtube course\sql-data-warehouse-project (1)\sql-data-warehouse-project\datasets\source_erp\CUST_AZ12.csv'
WITH(
   FIRSTROW = 2,
   FIELDTERMINATOR = ',',
   TABLOCK
   );

SET @end_time= GETDATE();
PRINT'>> Load Duration:'+CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+' Seconds';

SET @start_time= GETDATE();
   
Print'>> Truncating Table:bronze.erp_LOC_A101';

Truncate table bronze.erp_LOC_A101;

Print'>> Inserting Data into Table:bronze.erp_LOC_A101';

BULK insert bronze.erp_LOC_A101
from 'D:\SQL youtube course\sql-data-warehouse-project (1)\sql-data-warehouse-project\datasets\source_erp\LOC_A101.csv'
WITH(
   FIRSTROW = 2,
   FIELDTERMINATOR = ',',
   TABLOCK
   );

SET @end_time= GETDATE();
PRINT'>> Load Duration:'+CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+' Seconds';

SET @start_time= GETDATE();
   
Print'>> Truncating Table:bronze.erp_PX_CAT_G1V2';

Truncate table bronze.erp_PX_CAT_G1V2;

Print'>> Inserting Data into Table:bronze.erp_PX_CAT_G1V2';

BULK insert bronze.erp_PX_CAT_G1V2
from 'D:\SQL youtube course\sql-data-warehouse-project (1)\sql-data-warehouse-project\datasets\source_erp\PX_CAT_G1V2.csv'
WITH(
   FIRSTROW = 2,
   FIELDTERMINATOR = ',',
   TABLOCK
   );

SET @end_time= GETDATE();
PRINT'>> Load Duration:'+CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+' Seconds';

END TRY
BEGIN CATCH 
    Print' ======================================'
    Print' Error Occured while loading Bronze Layer'
    Print 'Error message'+ error_message();
    Print 'Error Number'+ cast(error_number() As NVARCHAR);
    PRINT 'ERROR Message'+ CAST(ERROR_STATE() AS NVARCHAR);
    Print' ======================================'
END CATCH
END


