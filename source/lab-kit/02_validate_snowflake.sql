-- AIM HOL - Step 2: deep, read-only check of the Snowflake target account.
-- Run: snow sql -c <your-connection> -f 02_validate_snowflake.sql
-- Needs a role that can CREATE DATABASE (ACCOUNTADMIN in a trial account) and a warehouse.

-- Who / where am I
SELECT CURRENT_ACCOUNT(), CURRENT_REGION(), CURRENT_ROLE(), CURRENT_WAREHOUSE();

-- Cross-region inference must not be DISABLED (e.g. ANY_REGION, or AWS_EU for EU processing)
SHOW PARAMETERS LIKE 'CORTEX_ENABLED_CROSS_REGION' IN ACCOUNT;

-- Cortex COMPLETE available, and the AIM model reachable (expected: OK)
SHOW FUNCTIONS LIKE 'COMPLETE' IN SCHEMA SNOWFLAKE.CORTEX;
SELECT LEFT(SNOWFLAKE.CORTEX.COMPLETE('claude-opus-5', 'Reply OK'), 20) AS opus5_check;

-- Warehouses you can use
SHOW WAREHOUSES;

-- AIM metadata database (AIM creates it on first use if it does not exist)
SHOW DATABASES LIKE 'SNOWCONVERT_AI';

-- Optional: SPCS compute pools, only needed to run data-migration workers on Snowflake compute
SHOW COMPUTE POOLS;
