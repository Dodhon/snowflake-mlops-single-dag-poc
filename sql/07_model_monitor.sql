/*
  07_model_monitor.sql
  Creates one regression Model Monitor for one selected Registry version.

  CHANGE ME:
  - CHANGE_ME_ROLE
  - CHANGE_ME_DATABASE
  - CHANGE_ME_WAREHOUSE
  - CHANGE_ME_MODEL_NAME
  - CHANGE_ME_SELECTED_MODEL_VERSION
  - CHANGE_ME_MODEL_FUNCTION
  - CHANGE_ME_MONITOR_NAME
  - Prediction/actual clauses when using classification

  Run this template manually once to prove the monitor contract. Then put the
  same create-or-verify logic inside CHANGE_ME_ENSURE_MONITOR_PROCEDURE so the
  Task Graph can ensure a monitor for each selected version.

  Snowflake constraints reflected here:
  - The monitor lives in the same database/schema as the Registry model.
  - TIMESTAMP_COLUMN must be TIMESTAMP_NTZ.
  - A model-version monitor requires at least one prediction column.
  - Model-version AGGREGATION_WINDOW uses days.
  - BASELINE is required for drift metrics.
*/

USE ROLE CHANGE_ME_ROLE;
USE WAREHOUSE CHANGE_ME_WAREHOUSE;
USE DATABASE CHANGE_ME_DATABASE;
USE SCHEMA MODEL_REGISTRY;

CREATE MODEL MONITOR IF NOT EXISTS CHANGE_ME_DATABASE.MODEL_REGISTRY.CHANGE_ME_MONITOR_NAME WITH
  MODEL = CHANGE_ME_DATABASE.MODEL_REGISTRY.CHANGE_ME_MODEL_NAME
  VERSION = 'CHANGE_ME_SELECTED_MODEL_VERSION'
  FUNCTION = 'CHANGE_ME_MODEL_FUNCTION'
  SOURCE = CHANGE_ME_DATABASE.MONITORING.MODEL_MONITOR_SOURCE
  WAREHOUSE = CHANGE_ME_WAREHOUSE
  REFRESH_INTERVAL = '1 day'
  AGGREGATION_WINDOW = '1 day'
  TIMESTAMP_COLUMN = PREDICTION_TS
  BASELINE = CHANGE_ME_DATABASE.MONITORING.MODEL_BASELINE
  ID_COLUMNS = ('ENTITY_KEY')
  PREDICTION_SCORE_COLUMNS = ('PREDICTION');

/*
  CHANGE ME when actual regression values are populated and validated:
  add this clause before the final semicolon above:

    ACTUAL_SCORE_COLUMNS = ('ACTUAL')

  Classification alternatives:
  - Binary classification may use prediction scores or classes; actuals are
    classes.
  - Multi-class classification uses STRING prediction and actual classes.
  Replace PREDICTION_SCORE_COLUMNS with the appropriate documented
  PREDICTION_CLASS_COLUMNS / ACTUAL_CLASS_COLUMNS clauses and align the table
  column types in 04_processing_tables.sql.
*/

SHOW MODEL MONITORS IN SCHEMA CHANGE_ME_DATABASE.MODEL_REGISTRY;
DESCRIBE MODEL MONITOR CHANGE_ME_DATABASE.MODEL_REGISTRY.CHANGE_ME_MONITOR_NAME;

-- Safe if the monitor exists and was suspended after source-related failures.
ALTER MODEL MONITOR IF EXISTS
  CHANGE_ME_DATABASE.MODEL_REGISTRY.CHANGE_ME_MONITOR_NAME RESUME;
