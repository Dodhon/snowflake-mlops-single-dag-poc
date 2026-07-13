/*
  09_suspend_and_rollback.sql
  Safely stops new graph runs and documents explicit rollback/cleanup actions.

  CHANGE ME:
  - CHANGE_ME_ROLE
  - CHANGE_ME_DATABASE
  - CHANGE_ME_MODEL_NAME
  - CHANGE_ME_PREVIOUS_MODEL_VERSION

  Only the root-task suspension executes by default. Every rollback or DROP
  statement remains commented because it changes model selection or deletes
  account objects.
*/

USE ROLE CHANGE_ME_ROLE;
USE DATABASE CHANGE_ME_DATABASE;
USE SCHEMA ML_OPS;

-- Safe operational stop: prevents new Task Graph runs from starting.
ALTER TASK IF EXISTS
  CHANGE_ME_DATABASE.ML_OPS.T00_BUILD_FEATURES SUSPEND;

SHOW TASKS IN SCHEMA CHANGE_ME_DATABASE.ML_OPS;

/*
  MODEL ROLLBACK — CHANGE ME and run deliberately.
  This changes only the Registry default/selected version. Scoring code should
  remain unchanged, and the prior candidate version remains available.

  ALTER MODEL CHANGE_ME_DATABASE.MODEL_REGISTRY.CHANGE_ME_MODEL_NAME
    SET DEFAULT_VERSION = 'CHANGE_ME_PREVIOUS_MODEL_VERSION';
*/

/*
  MONITOR SUSPENSION — optional and reversible.

  ALTER MODEL MONITOR IF EXISTS
    CHANGE_ME_DATABASE.MODEL_REGISTRY.CHANGE_ME_MONITOR_NAME SUSPEND;
*/

/*
  DESTRUCTIVE CLEANUP — intentionally commented.

  Drop dependent/finalizer tasks before the root. Confirm that no retained
  POC evidence is needed before enabling any line.

  DROP TASK IF EXISTS CHANGE_ME_DATABASE.ML_OPS.T99_FINALIZER;
  DROP TASK IF EXISTS CHANGE_ME_DATABASE.ML_OPS.T03_ENSURE_MODEL_MONITOR;
  DROP TASK IF EXISTS CHANGE_ME_DATABASE.ML_OPS.T02_SCORE_AND_WRITE_PREDICTIONS;
  DROP TASK IF EXISTS CHANGE_ME_DATABASE.ML_OPS.T01_TRAIN_EVALUATE_REGISTER_PROMOTE;
  DROP TASK IF EXISTS CHANGE_ME_DATABASE.ML_OPS.T00_BUILD_FEATURES;

  DROP STREAM IF EXISTS CHANGE_ME_DATABASE.RAW.CHANGE_ME_SOURCE_STREAM;

  Do not drop the database, source table, Registry model, Feature Store objects,
  Dataset versions, Experiment runs, predictions, or Event Table unless their
  retention and ownership have been reviewed separately.
*/
