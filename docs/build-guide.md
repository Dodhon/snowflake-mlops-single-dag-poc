# Beginning-to-End Build Guide

Complete each step's pass condition before moving to the next step.

## 1. Fill the object-name sheet

Choose neutral account-specific names for:

```text
CONNECTION
POC_DATABASE
WAREHOUSE
RAW_SCHEMA
FEATURE_STORE_SCHEMA
REGISTRY_SCHEMA
MONITORING_SCHEMA
OBSERVABILITY_SCHEMA
SOURCE_TABLE
SOURCE_STREAM
ENTITY_KEY
EVENT_TIMESTAMP
LABEL_COLUMN
FEATURE_TABLE
FEATURE_VIEW_NAME
MODEL_NAME
MODEL_FUNCTION
PREDICTIONS_TABLE
```

Do not place credentials, tokens, private keys, or connection secrets in the repository.

**Pass:** every placeholder needed by later steps has one chosen value.

## 2. Pin dependencies

Pin compatible versions of:

```text
snowflake-connector-python
snowflake-snowpark-python
snowflake-ml-python
pandas
scikit-learn or another supported model package
```

ML Jobs require `snowflake-ml-python` 1.26.0 or later, although the minimum architecture uses a headless Notebook Project rather than making ML Jobs a graph dependency.

**Pass:** the selected runtime can import the Snowflake ML Feature Store, Dataset, Experiment, and Registry APIs.

## 3. Verify the connection and account capabilities

Run a Snowflake CLI connection test, then verify the active role, warehouse, database context, and region.

Confirm the role can create:

- Database and schemas
- Warehouse
- Stream
- Tasks and task graph
- Feature Store objects
- Dataset and Experiment objects
- Registry model versions
- Model Monitor
- Optional Event Table

**Pass:** all required object types can be created in the target account.

## 4. Create one database, warehouse, and schema set

Create one development-only database with schemas for:

```text
RAW
FEATURE_STORE
MODEL_REGISTRY
MONITORING
OBSERVABILITY
```

Use one warehouse for the first POC.

**Pass:** all schemas and the warehouse are visible to the execution role.

## 5. Create or load `SOURCE_DATA`

Minimum contract:

```text
ENTITY_KEY
EVENT_TS
LABEL
RAW FEATURE INPUTS
```

Load:

- Historical rows for candidate evaluation
- A small controlled current batch for graph triggering and final scoring

**Pass:** entity count, row count, minimum timestamp, and maximum timestamp match the planned sample.

## 6. Create the Stream

Create one Stream on `SOURCE_DATA`.

Only the root task may read this Stream.

**Pass:** inserting a controlled row makes `SYSTEM$STREAM_HAS_DATA` return true.

## 7. Create `FEATURE_VALUES`

Include:

```text
RUN_ID
ENTITY_KEY
FEATURE_TS
FEATURE_VIEW_VERSION
FEATURE COLUMNS
LABEL
COMPUTED_AT
```

The root task must write idempotently at the chosen logical grain.

**Pass:** a manual feature transformation writes expected rows without duplicate entity/time/version keys.

## 8. Register the Feature Store

Using `snowflake-ml-python`:

1. Open/create the Feature Store schema.
2. Register one Entity using `ENTITY_KEY`.
3. Define an external Feature View over `FEATURE_VALUES`.
4. Set `refresh_freq=None`.
5. Register version `V1`.

**Pass:** the Feature Store API can list and read Feature View `V1`.

## 9. Create `PREDICTIONS` and monitor views

Create the predictions table with exact model provenance. Create:

- `MODEL_MONITOR_SOURCE` view over predictions
- `MODEL_BASELINE` fixed-cutoff view over stable historical data

**Pass:** both views compile before they contain production rows.

## 10. Optionally create one Event Table

Use one Event Table for task, procedure, and supported Snowpark/Notebook events. Set a narrow event level such as `ERROR` initially.

Skip this step if built-in Task History and Query History are sufficient for the POC.

**Pass:** a controlled task failure can be found either in the Event Table or built-in task history.

## 11. Seed an approved baseline model

Train and register one simple baseline as `V0_BASELINE`. Ensure it is callable through the intended model function and make it the Registry default.

The baseline provides:

- A comparison target
- A production/default version before the candidate exists
- A rollback target

