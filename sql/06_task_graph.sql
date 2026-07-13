/*
  06_task_graph.sql
  Creates the linear Stream-triggered Task Graph.

  CHANGE ME:
  - CHANGE_ME_ROLE
  - CHANGE_ME_DATABASE
  - CHANGE_ME_WAREHOUSE
  - CHANGE_ME_SOURCE_STREAM
  - CHANGE_ME_BUILD_FEATURES_PROCEDURE
  - CHANGE_ME_NOTEBOOK_PROJECT
  - CHANGE_ME_NOTEBOOK_FILE.ipynb       (Snowflake project path/name)
  - CHANGE_ME_COMPUTE_POOL
  - CHANGE_ME_RUNTIME
  - CHANGE_ME_NOTEBOOK_ARGUMENTS
  - CHANGE_ME_PATH/requirements.txt     (Snowflake project-relative path)
  - CHANGE_ME_SCORE_PROCEDURE
  - CHANGE_ME_ENSURE_MONITOR_PROCEDURE

  REQUIRED PRE-EXISTING EXECUTION OBJECTS
  1. CHANGE_ME_BUILD_FEATURES_PROCEDURE()
     - is the only code that consumes CHANGE_ME_SOURCE_STREAM
     - writes durable FEATURE_VALUES rows
     - safely handles a false-positive Stream trigger with zero rows
  2. CHANGE_ME_NOTEBOOK_PROJECT
     - creates the Dataset and Experiment run
     - trains, evaluates, and registers the candidate
     - changes the Registry default only when the promotion gate passes
     - returns only after the run reaches a terminal state
  3. CHANGE_ME_SCORE_PROCEDURE()
     - resolves the approved/default Registry version
     - scores the current feature batch
     - writes PREDICTIONS with the exact version used
  4. CHANGE_ME_ENSURE_MONITOR_PROCEDURE()
     - creates or verifies one monitor for the selected version

  This file deliberately does not create placeholder/no-op procedure bodies.
  A no-op would let the graph appear successful without producing ML evidence.
*/

USE ROLE CHANGE_ME_ROLE;
USE WAREHOUSE CHANGE_ME_WAREHOUSE;
USE DATABASE CHANGE_ME_DATABASE;
USE SCHEMA ML_OPS;

-- Root: the only Stream consumer. The graph cannot overlap with itself.
CREATE OR REPLACE TASK CHANGE_ME_DATABASE.ML_OPS.T00_BUILD_FEATURES
  WAREHOUSE = CHANGE_ME_WAREHOUSE
  OVERLAP_POLICY = NO_OVERLAP
  TASK_AUTO_RETRY_ATTEMPTS = 1
  SUSPEND_TASK_AFTER_NUM_FAILURES = 3
  LOG_LEVEL = 'ERROR'
  QUERY_TAG = '{"app":"snowflake_mlops_poc","env":"dev","graph":"single_dag_poc","step":"build_features"}'
  COMMENT = 'Consumes the source Stream and writes durable feature rows'
  WHEN SYSTEM$STREAM_HAS_DATA(
    'CHANGE_ME_DATABASE.RAW.CHANGE_ME_SOURCE_STREAM'
  )
AS
  CALL CHANGE_ME_DATABASE.ML_OPS.CHANGE_ME_BUILD_FEATURES_PROCEDURE();

-- Training task: runs the complete Dataset -> Experiment -> train -> evaluate
-- -> register -> promote-or-retain sequence synchronously.
CREATE OR REPLACE TASK CHANGE_ME_DATABASE.ML_OPS.T01_TRAIN_EVALUATE_REGISTER_PROMOTE
  WAREHOUSE = CHANGE_ME_WAREHOUSE
  LOG_LEVEL = 'ERROR'
  QUERY_TAG = '{"app":"snowflake_mlops_poc","env":"dev","graph":"single_dag_poc","step":"train_evaluate_register_promote"}'
  COMMENT = 'Synchronously trains, evaluates, registers, and gates one candidate'
  AFTER CHANGE_ME_DATABASE.ML_OPS.T00_BUILD_FEATURES
