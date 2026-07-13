/*
  Snowflake MLOps single-DAG POC — read this file before running anything.

  HOW TO USE
  1. Copy this folder to your working branch.
  2. Search every .sql file for the exact text: CHANGE ME
  3. Replace every CHANGE_ME_* token with an unquoted Snowflake identifier
     unless the surrounding comments say the value is a quoted path/string.
  4. Keep the same replacement in every file.
  5. Run 01 through 05 in order.
  6. Register the Feature View and baseline model, then implement/smoke-test
     the three procedures and Notebook Project described in 06.
  7. Run 06 to create the suspended graph. Do not enable it yet.
  8. Run 07 against an existing approved version to prove monitor DDL.
  9. Enable the graph using the commented statement at the end of 06.
 10. Run 08 for acceptance checks.
 11. Use 09 only for an intentional suspension or rollback.

  IDENTIFIER RULE
  The templates use unquoted uppercase identifiers. Prefer names containing
  only letters, digits, and underscores. If you choose quoted mixed-case names,
  you must add double quotes consistently in every file.

  REQUIRED GLOBAL REPLACEMENTS

  CHANGE_ME_ROLE
    Snowflake role that owns every object in this POC Task Graph.

  CHANGE_ME_DATABASE
    POC database name.

  CHANGE_ME_WAREHOUSE
    Warehouse used by SQL tasks, scoring, and Model Monitor refresh.

  CHANGE_ME_SOURCE_TABLE
    Existing or sample source-table name in CHANGE_ME_DATABASE.RAW.

  CHANGE_ME_SOURCE_STREAM
    Stream created over CHANGE_ME_SOURCE_TABLE.

  CHANGE_ME_ENTITY_KEY_COLUMN
    Source-table entity/join-key column.

  CHANGE_ME_EVENT_TS_COLUMN
    Source-table event-time column. Use TIMESTAMP_NTZ where possible.

  CHANGE_ME_LABEL_COLUMN
    Source-table ground-truth column.

  CHANGE_ME_RAW_FEATURE_1_COLUMN / CHANGE_ME_RAW_FEATURE_2_COLUMN
    Source input columns used by your feature transformation.

  CHANGE_ME_FEATURE_1_EXPRESSION / CHANGE_ME_FEATURE_2_EXPRESSION
    Expressions used by your feature-building procedure or SQL.

  CHANGE_ME_MODEL_NAME
    First-class Snowflake Model Registry model object.

  CHANGE_ME_MODEL_FUNCTION
    Model inference function, normally PREDICT.

  CHANGE_ME_NOTEBOOK_PROJECT
    Snowflake Notebook Project object used for synchronous training.

  CHANGE_ME_NOTEBOOK_FILE.ipynb
    MAIN_FILE inside the Notebook Project.

  CHANGE_ME_COMPUTE_POOL
    Compute Pool used by the Notebook Project.

  CHANGE_ME_RUNTIME
    Supported Notebook Project runtime, for example V2.2-CPU-PY3.10.

  CHANGE_ME_PATH/requirements.txt
    Requirements file path relative to the Notebook Project. This is a
    Snowflake project path, not a local laptop path.

  CHANGE_ME_NOTEBOOK_ARGUMENTS
    Quoted argument string passed to the training notebook.

  CHANGE_ME_BUILD_FEATURES_PROCEDURE
    Stored procedure that consumes the Stream and writes FEATURE_VALUES.

  CHANGE_ME_SCORE_PROCEDURE
    Stored procedure that resolves the approved/default Registry version,
    scores the current batch, and writes PREDICTIONS with exact version.

  CHANGE_ME_ENSURE_MONITOR_PROCEDURE
    Stored procedure that creates or verifies a Model Monitor for the
    selected model version.

  CHANGE_ME_MONITOR_NAME
    Model Monitor object name. The monitor must live in MODEL_REGISTRY,
    beside CHANGE_ME_MODEL_NAME.

  CHANGE_ME_SELECTED_MODEL_VERSION
    Exact approved Registry version to monitor. Replace this after training.

  CHANGE_ME_PREVIOUS_MODEL_VERSION
    Exact prior approved Registry version used for an intentional rollback.

  CHANGE_ME_BASELINE_CUTOFF
    In 05_monitoring_views.sql, replace the valid example timestamp with the
    fixed cutoff used for your baseline snapshot.

  SAFETY
  - No script contains credentials.
  - No DROP statement executes by default.
  - 02_observability.sql does not change the account Event Table unless you
    deliberately uncomment the ACCOUNTADMIN statement.
  - 09_suspend_and_rollback.sql suspends the graph, but rollback/drop commands
    remain commented until you intentionally enable them.

  IMPORTANT EXECUTION CONTRACT
  The three CHANGE_ME_* procedure objects referenced by 06_task_graph.sql must
  already exist and must return only after their work is durable. The templates
  do not provide fake procedure bodies because feature engineering, model
  signatures, approved-version resolution, and scoring are account-specific.
*/