**Pass:** Registry shows `V0_BASELINE`, and a fixed smoke input can call it successfully.

## 12. Implement `T00_BUILD_FEATURES`

The root task:

1. Triggers when the Stream has data.
2. Generates a run identifier.
3. Reads and consumes the Stream.
4. Computes model-ready features.
5. Writes `FEATURE_VALUES`.
6. Returns success only after rows are durable.

Use `OVERLAP_POLICY = NO_OVERLAP` for the root.

**Pass:** one source insert causes one feature batch, and rerunning the transformation does not duplicate rows.

## 13. Implement the synchronous training Notebook Project

The Notebook Project executed by `T01` must:

1. Read Feature View `V1`.
2. Create a versioned Dataset.
3. Start an Experiment run.
4. Record parameters, runtime, package versions, source window, Dataset identity, and feature-view identity.
5. Train the candidate with deterministic seeds.
6. Evaluate the candidate against the baseline using one holdout or small walk-forward test.
7. Run a candidate inference smoke check.
8. Log the candidate in Model Registry with a unique version.
9. Store candidate and baseline metrics in Experiment and Registry metadata.
10. Set the candidate as Registry default only when all promotion checks pass.
11. Otherwise leave the current default unchanged.

**Pass:** manual headless execution creates the Dataset, Experiment run, candidate version, metric evidence, and deterministic promotion result.

## 14. Implement `T01_TRAIN_EVALUATE_REGISTER_PROMOTE`

The task synchronously executes the Notebook Project. It must not report success before the notebook reaches a terminal result.

**Pass:** after `T00`, `T01` creates one candidate and either promotes it or retains the baseline without manual intervention.

## 15. Implement `T02_SCORE_AND_WRITE_PREDICTIONS`

The task:

1. Resolves the Registry default/selected version after promotion.
2. Reads the current feature batch.
3. Scores it.
4. Validates required output values.
5. Writes directly to `PREDICTIONS`.
6. Stores the exact model version used.

**Pass:** prediction count matches scoring-input count, and every prediction has a model version.

## 16. Implement `T03_ENSURE_MODEL_MONITOR`

The task:

1. Resolves the selected version.
2. Verifies monitor-source column types.
3. Checks whether that version already has a monitor.
4. Creates the monitor if needed.
5. Verifies the monitor is not suspended.

A model-version monitor must be in the same database and schema as its Registry model.

**Pass:** the selected model version has one visible monitor pointed at the expected source and baseline.

## 17. Implement `T99_FINALIZER`

The finalizer provides a terminal graph result using Snowflake graph/task history and optional event logs. It should expose whether the graph:

- Promoted the candidate
- Retained the baseline
- Failed before prediction output
- Failed during monitoring setup

A custom run-ledger table is deferred.

**Pass:** every graph run has an inspectable terminal state.

## 18. Create the Task Graph

Create dependencies:

```text
T00_BUILD_FEATURES
  -> T01_TRAIN_EVALUATE_REGISTER_PROMOTE
  -> T02_SCORE_AND_WRITE_PREDICTIONS
  -> T03_ENSURE_MODEL_MONITOR

T99_FINALIZER finalizes T00_BUILD_FEATURES
```

All graph tasks must have the same owner and reside in the same database and schema.

**Pass:** dependency inspection shows one root, three linear children, and one finalizer.

## 19. Enable and trigger the graph

Resume descendants before the root or enable the graph recursively. Insert one controlled source batch and let the Stream trigger the root.

**Pass:** one complete graph execution appears in `COMPLETE_TASK_GRAPHS`.

## 20. Run the acceptance demonstration

Show:

1. Source rows and Stream trigger.
2. Feature rows and Feature View version.
3. Dataset version and Experiment run.
4. Baseline and candidate Registry versions.
5. Candidate-versus-baseline metric.
6. Promotion decision and selected Registry default.
7. Prediction rows with exact model version.
8. Model Monitor for the selected version.
9. Task Graph history and related query history.

**Pass:** all nine artifacts come from the same controlled execution.

## 21. Stop at the POC boundary

Do not add production hardening until the acceptance demonstration works. The next layer may include durable batches, ledgers, staging publication, persistent backtest evidence, alerts, environment promotion, and CI/CD, but none is required to prove this graph.