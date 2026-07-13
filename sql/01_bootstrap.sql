/*
  01_bootstrap.sql
  Creates the minimum database, warehouse, and schema layout.

  CHANGE ME:
  - CHANGE_ME_ROLE
  - CHANGE_ME_DATABASE
  - CHANGE_ME_WAREHOUSE

  Run as a role allowed to create these objects. Keep the same owner role for
  every Task in the graph; Snowflake Task Graph members must share an owner.
*/

USE ROLE CHANGE_ME_ROLE;

CREATE DATABASE IF NOT EXISTS CHANGE_ME_DATABASE
  COMMENT = 'Development-only Snowflake MLOps single-DAG POC';

CREATE WAREHOUSE IF NOT EXISTS CHANGE_ME_WAREHOUSE
  WAREHOUSE_SIZE = 'XSMALL'       -- CHANGE ME if the model workload needs more compute.
  AUTO_SUSPEND = 60
  AUTO_RESUME = TRUE
  INITIALLY_SUSPENDED = TRUE
  COMMENT = 'Warehouse for the Snowflake MLOps single-DAG POC';

CREATE SCHEMA IF NOT EXISTS CHANGE_ME_DATABASE.RAW
  COMMENT = 'Source data and source Stream';

CREATE SCHEMA IF NOT EXISTS CHANGE_ME_DATABASE.ML_OPS
  COMMENT = 'Tasks and stored procedures for the POC';

CREATE SCHEMA IF NOT EXISTS CHANGE_ME_DATABASE.FEATURE_STORE
  COMMENT = 'Snowflake Feature Store schema';

CREATE SCHEMA IF NOT EXISTS CHANGE_ME_DATABASE.MODEL_REGISTRY
  COMMENT = 'Snowflake Model Registry models and Model Monitors';

CREATE SCHEMA IF NOT EXISTS CHANGE_ME_DATABASE.MONITORING
  COMMENT = 'Prediction tables and Model Monitor source views';

CREATE SCHEMA IF NOT EXISTS CHANGE_ME_DATABASE.OBSERVABILITY
  COMMENT = 'Optional Event Table and observability views';

USE WAREHOUSE CHANGE_ME_WAREHOUSE;
USE DATABASE CHANGE_ME_DATABASE;
USE SCHEMA ML_OPS;

-- Validation: all six schemas should be returned.
SHOW SCHEMAS IN DATABASE CHANGE_ME_DATABASE;

-- Validation: the intended warehouse should be returned.
SHOW WAREHOUSES LIKE 'CHANGE_ME_WAREHOUSE';
