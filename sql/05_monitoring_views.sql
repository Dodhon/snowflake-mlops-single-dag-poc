/*
  05_monitoring_views.sql
  Creates the live Model Monitor source and a fixed historical baseline.

  CHANGE ME:
  - CHANGE_ME_ROLE
  - CHANGE_ME_DATABASE
  - CHANGE_ME_WAREHOUSE
  - The cutoff timestamp marked CHANGE_ME_BASELINE_CUTOFF
  - Included feature/prediction/actual columns if your model contract differs

  The baseline must be fixed. Do not use a moving expression such as
  DATEADD(day, -30, CURRENT_TIMESTAMP()) because the reference distribution
  would change on every refresh.
*/

USE ROLE CHANGE_ME_ROLE;
USE WAREHOUSE CHANGE_ME_WAREHOUSE;
USE DATABASE CHANGE_ME_DATABASE;
USE SCHEMA MONITORING;

CREATE OR REPLACE VIEW CHANGE_ME_DATABASE.MONITORING.MODEL_MONITOR_SOURCE AS
SELECT
  RUN_ID,
  ENTITY_KEY,
  PREDICTION_TS,
  MODEL_NAME,
  MODEL_VERSION,
  FEATURE_VIEW_VERSION,
  FEATURE_1,
  FEATURE_2,
  PREDICTION,
  ACTUAL,
  CREATED_AT
FROM CHANGE_ME_DATABASE.MONITORING.PREDICTIONS;

/*
  CHANGE ME — CHANGE_ME_BASELINE_CUTOFF:
  Replace 2000-01-01 00:00:00 with a fixed timestamp that selects a stable,
  representative historical prediction sample. The valid example value keeps
  the SQL parseable before customization, but it may intentionally return zero
  rows in a new account.
*/
CREATE OR REPLACE VIEW CHANGE_ME_DATABASE.MONITORING.MODEL_BASELINE AS
SELECT
  RUN_ID,
  ENTITY_KEY,
  PREDICTION_TS,
  MODEL_NAME,
  MODEL_VERSION,
  FEATURE_VIEW_VERSION,
  FEATURE_1,
  FEATURE_2,
  PREDICTION,
  ACTUAL,
  CREATED_AT
FROM CHANGE_ME_DATABASE.MONITORING.PREDICTIONS
WHERE PREDICTION_TS < TO_TIMESTAMP_NTZ('2000-01-01 00:00:00');

DESCRIBE VIEW CHANGE_ME_DATABASE.MONITORING.MODEL_MONITOR_SOURCE;
DESCRIBE VIEW CHANGE_ME_DATABASE.MONITORING.MODEL_BASELINE;

-- The baseline must contain rows before drift evidence can be demonstrated.
SELECT COUNT(*) AS BASELINE_ROW_COUNT
FROM CHANGE_ME_DATABASE.MONITORING.MODEL_BASELINE;