AS
  EXECUTE NOTEBOOK PROJECT CHANGE_ME_DATABASE.ML_OPS.CHANGE_ME_NOTEBOOK_PROJECT
    MAIN_FILE = 'CHANGE_ME_NOTEBOOK_FILE.ipynb'
    COMPUTE_POOL = 'CHANGE_ME_COMPUTE_POOL'
    QUERY_WAREHOUSE = 'CHANGE_ME_WAREHOUSE'
    RUNTIME = 'CHANGE_ME_RUNTIME'
    ARGUMENTS = 'CHANGE_ME_NOTEBOOK_ARGUMENTS'
    REQUIREMENTS_FILE = 'CHANGE_ME_PATH/requirements.txt';

-- Scoring task: must record the exact selected Registry version in every row.
CREATE OR REPLACE TASK CHANGE_ME_DATABASE.ML_OPS.T02_SCORE_AND_WRITE_PREDICTIONS
  WAREHOUSE = CHANGE_ME_WAREHOUSE
  LOG_LEVEL = 'ERROR'
  QUERY_TAG = '{"app":"snowflake_mlops_poc","env":"dev","graph":"single_dag_poc","step":"score_and_write_predictions"}'
  COMMENT = 'Scores with the selected Registry version and persists predictions'
  AFTER CHANGE_ME_DATABASE.ML_OPS.T01_TRAIN_EVALUATE_REGISTER_PROMOTE
AS
  CALL CHANGE_ME_DATABASE.ML_OPS.CHANGE_ME_SCORE_PROCEDURE();

-- Monitoring task: verifies/creates a Model Monitor for the selected version.
CREATE OR REPLACE TASK CHANGE_ME_DATABASE.ML_OPS.T03_ENSURE_MODEL_MONITOR
  WAREHOUSE = CHANGE_ME_WAREHOUSE
  LOG_LEVEL = 'ERROR'
  QUERY_TAG = '{"app":"snowflake_mlops_poc","env":"dev","graph":"single_dag_poc","step":"ensure_model_monitor"}'
  COMMENT = 'Ensures selected-version monitoring exists and is active'
  AFTER CHANGE_ME_DATABASE.ML_OPS.T02_SCORE_AND_WRITE_PREDICTIONS
AS
  CALL CHANGE_ME_DATABASE.ML_OPS.CHANGE_ME_ENSURE_MONITOR_PROCEDURE();

-- Finalizer: runs after the graph finishes or a graph task fails.
CREATE OR REPLACE TASK CHANGE_ME_DATABASE.ML_OPS.T99_FINALIZER
  WAREHOUSE = CHANGE_ME_WAREHOUSE
  FINALIZE = CHANGE_ME_DATABASE.ML_OPS.T00_BUILD_FEATURES
  LOG_LEVEL = 'ERROR'
  QUERY_TAG = '{"app":"snowflake_mlops_poc","env":"dev","graph":"single_dag_poc","step":"finalizer"}'
  COMMENT = 'Makes the graph terminal state visible in Task History'
AS
  SELECT SYSTEM$SET_RETURN_VALUE('FINALIZER_COMPLETED');

/*
  ENABLE THE GRAPH — intentionally commented.
  SYSTEM$TASK_DEPENDENTS_ENABLE recursively resumes the named root and all
  dependents. Run this only after:
  1. all procedures and the Notebook Project pass manual smoke checks;
  2. 07_model_monitor.sql proves the monitor DDL for an approved version; and
  3. the source Stream is ready for a controlled run.

  SELECT SYSTEM$TASK_DEPENDENTS_ENABLE(
    'CHANGE_ME_DATABASE.ML_OPS.T00_BUILD_FEATURES'
  );
*/

/*
  OPTIONAL MANUAL DEV EXECUTION
  A Stream-triggered root normally starts when the Stream has data. Use this
  only for a controlled test after checking that the Stream and source batch
  are ready.

  EXECUTE TASK CHANGE_ME_DATABASE.ML_OPS.T00_BUILD_FEATURES;
*/
